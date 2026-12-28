# Performance Baseline

Date: 2026-12-27

This document records the pre-optimization baseline for the POS platform. It was
produced without changing production behavior, database schemas, API contracts,
prices, VAT, payment calculations, transaction rules, or features. No
optimizations were implemented.

All measurements below were actually executed against ephemeral local
infrastructure with synthetic test data. No production data or production
services were used.

## 1. Reviewed workflows and expected behavior

| Area | Expected behavior reviewed |
|---|---|
| Menu loading | Public restaurant and menu endpoints return the active menu with categories, products, prices, VAT rates, stock/enabled flags and opening-hours availability. The staff apps cache menus locally and load drafts/cached menus when offline. |
| Floor status | Floor snapshots expose zones, tables, table sessions, order state and pending service information; opening/closing a session updates table occupancy without affecting orders belonging to other tables. |
| Order submission | Dine-in orders attach to the table session/bill, increment round numbers, are idempotent by `submission_id`, preserve item notes/modifiers and snapshot prices. Public takeaway orders use `submission_id` idempotency so an offline replay cannot create a duplicate. |
| Billing | Bills aggregate rounds and items; discounts recalculate totals and VAT; item splits/merges preserve order and line ownership; receipts reflect totals, VAT breakdown and payments. |
| Payments | Payments are idempotent by key, support split allocations, require an open cash shift for cash, reject overpayment, and a fully paid bill marks the bill paid and closes its table session. |
| Reservations | Availability reflects tables, duration, buffer and existing reservations; public creation returns a capability token (never exposed in staff lists); seat/complete/cancel transitions are idempotent where specified. |
| KDS | Station snapshots (`kitchen`, `bar`) show active tickets/items; acknowledge → start → ready → complete transitions and hold/release work without changing billing amounts. |
| Printing | Accepted kitchen/bar tickets enqueue print jobs; workers atomically claim a pending job, receive ESC/POS bytes and printer metadata, and report `printed`, `failed` or `needs_review`; reprints are idempotent. |
| Offline recovery | Flutter `PrintWorker` records an attempt before transport I/O, treats uncertain outcomes as `needs_review` instead of blindly reprinting, and resumes jobs from the server queue. React carts/submissions persist to local storage and replay with idempotency keys. |

## 2. Regression tests added and results

All tests currently in the working tree pass.

### Backend (Go)

| File | Coverage |
|---|---|
| `backend/internal/api/availability_test.go` | Available days/time windows, product/menu availability |
| `backend/internal/api/billing_vat_test.go` | VAT-inclusive breakdown, multi-rate totals, discounts, bill total invariants |
| `backend/internal/api/helpers_test.go` | UUID/time helpers, DB error mapping, strict JSON decoding |
| `backend/internal/api/reservations_engine_test.go` | Table assignment, combined tables, buffers/blocks, fixed tables, occupancy boundaries |
| `backend/internal/api/website_schedule_test.go` | Weekly periods, overrides/closures, overnight intervals, booking slots, validation |
| `backend/internal/money/money_test.go` | VAT-included calculations, line totals, formatting |
| `backend/internal/printing/escpos_test.go` | Paper width, CP858 encoding, kitchen/bar tickets, receipts, wrapping |
| `backend/internal/api/workflows_integration_test.go` | End-to-end menu loading, floor/session, order rounds/idempotency, KDS, printing, discounts/VAT, cash/card payments, receipt, public takeaway/offline retry, reservations lifecycle |

Results:

- `env -u POS_TEST_DATABASE_URL go test ./... -count=1` → **45 unit tests passed**
  (`internal/api`, `internal/money`, `internal/printing`); the 3 integration tests
  were skipped because no test database URL was set.
- `scripts/test-integration.sh -v` (ephemeral `postgres:18-alpine`, database
  `pos_test`) → **3 integration tests passed** plus all unit tests:
  - `TestIntegrationDineInOrderBillingKDSPrinting` (0.43s)
  - `TestIntegrationTakeawayPublicOrderAndOfflineRetry` (0.41s)
  - `TestIntegrationReservationsLifecycle` (0.37s)
  - packages: `internal/api` 1.451s, `internal/money` 0.155s, `internal/printing` 0.156s.

### Flutter (`apps/packages/pos_core`)

Added `flutter_test` as a dev dependency and 7 test files:

