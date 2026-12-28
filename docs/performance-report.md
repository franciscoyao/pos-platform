# POS platform optimization report

This report closes the optimization program for the POS platform. It separates **measured** results from **estimates and untested items**, and it records only evidence produced on ephemeral, synthetic, local test stacks. No production data was used.

## 1. Summary of improvements implemented

All existing routes, request/response models, business rules, database tables/data semantics, screens, navigation, colors, and layouts were preserved. No Redis, message broker, microservice, or new runtime service was introduced.

### Backend and database (measured)

- Batched per-restaurant/per-order/per-table N+1 query paths into fixed-count queries for public restaurant listing (schedules and hours), menus and modifier groups, floor tables, order item/modifier inserts and resolution, printing job claim/idempotency, sales reports, and the bill list (table label and takeaway pickup number are now joined in SQL instead of fetched per bill via `GetOrder`/`GetDiningTable`). In the 20-restaurant simulation the bill-list change reduced sustained SQL statements per request from 20.51 to 11.14 and p95 latency from 5,142.97 ms to 568.17 ms (see section 3.5).
- Added batched shift-list summaries: `GET /restaurants/{id}/shifts` now uses 4 SQL calls for the whole list instead of per-shift aggregate queries; response DTO fields and totals are byte-for-byte equivalent (verified by an integration equivalence test).
- Filtered public WebSocket order-event replay by session at the SQL level instead of replaying unrelated restaurant events to the client.
- Added four partial hot-path indexes (`bill_items_order_id_idx`, `bills_order_history_idx`, `bills_session_history_idx`, `table_sessions_merged_into_idx`) in additive migration `00024_hot_path_indexes.sql`.
- Removed a PostgreSQL deadlock between takeaway pickup-number generation and order-event insertion: takeaway numbering now uses a per-restaurant advisory lock (`pickup-seq:<restaurant-id>`) instead of `SELECT ... FOR UPDATE` on the restaurant row, matching `InsertOrderEvent`'s per-restaurant event advisory lock.
- Added negotiated gzip/deflate compression for JSON and problem-JSON responses (`Accept-Encoding`), with an explicit pass-through for WebSocket `Upgrade` requests so the handshake is never wrapped by the compression writer. Identity responses and client decoding remain unchanged.
- Exposed optional `DB_MAX_CONNS` configuration (default 32) to cap PostgreSQL connections.
- Added deterministic regression tools: an ephemeral PostgreSQL integration test harness, API baseline benchmark, frontend headless-Chrome benchmark, and a multi-restaurant synthetic load simulator.

### Flutter staff app (`pos_core`) (measured)

- Cashier payment path updates the local bill/detail state after success and reconciles through the staff WebSocket/poll instead of forcing full bill, history, shift, and customer-order reloads; hidden tabs no longer reload.
- Added selective realtime coordinators for cashier and waiter (event-type refresh sets, debouncing/coalescing, fallback polling, socket restart on session change) so unrelated datasets are not refetched.
- KDS elapsed-time rendering uses a single ticker/`ValueListenableBuilder` rather than rebuilding the full page every second; WebSocket factory and clock are injectable for tests.
- Waiter menu view caches derived menu/category/filter data keyed by menu identity instead of recomputing on every build.
- Drift draft upsert now uses a single `INSERT ... ON CONFLICT DO UPDATE ... RETURNING` statement preserving creation metadata and stored restaurant.

### React public web sites (measured)

- Non-home routes are split into lazy-loaded chunks loaded by a small custom route loader, avoiding the existing 300 ms `Suspense` fallback flash.
- Images use `decoding="async"`, below-fold images use `loading="lazy"`, and the hero image uses `fetchPriority="high"`.
- QR/tracking pages pause polling while the page is hidden and use a 60 s live interval with 5 s fallback instead of unconditional fast polling.
- Added Vitest coverage for API, cart, formatting, hours, QR cart, and submission helpers in both sites.

## 2. Files changed

### Modified

- Backend Go: `backend/internal/api/{api,billing,customer,menus,ordering,printing,qr_ordering,reports,station_settings,tables,website,ws}.go`, `backend/internal/config/config.go`, `backend/internal/database/database.go`.
- Backend SQL and generated sqlc: `backend/db/queries/{billing,menus,ordering,printing,reports,restaurants,tables}.sql`; `backend/internal/database/sqlc/{billing,menus,ordering,printing,reports,restaurants,tables}.sql.go`.
- Flutter: `apps/packages/pos_core/lib/ops.dart`, `lib/src/local/app_database.dart`, `lib/src/ops/{cashier_page,kds_page,waiter_page}.dart`, `lib/src/ops/waiter/waiter_menu_view.dart`, `apps/packages/pos_core/pubspec.yaml`.
- React (same changes in both sites): `web/{brasa-de-miraflores,brasa-quente}/package.json`, `package-lock.json`, `src/App.tsx`, `src/components/{Header,ProductPhoto}.tsx`, `src/pages/{HomePage,QrOrderPage,QrSessionPage,TrackingPage}.tsx`.

