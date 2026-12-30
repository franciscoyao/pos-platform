# AI & Data Intelligence Platform — Verified Implementation Specification

This document reconciles the *Complete implementation blueprint for POS Platform* against the **actual checkout** in this repository (`POS Platform v2`), rather than the V1 assumptions referenced in the blueprint.

## 1. Repository Audit Summary (Blueprint vs. Actual Checkout)

| Area | Blueprint Assumption (V1) | Verified Actual Checkout (`pos-platform`) |
| --- | --- | --- |
| Repository state | Public V1 URL showing V2 README | Private **POS Platform v2** checkout (`HEAD` = `565206c`) |
| Go backend | Go + Chi + Huma | Go `1.27.0`, Chi `v5.5.0`, Huma `v2.41.0`, pgx `v5.14.1`, sqlc `v1.31.1`, Goose `v3.30.2` (`backend/go.mod`) |
| Existing migrations | Unspecified | `00001_create_organizations.sql` through `00026_analytics_indexes.sql` (embedded via `backend/db/embed.go`) |
| OpenAPI contract | 128 `/api/v1` paths | **129** `/api/v1` paths, OpenAPI version `0.2.0` (`openapi/openapi.json`, `backend/cmd/openapi/main.go`) |
| Existing report endpoints | `GET /api/v1/reports/sales` | `GET /api/v1/reports/sales` **and** `GET /api/v1/reports/analytics` (`backend/internal/api/reports.go`) |
| Money & VAT conventions | Integer cents, VAT in basis points | `int64` cents and `int32` VAT bps (VAT-inclusive extraction) in `backend/internal/money/money.go` |
| Auth & roles | Bearer tokens, org/restaurant scoped | `authMiddleware` SHA-256 hashed 30-day sessions in `sessions`, `IsOwner` + `restaurant_memberships.role` (`owner`, `manager`, `waiter`, `cashier`, `kitchen`, `bar`, `kiosk`), `argon2id` PINs (`backend/internal/api/auth.go`) |
| Real-time & offline | WebSockets + Drift local cache | Per-restaurant WebSocket hub with persisted `order_events` (`backend/internal/api/ws.go`), Drift `CachedMenus` + `LocalDrafts` (`apps/packages/pos_core/lib/src/local/app_database.dart`) |
| Flutter Admin | `apps/pos_admin` | Flutter `3.50.4` / Dart `3.14.4`, 13 sidebar sections in Portuguese (`apps/pos_admin/lib/src/admin_sections.dart`), `IndexedStack` + `TickerMode` (`admin_shell.dart`), `PosApi` JSON facade (`apps/packages/pos_core/lib/src/api/pos_api.dart`) |
| Generated Dart client | `apps/packages/pos_core/lib/src/generated` | Regenerated via `./scripts/generate.sh` (`sqlc` + `go run ./cmd/openapi`) and `./scripts/generate-dart-client.sh` (Docker `openapitools/openapi-generator-cli:v7.28.0`) |
| Backups & health | Documented backup/restore scripts | `scripts/backup-db.sh`, `scripts/restore-db.sh`, `scripts/healthcheck.sh` exist; backend commit `565206c` removed backend-side backup automation and kept runtime health monitoring |
| Inventory & purchasing | Missing | Confirmed missing — no tables or routes for ingredients, recipes, stock, suppliers, purchases, price history, or AI sync |
| Local AI platform | Missing | Confirmed missing — new standalone `ai-local/` Python package on Admin workstation (never added to central `docker-compose.yml`) |

## 2. Deployment & Security Boundaries

- **Central POS server (old laptop / pilot host):** Runs only existing `db` (PostgreSQL 18), `api` (Go), and `caddy` via `docker-compose.yml`. No OCR, LLMs, training, Python services, Redis, NATS, or Kubernetes.
- **Admin workstation (`ai-local/`):** FastAPI bound strictly to `127.0.0.1:8765`, with optional bearer token auth (`AI_LOCAL_TOKEN`) for both Flutter Admin and the native Admin Control Gateway.
- **Three data-access routes:**
  - **Route A — Go API (`PosSyncClient`):** Primary operational read/write path using existing bearer tokens and `/api/v1/*`.
  - **Route B — Restricted read-only PostgreSQL (`analytics.*` views):** Validated by `ai_local.data_access.sql_guard` allowing only `SELECT`/`WITH` over approved `analytics.*` views, mandatory `restaurant_id` scoping, date-range cap (<= 366 days), row limit, and statement timeout. Never uses DB owner credentials.
  - **Route C — Local encrypted/private storage:** Local files (invoices/receipts/statements metadata), SQLite (metadata, tasks, outbox, formulas, audits, providers), DuckDB + Parquet snapshots (local analytical queries with Polars/Arrow interop).