| File | Coverage |
|---|---|
| `test/api_config_test.dart` | URL normalization/validation, defaults, environment overrides, health/WebSocket URI |
| `test/json_utils_test.dart` | JSON type coercion, money formatting/parsing, short IDs |
| `test/pos_api_test.dart` | Health/status mapping, auth header, GET/POST bodies, error-problem priority, timeout/network mapping |
| `test/connection_monitor_test.dart` | Online/degraded/offline transitions, polling start/stop/dispose |
| `test/app_database_test.dart` | Drift menu cache, draft persistence/order/clear, preferences |
| `test/print_worker_test.dart` | Claim → attempt draft → transport → complete, offline failure, `needs_review`, retry, completion error recovery, drain/idle |
| `test/waiter_models_test.dart` | Basket totals/modifiers, table filtering/labels, stations, quick notes, elapsed formatting |

Command: `cd apps/packages/pos_core && flutter test --reporter expanded`

Result: **63 tests passed**.

### React (`web/brasa-de-miraflores` and `web/brasa-quente`)

Identical test suites added under `tests/` in both sites:

| File | Coverage |
|---|---|
| `tests/api.test.ts` | Public restaurant/menu/order/QR/reservation endpoints, bodies, error mapping, URL helpers |
| `tests/cart.test.ts` | Cart totals, item keys, merge/upsert, quantity/notes limits, persistence/error tolerance |
| `tests/submission.test.ts` | Cart fingerprints, UUID generation, idempotency key reuse/scope, storage failure recovery |
| `tests/qrCart.test.ts` | QR cart/guest-name localStorage isolation, malformed data, unavailable storage |
| `tests/format.test.ts` | Money/date/time/timezone formatting, `addDays` boundaries |
| `tests/hours.test.ts` | Weekly schedule resolution, overrides/closures, open states, service pauses, special dates |

Commands:

- `cd web/brasa-de-miraflores && npm test` → **76 tests passed**
- `cd web/brasa-quente && npm test` → **76 tests passed**

Both sites also pass `npm run build` (`tsc -b && vite build`).

## 3. Baseline environment and methodology

### Environment

- Machine: Apple M5 Pro (15 cores, 24 GB RAM), macOS 27.3.1 (Darwin arm64)
- Go 1.27.5; PostgreSQL 18.7 (`postgres:18-alpine` in Docker); Flutter 3.50.4;
  Dart 3.14.4; Node v26.15.1; npm 11.21.3; Python 3.14.7
- Browser: Google Chrome 159.0.8154.113 (headless via CDP)

### API and database method (`scripts/perf-baseline.sh`)

- Compiled the real backend binary (`go build ./cmd/api`) and ran it against a
  disposable Docker PostgreSQL 18 container with `pg_stat_statements` enabled,
  database `pos_baseline_test` (name ends in `_test`; localhost only).
- Seeded through public/API endpoints: one organization/restaurant, 5 tables,
  kitchen printer, 20 takeaway products, 2 dine-in products, open session with
  two rounds, public takeaway orders, KDS tickets, 26 pending reprint jobs, open
  shift. All credentials/emails are test-only.
- Measured over loopback HTTP with a persistent Python `http.client` connection:
  10 warm-up calls per read endpoint, 100 samples for reads; 25 samples for
  order/takeaway/replay writes; 15 for payments/reservations; 20 for print
  claim/complete; 10/5 warm-ups for writes. Latency is wall time from request
  start to full response body read.
- Database counts: called `pg_stat_statements_reset()` (via `docker exec psql`
  outside the timed request), executed one operation, then summed `calls`,
  `rows` and `total_exec_time` for the database, excluding
  `pg_stat_statements` queries themselves. Counts include every SQL statement
  executed during handling the request; `total_exec_time` is database execution
  time and excludes network round trips and application/JSON processing.
- This is a single-client, single-process, warm-cache, loopback baseline. It does
  not measure concurrency, lock contention, production network latency or
  production data volumes.

### Frontend method (`scripts/perf-frontend.sh`)

- Ran fresh production builds for both sites, then served each `dist/` through a
  loopback static server that proxies `/api/*` to a separately seeded ephemeral
  backend (restaurant named to match the site).
- Opened the built site in headless Chrome 159 at 1365×900, desktop emulation,
  network cache disabled (`Network.setCacheDisabled(true)`), no CPU/network
  throttling, uncompressed static files over loopback, and measured navigation
  timing, paint, LCP, CLS, long tasks, DOM nodes, transfer bytes and API request
  counts. Routes: `/`, takeaway menu (20 products), dine-in menu (2 products).
  Each route had 1 warm-up navigation + 5 measured navigations; values below are
  medians.