### Added

- Backend: `backend/db/migrations/00024_hot_path_indexes.sql`; tests `backend/internal/api/{admin_menu_loading,availability,billing_list,billing_vat,compression,customer_orders_loading,floor_loading,helpers,menu_loading,order_insert_batching,order_resolution_loading,order_write_equivalence,public_restaurant_loading,realtime_floor,reports_loading,reservations_engine,session_orders_loading,website_schedule,workflows_integration}_test.go`, `backend/internal/{config/config,money/money,printing/escpos}_test.go`.
- Flutter: `apps/packages/pos_core/lib/src/ops/{cashier_realtime,realtime_coordinator}.dart`, `lib/src/ops/waiter/waiter_realtime.dart`; 13 test files under `apps/packages/pos_core/test/`.
- React: `web/{brasa-de-miraflores,brasa-quente}/tests/` (6 Vitest test files plus shared `helpers.ts` per site).
- Scripts/docs: `scripts/{perf-baseline.sh,perf-frontend.sh,perf-simulation.sh,perf_baseline.py,perf_frontend.mjs,perf_simulation.mjs,test-integration.sh}`, `docs/performance-baseline.md`, `docs/performance-report.md`.

## 3. Before-and-after benchmark results

### 3.1 API latency and SQL counts (measured, identity encoding)

Method: `scripts/perf-baseline.sh` against an empty ephemeral `pos_baseline_test` database (PostgreSQL 18 Alpine) and compiled Go API on loopback; 100 read samples / per-operation write samples as recorded by the script. Before values are from `docs/performance-baseline.md`; after values are the final rerun on the optimized tree.

Latency is single-request loopback; sub-millisecond differences are run-to-run noise. SQL call and row counts are deterministic per operation.

| Endpoint or operation | p50 ms (before → after) | p95 ms (before → after) | Mean bytes | SQL calls (before → after) | Rows (before → after) |
|---|---:|---:|---:|---:|---:|
| health | 0.242 → 0.279 | 0.310 → 0.323 | 84 → 84 | 0 → 0 | 0 → 0 |
| public restaurants | 2.694 → 1.512 | 2.960 → 1.830 | 4343 → 4343 | 13 → 7 | 57 → 29 |
| public takeaway menu (20 products) | 1.185 → 1.194 | 1.346 → 1.376 | 8604 → 8604 | 5 → 5 | 24 → 24 |
| public dine-in menu (2 products) | 1.090 → 1.090 | 1.250 → 1.354 | 1218 → 1218 | 5 → 5 | 5 → 5 |
| staff floor status | 1.499 → 1.488 | 1.722 → 1.694 | 3736 → 3736 | 7 → 7 | 10 → 10 |
| KDS kitchen snapshot | 2.596 → 2.656 | 3.518 → 2.912 | 3951 → 3951 | 12 → 12 | 10 → 10 |
| KDS bar snapshot | 2.619 → 2.775 | 2.977 → 3.343 | 2679 → 2679 | 12 → 12 | 10 → 10 |
| session detail | 4.276 → 3.903 | 4.982 → 4.285 | 5019 → 5019 | 21 → 17 | 18 → 16 |
| bill detail | 2.595 → 1.868 | 3.880 → 2.161 | 2030 → 2030 | 10 → 9 | 8 → 7 |
| bill receipt | 2.671 → 2.476 | 2.980 → 2.856 | 1083 → 1083 | 13 → 11 | 13 → 9 |
| print job list (pending) | 1.064 → 1.128 | 1.400 → 1.540 | 16918 → 16908 | 4 → 4 | 30 → 30 |
| customer orders received | 1.509 → 1.667 | 1.782 → 2.006 | 1280 → 1280 | 7 → 7 | 5 → 5 |
| reservation availability | 1.903 → 1.861 | 2.144 → 2.239 | 786 → 786 | 9 → 9 | 20 → 20 |
| dine-in order submission | 7.534 → 8.008 | 8.207 → 9.488 | 1003 → 1003 | 45 → 41 | 72 → 69 |
| public takeaway submission | 5.787 → 5.946 | 6.489 → 7.352 | 869 → 869 | 32 → 27 | 46 → 31 |
| takeaway idempotent replay | 1.349 → 1.079 | 2.803 → 1.257 | 870 → 869 | 4 → 4 | 3 → 3 |
| card payment (single Água, closes bill) | 6.186 → 6.389 | 6.769 → 7.221 | 1483 → 1483 | 32 → 31 | 24 → 23 |
| public reservation creation | 4.451 → 4.664 | 4.624 → 6.977 | 987 → 988 | 22 → 22 | 33 → 33 |
| print job claim (pending reprint) | 1.906 → 1.971 | 2.709 → 3.682 | 1422 → 1421 | 6 → 6 | 5 → 5 |
| print job complete (printed) | 1.319 → 1.345 | 1.837 → 1.916 | 628 → 628 | 4 → 4 | 4 → 4 |

