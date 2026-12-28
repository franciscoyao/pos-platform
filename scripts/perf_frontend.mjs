#!/usr/bin/env node
// Serves a built customer website with an API proxy, measures its bundle sizes
// and records cold-cache render timings in headless Google Chrome over CDP.
// Requires a running API, so it is normally invoked by scripts/perf-frontend.sh.
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import zlib from 'node:zlib';

const options = Object.fromEntries(
  process.argv.slice(2).map((arg) => {
    const [key, ...rest] = arg.replace(/^--/, '').split('=');
    return [key, rest.join('=')];
  }),
);

const distDir = path.resolve(options.dist || '');
const basePath = (options['base-path'] || '/').replace(/\/+$/, '') || '';
const apiBase = options['api-base'] || '';
const restaurantId = options['restaurant-id'] || '';
const label = options.label || path.basename(distDir);
const runs = Number(options.runs || 5);
const warmups = Number(options.warmup || 1);
const chromeBin =
  process.env.CHROME_BIN || '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

if (!fs.existsSync(distDir)) throw new Error(`dist directory not found: ${distDir}`);
if (!apiBase) throw new Error('--api-base is required');
if (!restaurantId) throw new Error('--restaurant-id is required');
if (!basePath) throw new Error('--base-path is required');

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.avif': 'image/avif',
  '.ico': 'image/x-icon',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.txt': 'text/plain; charset=utf-8',
};

function send(res, status, body, headers = {}) {
  res.writeHead(status, { 'Content-Type': 'text/plain; charset=utf-8', ...headers });
  res.end(body);
}

function proxy(req, res) {
  const target = new URL(req.url, apiBase);
  const upstream = http.request(
    {
      hostname: target.hostname,
      port: target.port || 80,
      path: target.pathname + target.search,
      method: req.method,
      headers: { ...req.headers, host: target.host },
    },
    (urlRes) => {
      res.writeHead(urlRes.statusCode || 502, urlRes.headers);
      urlRes.pipe(res);
    },
  );
  upstream.on('error', () => send(res, 502, 'bad gateway'));
  req.pipe(upstream);
}

const server = http.createServer((req, res) => {
  const url = new URL(req.url || '/', 'http://127.0.0.1');
  if (url.pathname === '/api' || url.pathname.startsWith('/api/')) {
    proxy(req, res);
    return;
  }
  if (url.pathname === '/' || url.pathname === basePath) {
    send(res, 308, '', { Location: `${basePath}/` });
    return;
  }
  if (!url.pathname.startsWith(`${basePath}/`)) {
    send(res, 404, 'not found');
    return;
  }
  let relative;
  try {
    relative = decodeURIComponent(url.pathname.slice(basePath.length + 1));
  } catch {
    send(res, 400, 'bad path');
    return;
  }
  const root = path.resolve(distDir);
  let filePath = path.resolve(root, relative);
  if (filePath !== root && !filePath.startsWith(`${root}${path.sep}`)) {
    send(res, 403, 'forbidden');
    return;
  }
  if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
    filePath = path.join(root, 'index.html');
  }
  const data = fs.readFileSync(filePath);
  const ext = path.extname(filePath).toLowerCase();
  const asset = url.pathname.startsWith(`${basePath}/assets/`);
  res.writeHead(200, {
    'Content-Type': MIME[ext] || 'application/octet-stream',
    'Content-Length': data.length,
    'Cache-Control': asset ? 'public, max-age=31536000, immutable' : 'no-store',
  });
  res.end(data);
});

function walk(dir) {
  const out = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) out.push(...walk(full));
    else out.push(full);
  }
  return out;
}

function bundleStats(dir) {
  const groups = new Map();
  let totalRaw = 0;
  let totalGzip = 0;
  let totalFiles = 0;
  for (const file of walk(dir)) {
    const ext = path.extname(file).toLowerCase();
    const data = fs.readFileSync(file);
    const gzip = zlib.gzipSync(data, { level: 6 }).length;
    let group = 'Other';
    if (['.js', '.mjs'].includes(ext)) group = 'JavaScript';
    else if (ext === '.css') group = 'CSS';
    else if (ext === '.html') group = 'HTML';
    else if (['.png', '.jpg', '.jpeg', '.webp', '.avif', '.svg', '.ico'].includes(ext)) group = 'Images';
    else if (['.woff', '.woff2'].includes(ext)) group = 'Fonts';
    const current = groups.get(group) || { files: 0, raw: 0, gzip: 0 };
    current.files += 1;
    current.raw += data.length;
    current.gzip += gzip;
    groups.set(group, current);
    totalRaw += data.length;
    totalGzip += gzip;
    totalFiles += 1;
  }
  return { groups, totalFiles, totalRaw, totalGzip };
}

