#!/usr/bin/env node
// Multi-restaurant operational load simulation for the POS platform.
// Runs only against an ephemeral localhost database ending in _test; all
// credentials, emails, customers and printers are synthetic. Never logs
// tokens, PINs, QR tokens, reservation cancel tokens or tokenized URLs.

import http from 'node:http';
import { execFile, spawn } from 'node:child_process';
import { promisify } from 'node:util';
import { randomUUID } from 'node:crypto';
import os from 'node:os';
import process from 'node:process';
import zlib from 'node:zlib';

const execFileAsync = promisify(execFile);

const API_BASE = process.env.SIM_API_BASE;
const PG_CONTAINER = process.env.SIM_PG_CONTAINER;
const PG_USER = process.env.SIM_PG_USER || 'postgres';
const PG_DB = process.env.SIM_PG_DB || '';
const API_PID = process.env.SIM_API_PID || '';
if (!API_BASE || !PG_CONTAINER || !PG_DB) {
  console.error('error: SIM_API_BASE, SIM_PG_CONTAINER and SIM_PG_DB are required');
  process.exit(1);
}
if (!PG_DB.endsWith('_test')) {
  console.error('error: simulation database must end in _test');
  process.exit(1);
}

const REST_COUNT = intEnv('SIM_RESTAURANTS', 20);
const ONLY_SCENARIOS = (process.env.SIM_SCENARIOS || '')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const DURATION_OVERRIDE = intEnv('SIM_DURATION_MS', 0);
const WARMUP_OVERRIDE = intEnv('SIM_WARMUP_MS', 0);
const CASHIER_POST_PAYMENT_FULL = process.env.SIM_CASHIER_POST_PAYMENT_FULL !== '0';
const ACCEPT_GZIP = process.env.SIM_ACCEPT_GZIP === '1';

const OWNER_EMAIL = 'owner@sim.example.test';
const OWNER_PIN = '593817';
const STAFF_PIN = '593818';
const OWNER_TOKEN = { value: '' };

// --- Deterministic PRNG + helpers -------------------------------------------

function intEnv(name, fallback) {
  const raw = process.env[name];
  if (raw == null || raw === '') return fallback;
  const n = Number(raw);
  if (!Number.isFinite(n) || n < 0) {
    throw new Error(`${name} must be a non-negative number`);
  }
  return Math.floor(n);
}