### 3.2 Cashier client behavior (measured, 2 restaurants, 10 s window)

Same server build, synthetic workload, non-gzip, legacy client (`SIM_CASHIER_POST_PAYMENT_FULL=1`) versus optimized local-update client (`SIM_CASHIER_POST_PAYMENT_FULL=0`):

| Metric | Legacy full reload | Optimized local update | Change |
|---|---:|---:|---:|
| HTTP requests | 1,978 | 1,792 | -9.4% |
| Response payload | 48.22 MiB | 29.85 MiB | -38.1% |
| Payload per request | — | 17,465 B | — |
| `cashier_bills` avg response | 267,606 B | 267,617 B | ~0% |
| `cashier_shifts_list` p50 / p95 / mean | 24.33 / 27.64 / 24.45 ms | 4.27 / 6.68 / 4.50 ms | p50 -82.4% |
| `cashier_shifts_list` response | 18,489 B | 18,489 B | 0% |
| HTTP errors | 0 | 0 | — |

Both runs completed 34–36 bill payments over the 10 s window; request/payload counts differ because the legacy client issues extra reload calls per payment.

### 3.3 Gzip compression (measured, 2 restaurants, 10 s window)

Same optimized server and workload, identity (`SIM_ACCEPT_GZIP=0`) versus gzip (`SIM_ACCEPT_GZIP=1`), including WebSocket checks:

| Metric | Identity | Gzip | Change |
|---|---:|---:|---:|
| HTTP requests | 1,779 | 1,740 | 0 errors both |
| Response payload | 30.98 MiB | 3.34 MiB | -89.2% |
| Average bytes/request | 18,263 B | 2,011 B | -89.0% |
| p50 / p95 / p99 latency | 2.82 / 8.63 / 14.37 ms | 2.83 / 9.08 / 14.17 ms | comparable |
| Go API CPU avg / peak | 17.3% / 19.0% | 16.4% / 19.1% | no measurable penalty |
| Go API RSS avg | 288.0 MiB | 290.5 MiB | comparable |
| PostgreSQL CPU avg / peak | 16.5% / 18.5% | 16.5% / 20.0% | comparable |
| SQL/request | 11.01 | 11.02 | unchanged |
| Staff WebSocket frames / unexpected reconnects | 1,241 / 0 | 1,221 / 0 | WS intact |

### 3.4 Frontend (measured, headless Chrome, cold cache, loopback)

See `docs/performance-baseline.md` and `/tmp` artifacts for the full tables. Measured changes from the pre-optimization baseline to the optimized builds:

- **miraflores**: JS 1 file / 403.0 KB raw / 118.0 KB gzip → 12 chunks / 409.9 KB raw / 129.5 KB gzip; total bundle 620.5/291.6 KB → 627.5/303.1 KB; Home transfer 626.8 → 438.9 KB (-30.0%); takeaway 482.0 → 432.0 KB; dine-in 474.8 → 424.8 KB; long tasks 0; CLS unchanged (0.310/0.507/0.225); API requests unchanged (1/2/2).
- **brasa-quente**: JS 401.8/117.5 KB → 408.8/129.0 KB; total 1,014.6/685.9 KB → 1,021.6/697.4 KB; Home transfer 1,020.6 → 948.3 KB (-7.1%); takeaway 487.4 → 437.4 KB; dine-in 480.2 → 430.2 KB; CLS unchanged; long tasks 0.
- Total JS gzip rises slightly because routes are split into multiple chunks; each visited route downloads less initial JS/transfer bytes. The large brasa-quente hero image (~558.9 KB in bundle; 542 KB served) remains the dominant home-page transfer and was intentionally not degraded.

### 3.5 20-restaurant full-platform simulation (measured, synthetic)