function freePort() {
  return new Promise((resolve, reject) => {
    const probe = http.createServer();
    probe.once('error', reject);
    probe.listen(0, '127.0.0.1', () => {
      const port = probe.address().port;
      probe.close(() => resolve(port));
    });
  });
}

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

class CDP {
  constructor(wsUrl) {
    this.wsUrl = wsUrl;
    this.nextId = 1;
    this.pending = new Map();
    this.handlers = new Map();
  }

  async open() {
    this.ws = new WebSocket(this.wsUrl);
    await new Promise((resolve, reject) => {
      this.ws.addEventListener('open', resolve, { once: true });
      this.ws.addEventListener('error', reject, { once: true });
    });
    this.ws.addEventListener('message', (event) => {
      const text =
        typeof event.data === 'string' ? event.data : Buffer.from(event.data).toString('utf8');
      const message = JSON.parse(text);
      if (message.id) {
        const entry = this.pending.get(message.id);
        if (!entry) return;
        this.pending.delete(message.id);
        clearTimeout(entry.timer);
        if (message.error) entry.reject(new Error(`${entry.method}: ${message.error.message}`));
        else entry.resolve(message.result || {});
        return;
      }
      const handler = this.handlers.get(message.method);
      if (handler) handler(message.params || {});
    });
  }

  send(method, params = {}) {
    const id = this.nextId++;
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this.pending.delete(id);
        reject(new Error(`${method} timed out`));
      }, 30000);
      this.pending.set(id, { resolve, reject, method, timer });
      this.ws.send(JSON.stringify({ id, method, params }));
    });
  }

  on(method, handler) {
    this.handlers.set(method, handler);
  }

  close() {
    try {
      this.ws.close();
    } catch {
      // ignore
    }
  }
}

async function waitForChrome(port) {
  const deadline = Date.now() + 20000;
  while (Date.now() < deadline) {
    try {
      const response = await fetch(`http://127.0.0.1:${port}/json/version`);
      if (response.ok) return;
    } catch {
      // not ready yet
    }
    await sleep(100);
  }
  throw new Error('Chrome remote debugging endpoint did not start');
}

const initScript = `(() => {
  window.__perf = { lcp: 0, cls: 0, longTasks: [] };
  try {
    new PerformanceObserver((list) => {
      for (const entry of list.getEntries()) window.__perf.lcp = entry.startTime;
    }).observe({ type: 'largest-contentful-paint', buffered: true });
    new PerformanceObserver((list) => {
      for (const entry of list.getEntries()) {
        if (!entry.hadRecentInput) window.__perf.cls += entry.value;
      }
    }).observe({ type: 'layout-shift', buffered: true });
    new PerformanceObserver((list) => {
      for (const entry of list.getEntries()) {
        window.__perf.longTasks.push({ startTime: entry.startTime, duration: entry.duration });
      }
    }).observe({ type: 'longtask', buffered: true });
  } catch (error) {
    window.__perf.error = String(error);
  }
})();`;

const collectExpr = `(() => {
  const nav = performance.getEntriesByType('navigation')[0] || {};
  const paints = {};
  for (const paint of performance.getEntriesByType('paint')) paints[paint.name] = paint.startTime;
  const resources = performance.getEntriesByType('resource');
  const api = resources.filter((entry) => entry.name.includes('/api/'));
  const perf = window.__perf || { lcp: 0, cls: 0, longTasks: [] };
  const longTasks = perf.longTasks || [];
  const heading = document.querySelector('main h1[aria-label]') || document.querySelector('main h1');
  return {
    ttfbMs: nav.responseStart ? Math.max(0, nav.responseStart - nav.startTime) : 0,
    fcpMs: paints['first-contentful-paint'] ?? null,
    lcpMs: perf.lcp || null,
    dclMs: nav.domContentLoadedEventEnd || 0,
    loadMs: nav.loadEventEnd || 0,
    cls: perf.cls || 0,
    longTaskCount: longTasks.length,
    longTaskMaxMs: longTasks.reduce((max, task) => Math.max(max, task.duration), 0),
    domNodes: document.querySelectorAll('*').length,
    resourceCount: resources.length,
    transferBytes: resources.reduce((sum, entry) => sum + (entry.transferSize || 0), 0) + (nav.transferSize || 0),
    apiResourceCount: api.length,
    apiResourceMs: api.reduce((sum, entry) => sum + entry.duration, 0),
    heading: heading ? (heading.getAttribute('aria-label') || heading.innerText || '').trim() : '',
  };
})()`;