- **Write rule:** AI reads broadly within authorized restaurant scope; all operational state mutations go through authenticated Go API endpoints with `idempotency_key` enforcement. Never writes directly to PostgreSQL tables.
- **Secrets rule:** External LLM API keys are referenced by keychain/env key IDs (`keyring://...` or `env://...`) stored in the OS credential store or environment — never stored in SQLite, Flutter, OpenAPI, source code, or prompts.
- **Settled-sales rule:** Python analytics mirror `backend/db/queries/reports.sql` exactly: only `bills.status IN ('paid', 'closed')`, timestamp `COALESCE(b.closed_at, b.updated_at, b.created_at)`, VAT-inclusive extraction with `Decimal` / half-away-from-zero rounding to integer cents (`money.VatIncluded`).

## 3. Database Migrations (`backend/db/migrations/`)

| Migration | Purpose |
| --- | --- |
| `00027_inventory_and_purchasing.sql` | Adds canonical `catalog_products`, `ingredients` (base units: `kg`, `g`, `l`, `ml`, `unit`, yield factor bps, par/safety stock, waste allowance bps), `unit_conversions`, `recipes`, **versioned** `recipe_versions` (with `effective_from`/`effective_to` so historical changes never rewrite past consumption), `recipe_items`, `inventory_positions`, immutable `stock_movements` (with `idempotency_key`), `stocktakes` + `stocktake_items`, `suppliers`, `supplier_products` (SKU, pack size, pack unit, specification/fresh-vs-frozen equivalence tags, VAT rate bps, yield override), `purchase_records` + `purchase_items` (integer cents, VAT bps, discount cents, delivery fee cents, `idempotency_key`), `supplier_price_history`, `ai_sync_cursors`, and `ai_sync_outbox` (transactional idempotency log for AI-submitted operations) |
| `00028_analytics_views.sql` | Creates the read-only `analytics` schema and the 9 approved views: `analytics.sales_daily`, `analytics.sales_by_product`, `analytics.sales_by_restaurant`, `analytics.recipe_consumption`, `analytics.stock_movements`, `analytics.waste_history`, `analytics.supplier_price_history`, `analytics.purchase_history`, and `analytics.inventory_position` |

All monetary values use `BIGINT` integer cents; VAT and yield factors use `INTEGER` basis points (`10000` = `100%`); quantities use `NUMERIC(18, 6)` so grams/milliliters/kilograms remain exact without floating-point drift.

## 4. Go API Additions (`backend/internal/api/`)

All new endpoints follow `authMiddleware`, `authorizeRestaurant(ctx, user, restID, ...)`, Huma error helpers (`errUnprocessable`, `errNotFound`, `errConflict`), and `mapDBError`.

| File | Endpoints | Roles |
| --- | --- | --- |
| `backend/internal/api/inventory.go` | `GET/POST /api/v1/restaurants/{restaurantId}/ingredients`, `PUT /api/v1/restaurants/{restaurantId}/ingredients/{ingredientId}`, `GET/POST /api/v1/restaurants/{restaurantId}/unit-conversions`, `GET /api/v1/restaurants/{restaurantId}/inventory`, `GET/POST /api/v1/restaurants/{restaurantId}/stock-movements`, `GET/POST /api/v1/restaurants/{restaurantId}/stocktakes`, `GET /api/v1/restaurants/{restaurantId}/stocktakes/{stocktakeId}`, `POST /api/v1/restaurants/{restaurantId}/stocktakes/{stocktakeId}/apply` | Read: `owner`, `manager`, `kitchen`, `bar`; Write: `owner`, `manager` |
| `backend/internal/api/recipes.go` | `GET/POST /api/v1/restaurants/{restaurantId}/recipes`, `GET/PUT /api/v1/restaurants/{restaurantId}/recipes/{recipeId}`, `GET/POST /api/v1/restaurants/{restaurantId}/recipes/{recipeId}/versions`, `GET /api/v1/restaurants/{restaurantId}/recipes/consumption` | Read: `owner`, `manager`, `kitchen`, `bar`; Write: `owner`, `manager` |
| `backend/internal/api/purchasing.go` | `GET/POST /api/v1/catalog-products`, `GET/POST /api/v1/restaurants/{restaurantId}/suppliers`, `PUT /api/v1/restaurants/{restaurantId}/suppliers/{supplierId}`, `GET/POST /api/v1/restaurants/{restaurantId}/supplier-products`, `PUT /api/v1/restaurants/{restaurantId}/supplier-products/{supplierProductId}`, `GET/POST /api/v1/restaurants/{restaurantId}/purchases`, `GET /api/v1/restaurants/{restaurantId}/price-history`, `POST /api/v1/restaurants/{restaurantId}/price-observations` | Read: `owner`, `manager`; Write: `owner`, `manager` |
| `backend/internal/api/ai_sync.go` | `GET /api/v1/ai-sync/snapshot` (cursor-paginated sales/products/inventory/recipes/suppliers/purchases export scoped by org/restaurant), `POST /api/v1/ai-sync/operations` (idempotent ingestion of approved stock movements, price observations, and purchase drafts), `GET /api/v1/ai-sync/status`, `GET /api/v1/analytics/views`, `GET /api/v1/analytics/views/{viewName}` (parameterized read-only wrapper over approved `analytics.*` views with date range & row cap) | `owner`, `manager` |