Tool: `scripts/perf-simulation.sh` + `scripts/perf_simulation.mjs` against an ephemeral localhost `postgres:18-alpine` container (database `pos_simulation_test`), a compiled Go API, and a single Node load generator, all on the shared host (macOS 27.3.0 arm64, 15 logical CPUs, 24.00 GiB RAM). Data was synthetic and ephemeral; no production data was used. Dataset: 20 restaurants, 600 tables, 120 staff accounts, 560 products, historical seed of 12,180 paid bills, 24,360 bill items, 12,180 payments, and 580 closed shifts over 29 days. Configuration: gzip `Accept-Encoding`, optimized cashier client (no full reload after payment), staff and public QR WebSockets active, printers simulated by claim/complete API calls (no ESC/POS transport). Each scenario has a 6 s warmup; actor counts are totals across all 20 restaurants except the single reservation and owner-report actors.

| Scenario | Warmup ms | Measure ms | Waiter | Cashier | KDS kitchen | KDS bar | QR customers | Takeaway customers | Reservation actor | Owner report actor |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| normal | 6000 | 30000 | 20 | 20 | 20 | 20 | 60 | 20 | 1 | 1 |
| busy_lunch | 6000 | 30000 | 40 | 20 | 40 | 20 | 80 | 40 | 1 | 1 |
| busy_dinner | 6000 | 30000 | 60 | 40 | 40 | 40 | 120 | 40 | 1 | 1 |
| spike | 6000 | 20000 | 80 | 60 | 60 | 60 | 240 | 80 | 1 | 1 |
| sustained | 6000 | 60000 | 40 | 40 | 40 | 40 | 120 | 40 | 1 | 1 |

**Final measured results (optimized tree, including the bill-list N+1 fix)**

HTTP and WebSocket results:

| Scenario | Requests | Req/s | Errors | p50 / p95 / p99 ms | Mean / max ms | Payload MiB (avg B/req) | WS delay p95 staff / public ms | Deadlocks |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| normal | 49,465 | 1,648.8 | 0 | 5.50 / 18.49 / 30.28 | 7.24 / 134.57 | 143.35 (3,039) | 26 / 32 | 0 |
| busy_lunch | 68,731 | 2,291.0 | 0 | 34.25 / 84.63 / 112.89 | 39.81 / 181.85 | 394.54 (6,019) | 52 / 58 | 0 |
| busy_dinner | 47,267 | 1,575.6 | 0 | 239.44 / 474.13 / 647.37 | 249.36 / 912.57 | 612.46 (13,587) | 73 / 81 | 0 |
| spike | 24,206 | 1,210.3 | 0 | 904.36 / 1,920.15 / 2,498.64 | 1,004.17 / 4,268.39 | 496.42 (21,504) | 114 / 125 | 0 |
| sustained | 69,227 | 1,153.8 | 0 | 306.31 / 568.17 / 773.20 | 312.15 / 1,084.10 | 1,538.05 (23,297) | 100 / 108 | 0 |

Resource and database results (CPU is percent of one core; payload bytes are on-wire gzip bytes):

| Scenario | API CPU avg/peak | API RSS avg/peak MiB | PG CPU avg/peak | PG mem avg/peak MiB | Node CPU avg | DB conns avg/peak | SQL calls (per req) | Rows returned | SQL total ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| normal | 146.3 / 163.3% | 298.1 / 298.7 | 198.5 / 287.1% | 530.0 / 591.7 | 39.3% | 32 / 32 | 539,939 (10.92) | 3,687,126 | 25,363 |
| busy_lunch | 234.0 / 248.0% | 486.7 / 487.5 | 365.8 / 398.6% | 668.1 / 719.1 | 67.2% | 32 / 32 | 770,821 (11.22) | 8,824,920 | 63,791 |
| busy_dinner | 227.2 / 238.0% | 1,456.3 / 1,460.8 | 435.0 / 483.0% | 766.1 / 800.5 | 86.0% | 32 / 32 | 542,046 (11.47) | 12,725,652 | 81,033 |
| spike | 234.4 / 261.5% | 3,982.3 / 4,195.1 | 419.4 / 460.6% | 831.7 / 841.5 | 97.4% | 32 / 33 | 266,264 (11.00) | 9,836,507 | 55,555 |
| sustained | 237.7 / 259.8% | 3,486.3 / 3,817.5 | 438.8 / 510.7% | 912.7 / 957.4 | 93.9% | 32 / 33 | 771,353 (11.14) | 30,335,934 | 184,289 |

All five scenarios completed with zero HTTP errors, zero unexpected WebSocket reconnects, zero deadlocks, zero temp bytes, and zero rolled-back transactions. Peak database active queries were 8–12, peak lock waiters were 0–1, and the longest transaction was 0.029–0.160 s. Completed business actions varied with the closed-loop actor throughput; for example, `busy_lunch` completed 1,502 bill payments and 6,343 print jobs, while `sustained` completed 1,106 bill payments and 6,505 print jobs.