- Bundle sizes are read from the build output; gzip is zlib level 6.

## 4. Measured results

### 4.1 API response times — reads (loopback HTTP)

| Endpoint | N | min ms | p50 ms | p95 ms | p99 ms | max ms | mean ms | mean bytes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| health | 100 | 0.215 | 0.275 | 0.343 | 0.367 | 0.392 | 0.278 | 84 |
| public restaurants | 100 | 2.442 | 2.682 | 3.405 | 6.006 | 6.556 | 2.837 | 4343 |
| public takeaway menu (20 products) | 100 | 4.617 | 4.974 | 5.207 | 5.262 | 5.326 | 4.957 | 8604 |
| public dine-in menu (2 products) | 100 | 1.289 | 1.419 | 1.770 | 2.557 | 3.104 | 1.492 | 1218 |
| staff floor status | 100 | 2.201 | 2.457 | 2.757 | 2.955 | 2.980 | 2.474 | 3734 |
| KDS kitchen snapshot | 100 | 2.295 | 2.533 | 2.955 | 3.069 | 3.491 | 2.584 | 3950 |
| KDS bar snapshot | 100 | 2.357 | 2.523 | 2.898 | 3.066 | 4.879 | 2.605 | 2673 |
| session detail | 100 | 3.931 | 4.225 | 4.565 | 5.030 | 5.284 | 4.249 | 5013 |
| bill detail | 100 | 1.806 | 1.991 | 2.385 | 2.590 | 2.604 | 2.046 | 2028 |
| bill receipt | 100 | 2.421 | 2.616 | 5.065 | 7.159 | 7.194 | 2.936 | 1083 |
| print job list (pending) | 100 | 0.928 | 1.035 | 1.418 | 1.952 | 2.352 | 1.106 | 16916 |
| customer orders received | 100 | 1.368 | 1.474 | 1.794 | 2.035 | 2.041 | 1.526 | 1280 |
| reservation availability | 100 | 1.686 | 1.839 | 2.184 | 2.648 | 3.708 | 1.899 | 786 |

### 4.2 API response times — writes and state changes (loopback HTTP)

| Operation | N | min ms | p50 ms | p95 ms | p99 ms | max ms | mean ms | mean bytes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| dine-in order submission | 25 | 7.132 | 8.128 | 8.571 | 10.376 | 10.376 | 8.025 | 1003 |
| public takeaway submission | 25 | 5.667 | 5.989 | 6.330 | 6.408 | 6.408 | 5.977 | 869 |
| takeaway idempotent replay | 25 | 0.768 | 0.919 | 1.223 | 1.272 | 1.272 | 0.946 | 870 |
| card payment (single Água, closes bill) | 15 | 5.289 | 5.558 | 7.322 | 7.322 | 7.322 | 5.730 | 1482 |
| public reservation creation | 15 | 3.540 | 3.859 | 4.270 | 4.270 | 4.270 | 3.888 | 987 |
| print job claim (pending reprint) | 20 | 1.387 | 1.506 | 1.751 | 3.429 | 3.429 | 1.652 | 1422 |
| print job complete (printed) | 20 | 0.940 | 1.056 | 1.363 | 1.892 | 1.892 | 1.120 | 628 |

### 4.3 Database query counts per operation (`pg_stat_statements`)

| Operation | SQL calls | rows | sum DB exec ms |
|---|---:|---:|---:|
| health | 0 | 0 | 0.000 |
| public restaurants | 13 | 57 | 0.137 |
| public takeaway menu (20 products) | 25 | 25 | 0.297 |
| public dine-in menu (2 products) | 7 | 6 | 0.128 |
| staff floor status | 12 | 15 | 0.231 |
| KDS kitchen snapshot | 12 | 10 | 0.267 |
| KDS bar snapshot | 12 | 10 | 0.274 |
| session detail | 21 | 18 | 0.279 |
| bill detail | 10 | 8 | 0.152 |
| bill receipt | 13 | 13 | 0.194 |
| print job list (pending) | 4 | 30 | 0.125 |
| customer orders received | 7 | 5 | 0.176 |
| reservation availability | 9 | 20 | 0.140 |
| dine-in order submission | 45 | 72 | 0.643 |
| public takeaway submission | 32 | 46 | 0.447 |
| takeaway idempotent replay | 4 | 3 | 0.091 |
| card payment (closes bill) | 32 | 24 | 0.469 |
| public reservation creation | 22 | 33 | 0.386 |
| print job claim | 6 | 5 | 0.170 |
| print job complete | 4 | 4 | 0.157 |
| print job claim (idle, no job) | 5 | 3 | 0.114 |