SQL queries live in `backend/db/queries/inventory.sql`, `recipes.sql`, `purchasing.sql`, and `ai_sync.sql`, compiled with `sqlc` into `backend/internal/database/sqlc/`.

OpenAPI and Dart client regeneration:
```sh
./scripts/generate.sh
./scripts/generate-dart-client.sh
```

## 5. Local Python AI Platform (`ai-local/`)

Layout matches Section 12 of the blueprint exactly:

```
ai-local/
├── pyproject.toml
├── src/ai_local/
│   ├── main.py                  # FastAPI entrypoint (127.0.0.1:8765)
│   ├── config.py                # Local paths, security flags, env settings
│   ├── storage.py               # SQLite metadata/jobs/outbox/formulas/audit/providers + DuckDB snapshot layer
│   ├── units.py                 # Typed quantities, exact Decimal unit conversions, money (cents + bps)
│   ├── api/                     # FastAPI routers for /local/v1/*
│   ├── orchestration/           # Task & natural-language orchestrator wired to typed tools
│   ├── providers/               # Provider registry, Ollama local runtime, OpenAI-compatible HTTP adapter, keyring resolver, privacy gate, fallback
│   ├── tools/                   # Typed tool registry with JSON schema & permission metadata
│   ├── permissions/             # 4-tier permission levels (read, create, rule_controlled, approval_required)
│   ├── data_access/             # Go API sync client + restricted SQL validator for analytics.* views + DuckDB/Polars helper
│   ├── documents/               # Document store metadata, PaddleOCR optional adapter, invoice arithmetic checker
│   ├── analytics/               # Exact settled-sales reconciliation, cost-variance decomposition (price vs qty), DuckDB analytics
│   ├── product_matching/        # Deterministic canonical matcher (barcode, SKU, spec equivalence, fresh vs frozen guard)
│   ├── price_intelligence/      # Normalized effective cost per usable unit (yield, VAT, discount, delivery fee)
│   ├── forecasting/             # Chronological backtesting, metrics (MAE, RMSE, WAPE, bias, stockout, waste), baselines + LightGBM/CatBoost optional adapters + MLflow optional tracker
│   ├── purchasing/              # Reorder & supplier allocation optimizer (OR-Tools optional + exact fallback MILP/greedy allocator)
│   ├── formula_engine/          # Formula lifecycle, versioning, activation, rollback, snapshot history
│   ├── code_generation/         # Candidate Python formula code generator & diff preview
│   ├── sandbox/                 # Isolated low-privilege subprocess runner with AST import allowlist, resource limits & timeout
│   ├── validation/              # Automated edge-case & independent arithmetic checks
│   ├── excel/                   # openpyxl/XlsxWriter workbook inspection, multi-sheet report builder & xlwings optional desktop adapter
│   ├── application_control/     # Authenticated command queue for native Flutter Admin control + connector registry
│   ├── agents/                  # All 10 specialized agent definitions wired to shared typed tools
│   ├── automation/              # Persistent job queue with idempotency keys, retries, approval gates & APScheduler adapter
│   ├── sync/                    # Cursor pull from Go /api/v1/ai-sync/snapshot + transactional outbox push
│   └── audit/                   # Append-only audit log for every read, tool execution, formula change, and write
├── migrations/                  # Versioned SQLite schema migrations
├── scripts/                     # Run script (`run_local.sh`), macOS launchd / Windows service notes
└── tests/                       # Comprehensive Pytest suite covering units, money, SQL guard, sandbox, formulas, price intelligence, forecasting, purchasing, excel, API, sync, and permissions
```

### FastAPI Endpoints (`/local/v1/*`, bound to `127.0.0.1:8765`)