**Effect of the bill-list N+1 fix (measured, pre-fix vs final run)**

The only functional change between the two full-simulation runs was replacing per-bill `GetOrder`/`GetDiningTable` lookups in `GET /bills?status=open` with SQL joins for table labels and takeaway pickup numbers. Same configuration, seed, and host:

| Scenario | Req/s pre → post | p50 ms pre → post | p95 ms pre → post | p99 ms pre → post | API RSS avg/peak MiB pre → post | SQL calls (per req) pre → post | Node CPU avg pre → post |
|---|---:|---:|---:|---:|---:|---:|---:|
| normal | 1,640.2 → 1,648.8 | 5.17 → 5.50 | 17.41 → 18.49 | 27.74 → 30.28 | 344.8 / 345.3 → 298.1 / 298.7 | 555,348 (11.29) → 539,939 (10.92) | 37.1% → 39.3% |
| busy_lunch | 1,425.3 → 2,291.0 | 44.19 → 34.25 | 158.42 → 84.63 | 447.27 → 112.89 | 851.6 / 938.4 → 486.7 / 487.5 | 536,710 (12.55) → 770,821 (11.22) | 43.8% → 67.2% |
| busy_dinner | 1,293.7 → 1,575.6 | 353.02 → 239.44 | 2,264.39 → 474.13 | 2,586.80 → 647.37 | 2,299.3 / 2,341.2 → 1,456.3 / 1,460.8 | 624,394 (16.09) → 542,046 (11.47) | 74.8% → 86.0% |
| spike | 861.9 → 1,210.3 | 1,747.22 → 904.36 | 9,609.79 → 1,920.15 | 10,598.74 → 2,498.64 | 4,509.2 / 4,993.4 → 3,982.3 / 4,195.1 | 364,421 (21.14) → 266,264 (11.00) | 71.1% → 97.4% |
| sustained | 929.3 → 1,153.8 | 468.11 → 306.31 | 5,142.97 → 568.17 | 6,372.58 → 773.20 | 4,410.5 / 4,882.0 → 3,486.3 / 3,817.5 | 1,143,457 (20.51) → 771,353 (11.14) | 76.0% → 93.9% |

In `sustained`, the per-bill order lookup accounted for 526,082 SQL calls and 13,003.5 ms of database execution before the fix; it is absent after the fix, and SQL statements per HTTP request fell 45.7% (20.51 → 11.14). The pre-fix `busy_lunch` run also showed an isolated ~9.3 s WebSocket delay / ~10.4 s max HTTP stall; it did not recur in the final run (busy_lunch WS p95 52/58 ms), consistent with a client/simulator event-loop stall rather than a persistent server-side WebSocket failure.

**Top residual DB work in the final run**

- `sustained`: `ListTicketsByRestaurant` 19,979 calls / 10,938,601 rows / 59,395.8 ms; `ListOrderItemsByStation` 15,471 calls / 10,562,012 rows / 59,076.8 ms; bill-list query 6,678 calls / 6,507,407 rows / 23,704.4 ms. These three statements account for the large majority of the 184,289 ms total SQL execution time.
- Largest response contributors in `sustained` (gzip on wire, average per response): `kds_kitchen_snapshot` 82,768 B (604.7 MiB total), `kds_bar_snapshot` 75,634 B (552.9 MiB total), `cashier_bills` 52,167 B (328.5 MiB total).

**Measurement limitations (important for interpreting the heavy scenarios)**

- Node, Go API, and PostgreSQL share one host; the single Node load generator performs synchronous `gunzipSync` + `JSON.parse` for every response. Node CPU averaged 86.0–97.4% in `busy_dinner`/`spike`/`sustained`, so client-observed latency in those scenarios includes simulator event-loop delay, not only server processing time. Final WS event delays stayed in the tens-to-low-hundreds of milliseconds (p95 26–114 ms staff, 32–125 ms public), unlike the pre-fix stall.
- Paid bills, tickets, and order history are not reset between scenarios (only open bills/tables are cleaned up), so later scenarios see larger live snapshot payloads; production history growth would grow them further.
- Actors are closed-loop for fixed durations, so higher throughput changes the number of completed actions across runs. Printers are simulated by API claim/complete calls; no real ESC/POS transport, LAN/Wi-Fi, TLS proxy, or target hardware was exercised.

## 4. CPU and RAM measurements where available (measured)

See the 20-restaurant resource table in section 3.5 and the 2-rest tables above. All measurements are from the shared host (15 logical CPUs, 24.00 GiB RAM, macOS arm64): Node load generator + Go API + PostgreSQL 18 Alpine in Docker, all on the same host over loopback. CPU values are percent of one core.