### 4.4 Frontend bundle sizes

| Site | Asset group | Files | Raw KB | Gzip KB |
|---|---|---:|---:|---:|
| brasa-de-miraflores | JavaScript | 1 | 403.0 | 118.0 |
| brasa-de-miraflores | CSS | 1 | 53.4 | 10.1 |
| brasa-de-miraflores | HTML | 1 | 0.6 | 0.3 |
| brasa-de-miraflores | Images | 3 | 163.6 | 163.1 |
| brasa-de-miraflores | **Total** | 6 | 620.5 | 291.6 |
| brasa-quente | JavaScript | 1 | 401.8 | 117.5 |
| brasa-quente | CSS | 1 | 53.4 | 10.1 |
| brasa-quente | HTML | 1 | 0.5 | 0.3 |
| brasa-quente | Images | 2 | 558.9 | 557.9 |
| brasa-quente | **Total** | 5 | 1014.6 | 685.9 |

### 4.5 Frontend rendering (headless Chrome, cold cache, loopback)

| Site / Route | Runs | FCP ms | LCP ms | DCL ms | Load ms | TTFB ms | CLS | Long tasks | DOM nodes | Transfer KB | API requests |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| brasa-de-miraflores / Home | 5 | 60.0 | 100.0 | 23.6 | 23.7 | 1.5 | 0.310 | 0 | 351 | 626.8 | 1 |
| brasa-de-miraflores / Takeaway menu (20 products) | 5 | 60.0 | 60.0 | 22.0 | 22.1 | 1.3 | 0.507 | 0 | 317 | 482.0 | 2 |
| brasa-de-miraflores / Dine-in menu (2 products) | 5 | 56.0 | 56.0 | 21.5 | 21.6 | 1.3 | 0.225 | 0 | 131 | 474.8 | 2 |
| brasa-quente / Home | 5 | 56.0 | 104.0 | 22.0 | 22.1 | 1.4 | 0.310 | 0 | 331 | 1020.6 | 1 |
| brasa-quente / Takeaway menu (20 products) | 5 | 52.0 | 88.0 | 21.0 | 21.1 | 1.3 | 0.507 | 0 | 317 | 487.4 | 2 |
| brasa-quente / Dine-in menu (2 products) | 5 | 52.0 | 52.0 | 20.1 | 20.3 | 1.2 | 0.225 | 0 | 131 | 480.2 | 2 |

Notes:
- `Load` is the document load event; FCP/LCP include the client-side React render
  after the API fetches, which is why they occur later than the load event.
- Rendered content markers were confirmed in Chrome: Home shows the restaurant
  name; takeaway/dine-in menus show `Menu takeaway` / `Menu de sala`.
- Transfer bytes are uncompressed loopback bytes; production Caddy applies
  zstd/gzip and cache headers. The CLS values are measured layout-shift sums from
  the in-page observer, not a visual inspection.

## 5. Largest measured bottlenecks (from these results only)

1. **Dine-in order submission is the heaviest measured workflow:** p50 8.13 ms
   (mean 8.03 ms) and **45 SQL calls** per single-item request. Public takeaway
   submission (p50 5.99 ms, 32 SQL calls) and card payment (p50 5.56 ms, 32 SQL
   calls) are next. `total_exec_time` for those operations is only 0.47–0.64 ms,
   so the elapsed latency is dominated by work/round trips outside sum SQL
   execution time; the high number of SQL calls is the clearest DB-side hotspot
   to profile first.
2. **Read-path query fan-out:** public takeaway menu (20 products) is the slowest
   read at p50 4.97 ms with 25 SQL calls and ~8.6 KB mean response; session detail
   is p50 4.23 ms with 21 SQL calls; public restaurants makes 13 SQL calls for
   p50 2.68 ms. Health takes 0.275 ms with 0 SQL calls, giving a rough loopback
   HTTP/application floor.
3. **State-change/read sizes:** print job list is fast (p50 1.04 ms, 4 SQL calls)
   but mean response was ~16.9 KB with 26 pending jobs; response bytes grow with
   jobs. Reservation availability (p50 1.84 ms, 9 SQL calls) and reservation
   creation (p50 3.86 ms, 22 SQL calls) are moderate among writes.