function mulberry32(seed) {
  let a = seed >>> 0;
  return function rand() {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const rand = mulberry32(20261228);
const randInt = (min, max) => min + Math.floor(rand() * (max - min + 1));
const chance = (p) => rand() < p;
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
function hash32(text) {
  let h = 2166136261;
  for (let i = 0; i < text.length; i++) {
    h ^= text.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

function ymd(date) {
  return date.toISOString().slice(0, 10);
}
function utcDayOffset(days) {
  const now = new Date();
  return new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() + days));
}

function pad2(n) {
  return String(n).padStart(2, '0');
}

function utf8Bytes(text) {
  return Buffer.byteLength(text, 'utf8');
}

function sanitizeDetail(text) {
  return String(text || '')
    .replace(/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/gi, '<redacted>')
    .replace(/Bearer\s+\S+/gi, 'Bearer <redacted>')
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 180);
}

function percentile(values, p) {
  if (!values.length) return 0;
  const sorted = values.slice().sort((a, b) => a - b);
  const idx = Math.max(0, Math.min(sorted.length - 1, Math.ceil((p / 100) * sorted.length) - 1));
  return sorted[idx];
}

function round(n, digits = 1) {
  const f = 10 ** digits;
  return Math.round(n * f) / f;
}

// --- Logging (never logs secrets or tokenized paths) ------------------------

const errorLogCounts = new Map();
let actorErrorLines = 0;
function logActorError(where, err) {
  const message = sanitizeDetail(err && err.message ? err.message : err);
  const key = `${where}:${message}`;
  const count = (errorLogCounts.get(key) || 0) + 1;
  errorLogCounts.set(key, count);
  if (count <= 2 && actorErrorLines < 80) {
    actorErrorLines += 1;
    console.error(`[actor-error] ${where}: ${message}`);
  }
}
function logInfo(message) {
  console.error(message);
}

// --- HTTP client + metrics --------------------------------------------------

const agent = new http.Agent({
  keepAlive: true,
  maxSockets: 2048,
  maxFreeSockets: 512,
  keepAliveMsecs: 1000,
});

let currentMetrics = null;

class Metrics {
  constructor() {
    this.recording = false;
    this.startMs = 0;
    this.endAt = 0;
  }
  reset(startMs, durationMs) {
    this.recording = false;
    this.startMs = startMs;
    this.endAt = startMs + durationMs;
    this.byLabel = new Map();
    this.allDurations = [];
    this.totalRequests = 0;
    this.totalBytes = 0;
    this.errorCount = 0;
    this.errorSamples = [];
    this.errorSummary = new Map();
    this.buckets = new Map();
    this.statusClasses = { '2xx': 0, '3xx': 0, '4xx': 0, '5xx': 0, net: 0 };
    this.wsStaffDelay = [];
    this.wsPublicDelay = [];
    this.wsFrames = 0;
    this.wsOpens = { staff: 0, public: 0 };
    this.wsReconnects = { staff: 0, public: 0 };
    this.counts = {};
  }
  begin() {
    this.recording = true;
  }
  finish() {
    this.recording = false;
  }
  labelEntry(label) {
    let e = this.byLabel.get(label);
    if (!e) {
      e = { count: 0, errors: 0, durations: [], bytes: 0 };
      this.byLabel.set(label, e);
    }
    return e;
  }
  recordSuccess(label, ms, bytes, status, completedAt) {
    if (!this.recording) return;
    if (completedAt > this.endAt) return;
    const e = this.labelEntry(label);
    e.count += 1;
    e.durations.push(ms);
    e.bytes += bytes;
    this.totalRequests += 1;
    this.totalBytes += bytes;
    this.allDurations.push(ms);
    this.statusClasses[`${Math.floor(status / 100)}xx`] += 1;
    const sec = Math.max(0, Math.floor((completedAt - this.startMs) / 1000));
    this.buckets.set(sec, (this.buckets.get(sec) || 0) + 1);
  }
  recordFailure(label, ms, bytes, status, completedAt, message) {
    if (!this.recording) return;
    if (completedAt > this.endAt) return;
    const e = this.labelEntry(label);
    e.count += 1;
    e.errors += 1;
    e.durations.push(ms);
    e.bytes += bytes;
    this.totalRequests += 1;
    this.totalBytes += bytes;
    this.allDurations.push(ms);
    this.errorCount += 1;
    if (status === 0) this.statusClasses.net += 1;
    else this.statusClasses[`${Math.floor(status / 100)}xx`] += 1;
    const bucketKey = `${label}|${status}|${message}`;
    const existing = this.errorSummary.get(bucketKey);
    if (existing) existing.count += 1;
    else this.errorSummary.set(bucketKey, { count: 1, label, status, message });
    if (this.errorSamples.length < 20) {
      this.errorSamples.push({ label, status, message });
    }
    const sec = Math.max(0, Math.floor((completedAt - this.startMs) / 1000));
    this.buckets.set(sec, (this.buckets.get(sec) || 0) + 1);
  }
  inc(name, delta = 1) {
    if (!this.recording) return;
    this.counts[name] = (this.counts[name] || 0) + delta;
  }
  wsEvent(kind, msg, openedAt) {
    if (!this.recording || Date.now() > this.endAt) return;
    this.wsFrames += 1;
    const threshold = Number.isFinite(msg.connectedLatestId) ? msg.connectedLatestId : 0;
    if (msg.id > threshold) {
      const created = Date.parse(msg.created_at);
      if (Number.isFinite(created)) {
        const delay = Math.max(0, Date.now() - created);
        if (kind === 'staff') this.wsStaffDelay.push(delay);
        else this.wsPublicDelay.push(delay);
      }
    }
  }
  wsOpen(kind) {
    if (this.recording) this.wsOpens[kind] += 1;
  }
  wsReconnect(kind) {
    if (this.recording) this.wsReconnects[kind] += 1;
  }
}

function httpRequest(method, path, { token = null, body = null, label = 'request', timeoutMs = 20000 } = {}) {
  return new Promise((resolve, reject) => {
    const startedAt = Date.now();
    const hrtime = process.hrtime.bigint();
    const payload = body === null || body === undefined ? null : JSON.stringify(body);
    const headers = {};
    if (payload !== null) {
      headers['Content-Type'] = 'application/json';
      headers['Content-Length'] = utf8Bytes(payload);
    }
    if (token) headers.Authorization = `Bearer ${token}`;
    if (ACCEPT_GZIP) headers['Accept-Encoding'] = 'gzip';
    let settled = false;
    const finishFailure = (code) => {
      if (settled) return;
      settled = true;
      const elapsed = Number(process.hrtime.bigint() - hrtime) / 1e6;
      const message = `network ${code || 'error'}`;
      const m = currentMetrics;
      if (m) m.recordFailure(label, elapsed, 0, 0, Date.now(), message);
      reject(new Error(`request failed [${label}] ${message}`));
    };
    const req = http.request(API_BASE + path, { method, headers, agent }, (res) => {
      const chunks = [];
      let size = 0;
      res.on('data', (chunk) => {
        chunks.push(chunk);
        size += chunk.length;
      });
      res.on('end', () => {
        if (settled) return;
        settled = true;
        const elapsed = Number(process.hrtime.bigint() - hrtime) / 1e6;
        const completedAt = Date.now();
        const raw = Buffer.concat(chunks);
        let decoded = raw;
        if (String(res.headers['content-encoding'] || '').toLowerCase() === 'gzip') {
          try {
            decoded = zlib.gunzipSync(raw);
          } catch (err) {
            finishFailure(`gunzip:${err.code || err.message}`);
            return;
          }
        }
        const text = decoded.toString('utf8');
        let json = null;
        if (text) {
          try {
            json = JSON.parse(text);
          } catch {
            json = null;
          }
        }
        const status = res.statusCode || 0;
        const m = currentMetrics;
        if (m) {
          if (status >= 200 && status < 300) {
            m.recordSuccess(label, elapsed, size, status, completedAt);
          } else {
            const detail =
              json && typeof json === 'object'
                ? json.detail || json.title || json.error || json.message || ''
                : '';
            const message = `HTTP ${status} ${sanitizeDetail(detail)}`;
            m.recordFailure(label, elapsed, size, status, completedAt, message);
          }
        }
        resolve({
          status,
          json,
          text,
          bytes: size,
          ms: elapsed,
          get ok() {
            return this.status >= 200 && this.status < 300;
          },
        });
      });
      res.on('error', (err) => finishFailure(err.code || err.message));
    });
    req.on('error', (err) => finishFailure(err.code || err.message));
    req.setTimeout(timeoutMs, () => {
      req.destroy(Object.assign(new Error('timeout'), { code: 'ETIMEOUT' }));
    });
    if (payload !== null) req.write(payload);
    req.end();
    void startedAt;
  });
}

async function api(method, path, opts = {}) {
  const res = await httpRequest(method, path, opts);
  if (res.status < 200 || res.status >= 300) {
    const detail =
      res.json && typeof res.json === 'object'
        ? res.json.detail || res.json.title || res.json.error || res.json.message || ''
        : '';
    const err = new Error(
      `HTTP ${res.status} [${opts.label || 'request'}] ${sanitizeDetail(detail)}`,
    );
    err.status = res.status;
    err.json = res.json;
    err.label = opts.label;
    throw err;
  }
  return res.json;
}

function track(ctx, promise) {
  ctx.pending.add(promise);
  promise.catch(() => {}).finally(() => ctx.pending.delete(promise));
  return promise;
}

async function pause(ctx, ms, interruptible = true) {
  if (ms <= 0) return;
  const end = Date.now() + ms;
  while (Date.now() < end) {
    if (interruptible && ctx.stopping) return;
    await sleep(Math.min(100, Math.max(1, end - Date.now())));
  }
}

// --- WebSocket helper -------------------------------------------------------

function createSocket(ctx, { url, kind, useConnectedLatest = true, onConnected, onEvent, onResync, onOpen, label }) {
  let closed = false;
  let ws = null;
  let timer = null;
  let connectedLatestId = 0;
  let latestEventId = 0;
  const handle = {
    close() {
      closed = true;
      if (timer) {
        clearTimeout(timer);
        timer = null;
      }
      try {
        ws?.close();
      } catch {
        // Best effort teardown.
      }
    },
    get connected() {
      return ws && ws.readyState === 1;
    },
    get latestEventId() {
      return latestEventId;
    },
  };
  function connect() {
    if (closed) return;
    try {
      ws = new WebSocket(url);
    } catch (err) {
      logActorError(label, new Error(`websocket init failed`));
      timer = setTimeout(connect, 1000);
      return;
    }
    ws.addEventListener('open', () => {
      if (closed) return;
      if (currentMetrics) currentMetrics.wsOpen(kind);
      try {
        onOpen?.();
      } catch (err) {
        logActorError(label, err);
      }
    });
    ws.addEventListener('message', (event) => {
      if (closed) return;
      let msg;
      try {
        msg = JSON.parse(String(event.data));
      } catch {
        return;
      }
      if (!msg || typeof msg !== 'object') return;
      if (msg.type === 'connected') {
        connectedLatestId = Number(msg.latest_event_id) || 0;
        if (useConnectedLatest) latestEventId = Math.max(latestEventId, connectedLatestId);
        try {
          onConnected?.(msg);
        } catch (err) {
          logActorError(label, err);
        }
        return;
      }
      if (msg.type === 'resync') {
        try {
          onResync?.();
        } catch (err) {
          logActorError(label, err);
        }
        return;
      }
      if (msg.type !== 'event') return;
      const id = Number(msg.id) || 0;
      if (id > 0) {
        if (id <= latestEventId) return;
        latestEventId = id;
      }
      const enriched = { ...msg, connectedLatestId };
      if (currentMetrics) currentMetrics.wsEvent(kind, enriched, 0);
      try {
        onEvent?.(enriched, msg.payload || {});
      } catch (err) {
        logActorError(label, err);
      }
    });
    ws.addEventListener('close', () => {
      if (closed) return;
      if (currentMetrics) currentMetrics.wsReconnect(kind);
      timer = setTimeout(connect, 500);
    });
    ws.addEventListener('error', () => {
      // The close handler performs reconnection; never log the socket URL.
    });
  }
  connect();
  return handle;
}

// --- Seeding via API --------------------------------------------------------

const DAY_SERVICES = [
  { service: 'lunch', opens_at: '11:00', closes_at: '15:00', closed: false },
  { service: 'dinner', opens_at: '18:00', closes_at: '23:00', closed: false },
];
function openingHours() {
  const out = [];
  for (let day = 0; day < 7; day++) {
    for (const s of DAY_SERVICES) {
      out.push({
        day_of_week: day,
        service: s.service,
        opens_at: s.opens_at,
        closes_at: s.closes_at,
        closed: s.closed,
      });
    }
  }
  return out;
}

function restaurantBody(index, name) {
  const num = pad2(index + 1);
  return {
    name,
    address: 'Rua de Teste 1',
    phone: '+351 210 000 000',
    email: `rest${num}@sim.example.test`,
    currency: 'EUR',
    timezone: 'UTC',
    takeaway_enabled: true,
    reservations_enabled: true,
    qr_ordering_enabled: true,
    pickup_lead_minutes: 15,
    pickup_slot_minutes: 15,
    pickup_max_orders_per_slot: 100,
    pickup_max_ahead_days: 7,
    customer_orders_require_approval: false,
    qr_orders_require_approval: false,
    reservation_duration_minutes: 90,
    reservation_buffer_minutes: 15,
    reservation_slot_minutes: 30,
    reservation_max_ahead_days: 30,
    reservation_min_party_size: 1,
    reservation_max_party_size: 20,
    reservations_require_approval: false,
    estimated_prep_minutes: 20,
    opening_hours: openingHours(),
    website_published: true,
  };
}

const STAFF_ACCOUNTS = [
  { key: 'waiter1', role: 'waiter' },
  { key: 'waiter2', role: 'waiter' },
  { key: 'cashier1', role: 'cashier' },
  { key: 'cashier2', role: 'cashier' },
  { key: 'kitchen1', role: 'kitchen' },
  { key: 'bar1', role: 'bar' },
];

async function seedRestaurantData(index, restaurant) {
  const rid = restaurant.id;
  const token = OWNER_TOKEN.value;
  const pad = pad2(index + 1);

  const zone = await api('POST', `/api/v1/restaurants/${rid}/zones`, {
    token,
    body: { name: 'Sala Principal' },
    label: 'seed_zone',
  });

  const tables = [];
  for (let i = 0; i < 30; i++) {
    const t = await api('POST', `/api/v1/zones/${zone.id}/tables`, {
      token,
      body: {
        label: String(i + 1),
        capacity: 4,
        position_x: (i % 6) * 220,
        position_y: Math.floor(i / 6) * 150,
        width: 140,
        height: 90,
      },
      label: 'seed_table',
    });
    tables.push({ id: t.id, label: t.label, qr_token: t.qr_token, state: 'free' });
  }

  const products = { dine_in: [], takeaway: [] };
  for (const menuType of ['dine_in', 'takeaway']) {
    const menu = await api('POST', `/api/v1/restaurants/${rid}/menus`, {
      token,
      body: { type: menuType, name: menuType === 'dine_in' ? 'Dine-In' : 'Takeaway' },
      label: 'seed_menu',
    });
    const catFood = await api('POST', `/api/v1/menus/${menu.id}/categories`, {
      token,
      body: { name_pt: 'Cozinha', name_en: 'Kitchen' },
      label: 'seed_category',
    });
    const catBar = await api('POST', `/api/v1/menus/${menu.id}/categories`, {
      token,
      body: { name_pt: 'Bar', name_en: 'Bar' },
      label: 'seed_category',
    });
    const kitchenCount = menuType === 'dine_in' ? 12 : 8;
    const barCount = 4;
    for (let i = 0; i < kitchenCount; i++) {
      const p = await api('POST', `/api/v1/menus/${menu.id}/products`, {
        token,
        body: {
          category_id: catFood.id,
          name_pt: `Prato ${menuType} ${i + 1}`,
          name_en: `Dish ${menuType} ${i + 1}`,
          description_pt: '',
          description_en: '',
          price_cents: 1200 + i * 150,
          vat_rate_bps: 2300,
          allergens: [],
          dietary: [],
          station: 'kitchen',
          prep_minutes: 10,
          in_stock: true,
          enabled: true,
        },
        label: 'seed_product',
      });
      products[menuType].push({
        id: p.id,
        station: 'kitchen',
        price_cents: p.price_cents,
        vat_rate_bps: p.vat_rate_bps,
      });
    }
    for (let i = 0; i < barCount; i++) {
      const p = await api('POST', `/api/v1/menus/${menu.id}/products`, {
        token,
        body: {
          category_id: catBar.id,
          name_pt: `Bebida ${menuType} ${i + 1}`,
          name_en: `Drink ${menuType} ${i + 1}`,
          description_pt: '',
          description_en: '',
          price_cents: 350 + i * 100,
          vat_rate_bps: 1300,
          allergens: [],
          dietary: [],
          station: 'bar',
          prep_minutes: 2,
          in_stock: true,
          enabled: true,
        },
        label: 'seed_product',
      });
      products[menuType].push({
        id: p.id,
        station: 'bar',
        price_cents: p.price_cents,
        vat_rate_bps: p.vat_rate_bps,
      });
    }
  }

  for (const [station, ip] of [
    ['kitchen', '192.0.2.10'],
    ['bar', '192.0.2.11'],
    ['cashier', '192.0.2.12'],
  ]) {
    await api('POST', `/api/v1/restaurants/${rid}/printers`, {
      token,
      body: {
        name: `${station} printer ${pad}`,
        ip_address: ip,
        port: 9100,
        station,
        paper_width_mm: 80,
        enabled: true,
      },
      label: 'seed_printer',
    });
  }

  const tokens = { waiter: [], cashier: [], kitchen: [], bar: [] };
  for (const acc of STAFF_ACCOUNTS) {
    const email = `${acc.key}.r${pad}@sim.example.test`;
    await api('POST', '/api/v1/staff', {
      token,
      body: {
        name: `${acc.role} ${pad}`,
        email,
        pin: STAFF_PIN,
        active: true,
        assignments: [{ restaurant_id: rid, role: acc.role }],
      },
      label: 'seed_staff',
    });
    const login = await api('POST', '/api/v1/auth/login', {
      body: { email, pin: STAFF_PIN },
      label: 'seed_login',
    });
    if (acc.key.startsWith('waiter')) tokens.waiter.push(login.token);
    else if (acc.key.startsWith('cashier')) tokens.cashier.push(login.token);
    else if (acc.key.startsWith('kitchen')) tokens.kitchen.push(login.token);
    else tokens.bar.push(login.token);
  }

  await api('POST', `/api/v1/restaurants/${rid}/shifts`, {
    token: tokens.cashier[0],
    body: { opening_float_cents: 10000 },
    label: 'seed_shift_open',
  });

  return {
    index,
    id: rid,
    name: restaurant.name,
    products,
    tables,
    tokens,
  };
}

async function seedAll() {
  logInfo(`seeding ${REST_COUNT} synthetic restaurants via API...`);
  const setup = await api('POST', '/api/v1/setup', {
    label: 'seed_setup',
    body: {
      organization_name: 'Simulação 20 Restaurantes',
      owner_name: 'Owner Sim',
      owner_email: OWNER_EMAIL,
      owner_pin: OWNER_PIN,
      restaurant: {
        name: 'Sim Restaurant 01',
        address: 'Rua de Teste 1',
        phone: '+351 210 000 000',
        email: 'rest01@sim.example.test',
        currency: 'EUR',
        timezone: 'UTC',
        takeaway_enabled: true,
        reservations_enabled: true,
        qr_ordering_enabled: true,
        opening_hours: openingHours(),
      },
    },
  });
  OWNER_TOKEN.value = setup.token;
  const list = await api('GET', '/api/v1/restaurants', {
    token: OWNER_TOKEN.value,
    label: 'seed_restaurant_list',
  });
  const first = list.find((r) => r.name === 'Sim Restaurant 01') || list[0];
  if (!first) throw new Error('setup did not create a restaurant');
  const firstBody = restaurantBody(0, 'Sim Restaurant 01');
  await api('PUT', `/api/v1/restaurants/${first.id}`, {
    token: OWNER_TOKEN.value,
    body: firstBody,
    label: 'seed_restaurant_update',
  });

  const restaurants = [{ id: first.id, name: 'Sim Restaurant 01' }];
  for (let i = 1; i < REST_COUNT; i++) {
    const name = `Sim Restaurant ${pad2(i + 1)}`;
    const created = await api('POST', '/api/v1/restaurants', {
      token: OWNER_TOKEN.value,
      body: restaurantBody(i, name),
      label: 'seed_restaurant_create',
    });
    restaurants.push({ id: created.id, name });
  }

  const seeds = [];
  for (const r of restaurants) {
    const seed = await seedRestaurantData(seeds.length, r);
    seeds.push(seed);
    if (seeds.length % 5 === 0 || seeds.length === restaurants.length) {
      logInfo(`  seeded ${seeds.length}/${restaurants.length} restaurants`);
    }
  }

  const historical = await seedHistoricalData();
  logInfo(
    `seed complete: ${seeds.length} restaurants, ${seeds.length * 30} tables, ${seeds.length * 2} menus, ` +
      `${seeds.reduce((n, s) => n + s.products.dine_in.length + s.products.takeaway.length, 0)} products, ` +
      `${seeds.length * STAFF_ACCOUNTS.length} staff accounts; historical SQL rows: ${JSON.stringify(historical)}`,
  );
  return { seeds, historical };
}

function runPsql(sql) {
  return new Promise((resolve, reject) => {
    const child = spawn(
      'docker',
      ['exec', '-i', PG_CONTAINER, 'psql', '-U', PG_USER, '-d', PG_DB, '-v', 'ON_ERROR_STOP=1', '-q', '-At'],
      { stdio: ['pipe', 'pipe', 'pipe'] },
    );
    let out = '';
    let err = '';
    child.stdout.on('data', (d) => {
      out += d;
    });
    child.stderr.on('data', (d) => {
      err += d;
    });
    child.on('error', (e) => reject(e));
    child.on('close', (code) => {
      if (code === 0) resolve(out);
      else reject(new Error(`psql failed (${code}): ${sanitizeDetail(err).slice(0, 400)}`));
    });
    child.stdin.end(sql);
  });
}

async function psqlRows(sql) {
  const out = await runPsql(sql);
  return out
    .split('\n')
    .map((l) => l.trim())
    .filter(Boolean)
    .map((l) => l.split('|'));
}

async function seedHistoricalData() {
  const sql = `
BEGIN;
CREATE TEMP TABLE sim_rest ON COMMIT DROP AS
  SELECT id FROM restaurants WHERE email LIKE 'rest%@sim.example.test';

CREATE TEMP TABLE sim_shifts ON COMMIT DROP AS
  WITH ins AS (
    INSERT INTO cash_shifts
      (restaurant_id, status, opened_at, opening_float_cents, counted_closing_cents,
       expected_closing_cents, difference_cents, closed_at, notes)
    SELECT r.id, 'closed',
      ((((now() AT TIME ZONE 'UTC')::date - d) + time '10:00') AT TIME ZONE 'UTC'),
      10000, 10000, 10000, 0,
      ((((now() AT TIME ZONE 'UTC')::date - d) + time '23:30') AT TIME ZONE 'UTC'),
      'simulation historical shift'
    FROM sim_rest r CROSS JOIN generate_series(1, 29) AS d
    RETURNING id, restaurant_id, closed_at
  )
  SELECT id, restaurant_id, (closed_at AT TIME ZONE 'UTC')::date AS shift_date FROM ins;

CREATE TEMP TABLE sim_src_bills ON COMMIT DROP AS
SELECT r.id AS restaurant_id,
       (((((now() AT TIME ZONE 'UTC')::date - d) + time '11:00'
          + ((b - 1) * interval '25 minutes')
          + (mod(abs(hashtext(r.id::text)::bigint), 7) * interval '2 seconds')) AT TIME ZONE 'UTC')) AS created_at
FROM sim_rest r
CROSS JOIN generate_series(1, 29) AS d
CROSS JOIN generate_series(1, 21) AS b;

CREATE TEMP TABLE sim_bills (id uuid, restaurant_id uuid, created_at timestamptz);
WITH ins AS (
  INSERT INTO bills
    (restaurant_id, type, status, subtotal_cents, discount_cents, vat_cents,
     total_cents, paid_cents, created_at, updated_at, closed_at)
  SELECT restaurant_id, 'dine_in', 'paid', 2500, 0, 432, 2500, 2500,
    created_at, created_at + interval '45 minutes', created_at + interval '50 minutes'
  FROM sim_src_bills
  RETURNING id, restaurant_id, created_at
)
INSERT INTO sim_bills SELECT id, restaurant_id, created_at FROM ins;

INSERT INTO bill_items
  (bill_id, name_pt, name_en, quantity, unit_price_cents, line_total_cents,
   vat_rate_bps, vat_cents, station, course, modifiers_text, created_at)
SELECT b.id, 'Prato Sim', 'Sim Dish', 1, 2000, 2000, 2300, 374,
       'kitchen', 'main', '', b.created_at
FROM sim_bills b;

INSERT INTO bill_items
  (bill_id, name_pt, name_en, quantity, unit_price_cents, line_total_cents,
   vat_rate_bps, vat_cents, station, course, modifiers_text, created_at)
SELECT b.id, 'Bebida Sim', 'Sim Drink', 1, 500, 500, 1300, 58,
       'bar', 'drinks', '', b.created_at
FROM sim_bills b;

WITH numbered AS (
  SELECT b.id, b.restaurant_id, b.created_at,
         row_number() OVER (PARTITION BY b.restaurant_id ORDER BY b.created_at, b.id) AS rn
  FROM sim_bills b
)
INSERT INTO payments
  (bill_id, restaurant_id, shift_id, method, amount_cents, tendered_cents,
   change_cents, reference, idempotency_key, created_at)
SELECT n.id, n.restaurant_id, s.id,
  CASE n.rn % 3 WHEN 0 THEN 'cash' WHEN 1 THEN 'card' ELSE 'mb_way' END,
  2500,
  CASE WHEN n.rn % 3 = 0 THEN 3000 ELSE NULL END,
  CASE WHEN n.rn % 3 = 0 THEN 500 ELSE 0 END,
  'SIM-HIST', 'sim-hist:' || n.id::text, n.created_at + interval '40 minutes'
FROM numbered n
JOIN sim_shifts s ON s.restaurant_id = n.restaurant_id
 AND s.shift_date = (n.created_at AT TIME ZONE 'UTC')::date;
COMMIT;
`;
  await runPsql(sql);
  const rows = await psqlRows(`
SELECT
  (SELECT count(*) FROM bills WHERE status = 'paid' AND closed_at BETWEEN now() - interval '31 days' AND now()),
  (SELECT count(*) FROM payments WHERE idempotency_key LIKE 'sim-hist:%'),
  (SELECT count(*) FROM bill_items bi JOIN bills b ON b.id = bi.bill_id WHERE b.status = 'paid' AND b.closed_at BETWEEN now() - interval '31 days' AND now()),
  (SELECT count(*) FROM cash_shifts WHERE status = 'closed' AND notes = 'simulation historical shift');
`);
  const [bills, payments, items, shifts] = rows[0].map((v) => Number(v));
  return { historicalBills: bills, historicalPayments: payments, historicalBillItems: items, historicalClosedShifts: shifts };
}

// --- Shared scenario state --------------------------------------------------

class AsyncQueue {
  constructor() {
    this.items = [];
    this.waiters = [];
  }
  push(item) {
    const waiter = this.waiters.shift();
    if (waiter) waiter(item);
    else this.items.push(item);
  }
  take(signal) {
    if (this.items.length) return Promise.resolve(this.items.shift());
    if (signal.aborted) return Promise.resolve(null);
    return new Promise((resolve) => {
      const waiter = (item) => {
        signal.removeEventListener('abort', onAbort);
        resolve(item);
      };
      const onAbort = () => {
        const idx = this.waiters.indexOf(waiter);
        if (idx >= 0) this.waiters.splice(idx, 1);
        resolve(null);
      };
      signal.addEventListener('abort', onAbort, { once: true });
      this.waiters.push(waiter);
    });
  }
  get demand() {
    return Math.max(0, this.waiters.length - this.items.length);
  }
}

function createRunState(seeds) {
  const ctx = {
    seeds,
    ownerToken: OWNER_TOKEN.value,
    metrics: currentMetrics,
    stopping: false,
    qrAbort: new AbortController(),
    pending: new Set(),
    qrQueues: seeds.map(() => new AsyncQueue()),
    sessionToTable: new Map(),
    claimedBills: new Set(),
    doneBills: new Set(),
    failedBills: new Set(),
    paidSessions: new Set(),
    billRequestedSessions: new Set(),
    paymentSeq: 0,
    sharedOpenBills: seeds.map(() => new Map()),
    sharedBillsVersion: seeds.map(() => 0),
  };
  ctx.inFlight = () => {
    let n = 0;
    for (const seed of seeds) {
      for (const t of seed.tables) {
        if (t.state !== 'free') n += 1;
      }
    }
    return n;
  };
  ctx.freeTableBySession = (sessionId) => {
    if (!sessionId) return;
    const table = ctx.sessionToTable.get(sessionId);
    if (table) {
      ctx.sessionToTable.delete(sessionId);
      table.state = 'free';
    }
  };
  ctx.markPaid = (sessionId, billId) => {
    ctx.doneBills.add(billId);
    if (sessionId) {
      ctx.paidSessions.add(sessionId);
      ctx.freeTableBySession(sessionId);
    }
  };
  return ctx;
}

function claimFreeTable(seed) {
  for (const table of seed.tables) {
    if (table.state === 'free') {
      table.state = 'occupied';
      return table;
    }
  }
  return null;
}

// --- Synthetic order helpers ------------------------------------------------

function makeItems(seed, menuType, count = 2) {
  const list = seed.products[menuType];
  const kitchen = list.filter((p) => p.station === 'kitchen');
  const bar = list.filter((p) => p.station === 'bar');
  const items = [];
  if (count <= 0) count = 2;
  items.push({
    product_id: kitchen[randInt(0, kitchen.length - 1)].id,
    quantity: 1,
    course: 'main',
    notes: '',
    modifier_option_ids: [],
  });
  if (count >= 2 || chance(0.5)) {
    items.push({
      product_id: bar[randInt(0, bar.length - 1)].id,
      quantity: chance(0.25) ? 2 : 1,
      course: 'drink',
      notes: '',
      modifier_option_ids: [],
    });
  }
  for (let i = 2; i < count; i++) {
    const pool = chance(0.6) ? kitchen : bar;
    const p = pool[randInt(0, pool.length - 1)];
    items.push({
      product_id: p.id,
      quantity: 1,
      course: p.station === 'kitchen' ? 'main' : 'drink',
      notes: '',
      modifier_option_ids: [],
    });
  }
  return items;
}

function randomSubmission() {
  return randomUUID();
}

// --- Actor: waiter ----------------------------------------------------------

function waiterRefreshForEvent(eventType, selectedSessionId, eventSessionId, payload) {
  const selected = (selectedSessionId || '').trim();
  const evSession = (eventSessionId || '').trim();
  const payloadSession = String(payload.session_id || '').trim();
  const targetSession = String(payload.target_session_id || '').trim();
  const sourceSession = String(payload.source_session_id || '').trim();
  const channel = String(payload.channel || '').trim();
  const hasSessionLink = Boolean(evSession || payloadSession || targetSession || sourceSession);
  const selectedInvolved = () =>
    Boolean(
      selected &&
        (evSession === selected ||
          payloadSession === selected ||
          targetSession === selected ||
          sourceSession === selected),
    );
  const isQrChannel = channel === 'qr' || (channel === '' && hasSessionLink);
  const flags = { floor: false, session: false, pendingQr: false, reservations: false };
  switch (eventType) {
    case 'floor.updated':
    case 'session.opened':
      flags.floor = true;
      break;
    case 'table.transferred':
    case 'sessions.merged':
    case 'sessions.separated':
      flags.floor = true;
      flags.session = selectedInvolved();
      break;
    case 'bill.requested':
    case 'bill.updated':
    case 'payment.recorded':
    case 'bill.closed':
    case 'refund.recorded':
      flags.floor = true;
      flags.session = selectedInvolved();
      break;
    case 'order.created':
    case 'order.item_cancelled':
      if (hasSessionLink) {
        flags.floor = true;
        flags.session = selectedInvolved();
      }
      break;
    case 'order.accepted':
      flags.floor = hasSessionLink;
      flags.session = hasSessionLink && selectedInvolved();
      flags.pendingQr = isQrChannel;
      break;
    case 'order.received':
    case 'order.rejected':
      flags.pendingQr = isQrChannel;
      break;
    case 'reservation.seated':
      flags.floor = true;
      flags.session = selectedInvolved();
      flags.reservations = true;
      break;
    default:
      if (eventType.startsWith('reservation.')) flags.reservations = true;
      else if (eventType.startsWith('ticket.')) flags.session = selectedInvolved();
  }
  return flags;
}

function mergeWaiterFlags(a, b) {
  return {
    floor: a.floor || b.floor,
    session: a.session || b.session,
    pendingQr: a.pendingQr || b.pendingQr,
    reservations: a.reservations || b.reservations,
  };
}
function emptyWaiterFlags() {
  return { floor: false, session: false, pendingQr: false, reservations: false };
}

async function runWaiter(ctx, seedIndex, token, actorIndex) {
  const seed = ctx.seeds[seedIndex];
  const rid = seed.id;
  const tokenValue = token;
  const state = {
    selectedSessionId: null,
    pending: emptyWaiterFlags(),
    refreshTimer: null,
    messages: 0,
  };
  const loadFloor = () =>
    api('GET', `/api/v1/restaurants/${rid}/floor`, { token: tokenValue, label: 'waiter_floor' });
  const loadSession = (sessionId) =>
    api('GET', `/api/v1/sessions/${sessionId}`, { token: tokenValue, label: 'waiter_session_detail' });
  const loadPendingQr = () =>
    api('GET', `/api/v1/restaurants/${rid}/customer-orders?status=received`, {
      token: tokenValue,
      label: 'waiter_pending_qr',
    });
  const loadReservations = () =>
    api(
      'GET',
      `/api/v1/restaurants/${rid}/reservations?from=${ymd(new Date())}&to=${ymd(utcDayOffset(1))}`,
      { token: tokenValue, label: 'waiter_reservations' },
    );
  const applyRefresh = (flags) => {
    if (ctx.cleanupMode) return;
    if (flags.floor) {
      const p = loadFloor();
      track(ctx, p);
    }
    if (flags.session && state.selectedSessionId) {
      const p = loadSession(state.selectedSessionId);
      track(ctx, p);
    }
    if (flags.pendingQr) {
      const p = loadPendingQr();
      track(ctx, p);
    }
    if (flags.reservations) {
      const p = loadReservations();
      track(ctx, p);
    }
  };
  const scheduleRefresh = (flags) => {
    if (!state.pending && !flags) return;
    if (flags) state.pending = mergeWaiterFlags(state.pending, flags);
    if (!state.refreshTimer) {
      state.refreshTimer = setTimeout(() => {
        state.refreshTimer = null;
        const out = state.pending;
        state.pending = emptyWaiterFlags();
        if (!ctx.cleanupMode) applyRefresh(out);
      }, 120);
    }
  };

  // Initial load mirrors WaiterPage._reloadAll (floor, menu data, pending QR, reservations).
  const initial = [
    loadFloor(),
    api('GET', `/api/v1/restaurants/${rid}/menus`, { token: tokenValue, label: 'waiter_menus' }),
    api('GET', `/api/v1/restaurants/${rid}/modifier-groups`, {
      token: tokenValue,
      label: 'waiter_modifier_groups',
    }),
    loadPendingQr(),
    loadReservations(),
  ];
  await Promise.allSettled(initial.map((p) => {
    track(ctx, p);
    return p;
  })).then((results) => {
    for (const r of results) {
      if (r.status === 'rejected') logActorError(`waiter-${seedIndex}-${actorIndex} initial`, r.reason);
    }
  });

  const socket = createSocket(ctx, {
    url: `${API_BASE.replace(/^http/, 'ws')}/api/v1/ws?token=${encodeURIComponent(tokenValue)}&restaurant_id=${encodeURIComponent(rid)}`,
    kind: 'staff',
    useConnectedLatest: true,
    label: `waiter-socket-${seedIndex}-${actorIndex}`,
    onConnected: () => {
      scheduleRefresh({ floor: true, session: Boolean(state.selectedSessionId), pendingQr: true, reservations: true });
    },
    onResync: () => {
      scheduleRefresh({ floor: true, session: Boolean(state.selectedSessionId), pendingQr: true, reservations: true });
    },
    onEvent: (msg, payload) => {
      state.messages += 1;
      const flags = waiterRefreshForEvent(
        msg.event || '',
        state.selectedSessionId,
        msg.session_id || '',
        payload || {},
      );
      if (flags.floor || flags.session || flags.pendingQr || flags.reservations) scheduleRefresh(flags);
    },
  });
  ctx.sockets.push(socket);

  try {
    while (!ctx.stopping) {
      // Mixed behavior: seat a QR walk-in when customers are waiting, while
      // still serving regular tables so both workflows are exercised.
      const queue = ctx.qrQueues[seedIndex];
      const qrProbability = queue.demand > 0 ? Math.min(0.75, 0.42 + 0.15 * queue.demand) : 0;
      if (qrProbability > 0 && chance(qrProbability)) {
        if (ctx.stopping) break;
        const table = claimFreeTable(seed);
        if (!table) {
          await pause(ctx, 120);
          continue;
        }
        try {
          const session = await api('POST', `/api/v1/tables/${table.id}/session`, {
            token: tokenValue,
            body: { guest_count: 2 },
            label: 'waiter_open_session',
          });
          ctx.sessionToTable.set(session.id, table);
          state.selectedSessionId = session.id;
          ctx.metrics.inc('waiter_sessions_opened');
          if (!ctx.stopping) {
            ctx.metrics.inc('waiter_qr_seats');
            queue.push({
              sessionId: session.id,
              tableId: table.id,
              qrToken: table.qr_token,
              seedIndex,
            });
          }
          await pause(ctx, randInt(60, 160));
        } catch (err) {
          table.state = 'free';
          logActorError(`waiter-${seedIndex}-${actorIndex} qr-open`, err);
        }
        continue;
      }

      const table = claimFreeTable(seed);
      if (!table) {
        await pause(ctx, 120);
        continue;
      }
      let sessionId = null;
      try {
        const session = await api('POST', `/api/v1/tables/${table.id}/session`, {
          token: tokenValue,
          body: { guest_count: randInt(2, 4) },
          label: 'waiter_open_session',
        });
        sessionId = session.id;
        ctx.sessionToTable.set(session.id, table);
        state.selectedSessionId = session.id;
        ctx.metrics.inc('waiter_sessions_opened');
        const rounds = chance(0.4) ? 2 : 1;
        for (let i = 0; i < rounds; i++) {
          if (i > 0) {
            if (ctx.stopping) break;
            await pause(ctx, randInt(300, 750));
            if (ctx.stopping) break;
          }
          const items = makeItems(seed, 'dine_in', randInt(2, 3));
          await api('POST', `/api/v1/restaurants/${rid}/orders`, {
            token: tokenValue,
            body: {
              session_id: sessionId,
              type: 'dine_in',
              submission_id: randomSubmission(),
              notes: '',
              items,
            },
            label: 'waiter_order',
          });
          ctx.metrics.inc('waiter_orders');
        }
        if (!ctx.stopping) await pause(ctx, randInt(500, 1400));
        await api('POST', `/api/v1/sessions/${sessionId}/request-bill`, {
          token: tokenValue,
          label: 'waiter_request_bill',
        });
        ctx.billRequestedSessions.add(sessionId);
        ctx.metrics.inc('waiter_bills_requested');
      } catch (err) {
        logActorError(`waiter-${seedIndex}-${actorIndex}`, err);
        if (sessionId) {
          // Ensure an open bill exists so cleanup can settle the session.
          try {
            await api('POST', `/api/v1/sessions/${sessionId}/request-bill`, {
              token: tokenValue,
              label: 'waiter_request_bill',
            });
            ctx.billRequestedSessions.add(sessionId);
          } catch (inner) {
            logActorError(`waiter-${seedIndex}-${actorIndex} recover-bill`, inner);
          }
        } else {
          table.state = 'free';
        }
      }
    }
  } finally {
    if (state.refreshTimer) {
      clearTimeout(state.refreshTimer);
      state.refreshTimer = null;
    }
    socket.close();
  }
}

// --- Actor: cashier ---------------------------------------------------------

function cashierRefreshForEvent(msg, payload) {
  const eventType = msg.event || '';
  switch (eventType) {
    case 'bill.requested':
    case 'bill.updated':
    case 'bill.closed':
    case 'payment.recorded':
    case 'refund.recorded':
    case 'sessions.merged':
    case 'sessions.separated':
    case 'table.transferred':
    case 'order.created':
    case 'order.item_cancelled':
    case 'order.accepted':
    case 'order.received':
    case 'order.rejected':
    case 'order.collected':
    case 'order.no_show':
      return true;
    default:
      return false;
  }
}

async function drainPrintJobs(ctx, seed, token, station, printerId, maxJobs = 10) {
  let printed = 0;
  for (let i = 0; i < maxJobs; i++) {
    if (ctx.cleanupMode) break;
    if (ctx.stopping && station !== 'cashier') break;
    const claimed = await api('POST', `/api/v1/restaurants/${seed.id}/print-jobs/claim`, {
      token,
      body: { printer_id: printerId, station },
      label: `${station}_print_claim`,
    });
    const job = claimed.job;
    if (!job) break;
    await api('POST', `/api/v1/print-jobs/${job.id}/complete`, {
      token,
      body: { status: 'printed', error: '' },
      label: `${station}_print_complete`,
    });
    printed += 1;
    ctx.metrics.inc('print_jobs_printed');
    ctx.metrics.inc(`${station}_print_jobs_printed`);
  }
  return printed;
}

async function processCashierPrinters(ctx, seed, token) {
  const printers = await api('GET', `/api/v1/restaurants/${seed.id}/printers`, {
    token,
    label: 'cashier_printers',
  });
  const enabled = (printers || []).filter((p) => p.station === 'cashier' && p.enabled);
  for (const p of enabled) {
    await drainPrintJobs(ctx, seed, token, 'cashier', p.id, 10);
  }
}

async function payBill(ctx, seedIndex, token, billSummary, state, actorIndex) {
  const seed = ctx.seeds[seedIndex];
  const rid = seed.id;
  const billId = billSummary.id;
  try {
    const detail = await api('GET', `/api/v1/bills/${billId}`, {
      token,
      label: 'cashier_bill_detail',
    });
    if (detail.status !== 'open') {
      ctx.doneBills.add(billId);
      ctx.freeTableBySession(detail.session_id || null);
      return true;
    }
    const remaining = Number(detail.remaining_cents) || 0;
    if (remaining <= 0) {
      ctx.doneBills.add(billId);
      return true;
    }
    const seq = (ctx.paymentSeq += 1);
    const methods = ['cash', 'card', 'mb_way'];
    const method = methods[(seq + actorIndex) % methods.length];
    const tendered = method === 'cash' ? remaining + 500 : null;
    const updated = await api('POST', `/api/v1/bills/${billId}/payments`, {
      token,
      body: {
        idempotency_key: `sim-pay:${billId}`,
        method,
        amount_cents: remaining,
        tendered_cents: tendered,
        reference: `SIM-${seq}`,
        allocations: [],
      },
      label: 'cashier_payment',
    });
    ctx.metrics.inc('bill_payments');
    ctx.metrics.inc(`payments_${method}`);
    ctx.markPaid(updated.session_id || detail.session_id || null, billId);

    const printWanted = hash32(billId) % 2 === 0;
    if (printWanted) {
      await api('POST', `/api/v1/bills/${billId}/print`, {
        token,
        body: { idempotency_key: `sim-receipt:${billId}` },
        label: 'cashier_receipt_print_request',
      });
      ctx.metrics.inc('receipt_print_requests');
      await processCashierPrinters(ctx, seed, token);
    } else if (hash32(billId) % 5 === 0) {
      await processCashierPrinters(ctx, seed, token);
    }

    // SIM_CASHIER_POST_PAYMENT_FULL=1 mirrors the legacy CashierPage._recordPayment
    // (explicit bills reload plus five hidden-tab reloads). 0 mirrors the optimized
    // page, which patches the local list from the payment response and lets the
    // staff WebSocket/poll reconcile.
    if (CASHIER_POST_PAYMENT_FULL) {
      await api('GET', `/api/v1/restaurants/${rid}/bills?status=open`, {
        token,
        label: 'cashier_bills',
      });
      const background = Promise.all([
        api('GET', `/api/v1/restaurants/${rid}/payments`, { token, label: 'cashier_payments_history' }),
        api('GET', `/api/v1/restaurants/${rid}/refunds`, { token, label: 'cashier_refunds_history' }),
        api('GET', `/api/v1/restaurants/${rid}/shifts/current`, {
          token,
          label: 'cashier_shifts_current',
        }),
        api('GET', `/api/v1/restaurants/${rid}/shifts`, { token, label: 'cashier_shifts_list' }),
        api('GET', `/api/v1/restaurants/${rid}/customer-orders?status=all`, {
          token,
          label: 'cashier_customer_orders',
        }),
      ]);
      track(ctx, background);
    }
    return true;
  } catch (err) {
    ctx.failedBills.add(billId);
    logActorError(`cashier-${seedIndex}-${actorIndex}`, err);
    return false;
  }
}

async function runCashier(ctx, seedIndex, token, actorIndex) {
  const seed = ctx.seeds[seedIndex];
  const rid = seed.id;
  const state = {
    openBills: [],
    pendingRefresh: false,
    refreshTimer: null,
    pumping: false,
    pumpAgain: false,
    pumpPromise: null,
    localClaimed: new Set(),
  };
  const loadBills = async () => {
    const list = await api('GET', `/api/v1/restaurants/${rid}/bills?status=open`, {
      token,
      label: 'cashier_bills',
    });
    state.openBills = Array.isArray(list) ? list : [];
  };
  const scheduleRefresh = () => {
    state.pendingRefresh = true;
    if (!state.refreshTimer) {
      state.refreshTimer = setTimeout(() => {
        state.refreshTimer = null;
        state.pendingRefresh = false;
        if (ctx.cleanupMode) return;
        const p = loadBills()
          .then(() => pump())
          .catch((err) => logActorError(`cashier-${seedIndex}-${actorIndex} refresh`, err));
        track(ctx, p);
      }, 120);
    }
  };
  const pump = async () => {
    if (ctx.cleanupMode) return;
    if (state.pumping) {
      state.pumpAgain = true;
      return;
    }
    state.pumping = true;
    try {
      while (!ctx.stopping && !ctx.cleanupMode) {
        const bill = state.openBills.find(
          (b) =>
            b &&
            b.id &&
            b.status === 'open' &&
            (Number(b.remaining_cents) || 0) > 0 &&
            (b.type === 'takeaway' ||
              (b.session_id && ctx.billRequestedSessions.has(b.session_id))) &&
            !ctx.claimedBills.has(b.id) &&
            !ctx.doneBills.has(b.id) &&
            !state.localClaimed.has(b.id) &&
            !ctx.failedBills.has(b.id),
        );
        if (!bill) break;
        state.localClaimed.add(bill.id);
        ctx.claimedBills.add(bill.id);
        const ok = await payBill(ctx, seedIndex, token, bill, state, actorIndex);
        if (ok) {
          state.openBills = state.openBills.filter((b) => b.id !== bill.id);
        } else {
          ctx.claimedBills.delete(bill.id);
        }
        if (!ctx.stopping) await pause(ctx, randInt(90, 240));
      }
    } finally {
      state.pumping = false;
      if (state.pumpAgain && !ctx.stopping && !ctx.cleanupMode) {
        state.pumpAgain = false;
        const p = pump();
        track(ctx, p);
      }
    }
  };

  // Initial load mirrors CashierPage.initState (bills, current + list shifts, customer orders).
  const initial = [
    loadBills(),
    api('GET', `/api/v1/restaurants/${rid}/shifts/current`, {
      token,
      label: 'cashier_shifts_current',
    }),
    api('GET', `/api/v1/restaurants/${rid}/shifts`, {
      token,
      label: 'cashier_shifts_list',
    }),
    api('GET', `/api/v1/restaurants/${rid}/customer-orders?status=all`, {
      token,
      label: 'cashier_customer_orders',
    }),
  ];
  await Promise.allSettled(initial.map((p) => {
    track(ctx, p);
    return p;
  })).then((results) => {
    for (const r of results) {
      if (r.status === 'rejected') logActorError(`cashier-${seedIndex}-${actorIndex} initial`, r.reason);
    }
  });
  state.pumpPromise = pump().catch((err) =>
    logActorError(`cashier-${seedIndex}-${actorIndex} pump`, err),
  );
  track(ctx, state.pumpPromise);

  const socket = createSocket(ctx, {
    url: `${API_BASE.replace(/^http/, 'ws')}/api/v1/ws?token=${encodeURIComponent(token)}&restaurant_id=${encodeURIComponent(rid)}`,
    kind: 'staff',
    useConnectedLatest: true,
    label: `cashier-socket-${seedIndex}-${actorIndex}`,
    onConnected: () => {
      scheduleRefresh();
    },
    onResync: () => {
      scheduleRefresh();
    },
    onEvent: (msg, payload) => {
      if (cashierRefreshForEvent(msg, payload)) scheduleRefresh();
    },
  });
  ctx.sockets.push(socket);

  try {
    while (!ctx.stopping) {
      await sleep(150);
    }
  } finally {
    if (state.refreshTimer) {
      clearTimeout(state.refreshTimer);
      state.refreshTimer = null;
    }
    socket.close();
    if (state.pumpPromise) await state.pumpPromise.catch(() => {});
  }
}

// --- Actor: KDS -------------------------------------------------------------

async function runKds(ctx, seedIndex, station, token, actorIndex, actorCount) {
  const seed = ctx.seeds[seedIndex];
  const rid = seed.id;
  const state = {
    tickets: [],
    refreshTimer: null,
    printing: false,
    snapshotSeq: 0,
    acting: false,
  };
  const drainForStation = async () => {
    if (state.printing || ctx.cleanupMode) return;
    state.printing = true;
    try {
      const printers = await api('GET', `/api/v1/restaurants/${rid}/printers`, {
        token,
        label: 'kds_printers',
      });
      const enabled = (printers || []).filter((p) => p.station === station && p.enabled);
      for (const p of enabled) {
        if (ctx.cleanupMode) break;
        await drainPrintJobs(ctx, seed, token, station, p.id, 10);
      }
    } catch (err) {
      logActorError(`kds-${station}-${seedIndex}-${actorIndex} printers`, err);
    } finally {
      state.printing = false;
    }
  };
  const loadSnapshot = async () => {
    const seq = ++state.snapshotSeq;
    const snap = await api('GET', `/api/v1/restaurants/${rid}/kds?station=${station}`, {
      token,
      label: `kds_${station}_snapshot`,
    });
    if (seq !== state.snapshotSeq) return;
    state.tickets = Array.isArray(snap.tickets) ? snap.tickets : [];
    if (snap.auto_print !== false) {
      // _autoProcessPrinters is fired unawaited by KdsPage after snapshots.
      const p = drainForStation();
      track(ctx, p);
    }
  };
  const scheduleRefresh = () => {
    if (state.refreshTimer) return;
    state.refreshTimer = setTimeout(() => {
      state.refreshTimer = null;
      if (ctx.cleanupMode) return;
      const p = loadSnapshot().catch((err) =>
        logActorError(`kds-${station}-${seedIndex}-${actorIndex} snapshot`, err),
      );
      track(ctx, p);
    }, 250);
  };

  await loadSnapshot().catch((err) => {
    logActorError(`kds-${station}-${seedIndex}-${actorIndex} initial`, err);
  });
  const socket = createSocket(ctx, {
    url: `${API_BASE.replace(/^http/, 'ws')}/api/v1/ws?token=${encodeURIComponent(token)}&restaurant_id=${encodeURIComponent(rid)}`,
    kind: 'staff',
    useConnectedLatest: true,
    label: `kds-socket-${station}-${seedIndex}-${actorIndex}`,
    onConnected: () => scheduleRefresh(),
    onResync: () => scheduleRefresh(),
    onEvent: (msg) => {
      if ((msg.event || '').startsWith('ticket.') || (msg.event || '').startsWith('order.')) {
        scheduleRefresh();
      }
    },
  });
  ctx.sockets.push(socket);

  const nextAction = (ticket) => {
    switch (ticket.status) {
      case 'incoming':
      case 'acknowledged':
        return 'start';
      case 'preparing':
        return 'ready';
      case 'ready':
        return 'complete';
      default:
        return null;
    }
  };

  try {
    while (!ctx.stopping) {
      if (state.acting) {
        await sleep(80);
        continue;
      }
      const actionable = state.tickets.filter((t) => nextAction(t));
      let target = actionable.find(
        (t) => hash32(String(t.id)) % Math.max(1, actorCount) === actorIndex,
      );
      if (!target) {
        await sleep(140);
        continue;
      }
      const action = nextAction(target);
      state.acting = true;
      try {
        await api('POST', `/api/v1/kds/tickets/${target.id}/${action}`, {
          token,
          body: {},
          label: `kds_${station}_action`,
        });
        ctx.metrics.inc('kds_actions');
        await loadSnapshot();
      } catch (err) {
        logActorError(`kds-${station}-${seedIndex}-${actorIndex} action`, err);
      } finally {
        state.acting = false;
      }
      await pause(ctx, randInt(200, 450));
    }
  } finally {
    if (state.refreshTimer) {
      clearTimeout(state.refreshTimer);
      state.refreshTimer = null;
    }
    socket.close();
  }
}

// --- Actor: QR customer -----------------------------------------------------

async function waitForPaid(ctx, sessionId, timeoutMs) {
  const started = Date.now();
  while (Date.now() - started < timeoutMs) {
    if (ctx.paidSessions.has(sessionId)) return true;
    if (ctx.stopping) return false;
    await sleep(40);
  }
  return ctx.paidSessions.has(sessionId);
}

async function runQrCustomer(ctx, seedIndex, actorIndex) {
  const seed = ctx.seeds[seedIndex];
  const rid = seed.id;
  const queue = ctx.qrQueues[seedIndex];
  while (true) {
    const task = await queue.take(ctx.qrAbort.signal);
    if (!task) break;
    const { sessionId, qrToken } = task;
    const minimal = ctx.stopping || ctx.cleanupMode;
    let socket = null;
    let refreshTimer = null;
    let destroyed = false;
    let finalRefresh = null;
    if (minimal) {
      try {
        await api('POST', `/api/v1/public/qr/${rid}/orders`, {
          body: {
            submission_id: randomSubmission(),
            table_token: qrToken,
            session_id: sessionId,
            guest_name: 'Cliente QR',
            notes: '',
            items: makeItems(seed, 'dine_in', 2),
          },
          label: 'qr_order',
        });
        ctx.metrics.inc('qr_orders');
        await api('POST', `/api/v1/public/qr/sessions/${sessionId}/request-bill`, {
          label: 'qr_request_bill',
        });
        ctx.billRequestedSessions.add(sessionId);
        ctx.metrics.inc('qr_bills_requested');
      } catch (err) {
        logActorError(`qr-${seedIndex}-${actorIndex} minimal`, err);
        try {
          await api('POST', `/api/v1/public/qr/sessions/${sessionId}/request-bill`, {
            label: 'qr_request_bill',
          });
        } catch (inner) {
          logActorError(`qr-${seedIndex}-${actorIndex} minimal-recover`, inner);
        }
      }
      continue;
    }
    try {
      await api('GET', `/api/v1/public/qr/${rid}?table=${encodeURIComponent(qrToken)}`, {
        label: 'qr_context',
      });
      const loadSession = () =>
        api('GET', `/api/v1/public/qr/sessions/${sessionId}`, { label: 'qr_session' });
      await loadSession();
      await api('GET', `/api/v1/public/restaurants/${rid}/menu?type=dine_in`, {
        label: 'qr_menu',
      });
      const scheduleSessionRefresh = () => {
        if (destroyed || ctx.cleanupMode) return;
        if (refreshTimer) return;
        refreshTimer = setTimeout(() => {
          refreshTimer = null;
          if (destroyed) return;
          finalRefresh = track(
            ctx,
            loadSession().catch((err) => logActorError(`qr-${seedIndex}-${actorIndex} refresh`, err)),
          );
        }, 120);
      };
      socket = createSocket(ctx, {
        url: `${API_BASE.replace(/^http/, 'ws')}/api/v1/ws/public?session_id=${encodeURIComponent(sessionId)}&after=0`,
        kind: 'public',
        useConnectedLatest: false,
        label: `qr-socket-${seedIndex}-${actorIndex}`,
        onOpen: () => {
          // QrSessionPage catches up on socket open.
          scheduleSessionRefresh();
        },
        onConnected: () => {},
        onResync: () => scheduleSessionRefresh(),
        onEvent: () => scheduleSessionRefresh(),
      });
      ctx.metrics.inc('qr_sessions');

      const rounds = chance(0.35) ? 3 : 2;
      for (let i = 0; i < rounds; i++) {
        if (i === 0) {
          await pause(ctx, randInt(500, 1200));
        } else {
          await pause(ctx, randInt(700, 1400));
        }
        if (ctx.stopping) break;
        const items = makeItems(seed, 'dine_in', randInt(2, 3));
        await api('POST', `/api/v1/public/qr/${rid}/orders`, {
          body: {
            submission_id: randomSubmission(),
            table_token: qrToken,
            session_id: sessionId,
            guest_name: 'Cliente QR',
            notes: '',
            items,
          },
          label: 'qr_order',
        });
        ctx.metrics.inc('qr_orders');
      }
      if (!ctx.stopping) await pause(ctx, randInt(500, 1100));
      await api('POST', `/api/v1/public/qr/sessions/${sessionId}/request-bill`, {
        label: 'qr_request_bill',
      });
      ctx.billRequestedSessions.add(sessionId);
      ctx.metrics.inc('qr_bills_requested');
      if (!ctx.stopping) {
        const paid = await waitForPaid(ctx, sessionId, 30000);
        if (paid) {
          ctx.metrics.inc('qr_sessions_paid_observed');
          // Allow the debounced session refresh to fire like the real page.
          await sleep(220);
        }
      }
    } catch (err) {
      logActorError(`qr-${seedIndex}-${actorIndex}`, err);
      try {
        await api('POST', `/api/v1/public/qr/sessions/${sessionId}/request-bill`, {
          label: 'qr_request_bill',
        });
        ctx.billRequestedSessions.add(sessionId);
      } catch (inner) {
        logActorError(`qr-${seedIndex}-${actorIndex} recover-bill`, inner);
      }
    } finally {
      destroyed = true;
      if (refreshTimer) {
        clearTimeout(refreshTimer);
        refreshTimer = null;
      }
      if (finalRefresh) await finalRefresh.catch(() => {});
      socket?.close();
    }
  }
}

// --- Actor: takeaway customer -----------------------------------------------

const PICKUP_SLOTS = [];
for (let m = 11 * 60; m <= 14 * 60 + 45; m += 15) PICKUP_SLOTS.push(m);
for (let m = 18 * 60; m <= 22 * 60 + 45; m += 15) PICKUP_SLOTS.push(m);

async function runTakeawayCustomer(ctx, seedIndex, actorIndex) {
  const seed = ctx.seeds[seedIndex];
  const rid = seed.id;
  let seq = actorIndex;
  while (!ctx.stopping) {
    seq += 1;
    try {
      await api('GET', '/api/v1/public/restaurants', { label: 'public_restaurants' });
      await api('GET', `/api/v1/public/restaurants/${rid}/menu?type=takeaway`, {
        label: 'public_takeaway_menu',
      });
      await pause(ctx, randInt(180, 500));
      if (ctx.stopping) break;
      const day = 1 + (seq % 6);
      const slotMinutes = PICKUP_SLOTS[seq % PICKUP_SLOTS.length];
      const pickupDate = utcDayOffset(day);
      pickupDate.setUTCHours(Math.floor(slotMinutes / 60), slotMinutes % 60, 0, 0);
      const pickupAt = pickupDate.toISOString().replace('.000Z', 'Z');
      const order = await api('POST', `/api/v1/public/restaurants/${rid}/takeaway-orders`, {
        body: {
          submission_id: randomSubmission(),
          customer_name: 'Cliente Takeaway',
          customer_phone: '+351 900 000 000',
          customer_email: 'cliente@sim.example.test',
          pickup_at: pickupAt,
          notes: 'sim',
          items: makeItems(seed, 'takeaway', randInt(2, 3)),
        },
        label: 'public_takeaway_order',
      });
      ctx.metrics.inc('takeaway_orders');
      const reference = order.reference;
      for (let poll = 0; poll < 2; poll++) {
        await pause(ctx, randInt(450, 1000));
        if (ctx.stopping) break;
        if (!reference) break;
        await api('GET', `/api/v1/public/orders/${encodeURIComponent(reference)}`, {
          label: 'public_tracking',
        });
        ctx.metrics.inc('takeaway_tracking_polls');
      }
      await pause(ctx, randInt(300, 900));
    } catch (err) {
      logActorError(`takeaway-${seedIndex}-${actorIndex}`, err);
      await pause(ctx, 400);
    }
  }
}

// --- Actor: reservations ----------------------------------------------------

async function runReservationActor(ctx) {
  let seq = 0;
  while (!ctx.stopping) {
    const seedIndex = seq % ctx.seeds.length;
    const seed = ctx.seeds[seedIndex];
    const rid = seed.id;
    seq += 1;
    try {
      const dayOffset = 1 + (seq % 20);
      const dateObj = utcDayOffset(dayOffset);
      const date = ymd(dateObj);
      await api(
        'GET',
        `/api/v1/public/restaurants/${rid}/reservation-availability?date=${date}&party_size=2`,
        { label: 'reservation_availability' },
      );
      const times = ['19:00', '19:30', '20:00', '20:30', '21:00'];
      const startsAt = `${date}T${times[seq % times.length]}:00Z`;
      const reservation = await api('POST', `/api/v1/public/restaurants/${rid}/reservations`, {
        body: {
          customer_name: 'Cliente Reserva',
          phone: '+351 900 000 001',
          email: 'reserva@sim.example.test',
          party_size: 2,
          starts_at: startsAt,
          notes: 'sim',
        },
        label: 'reservation_create',
      });
      ctx.metrics.inc('reservations_created');
      const cancelToken = reservation.cancel_token;
      if (cancelToken) {
        await api('GET', `/api/v1/public/reservations/${encodeURIComponent(cancelToken)}`, {
          label: 'reservation_status',
        });
        if (seq % 5 === 0) {
          await api(
            'POST',
            `/api/v1/public/reservations/${encodeURIComponent(cancelToken)}/cancel`,
            { label: 'reservation_cancel' },
          );
          ctx.metrics.inc('reservations_cancelled');
        }
      }
      await pause(ctx, randInt(150, 380));
    } catch (err) {
      logActorError(`reservation-${seedIndex}`, err);
      await pause(ctx, 500);
    }
  }
}

// --- Actor: owner / company reports -----------------------------------------

async function runOwnerReports(ctx) {
  let seq = 0;
  while (!ctx.stopping) {
    seq += 1;
    try {
      await api('GET', '/api/v1/restaurants', {
        token: ctx.ownerToken,
        label: 'owner_restaurants',
      });
      const from30 = ymd(utcDayOffset(-29));
      const to = ymd(new Date());
      await api(
        'GET',
        `/api/v1/reports/sales?from=${from30}&to=${to}&timezone=UTC`,
        { token: ctx.ownerToken, label: 'report_company_sales_30d' },
      );
      await pause(ctx, randInt(250, 550));
      if (ctx.stopping) break;
      const seed = ctx.seeds[seq % ctx.seeds.length];
      await api(
        'GET',
        `/api/v1/reports/sales?restaurantId=${seed.id}&from=${from30}&to=${to}&timezone=UTC`,
        { token: ctx.ownerToken, label: 'report_single_sales_30d' },
      );
      await pause(ctx, randInt(250, 550));
      if (ctx.stopping) break;
      const from7 = ymd(utcDayOffset(-6));
      await api(
        'GET',
        `/api/v1/reports/sales?from=${from7}&to=${to}&timezone=UTC`,
        { token: ctx.ownerToken, label: 'report_company_sales_7d' },
      );
      await pause(ctx, randInt(1200, 2600));
    } catch (err) {
      logActorError('owner-reports', err);
      await pause(ctx, 700);
    }
  }
}

// --- Resource + DB sampling -------------------------------------------------

function parsePsTime(text) {
  const s = String(text || '').trim();
  const m = s.match(/^(?:(\d+)-)?(?:(\d+):)?(\d+):(\d+(?:\.\d+)?)$/);
  if (!m) return NaN;
  const days = Number(m[1] || 0);
  const hours = Number(m[2] || 0);
  const minutes = Number(m[3] || 0);
  const seconds = Number(m[4] || 0);
  return days * 86400 + hours * 3600 + minutes * 60 + seconds;
}

async function sampleApiProcess() {
  if (!API_PID) return null;
  try {
    const { stdout } = await execFileAsync('ps', ['-p', API_PID, '-o', 'time=,rss='], {
      timeout: 3000,
    });
    const text = stdout.trim();
    const idx = text.lastIndexOf(' ');
    if (idx < 0) return null;
    const cpuText = text.slice(0, idx).trim();
    const rssKb = Number(text.slice(idx + 1).trim());
    const cpuSeconds = parsePsTime(cpuText);
    if (!Number.isFinite(cpuSeconds)) return null;
    return { cpuSeconds, rssKb: Number.isFinite(rssKb) ? rssKb : 0 };
  } catch {
    return null;
  }
}

const CGROUP_SCRIPT = `
if [ -r /sys/fs/cgroup/cpu.stat ]; then
  cpu=$(awk '/^usage_usec /{u=$2} /^throttled_usec /{t=$2} END{print u" "t+0}' /sys/fs/cgroup/cpu.stat)
  anon=$(awk '/^anon /{print $2}' /sys/fs/cgroup/memory.stat 2>/dev/null)
  mem=$(cat /sys/fs/cgroup/memory.current 2>/dev/null)
  echo "$cpu"
  echo "\${anon:-0} \${mem:-0}"
else
  usage=$(cat /sys/fs/cgroup/cpu/cpuacct.usage)
  thr=$(awk '/throttled_time/{print $2}' /sys/fs/cgroup/cpu/cpu.stat 2>/dev/null)
  mem=$(cat /sys/fs/cgroup/memory/memory.usage_in_bytes)
  anon=$(awk '/^total_rss /{print $2}' /sys/fs/cgroup/memory/memory.stat 2>/dev/null)
  echo "$((usage / 1000)) \${thr:-0}"
  echo "\${anon:-0} $mem"
fi`;

async function sampleContainerCgroup() {
  try {
    const { stdout } = await execFileAsync(
      'docker',
      ['exec', PG_CONTAINER, 'sh', '-c', CGROUP_SCRIPT],
      { timeout: 3000 },
    );
    const lines = stdout.trim().split('\n');
    if (lines.length < 2) return null;
    const cpu = lines[0].trim().split(/\s+/);
    const mem = lines[1].trim().split(/\s+/);
    return {
      usageUsec: Number(cpu[0]),
      throttledUsec: Number(cpu[1] || 0),
      anonBytes: Number(mem[0] || 0),
      memBytes: Number(mem[1] || 0),
    };
  } catch {
    return null;
  }
}

async function sampleDockerStatsFallback() {
  try {
    const { stdout } = await execFileAsync(
      'docker',
      ['stats', '--no-stream', '--format', '{{.CPUPerc}}|{{.MemUsage}}', PG_CONTAINER],
      { timeout: 5000 },
    );
    const [cpuRaw, memRaw] = stdout.trim().split('|');
    const cpuPct = parseFloat(cpuRaw);
    const memMatch = String(memRaw || '').match(/^([\d.]+)\s*([A-Za-z]+)/);
    let memBytes = 0;
    if (memMatch) {
      const units = { B: 1, KiB: 1024, MiB: 1024 ** 2, GiB: 1024 ** 3, kB: 1000, MB: 1000 ** 2, GB: 1000 ** 3 };
      memBytes = parseFloat(memMatch[1]) * (units[memMatch[2]] || 1);
    }
    return { cpuPct: Number.isFinite(cpuPct) ? cpuPct : 0, memBytes };
  } catch {
    return null;
  }
}

async function sampleDbActivity() {
  try {
    const { stdout } = await execFileAsync(
      'docker',
      [
        'exec',
        PG_CONTAINER,
        'psql',
        '-U',
        PG_USER,
        '-d',
        PG_DB,
        '-At',
        '-F',
        '|',
        '-c',
        `SELECT
          (SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND pid <> pg_backend_pid()),
          (SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND pid <> pg_backend_pid() AND state = 'active'),
          (SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND pid <> pg_backend_pid() AND wait_event_type = 'Lock'),
          (SELECT count(*) FROM pg_locks WHERE NOT granted),
          (SELECT COALESCE(EXTRACT(EPOCH FROM max(now() - xact_start)), 0) FROM pg_stat_activity WHERE datname = current_database() AND pid <> pg_backend_pid() AND xact_start IS NOT NULL),
          (SELECT setting::int FROM pg_settings WHERE name = 'max_connections')`,
      ],
      { timeout: 4000 },
    );
    const parts = stdout.trim().split('|').map((v) => Number(v));
    return {
      connections: parts[0] || 0,
      active: parts[1] || 0,
      lockWaiters: parts[2] || 0,
      ungrantedLocks: parts[3] || 0,
      maxXactSec: parts[4] || 0,
      maxConnections: parts[5] || 0,
    };
  } catch {
    return null;
  }
}

async function readDatabaseSnapshot() {
  const rows = await psqlRows(`
SELECT xact_commit, xact_rollback, blks_read, blks_hit, tup_returned, tup_fetched,
       tup_inserted, tup_updated, tup_deleted, temp_bytes, deadlocks, conflicts
FROM pg_stat_database WHERE datname = current_database();`);
  const v = rows[0].map((x) => Number(x));
  return {
    xactCommit: v[0], xactRollback: v[1], blksRead: v[2], blksHit: v[3],
    tupReturned: v[4], tupFetched: v[5], tupInserted: v[6], tupUpdated: v[7],
    tupDeleted: v[8], tempBytes: v[9], deadlocks: v[10], conflicts: v[11],
  };
}

async function readQueryStats() {
  const rows = await psqlRows(`
SELECT calls, rows, total_exec_time,
  replace(replace(replace(replace(query, E'\n', ' '), E'\r', ' '), E'\t', ' '), '|', '/')
FROM pg_stat_statements
WHERE dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
  AND query NOT ILIKE '%pg_stat_%'
  AND query NOT ILIKE '%pg_locks%'
  AND query NOT ILIKE '%pg_settings%'
ORDER BY total_exec_time DESC
LIMIT 200;`);
  let calls = 0;
  let rowsReturned = 0;
  let totalExecMs = 0;
  const top = [];
  for (const row of rows) {
    const c = Number(row[0]) || 0;
    const r = Number(row[1]) || 0;
    const t = Number(row[2]) || 0;
    calls += c;
    rowsReturned += r;
    totalExecMs += t;
    if (top.length < 12) {
      top.push({
        calls: c,
        rows: r,
        totalMs: t,
        meanMs: c > 0 ? t / c : 0,
        query: String(row[3] || '').replace(/\s+/g, ' ').slice(0, 130),
      });
    }
  }
  return { calls, rows: rowsReturned, totalExecMs, top };
}

async function collectSystemSnapshot() {
  const [api, cg, db] = await Promise.all([
    sampleApiProcess(),
    sampleContainerCgroup(),
    sampleDbActivity(),
  ]);
  return { at: Date.now(), api, cg, db };
}

// --- Scenario runner --------------------------------------------------------

const SCENARIO_DEFS = [
  {
    name: 'normal',
    description: 'Normal service across 20 restaurants',
    warmupMs: 6000,
    durationMs: 30000,
    perRestaurant: { waiter: 1, cashier: 1, kdsKitchen: 1, kdsBar: 1, qr: 3, takeaway: 1 },
    reservations: 1,
    ownerReports: 1,
  },
  {
    name: 'busy_lunch',
    description: 'Busy lunch service across 20 restaurants',
    warmupMs: 6000,
    durationMs: 30000,
    perRestaurant: { waiter: 2, cashier: 1, kdsKitchen: 2, kdsBar: 1, qr: 4, takeaway: 2 },
    reservations: 1,
    ownerReports: 1,
  },
  {
    name: 'busy_dinner',
    description: 'Busy dinner service across 20 restaurants',
    warmupMs: 6000,
    durationMs: 30000,
    perRestaurant: { waiter: 3, cashier: 2, kdsKitchen: 2, kdsBar: 2, qr: 6, takeaway: 2 },
    reservations: 1,
    ownerReports: 1,
  },
  {
    name: 'spike',
    description: 'Traffic spike / burst across 20 restaurants',
    warmupMs: 6000,
    durationMs: 20000,
    perRestaurant: { waiter: 4, cashier: 3, kdsKitchen: 3, kdsBar: 3, qr: 12, takeaway: 4 },
    reservations: 1,
    ownerReports: 1,
  },
  {
    name: 'sustained',
    description: 'Sustained busy dinner load (60 s)',
    warmupMs: 6000,
    durationMs: 60000,
    perRestaurant: { waiter: 2, cashier: 2, kdsKitchen: 2, kdsBar: 2, qr: 6, takeaway: 2 },
    reservations: 1,
    ownerReports: 1,
  },
];

async function startScenarioActors(ctx, seedData, def) {
  const n = seedData.length;
  const per = def.perRestaurant;
  const totals = {
    waiter: per.waiter * n,
    cashier: per.cashier * n,
    kdsKitchen: per.kdsKitchen * n,
    kdsBar: per.kdsBar * n,
    qr: per.qr * n,
    takeaway: per.takeaway * n,
    reservations: def.reservations || 0,
    ownerReports: def.ownerReports || 0,
  };
  const promises = [];
  const sockets = [];
  ctx.sockets = sockets;
  const spawnActor = (fn, name) => {
    const p = fn().catch((err) => {
      logActorError(`actor ${name}`, err);
    });
    promises.push(p);
  };

  for (const seedIndex of ctx.seeds.keys()) {
    const seed = ctx.seeds[seedIndex];
    for (let i = 0; i < per.waiter; i++) {
      const token = seed.tokens.waiter[i % seed.tokens.waiter.length];
      spawnActor(() => runWaiter(ctx, seedIndex, token, i), `waiter-${seedIndex}-${i}`);
    }
    for (let i = 0; i < per.cashier; i++) {
      const token = seed.tokens.cashier[i % seed.tokens.cashier.length];
      spawnActor(() => runCashier(ctx, seedIndex, token, i), `cashier-${seedIndex}-${i}`);
    }
    for (let i = 0; i < per.kdsKitchen; i++) {
      const token = seed.tokens.kitchen[0];
      spawnActor(
        () => runKds(ctx, seedIndex, 'kitchen', token, i, per.kdsKitchen),
        `kds-kitchen-${seedIndex}-${i}`,
      );
    }
    for (let i = 0; i < per.kdsBar; i++) {
      const token = seed.tokens.bar[0];
      spawnActor(
        () => runKds(ctx, seedIndex, 'bar', token, i, per.kdsBar),
        `kds-bar-${seedIndex}-${i}`,
      );
    }
    for (let i = 0; i < per.qr; i++) {
      spawnActor(() => runQrCustomer(ctx, seedIndex, i), `qr-${seedIndex}-${i}`);
    }
    for (let i = 0; i < per.takeaway; i++) {
      spawnActor(() => runTakeawayCustomer(ctx, seedIndex, i), `takeaway-${seedIndex}-${i}`);
    }
  }
  for (let i = 0; i < totals.reservations; i++) {
    spawnActor(() => runReservationActor(ctx), `reservation-${i}`);
  }
  for (let i = 0; i < totals.ownerReports; i++) {
    spawnActor(() => runOwnerReports(ctx), `owner-reports-${i}`);
  }
  return { counts: totals, promises, sockets };
}

async function waitForInFlight(ctx, timeoutMs = 8000) {
  const start = Date.now();
  while (ctx.pending.size > 0 && Date.now() - start < timeoutMs) {
    await Promise.race([Promise.allSettled([...ctx.pending]), sleep(100)]);
  }
}

async function stopScenarioActors(ctx, actorRun) {
  ctx.stopping = true;
  // Waiters finish their current table and exit; QR queue is then drained.
  ctx.qrAbort.abort();
  const settled = await Promise.race([
    Promise.allSettled(actorRun.promises),
    sleep(25000).then(() => 'timeout'),
  ]);
  if (settled === 'timeout') {
    logInfo('warning: actor stop timed out');
  }
  for (const s of actorRun.sockets) s.close();
  await waitForInFlight(ctx, 8000);
}

async function cleanupDrainPrints(ctx, seed) {
  try {
    const printers = await api('GET', `/api/v1/restaurants/${seed.id}/printers`, {
      token: ctx.ownerToken,
      label: 'cleanup_printers',
    });
    const tokens = {
      kitchen: seed.tokens.kitchen[0],
      bar: seed.tokens.bar[0],
      cashier: seed.tokens.cashier[0],
    };
    for (const p of printers || []) {
      const token = tokens[p.station];
      if (!token || !p.enabled) continue;
      for (let i = 0; i < 400; i++) {
        const claimed = await api('POST', `/api/v1/restaurants/${seed.id}/print-jobs/claim`, {
          token,
          body: { printer_id: p.id, station: p.station },
          label: 'cleanup_print_claim',
        });
        const job = claimed.job;
        if (!job) break;
        await api('POST', `/api/v1/print-jobs/${job.id}/complete`, {
          token,
          body: { status: 'printed', error: '' },
          label: 'cleanup_print_complete',
        });
      }
    }
  } catch (err) {
    logActorError(`cleanup-print-${seed.index}`, err);
  }
}

async function cleanupScenario(ctx) {
  ctx.cleanupMode = true;
  for (const seed of ctx.seeds) {
    const waiterToken = seed.tokens.waiter[0];
    try {
      const floor = await api('GET', `/api/v1/restaurants/${seed.id}/floor`, {
        token: waiterToken,
        label: 'cleanup_floor',
      });
      // Ensure every orphan open session has at least one item and a requested bill.
      for (const zone of floor.zones || []) {
        for (const t of zone.tables || []) {
          if (!t.session_id) continue;
          const hasBill = Boolean(t.bill_id);
          const billTotal = Number(t.bill_total_cents) || 0;
          if (hasBill && billTotal > 0) continue;
          try {
            const kitchen = seed.products.dine_in.find((p) => p.station === 'kitchen');
            await api('POST', `/api/v1/restaurants/${seed.id}/orders`, {
              token: waiterToken,
              body: {
                session_id: t.session_id,
                type: 'dine_in',
                submission_id: randomSubmission(),
                notes: 'cleanup',
                items: [
                  {
                    product_id: kitchen.id,
                    quantity: 1,
                    course: 'main',
                    notes: '',
                    modifier_option_ids: [],
                  },
                ],
              },
              label: 'cleanup_orphan_order',
            });
            await api('POST', `/api/v1/sessions/${t.session_id}/request-bill`, {
              token: waiterToken,
              label: 'cleanup_orphan_request_bill',
            });
          } catch (err) {
            logActorError(`cleanup-orphan-${seed.index}`, err);
          }
        }
      }
      const bills = await api('GET', `/api/v1/restaurants/${seed.id}/bills?status=open`, {
        token: seed.tokens.cashier[0],
        label: 'cleanup_bills',
      });
      for (const bill of bills || []) {
        try {
          if (bill.status !== 'open') {
            if (bill.session_id) ctx.freeTableBySession(bill.session_id);
            continue;
          }
          const detail = await api('GET', `/api/v1/bills/${bill.id}`, {
            token: seed.tokens.cashier[0],
            label: 'cleanup_bill_detail',
          });
          if (detail.status === 'open' && Number(detail.remaining_cents) > 0) {
            await api('POST', `/api/v1/bills/${bill.id}/payments`, {
              token: seed.tokens.cashier[0],
              body: {
                idempotency_key: `sim-clean:${bill.id}`,
                method: 'card',
                amount_cents: Number(detail.remaining_cents),
                tendered_cents: null,
                reference: 'SIM-CLEAN',
                allocations: [],
              },
              label: 'cleanup_payment',
            });
          }
          if (detail.session_id) ctx.freeTableBySession(detail.session_id);
        } catch (err) {
          logActorError(`cleanup-bill-${seed.index}`, err);
        }
      }
      const floorAfter = await api('GET', `/api/v1/restaurants/${seed.id}/floor`, {
        token: waiterToken,
        label: 'cleanup_floor',
      });
      const floorStatus = new Map();
      for (const zone of floorAfter.zones || []) {
        for (const t of zone.tables || []) floorStatus.set(t.id, t.status);
      }
      let notFree = 0;
      for (const table of seed.tables) {
        const status = floorStatus.get(table.id);
        if (status === 'free' || status === undefined) {
          table.state = 'free';
        } else {
          table.state = 'occupied';
          notFree += 1;
        }
      }
      if (notFree > 0) {
        logInfo(`warning: restaurant ${seed.index + 1} has ${notFree} non-free tables after cleanup`);
      }
      await cleanupDrainPrints(ctx, seed);
    } catch (err) {
      logActorError(`cleanup-${seed.index}`, err);
      for (const table of seed.tables) table.state = 'free';
    }
  }
  ctx.sessionToTable.clear();
}

function summarizeLatency(durations) {
  if (!durations.length) return { count: 0, mean: 0, p50: 0, p95: 0, p99: 0, max: 0 };
  let sum = 0;
  let max = 0;
  for (const d of durations) {
    sum += d;
    if (d > max) max = d;
  }
  return {
    count: durations.length,
    mean: sum / durations.length,
    p50: percentile(durations, 50),
    p95: percentile(durations, 95),
    p99: percentile(durations, 99),
    max,
  };
}

async function runScenario(ctx, def, scenarioIndex) {
  const warmupMs = WARMUP_OVERRIDE || def.warmupMs;
  const durationMs = DURATION_OVERRIDE || def.durationMs;
  logInfo(`\n[scenario ${scenarioIndex + 1}] ${def.name}: warmup ${warmupMs}ms, measure ${durationMs}ms...`);

  // Reset run-specific state; historical tables remain from previous cleanup.
  ctx.stopping = false;
  ctx.cleanupMode = false;
  ctx.qrAbort = new AbortController();
  ctx.qrQueues = ctx.seeds.map(() => new AsyncQueue());
  ctx.sessionToTable.clear();
  ctx.claimedBills = new Set();
  ctx.doneBills = new Set();
  ctx.failedBills = new Set();
  ctx.paidSessions = new Set();
  ctx.paymentSeq = 0;
  ctx.pending.clear();
  for (const seed of ctx.seeds) {
    for (const table of seed.tables) {
      if (table.state === 'occupied') table.state = 'free';
    }
  }

  const actorRun = await startScenarioActors(ctx, ctx.seeds, def);
  await sleep(warmupMs);
  if (ctx.stopping) throw new Error('actors stopped unexpectedly during warmup');

  const metrics = currentMetrics;
  const startMs = Date.now();
  const endMs = startMs + durationMs;
  metrics.reset(startMs, durationMs);

  // Reset DB stats after warmup; read baselines.
  await runPsql('SELECT pg_stat_statements_reset();');
  const dbBefore = await readDatabaseSnapshot();
  const firstSample = await collectSystemSnapshot();
  const nodeCpuStart = process.cpuUsage();
  metrics.begin();

  const samples = [];
  let previous = firstSample;
  let cgroupMode = Boolean(firstSample.cg);
  let samplerBusy = false;
  let samplerError = null;
  const sampleOnce = async () => {
    if (samplerBusy) return;
    samplerBusy = true;
    try {
      const snap = await collectSystemSnapshot();
      const now = Date.now();
      const dt = now - previous.at;
      const entry = {
        at: now,
        apiCpuPct: null,
        apiRssKb: snap.api ? snap.api.rssKb : null,
        pgCpuPct: null,
        pgMemMb: snap.cg ? (snap.cg.memBytes || snap.cg.anonBytes) / (1024 * 1024) : null,
        pgAnonMb: snap.cg ? snap.cg.anonBytes / (1024 * 1024) : null,
        pgThrottledMsDelta: null,
        dbConns: snap.db ? snap.db.connections : null,
        dbActive: snap.db ? snap.db.active : null,
        dbLockWaiters: snap.db ? snap.db.lockWaiters : null,
        dbUngrantedLocks: snap.db ? snap.db.ungrantedLocks : null,
        dbMaxXactSec: snap.db ? snap.db.maxXactSec : null,
      };
      if (snap.api && previous.api && dt > 0) {
        const deltaCpu = snap.api.cpuSeconds - previous.api.cpuSeconds;
        entry.apiCpuPct = Math.max(0, (deltaCpu / (dt / 1000)) * 100);
      }
      if (snap.cg && previous.cg && dt > 0) {
        const deltaUsec = snap.cg.usageUsec - previous.cg.usageUsec;
        entry.pgCpuPct = Math.max(0, (deltaUsec / (dt * 1000)) * 100);
        entry.pgThrottledMsDelta = Math.max(0, (snap.cg.throttledUsec - previous.cg.throttledUsec) / 1000);
      }
      if (!snap.cg && cgroupMode) {
        cgroupMode = false;
      }
      if (!cgroupMode && now % 2 === 0) {
        const fallback = await sampleDockerStatsFallback();
        if (fallback) {
          entry.pgCpuPct = fallback.cpuPct;
          entry.pgMemMb = fallback.memBytes / (1024 * 1024);
        }
      }
      samples.push(entry);
      previous = snap;
    } catch (err) {
      samplerError = sanitizeDetail(err && err.message ? err.message : err);
      logActorError('sampler', err);
    } finally {
      samplerBusy = false;
    }
  };
  const sampleTimer = setInterval(() => {
    if (Date.now() < endMs) void sampleOnce();
  }, 1000);

  await sleep(durationMs);
  metrics.finish();
  clearInterval(sampleTimer);
  const nodeCpuEnd = process.cpuUsage(nodeCpuStart);
  // Final samples for cumulative CPU deltas; recorded after finish (not counted in metrics).
  await sampleOnce().catch(() => {});
  const dbAfter = await readDatabaseSnapshot();
  const queryStats = await readQueryStats().catch((err) => {
    logActorError('query-stats', err);
    return { calls: 0, rows: 0, totalExecMs: 0, top: [] };
  });

  // Stop actors only after metrics window closed; their teardown requests are not counted.
  await stopScenarioActors(ctx, actorRun);
  // Let print queues and pending WS delivery settle briefly (not counted).
  await sleep(300);
  const jobRows = await psqlRows(`
SELECT status, count(*) FROM print_jobs GROUP BY status ORDER BY status;`).catch(() => []);
  const jobStats = Object.fromEntries(jobRows.map(([s, c]) => [s, Number(c)]));

  // Clean up open bills/tables between scenarios (not measured).
  await cleanupScenario(ctx);
  const scenarioResult = buildScenarioResult({
    def,
    warmupMs,
    durationMs,
    counts: actorRun.counts,
    metrics,
    samples,
    nodeCpuEnd,
    dbBefore,
    dbAfter,
    queryStats,
    cgroupMode,
    jobStats,
    samplerError,
  });
  logInfo(
    `[scenario ${def.name}] done: ${metrics.totalRequests} requests, ${metrics.errorCount} errors, ` +
      `${round(metrics.totalRequests / (durationMs / 1000), 1)} req/s, sql/req=` +
      `${round(queryStats.calls / Math.max(1, metrics.totalRequests), 1)}`,
  );
  return scenarioResult;
}

function buildScenarioResult({
  def,
  warmupMs,
  durationMs,
  counts,
  metrics,
  samples,
  nodeCpuEnd,
  dbBefore,
  dbAfter,
  queryStats,
  cgroupMode,
  jobStats,
  samplerError,
}) {
  const durationSec = durationMs / 1000;
  const latency = summarizeLatency(metrics.allDurations);
  const perLabel = [];
  for (const [label, e] of metrics.byLabel.entries()) {
    const s = summarizeLatency(e.durations);
    perLabel.push({
      label,
      count: e.count,
      errors: e.errors,
      p50: s.p50,
      p95: s.p95,
      p99: s.p99,
      mean: s.mean,
      max: s.max,
      bytes: e.bytes,
    });
  }
  perLabel.sort((a, b) => b.count - a.count || a.label.localeCompare(b.label));

  let peakRps = 0;
  for (const v of metrics.buckets.values()) peakRps = Math.max(peakRps, v);
  const apiCpu = samples.map((s) => s.apiCpuPct).filter((v) => v != null);
  const pgCpu = samples.map((s) => s.pgCpuPct).filter((v) => v != null);
  const apiRss = samples.map((s) => s.apiRssKb).filter((v) => v != null);
  const pgMem = samples.map((s) => s.pgMemMb).filter((v) => v != null);
  const num = (v) => (Number.isFinite(v) ? v : 0);
  const avg = (arr) => (arr.length ? arr.reduce((a, b) => a + b, 0) / arr.length : 0);
  const peak = (arr) => (arr.length ? Math.max(...arr) : 0);

  const wsStaff = summarizeLatency(metrics.wsStaffDelay);
  const wsPublic = summarizeLatency(metrics.wsPublicDelay);

  const dbDelta = {};
  for (const key of Object.keys(dbBefore)) {
    dbDelta[key] = dbAfter[key] - dbBefore[key];
  }
  const blkTotal = dbDelta.blksRead + dbDelta.blksHit;
  const cacheHitPct = blkTotal > 0 ? (dbDelta.blksHit / blkTotal) * 100 : 0;
  const nodeCpuPct = (nodeCpuEnd.user + nodeCpuEnd.system) / (durationMs * 1000) * 100;

  return {
    name: def.name,
    description: def.description,
    warmupMs,
    durationMs,
    counts,
    totalRequests: metrics.totalRequests,
    errors: metrics.errorCount,
    errorRatePct: metrics.totalRequests ? (metrics.errorCount / metrics.totalRequests) * 100 : 0,
    errorSummary: [...metrics.errorSummary.values()].sort((a, b) => b.count - a.count),
    errorSamples: metrics.errorSamples,
    throughputRps: metrics.totalRequests / durationSec,
    peakRps,
    totalBytes: metrics.totalBytes,
    bytesPerRequest: metrics.totalRequests ? metrics.totalBytes / metrics.totalRequests : 0,
    latency,
    perLabel,
    statusClasses: metrics.statusClasses,
    resources: {
      apiCpuAvgPct: avg(apiCpu),
      apiCpuPeakPct: peak(apiCpu),
      apiRssAvgMb: avg(apiRss) / 1024,
      apiRssPeakMb: peak(apiRss) / 1024,
      pgCpuAvgPct: avg(pgCpu),
      pgCpuPeakPct: peak(pgCpu),
      pgMemAvgMb: avg(pgMem),
      pgMemPeakMb: peak(pgMem),
      pgAnonPeakMb: peak(samples.map((s) => s.pgAnonMb).filter((v) => v != null)),
      nodeCpuAvgPct: nodeCpuPct,
      dbConnectionsPeak: peak(samples.map((s) => s.dbConns).filter((v) => v != null)),
      dbConnectionsAvg: avg(samples.map((s) => s.dbConns).filter((v) => v != null)),
      dbActivePeak: peak(samples.map((s) => s.dbActive).filter((v) => v != null)),
      dbLockWaitersPeak: peak(samples.map((s) => s.dbLockWaiters).filter((v) => v != null)),
      dbUngrantedLocksPeak: peak(samples.map((s) => s.dbUngrantedLocks).filter((v) => v != null)),
      dbMaxXactPeakSec: peak(samples.map((s) => s.dbMaxXactSec).filter((v) => v != null)),
      sampleCount: samples.length,
      cgroupMode,
      samplerError,
    },
    db: {
      sqlCalls: queryStats.calls,
      sqlRows: queryStats.rows,
      sqlExecMs: queryStats.totalExecMs,
      sqlCallsPerHttpRequest: metrics.totalRequests ? queryStats.calls / metrics.totalRequests : 0,
      xactCommit: dbDelta.xactCommit,
      xactRollback: dbDelta.xactRollback,
      blksRead: dbDelta.blksRead,
      blksHit: dbDelta.blksHit,
      cacheHitPct,
      tupReturned: dbDelta.tupReturned,
      tupFetched: dbDelta.tupFetched,
      tupInserted: dbDelta.tupInserted,
      tupUpdated: dbDelta.tupUpdated,
      tupDeleted: dbDelta.tupDeleted,
      tempBytes: dbDelta.tempBytes,
      deadlocks: dbDelta.deadlocks,
      conflicts: dbDelta.conflicts,
      topQueries: queryStats.top,
    },
    ws: {
      opens: metrics.wsOpens,
      reconnects: metrics.wsReconnects,
      frames: metrics.wsFrames,
      staffDelay: wsStaff,
      publicDelay: wsPublic,
      staffDelaySamples: metrics.wsStaffDelay.length,
    },
    operations: metrics.counts,
    printJobsTotal: jobStats,
  };
}

// --- Markdown report --------------------------------------------------------

function fmt(n, digits = 1) {
  if (n == null || !Number.isFinite(n)) return 'n/a';
  return Number(n).toFixed(digits);
}
function fmtInt(n) {
  if (n == null || !Number.isFinite(n)) return 'n/a';
  return Math.round(n).toLocaleString('en-US');
}
function fmtMs(n) {
  return fmt(n, 2);
}

function renderReport({ host, seedInfo, historical, results, meta }) {
  const lines = [];
  lines.push('# 20-restaurant load simulation — measured results');
  lines.push('');
  lines.push(`Generated: ${new Date().toISOString()}`);
  lines.push('');
  lines.push('## Environment');
  lines.push('');
  lines.push(`- Host: macOS ${host.release} ${host.arch}, ${host.cpus} logical CPUs, ${fmt(host.memBytes / 1024 ** 3, 2)} GiB RAM.`);
  lines.push('- Stack: Node load generator + compiled Go API + PostgreSQL 18 Alpine in Docker, all on the same host over loopback.');
  lines.push('- Data: synthetic only; ephemeral localhost database ending in `_test`, removed after the run. No production data.');
  lines.push(`- Restaurants: ${seedInfo.restaurants}; tables: ${seedInfo.tables}; staff accounts: ${seedInfo.staff}; products: ${seedInfo.products}.`);
  lines.push(`- Historical seed: ${historical.historicalBills ?? 0} paid bills, ${historical.historicalBillItems ?? 0} bill items, ${historical.historicalPayments ?? 0} payments, ${historical.historicalClosedShifts ?? 0} closed shifts (last 29 days).`);
  lines.push(`- Configuration: cashier post-payment mode = ${meta.cashierPostPaymentFull ? 'legacy full reload (bills + payments + refunds + shifts + customer orders)' : 'optimized local list update (reconcile via staff WebSocket/poll)'}; HTTP Accept-Encoding = ${meta.acceptGzip ? 'gzip' : 'identity'}.`);
  lines.push(`- Note: Node, Go API and PostgreSQL share this host; latency is loopback and synthetic. Target hardware (Ryzen 5 7600, 32 GB) was not physically available.`);
  lines.push('');
  lines.push('## Scenario configuration');
  lines.push('');
  lines.push('| Scenario | Warmup ms | Measure ms | Waiter | Cashier | KDS kitchen | KDS bar | QR customers | Takeaway customers | Reservation actor | Owner report actor |');
  lines.push('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|');
  for (const r of results) {
    const c = r.counts;
    lines.push(
      `| ${r.name} | ${r.warmupMs} | ${r.durationMs} | ${c.waiter} | ${c.cashier} | ${c.kdsKitchen} | ${c.kdsBar} | ${c.qr} | ${c.takeaway} | ${c.reservations} | ${c.ownerReports} |`,
    );
  }
  lines.push('');
  lines.push('Actor counts are totals across all restaurants (except the single reservation and owner-report actors). Each staff terminal holds its own staff WebSocket; each active QR table holds a public session WebSocket.');
  lines.push('');
  for (const r of results) {
    lines.push(`## ${r.name}`);
    lines.push('');
    lines.push(`${r.description}.`);
    lines.push('');
    lines.push('### HTTP throughput and latency (ms)');
    lines.push('');
    lines.push('| Metric | Value |');
    lines.push('|---|---:|');
    lines.push(`| Total HTTP requests | ${fmtInt(r.totalRequests)} |`);
    lines.push(`| Throughput (req/s) | ${fmt(r.throughputRps, 1)} |`);
    lines.push(`| Peak 1-second bucket (req/s) | ${fmtInt(r.peakRps)} |`);
    lines.push(`| Errors (non-2xx + network) | ${fmtInt(r.errors)} (${fmt(r.errorRatePct, 3)}%) |`);
    lines.push(`| p50 / p95 / p99 (ms) | ${fmtMs(r.latency.p50)} / ${fmtMs(r.latency.p95)} / ${fmtMs(r.latency.p99)} |`);
    lines.push(`| Mean / max (ms) | ${fmtMs(r.latency.mean)} / ${fmtMs(r.latency.max)} |`);
    lines.push(`| Response payload total | ${fmt(r.totalBytes / 1024 / 1024, 2)} MiB (${fmtInt(r.bytesPerRequest)} B/req avg) |`);
    lines.push(`| Status classes | ${Object.entries(r.statusClasses).map(([k, v]) => `${k}:${v}`).join(', ')} |`);
    lines.push('');
    lines.push('### Resource usage (sample interval 1 s)');
    lines.push('');
    lines.push('| Resource | Average | Peak |');
    lines.push('|---|---:|---:|');
    lines.push(`| Go API CPU (% of one core) | ${fmt(r.resources.apiCpuAvgPct)}% | ${fmt(r.resources.apiCpuPeakPct)}% |`);
    lines.push(`| Go API RSS (MiB) | ${fmt(r.resources.apiRssAvgMb)} | ${fmt(r.resources.apiRssPeakMb)} |`);
    lines.push(`| PostgreSQL container CPU (% of one core) | ${fmt(r.resources.pgCpuAvgPct)}% | ${fmt(r.resources.pgCpuPeakPct)}% |`);
    lines.push(`| PostgreSQL container memory (MiB) | ${fmt(r.resources.pgMemAvgMb)} | ${fmt(r.resources.pgMemPeakMb)} |`);
    lines.push(`| PostgreSQL anon memory peak (MiB) | — | ${fmt(r.resources.pgAnonPeakMb)} |`);
    lines.push(`| Node load generator CPU (% of one core) | ${fmt(r.resources.nodeCpuAvgPct)}% | — |`);
    lines.push(`| DB connections | ${fmt(r.resources.dbConnectionsAvg)} | ${fmt(r.resources.dbConnectionsPeak)} |`);
    lines.push(`| DB active queries peak | — | ${fmt(r.resources.dbActivePeak)} |`);
    lines.push(`| DB lock waiters peak | — | ${fmt(r.resources.dbLockWaitersPeak)} |`);
    lines.push(`| DB ungranted locks peak | — | ${fmt(r.resources.dbUngrantedLocksPeak)} |`);
    lines.push(`| DB longest transaction peak (s) | — | ${fmt(r.resources.dbMaxXactPeakSec, 3)} |`);
    lines.push('');
    lines.push(`Resource mode: cgroup=${r.resources.cgroupMode ? 'yes' : 'docker-stats fallback'}; samples=${r.resources.sampleCount}.${r.resources.samplerError ? ` sampler error: ${r.resources.samplerError}` : ''}`);
    lines.push('');
    lines.push('### Database work (pg_stat_statements + pg_stat_database)');
    lines.push('');
    lines.push('| Metric | Value |');
    lines.push('|---|---:|');
    lines.push(`| SQL statements executed (sampling queries excluded) | ${fmtInt(r.db.sqlCalls)} |`);
    lines.push(`| SQL statements per HTTP request | ${fmt(r.db.sqlCallsPerHttpRequest, 2)} |`);
    lines.push(`| Rows returned / affected | ${fmtInt(r.db.sqlRows)} |`);
    lines.push(`| SQL total execution time | ${fmt(r.db.sqlExecMs, 0)} ms |`);
    lines.push(`| Transactions committed / rolled back (incl. ~1/s sampler) | ${fmtInt(r.db.xactCommit)} / ${fmtInt(r.db.xactRollback)} |`);
    lines.push(`| Buffer reads / hits; cache hit | ${fmtInt(r.db.blksRead)} / ${fmtInt(r.db.blksHit)}; ${fmt(r.db.cacheHitPct, 2)}% |`);
    lines.push(`| Tuples returned / fetched | ${fmtInt(r.db.tupReturned)} / ${fmtInt(r.db.tupFetched)} |`);
    lines.push(`| Tuples inserted / updated / deleted | ${fmtInt(r.db.tupInserted)} / ${fmtInt(r.db.tupUpdated)} / ${fmtInt(r.db.tupDeleted)} |`);
    lines.push(`| Temp bytes / deadlocks / conflicts | ${fmtInt(r.db.tempBytes)} / ${fmtInt(r.db.deadlocks)} / ${fmtInt(r.db.conflicts)} |`);
    lines.push('');
    if (r.db.topQueries.length) {
      lines.push('Top SQL statements by total execution time:');
      lines.push('');
      lines.push('| Calls | Rows | Total ms | Mean ms | Statement |');
      lines.push('|---:|---:|---:|---:|---|');
      for (const q of r.db.topQueries) {
        lines.push(
          `| ${fmtInt(q.calls)} | ${fmtInt(q.rows)} | ${fmt(q.totalMs, 1)} | ${fmt(q.meanMs, 3)} | \`${q.query.replace(/\|/g, '\\|').replace(/`/g, "'")}\` |`,
        );
      }
      lines.push('');
    }
    lines.push('### WebSocket activity');
    lines.push('');
    lines.push('| Metric | Staff sockets | Public QR sockets |');
    lines.push('|---|---:|---:|');
    lines.push(`| Opens during measurement | ${fmtInt(r.ws.opens.staff)} | ${fmtInt(r.ws.opens.public)} |`);
    lines.push(`| Unexpected reconnects | ${fmtInt(r.ws.reconnects.staff)} | ${fmtInt(r.ws.reconnects.public)} |`);
    lines.push(`| Event frames received (total) | ${fmtInt(r.ws.frames)} | — |`);
    lines.push(`| Live event delay p50 / p95 / p99 (ms) | ${fmtMs(r.ws.staffDelay.p50)} / ${fmtMs(r.ws.staffDelay.p95)} / ${fmtMs(r.ws.staffDelay.p99)} | ${fmtMs(r.ws.publicDelay.p50)} / ${fmtMs(r.ws.publicDelay.p95)} / ${fmtMs(r.ws.publicDelay.p99)} |`);
    lines.push(`| Live event delay samples | ${fmtInt(r.ws.staffDelaySamples)} | ${fmtInt(r.ws.publicDelay.count)} |`);
    lines.push('');
    lines.push('### Operational counts during measurement');
    lines.push('');
    lines.push('| Counter | Value |');
    lines.push('|---|---:|');
    for (const [k, v] of Object.entries(r.operations).sort(([a], [b]) => a.localeCompare(b))) {
      lines.push(`| ${k} | ${fmtInt(v)} |`);
    }
    if (Object.keys(r.printJobsTotal).length) {
      lines.push(`| print_jobs table at scenario end (${Object.entries(r.printJobsTotal).map(([k, v]) => `${k}:${v}`).join(', ')}) | — |`);
    }
    lines.push('');
    lines.push('### Endpoint latency breakdown');
    lines.push('');
    lines.push('| Endpoint label | Requests | Errors | p50 ms | p95 ms | p99 ms | Mean ms | Max ms | Avg bytes |');
    lines.push('|---|---:|---:|---:|---:|---:|---:|---:|---:|');
    for (const e of r.perLabel) {
      lines.push(
        `| ${e.label} | ${fmtInt(e.count)} | ${fmtInt(e.errors)} | ${fmtMs(e.p50)} | ${fmtMs(e.p95)} | ${fmtMs(e.p99)} | ${fmtMs(e.mean)} | ${fmtMs(e.max)} | ${fmtInt(e.count ? e.bytes / e.count : 0)} |`,
      );
    }
    lines.push('');
    if (r.errorSummary.length) {
      lines.push('### Errors');
      lines.push('');
      lines.push('| Count | Label | Status | Detail |');
      lines.push('|---:|---|---:|---|');
      for (const e of r.errorSummary.slice(0, 25)) {
        lines.push(`| ${e.count} | ${e.label} | ${e.status} | ${String(e.message).replace(/\|/g, '\\|')} |`);
      }
      lines.push('');
    } else {
      lines.push('Errors: none recorded in the measurement window.');
      lines.push('');
    }
  }
  lines.push('## Measurement notes and limitations');
  lines.push('');
  lines.push('- Single host: Node load generator, Go API and Docker PostgreSQL compete for the same CPU, memory and disk. This is not the target Ryzen 5 7600 / 32 GB machine.');
  lines.push('- Loopback networking removes real LAN/Wi-Fi latency and packet loss.');
  lines.push('- Data is synthetic and generated via API/SQL, not production data; menu/table/order sizes are representative but simplified (30 tables, 16 dine-in/12 takeaway products, 29 days × 21 historical bills per restaurant).');
  lines.push('- Resource sampling runs every second and executes psql/docker exec commands; this adds small measurement overhead. `pg_stat_database` transaction counts include those sampler transactions.');
  lines.push('- Staff WebSocket event delay is receive time minus event `created_at` on live frames; replayed historical frames are excluded. Public QR sockets replay from cursor 0 like the client, but only live frames above the connect-time latest event id are included in delay stats.');
  lines.push('- HTTP latency includes errors and all sampled requests completed inside the measurement window; actor teardown and cleanup between scenarios are excluded.');
  lines.push('- Printers are simulated by claiming jobs and completing them as `printed`; no ESC/POS bytes are sent to real printers (printer IPs use TEST-NET documentation addresses).');
  lines.push('');
  return lines.join('\n');
}