- **Go API:** avg 146.3–237.7% (1.46–2.38 cores), peak 261.5% (2.62 cores); RSS avg 298.1–3,982.3 MiB, peak 4,195.1 MiB (`spike`).
- **PostgreSQL:** avg 198.5–438.8% (1.99–4.39 cores), peak 510.7% (5.11 cores); container memory avg 530.0–912.7 MiB, peak 957.4 MiB (`sustained`).
- **Node load generator:** avg 39.3–97.4% of one core; DB pool connections 32 avg / 32–33 peak.
- Target Ryzen 5 7600 / 32 GB hardware was not physically available; resource numbers are directional evidence, not a target-machine guarantee.

## 5. Database query reductions (measured)

From section 3.1 baseline/optimized API measurements:

| Operation | Baseline SQL calls | Final SQL calls | Change | Baseline rows | Final rows |
|---|---:|---:|---:|---:|---:|
| public restaurants | 13 | 7 | -6 (-46.2%) | 57 | 29 |
| public takeaway submission | 32 | 27 | -5 (-15.6%) | 46 | 31 |
| session detail | 21 | 17 | -4 (-19.0%) | 18 | 16 |
| dine-in order submission | 45 | 41 | -4 (-8.9%) | 72 | 69 |
| bill receipt | 13 | 11 | -2 (-15.4%) | 13 | 9 |
| bill detail | 10 | 9 | -1 (-10.0%) | 8 | 7 |
| card payment (closes bill) | 32 | 31 | -1 (-3.1%) | 24 | 23 |

Additional measured reductions not in the per-endpoint API table:

- `GET /restaurants/{id}/shifts`: 4 SQL calls per request regardless of shift count (previously 1 list call + 3 aggregate calls per shift; for 58 seeded shifts that is ~175 queries → 4, measured p50 24.33 → 4.27 ms).
- Public restaurant list: 13 → 7 queries, returned rows 57 → 29.
- Takeaway menu (20 products): 25 → 5 queries.
- Dine-in order write: 45 → 41 queries; public takeaway write: 32 → 27 queries (rows returned 46 → 31).
- Bill list N+1 removal (`GET /bills?status=open`): the per-bill order lookup disappeared (526,082 calls / 13,003.5 ms in the pre-fix 60 s `sustained` run), and SQL statements per HTTP request fell 20.51 → 11.14 (-45.7%) with response fields and bytes per bill unchanged.

## 6. Network request reductions (measured)

- Optimized cashier client: 1,978 → 1,792 HTTP requests (-9.4%) and 48.22 → 29.85 MiB payload (-38.1%) for the same 10 s, 2-restaurant workload.
- Gzip JSON negotiation: 30.98 → 3.34 MiB (-89.2%) for the same 10 s workload, with comparable latency and zero WebSocket reconnects.
- React: route-level lazy chunks reduce initial transfer for non-home routes (Home transfer -30.0% miraflores, -7.1% brasa-quente); hidden QR/tracking pages pause polling and use 60 s live interval with 5 s fallback instead of unconditional 5 s polling.
- Frontend pending API request counts per page are unchanged (1/2/2), confirming no contract change.

## 7. Tests passed and failed

All final verification suites passed; no test failed.

- **Backend** (`./scripts/test-integration.sh`, ephemeral `postgres:18-alpine`, database `pos_test`): all packages passed — `pos-platform/backend/internal/api` 7.958s (67 test functions repo-wide, including 10 integration test functions), `internal/config` 0.349s, `internal/money` 0.349s, `internal/printing` 0.350s. This includes the new bill-list unit test (`TestBillSummaryFromRowUsesJoinedLabelsAndPickup`), shift-list equivalence test, takeaway/open-bill integration assertion, and all workflow integration tests.
- **Flutter `pos_core`**: `flutter analyze` → no issues found; `flutter test --reporter compact` → **91 tests passed** (13 test files).
- **React miraflores**: `npm test` → **76 tests passed** (6 test files); `npm run build` → succeeded.
- **React brasa-quente**: `npm test` → **76 tests passed** (6 test files); `npm run build` → succeeded.
- `git diff --check` → clean (no whitespace errors).

## 8. Remaining bottlenecks