- `GET /local/v1/health`
- `POST /local/v1/ai/query`, `GET/POST/PUT/DELETE /local/v1/ai/providers`, `GET /local/v1/ai/tools`
- `POST /local/v1/analysis/run`, `GET /local/v1/analysis/results`, `POST /local/v1/analysis/sql`
- `GET/POST /local/v1/formulas`, `POST /local/v1/formulas/create`, `POST /local/v1/formulas/test`, `POST /local/v1/formulas/activate`, `POST /local/v1/formulas/rollback`
- `POST /local/v1/models/train`, `POST /local/v1/models/evaluate`, `GET /local/v1/models/versions`
- `GET/POST /local/v1/automation/tasks`, `POST /local/v1/automation/run`, `POST /local/v1/automation/pause`, `GET /local/v1/automation/approvals`, `POST /local/v1/automation/approvals/{approvalId}/resolve`
- `GET /local/v1/excel/workbooks`, `POST /local/v1/excel/analyse`, `POST /local/v1/excel/create`, `POST /local/v1/excel/validate`
- `POST /local/v1/documents/upload`, `POST /local/v1/documents/extract`, `POST /local/v1/documents/review`, `GET /local/v1/documents`
- `POST /local/v1/purchasing/optimise`, `POST /local/v1/price-intelligence/compare`, `POST /local/v1/shopping-list/preview`, `POST /local/v1/shopping-list/apply`
- `POST /local/v1/sync/pull`, `POST /local/v1/sync/push`, `GET /local/v1/sync/status`
- `GET /local/v1/app-control/commands`, `POST /local/v1/app-control/commands`, `POST /local/v1/app-control/commands/{commandId}/ack`
- `GET /local/v1/audit`

## 6. Flutter Admin Additions (`apps/pos_admin/`)

- New `AdminSection` entries in `apps/pos_admin/lib/src/admin_sections.dart`:
  - `inventory` (`Inventário`) — Ingredients, Recipes & Versions, Stock Movements/Stocktakes, Suppliers & Supplier Products, Purchases & Price History backed by the new Go `/api/v1/*` endpoints.
  - `aiIntelligence` (`IA & Dados`) — New top-level workspace (`apps/pos_admin/lib/features/ai_intelligence/`) reusing `PosColors`, `PosCard`, `PosPageHeader`, `PosStatusBadge`, `PosLoadingIndicator`, `PosEmptyState`, and `PosErrorMessage`.
- Sub-modules under `apps/pos_admin/lib/features/ai_intelligence/`:
  - `local_ai_client.dart` — HTTP client targeting `AI_LOCAL_BASE_URL` (default `http://127.0.0.1:8765`), token-aware, independent of the Go `PosApi`.
  - `admin_control_bridge.dart` — Native Admin Command Gateway implementing `get_current_screen`, `navigate_to`, `select_restaurant`, `set_date_range`, `get_dashboard_data`, `run_python_analysis`, `create_excel_report`, `preview_formula_change`, `preview_shopping_list`, `apply_shopping_list_update` without simulated UI clicks.
  - `overview/` — Service health, sync cursor, outbox count, quick navigation cards.
  - `data_explorer/` — Browse Go API snapshots, approved `analytics.*` views, and local files/tables.
  - `python_analytics/` — Run exact Decimal/DuckDB analytics (sales reconciliation, cost-variance decomposition) and inspect calculation provenance.
  - `ai_analysis/` — Natural-language business query view showing linked numeric findings, formula/data versions, source records, and suggested actions.
  - `formula_studio/` — Create, sandbox-test, chronologically backtest, activate, and roll back versioned formulas.
  - `excel_studio/` — List, analyze, generate multi-sheet comparison reports, and validate workbooks.
  - `price_intelligence/` — Compare normalized supplier prices (effective cost per usable unit, fresh vs. frozen guard, VAT/discount/delivery fees) and run purchasing optimization.
  - `model_studio/` — Train/evaluate forecasting baselines & optional ML models, inspect MAE/RMSE/WAPE/bias/stockout/waste metrics and version registry.
  - `automation_centre/` — Manage specialized agents, persistent tasks, idempotency status, approval queue, and pause/run controls.
  - `provider_settings/` — Configure local Ollama & optional API providers, credential references, privacy classification, context/concurrency/cost limits, fallback chains.
  - `audit/` — Inspect append-only read/tool/formula/write audit logs and permission tiers.

## 7. Phased Acceptance Verification

| Phase | Automated Verification |
| --- | --- |
| Go Schema & API | `gofmt -l .`, `go build ./...`, `go vet ./...`, unit tests (`go test ./...`), and `./scripts/test-integration.sh` against ephemeral PostgreSQL 18 testing migrations `00001`–`00028`, recipe effective-date versioning, stock movements/stocktakes idempotency, supplier price history, AI-sync cursor/outbox, and `analytics.*` views |
| Local Python Platform | `pytest` in `ai-local/` covering exact money/unit math, settled-sales parity with Go, SQL view guard injection prevention, invoice arithmetic verification, fresh-vs-frozen product matching, normalized price ranking, sandbox import/timeout blocking, chronological backtesting & leakage prevention, Excel workbook generation & validation, FastAPI endpoints, permission enforcement, idempotency, and sync cursor/outbox |
| Flutter Admin | `flutter analyze` and `flutter test` across `pos_core` and `pos_admin`, plus `flutter build macos` verification |