// --- Main -------------------------------------------------------------------

async function main() {
  const host = {
    cpus: os.cpus().length,
    memBytes: os.totalmem(),
    release: os.release(),
    arch: os.arch(),
  };
  logInfo(
    `host: ${host.cpus} logical CPUs, ${(host.memBytes / 1024 ** 3).toFixed(1)} GiB RAM, Node ${process.version}; ` +
      `mode=${CASHIER_POST_PAYMENT_FULL ? 'cashier-legacy-full-reload' : 'cashier-optimized-local-update'}; ` +
      `accept-encoding=${ACCEPT_GZIP ? 'gzip' : 'identity'}`,
  );
  const seeded = await seedAll();
  const { seeds, historical } = seeded;

  currentMetrics = new Metrics();
  const ctx = createRunState(seeds);

  const defs = SCENARIO_DEFS.filter((d) => !ONLY_SCENARIOS.length || ONLY_SCENARIOS.includes(d.name));
  const results = [];
  for (let i = 0; i < defs.length; i++) {
    const result = await runScenario(ctx, defs[i], i);
    results.push(result);
  }

  const report = renderReport({
    host,
    seedInfo: {
      restaurants: seeds.length,
      tables: seeds.reduce((n, s) => n + s.tables.length, 0),
      staff: seeds.length * STAFF_ACCOUNTS.length,
      products: seeds.reduce(
        (n, s) => n + s.products.dine_in.length + s.products.takeaway.length,
        0,
      ),
    },
    historical,
    results,
    meta: { cashierPostPaymentFull: CASHIER_POST_PAYMENT_FULL, acceptGzip: ACCEPT_GZIP },
  });
  process.stdout.write(report);
  agent.destroy();
}

main().catch((err) => {
  console.error(`simulation failed: ${sanitizeDetail(err && err.message ? err.message : err)}`);
  if (err && err.stack) {
    // Stack paths only; no credentials or tokenized URLs are part of stack frames.
    console.error(
      String(err.stack)
        .split('\n')
        .slice(0, 8)
        .map((l) => (l.includes('?token=') || l.includes('/reservations/') || l.includes('?table=') ? '<redacted frame>' : sanitizeDetail(l)))
        .join('\n'),
    );
  }
  process.exit(1);
});