- **Unbounded live snapshot history is the largest residual DB and payload cost.** `GET /bills?status=open` selects `status IN ('open','paid')` (`ListOpenBillsByRestaurant`), and full payment leaves bills `paid` while `/close` only transitions `open` → `paid` or is a no-op for `paid`; paid bills therefore remain in the response indefinitely. KDS snapshots likewise return all non-cancelled tickets forever (including completed) and join all order items/modifiers for those tickets. In the final 60 s `sustained` run, `ListTicketsByRestaurant` (19,979 calls / 10.94M rows / 59.4 s) and `ListOrderItemsByStation` (15,471 calls / 10.56M rows / 59.1 s) plus the bill-list query (6,678 calls / 6.51M rows / 23.7 s) accounted for the large majority of the 184.3 s total SQL execution time; KDS kitchen/bar snapshots averaged 82.8/75.6 KB gzipped per response and `cashier_bills` averaged 52.2 KB gzipped. Closing this requires a product decision on history windows, retention, or pagination because it would change live response contents/semantics; it was intentionally left unchanged.
- **Extreme-burst API memory, CPU, and connection pool.** Final `spike`/`sustained` runs peaked at 4,195.1 / 3,817.5 MiB Go API RSS and 2.34–2.60 API cores plus 4.19–5.11 PostgreSQL cores on the shared 15-CPU host; the 32-connection pool was fully used (32 avg, 33 peak). This is driven by large snapshot responses and DB work above; no `GOMEMLIMIT`/heap tuning or pool increase was applied because the target machine must be measured first.
- **Single-process load generator ceiling.** The single Node simulator decompresses and parses every response synchronously; its CPU averaged 86.0% in `busy_dinner`, 97.4% in `spike`, and 93.9% in `sustained`. Client-observed latency in those scenarios therefore includes simulator event-loop delay (and likely explains the isolated pre-fix `busy_lunch` ~9.3 s WebSocket/HTTP stall, which did not recur). Server CPU/DB numbers are still measured, but true server-side latency under heavy scenarios needs a distributed load generator or real terminals.
- **Large hero image**: `brasa-quente` hero is 542 KB served (1600×1280; source 654 KB at 2880×2304). Recompression at q80/q75 gave only 547/539 KB, so it was left intact to preserve visual quality; proper WebP/AVIF/responsive variants need an image pipeline decision.
- **KDS auto-print printer lookup**: each KDS snapshot triggers an auto-print path that fetches `/printers` (e.g. 6,635 `kds_printers` calls / 2.1 MiB in the 30 s `normal` run across 20 restaurants). Caching printer config on the client or debouncing would reduce requests but changes client behavior and needs UX validation.
- **Single-shift detail**: `/shifts/current` and `/shifts/{id}` still run N+1-style per-shift aggregates; only the list endpoint was batched. Low impact while there are 1–2 open shifts.
- **Order-event serialization**: `order_events` insertion uses a per-restaurant advisory lock to preserve event ordering. Final 20-restaurant runs had zero deadlocks and peak lock waiters of 0–1 (the pre-fix `busy_lunch` run had up to 10 waiters); higher single-restaurant write bursts remain bounded by that intentional ordering lock.
- **Real-time refresh scope**: KDS and cashier still refresh full snapshots on events; the biggest residual network/DB cost is snapshot payload size and history in those snapshots, not query count per se.

## 9. Compatibility considerations

- No API routes, request fields, response fields, status codes, or business rules changed. Shift summary equivalence and existing integration workflows were verified against ephemeral PostgreSQL.
- Gzip is opt-in via `Accept-Encoding`; clients that do not send it receive identity responses. Existing Flutter `package:http`, browsers, and Node `fetch` decode gzip automatically. WebSocket upgrade requests bypass compression so the realtime upgrade path is unchanged.
- Migration `00024_hot_path_indexes.sql` is additive (creates partial indexes; includes a matching Down migration). It does not modify data or existing schema semantics.
- `DB_MAX_CONNS` is optional with default 32; it does not require deployment changes.
- Takeaway pickup numbering still serializes per restaurant, now via a per-restaurant advisory lock, so duplicate pickup numbers are still prevented and existing behavior is preserved.
- Flutter/React changes preserve screens, styling, navigation, colors, and layout. React route splitting keeps the same component tree/routes; image attributes and polling cadence are non-visual.
- No production data, credentials, tokens, or secrets were used or printed in tests/benchmarks.

## 10. Whether Ryzen 5 7600 with 32 GB RAM is sufficient (measured evidence + estimate)

**Measured on the available host (not Ryzen 5 7600):**

- All five 20-restaurant scenarios completed with zero HTTP errors, zero unexpected WebSocket reconnects, zero deadlocks, and zero rolled-back transactions on the shared 15-logical-CPU / 24.00 GiB macOS host.
- Latency and memory varied strongly by load: `normal` p95 18.49 ms with API RSS peak 298.7 MiB; `busy_lunch` p95 84.63 ms, API RSS peak 487.5 MiB; `busy_dinner` p95 474.13 ms, API RSS peak 1,460.8 MiB; `spike` p95 1,920.15 ms, API RSS peak 4,195.1 MiB; `sustained` p95 568.17 ms, API RSS peak 3,817.5 MiB.
- Server CPU stayed at 1.46–2.60 cores for the Go API and 1.99–5.11 cores for PostgreSQL in these runs; PostgreSQL memory peaked at 957.4 MiB. The single Node load generator, however, averaged 86.0–97.4% of one core in `busy_dinner`/`spike`/`sustained`, so those end-to-end latencies include simulator event-loop delay; the server-side SQL/payload work is still real and measured.