4. **Frontend payload:** the production build ships one ~403 KB raw JavaScript
   chunk (~118 KB gzip) and ~53 KB raw CSS (~10 KB gzip). `brasa-quente` Home
   transfers ~1021 KB vs ~627 KB for `brasa-de-miraflores` because its two image
   assets total 558.9 KB raw (gzip barely reduces them); menu pages transfer
   ~475–487 KB. Images dominate uncompressed transfer on `brasa-quente` Home.
5. **Layout stability:** cold-cache CLS medians are 0.310 on Home and 0.507 on the
   takeaway menu on both sites. Long tasks (>50 ms) were 0 in all measured runs.
   This is a measured rendering quality signal to investigate later; the data
   here does not identify which component causes the shift.

## 6. Measurements that require a running environment or real hardware

The following cannot be measured reliably by the local unit tests or the
ephemeral harness and still need a running environment or real hardware:

- **Physical printers and print transport:** actual LAN (TCP 9100), USB, CUPS
  and Bluetooth printer throughput, timeout/buffer behavior, paper cutter/drawer
  commands, and end-to-end `PrintWorker` execution on real printer hardware.
  The baseline measures only API claim/complete and payload generation; the
  Flutter worker transport is tested with a mocked HTTP client.
- **Flutter rendering and device performance:** frame build/raster times, jank,
  startup time, memory consumption and touch latency for `pos_staff` and
  `pos_admin` on Android, iOS, macOS, Windows and Linux. Measure with profile
  builds on real devices/emulators (DevTools performance overlay); this baseline
  has no Flutter frame timings because no device/render target was attached.
- **Real network conditions:** TLS termination, Tailscale Funnel, production
  Caddy compression/caching, WAN latency/loss, and concurrent client load.
  The API baseline is single-client loopback HTTP.
- **Real browser/device rendering:** Safari/Firefox, mobile viewports, CPU/network
  throttling, high-DPI/GPU rendering and real product/gallery photos. The React
  baseline used headless desktop Chrome over loopback with empty gallery/product
  image folders and placeholder pictures.
- **Real offline transitions and recovery:** airplane-mode/Wi-Fi loss on devices,
  long offline periods, duplicate submission races, OS background suspension of
  print workers, and drift SQLite file I/O on device storage (tests use an
  in-memory database).
- **Concurrency and data volume:** multiple waiters/KDS stations/print workers,
  table/order lock contention, WebSocket fan-out, large menus/orders/reservations
  and long-running print queues. The fixture had 1 restaurant, 5 tables, 20
  takeaway products and 26 pending print jobs.
- **Production database characteristics:** production Postgres hardware/settings,
  shared buffers, cache hit ratio, autovacuum and real query plans. Baseline used
  a warm, disposable Docker Postgres 18 Alpine database.
- **Admin/reporting and external integrations:** exports/imports, image
  processing, reports and payment-terminal/MB Way integrations require running
  external services and representative data.

## 7. What remains untested

- No Flutter widget/UI tests or integration tests exist for `pos_staff` or
  `pos_admin` screens; only the shared `pos_core` package has tests. Flutter
  screen behavior (table management, cart UI, printing settings, admin screens)
  is therefore not covered by automated tests here.
- React tests cover library logic, not page components; cart, checkout,
  reservation, QR order, tracking and reservation-status pages are not covered
  by component tests. The browser baseline only loads Home, takeaway menu and
  dine-in menu.
- Backend regression tests cover the critical order/billing/KDS/printing/
  takeaway/reservation workflow, but not every admin CRUD, reporting, export/
  import, image-processing, authentication/session and WebSocket path.
- No load/soak testing, concurrency testing, or real printer/device end-to-end
  testing was performed.
- The fixture uses test-only credentials and synthetic data; no production data
  was read or modified.

## 8. Reproducing the baseline

```sh
# API latency + pg_stat_statements query counts (ephemeral Docker Postgres 18)
scripts/perf-baseline.sh

# Production builds + headless Chrome rendering (needs Chrome and npm deps)
scripts/perf-frontend.sh

# Regression suites
cd backend && env -u POS_TEST_DATABASE_URL go test ./... -count=1
cd .. && scripts/test-integration.sh -v
cd apps/packages/pos_core && flutter test --reporter expanded
cd ../../../web/brasa-de-miraflores && npm test
cd ../brasa-quente && npm test
```

No optimizations have been applied; this document is the stopping point for
the baseline step.