function median(values) {
  const nums = values.filter((v) => typeof v === 'number' && Number.isFinite(v)).sort((a, b) => a - b);
  if (!nums.length) return null;
  const middle = Math.floor(nums.length / 2);
  return nums.length % 2 ? nums[middle] : (nums[middle - 1] + nums[middle]) / 2;
}

function fmt(value, digits = 1) {
  return typeof value === 'number' && Number.isFinite(value) ? value.toFixed(digits) : 'n/a';
}

async function main() {
  const port = await freePort();
  await new Promise((resolve) => server.listen(port, '127.0.0.1', resolve));
  const origin = `http://127.0.0.1:${port}`;

  const profileDir = fs.mkdtempSync(path.join(os.tmpdir(), 'pos-perf-chrome-'));
  const debugPort = await freePort();
  const chromeProc = spawn(
    chromeBin,
    [
      '--headless=new',
      '--disable-gpu',
      '--no-first-run',
      '--no-default-browser-check',
      '--disable-background-networking',
      '--disable-component-update',
      '--disable-extensions',
      '--disable-sync',
      '--metrics-recording-only',
      '--mute-audio',
      '--hide-scrollbars',
      '--window-size=1365,900',
      `--remote-debugging-port=${debugPort}`,
      '--remote-allow-origins=*',
      `--user-data-dir=${profileDir}`,
      'about:blank',
    ],
    { stdio: ['ignore', 'ignore', 'ignore'] },
  );

  let cdp;
  try {
    await waitForChrome(debugPort);
    const targets = await fetch(`http://127.0.0.1:${debugPort}/json/list`).then((r) => r.json());
    const target = targets.find((item) => item.type === 'page');
    if (!target?.webSocketDebuggerUrl) throw new Error('no page target available');
    cdp = new CDP(target.webSocketDebuggerUrl);
    await cdp.open();
    await cdp.send('Page.enable');
    await cdp.send('Runtime.enable');
    await cdp.send('Network.enable');
    await cdp.send('Emulation.setDeviceMetricsOverride', {
      width: 1365,
      height: 900,
      deviceScaleFactor: 1,
      mobile: false,
    });
    await cdp.send('Network.setCacheDisabled', { cacheDisabled: true });
    await cdp.send('Page.addScriptToEvaluateOnNewDocument', { source: initScript });

    const state = { inflight: new Map(), lastActivity: Date.now(), failures: 0 };
    cdp.on('Network.requestWillBeSent', (p) => {
      state.inflight.set(p.requestId, { url: p.request?.url || '' });
      state.lastActivity = Date.now();
    });
    cdp.on('Network.loadingFinished', (p) => {
      state.inflight.delete(p.requestId);
      state.lastActivity = Date.now();
    });
    cdp.on('Network.loadingFailed', (p) => {
      state.inflight.delete(p.requestId);
      state.failures += 1;
      state.lastActivity = Date.now();
    });

    async function navigateAndMeasure(url, markerExpr) {
      state.inflight.clear();
      state.failures = 0;
      await cdp.send('Page.navigate', { url: 'about:blank' });
      await sleep(120);
      state.inflight.clear();
      state.lastActivity = Date.now();
      const nav = await cdp.send('Page.navigate', { url });
      if (nav.errorText) throw new Error(`navigation to ${url} failed: ${nav.errorText}`);
      const deadline = Date.now() + 20000;
      let markerOk = false;
      while (Date.now() < deadline) {
        if (markerExpr) {
          const check = await cdp.send('Runtime.evaluate', {
            expression: markerExpr,
            returnByValue: true,
          });
          markerOk = !!check.result?.value;
        } else {
          markerOk = true;
        }
        if (markerOk && state.inflight.size === 0 && Date.now() - state.lastActivity > 500) break;
        await sleep(50);
      }
      if (!markerOk) throw new Error(`page did not reach the expected state: ${url}`);
      await cdp.send('Runtime.evaluate', {
        expression:
          'new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(resolve, 150))))',
        awaitPromise: true,
      });
      const result = await cdp.send('Runtime.evaluate', {
        expression: collectExpr,
        returnByValue: true,
      });
      return { ...result.result.value, failedRequests: state.failures };
    }

    const routes = [
      { name: 'Home', url: `${origin}${basePath}/`, marker: `(() => { const h = document.querySelector('main h1[aria-label]'); return !!h && document.readyState === 'complete'; })()` },
      {
        name: 'Takeaway menu (20 products)',
        url: `${origin}${basePath}/restaurants/${encodeURIComponent(restaurantId)}/menu?type=takeaway`,
        marker: `document.readyState === 'complete' && document.body.innerText.includes('Prato 01')`,
      },
      {
        name: 'Dine-in menu (2 products)',
        url: `${origin}${basePath}/restaurants/${encodeURIComponent(restaurantId)}/menu?type=dine_in`,
        marker: `document.readyState === 'complete' && document.body.innerText.includes('Picanha')`,
      },
    ];

    const results = [];
    for (const route of routes) {
      for (let i = 0; i < warmups; i += 1) {
        await navigateAndMeasure(route.url, route.marker);
      }
      const samples = [];
      for (let i = 0; i < runs; i += 1) {
        samples.push(await navigateAndMeasure(route.url, route.marker));
      }
      results.push({ route, samples });
    }

    const bundles = bundleStats(distDir);
    console.log(`\n## Frontend bundle sizes — ${label}\n`);
    console.log('| Asset group | Files | Raw KB | Gzip KB |');
    console.log('|---|---:|---:|---:|');
    for (const groupName of ['JavaScript', 'CSS', 'HTML', 'Images', 'Fonts', 'Other']) {
      const stats = bundles.groups.get(groupName);
      if (!stats) continue;
      console.log(
        `| ${groupName} | ${stats.files} | ${(stats.raw / 1024).toFixed(1)} | ${(stats.gzip / 1024).toFixed(1)} |`,
      );
    }
    console.log(
      `| **Total** | ${bundles.totalFiles} | ${(bundles.totalRaw / 1024).toFixed(1)} | ${(bundles.totalGzip / 1024).toFixed(1)} |`,
    );

    console.log(`\n## Frontend rendering — ${label} (headless Chrome, 1365x900, cold cache, loopback)\n`);
    console.log(
      '| Route | Runs | FCP ms | LCP ms | DCL ms | Load ms | TTFB ms | CLS | Long tasks | DOM nodes | Transfer KB | API requests |',
    );
    console.log('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|');
    for (const { route, samples } of results) {
      const med = (key) => median(samples.map((sample) => sample[key]));
      console.log(
        `| ${route.name} | ${samples.length} | ${fmt(med('fcpMs'))} | ${fmt(med('lcpMs'))} | ${fmt(med('dclMs'))} | ${fmt(med('loadMs'))} | ${fmt(med('ttfbMs'))} | ${fmt(med('cls'), 3)} | ${fmt(med('longTaskCount'), 0)} | ${fmt(med('domNodes'), 0)} | ${fmt((med('transferBytes') || 0) / 1024)} | ${fmt(med('apiResourceCount'), 0)} |`,
      );
    }
    const rendered = results.map(({ route, samples }) => `${route.name}: ${samples[0].heading || 'n/a'}`);
    console.log(`\nRendered markers (first sample): ${rendered.join('; ')}\n`);
  } finally {
    if (cdp) cdp.close();
    if (chromeProc.exitCode === null) {
      chromeProc.kill('SIGKILL');
      await Promise.race([
        new Promise((resolve) => chromeProc.once('exit', resolve)),
        sleep(2000),
      ]);
    }
    await new Promise((resolve) => server.close(resolve));
    try {
      fs.rmSync(profileDir, { recursive: true, force: true, maxRetries: 5, retryDelay: 100 });
    } catch {
      // Chrome may still be releasing profile files; temporary directory can be cleaned by the OS.
    }
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