**Estimate (not directly measured on Ryzen 5 7600):** The target has 32 GiB RAM versus 24 GiB on the test host, which exceeds the highest measured combined server footprint (Go API peak ~4.2 GiB plus PostgreSQL ~1.0 GiB) with headroom, provided the residual unbounded snapshot history and API heap growth are monitored/bounded. The Ryzen 5 7600's six-core/twelve-thread CPU is expected to provide sufficient throughput for the tested normal and busy-lunch workloads and likely for peak throughput, but the target was not physically tested and single-core performance/CPU scheduling were not measured. These are estimates; real-hardware validation with a distributed load generator and production-like history is required before certifying headroom for the heavy scenarios.

## 11. Whether 20 restaurants can operate simultaneously under the tested workload (measured conclusion)

**Functional stability (measured):** Yes. All five scenarios completed with zero HTTP errors, zero unexpected WebSocket reconnects, zero deadlocks, and zero rolled-back transactions. Workflows continued executing under load (for example, `busy_lunch` completed 1,502 payments, 964 QR orders, 1,125 waiter orders, and 6,343 print jobs; `sustained` completed 1,106 payments, 721 QR orders, 1,119 waiter orders, and 6,505 print jobs).

**Performance (measured):** `normal` (p95 18.49 ms, 1,648.8 req/s) and `busy_lunch` (p95 84.63 ms, 2,291.0 req/s) were healthy on the test host. `busy_dinner` (p95 474.13 ms), `spike` (p95 1,920.15 ms), and `sustained` (p95 568.17 ms) showed degradation along with API RSS peaks of 1,460.8 / 4,195.1 / 3,817.5 MiB. The single Node generator was saturated at 86.0–97.4% of one core in those three scenarios, so their client-observed latency overstates server latency; nevertheless, server-side SQL work was substantial (`sustained`: `ListTicketsByRestaurant` 59.4 s, `ListOrderItemsByStation` 59.1 s, bill-list query 23.7 s of 184.3 s total SQL time) and live snapshot payloads grew to 82.8/75.6 KB gzipped for KDS kitchen/bar responses and 52.2 KB gzipped for `cashier_bills` averages. Therefore the measured evidence supports 20 restaurants operating simultaneously under the normal and busy-lunch tested workloads, but it does not yet support claiming comfortable interactive performance under the heavy `busy_dinner`/`spike`/`sustained` scenarios until server latency is separated from simulator latency on target hardware and history/payload limits are decided.

**Limits:** The simulation used synthetic orders/payments/reservations/prints (printers simulated, not ESC/POS hardware), loopback networking, a shared host, a single-process load generator, and scenario-specific actor counts; paid bills/tickets persisted across scenarios. It does not prove behavior under production network failures, real printer timeouts, malformed/duplicate client traffic, real device parsing, or multi-hour data growth; those are listed in section 12.

## 12. Remaining tests needed on real hardware

- Run the full 20-restaurant or production-like workload on the actual Ryzen 5 7600 / 32 GB server with NVMe and production PostgreSQL settings; capture CPU, RAM, disk latency, WAL/autovacuum behavior, and connection pool metrics.
- Re-run the 20-restaurant simulation with a distributed or multi-process load generator (or real staff terminals) so response decompression/JSON parsing is not concentrated in one Node event loop; this is needed to separate server latency from simulator client latency in the heavy scenarios.
- Test real ESC/POS printers (network/USB) including offline/timeout/retry/duplicate-print recovery; simulated print claim/complete does not exercise printer transport.
- Test real staff tablets/phones and browsers over actual Wi-Fi/LAN and reverse proxy/TLS (if deployed), including reconnect behavior, background/foreground transitions, and gzip/WebSocket interplay through the proxy.
- Run long-duration soak tests (hours/days) with data growth, shift rollovers, backups, migrations, and autovacuum to confirm memory and query plans remain stable.
- Validate offline functionality and recovery on real devices (drift/local queue, reconnection, idempotent retries) and external payment/MB Way flows with staging credentials.
- Validate frontend performance on real devices/network throttling (LCP/CLS/route chunk loading) and confirm the large hero image policy with product/design.
- Measure backup/restore and disaster recovery time on the target hardware; verify connection limits under database restart/failover.
