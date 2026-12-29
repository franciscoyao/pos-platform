# Architecture

POS Platform is a multi-restaurant POS system built as a Go API + PostgreSQL 18 behind Caddy, with Flutter Admin and Staff apps sharing `pos_core`. Implemented capabilities include: foundation and shared Flutter core, Admin management, menus/tables/QR, Waiter POS with merge/separate by bill items, Kitchen/Bar KDS, Cashier billing/shifts, local Epson TM-m30II-compatible printing, two independent React customer websites with takeaway ordering/tracking, QR table ordering with shared table sessions and live public updates, table reservations, management reports with CSV/XLSX exports, current live menus with temporary service pauses, configurable station receiving/printing, and a dedicated kiosk terminal with local printer settings and admin PIN controls. Kiosk and waiter devices also support local LAN, Bluetooth and USB printing through native platform channels.

## Runtime overview

```
                    ┌──────────────────────────── Docker Compose ────────────────────────────┐
  Customer browser ─▶│ Caddy (:80 local, :443 with TLS in production)                         │
                    │   ├── /api/*  ──▶ reverse_proxy ──▶ API container (:8080)              │
                    │   ├── /brasa-de-miraflores/* ──▶ ./web/brasa-de-miraflores/dist (SPA) │
                    │   ├── /brasa-quente/*        ──▶ ./web/brasa-quente/dist (SPA)        │
                    │   └── /                       ──▶ redirect to /brasa-de-miraflores/   │
                    │                                                                        │
                    │ API (Go 1.27, static binary, non-root)                                 │
                    │   ├── Chi router + middleware (request ID, real IP, logging, recover)  │
                    │   ├── Huma v2 operations ──▶ OpenAPI 3.1 at /api/openapi.{json,yaml}   │
                    │   ├── Huma docs UI at /api/docs                                        │
                    │   ├── Auth (bearer sessions), role/restaurant authorization            │
                    │   ├── WebSocket /api/v1/ws (staff) + /api/v1/ws/public (session-scoped) │
                    │   ├── goose migrations (embedded) applied at startup                   │
                    │   ├── ESC/POS formatter + print-job queue                              │
                    │   └── pgxpool ──────────▶ PostgreSQL 18 (:5432, internal network)      │
                    │                              └── named volume pgdata (persistent)         │
                    └────────────────────────────────────────────────────────────────────────┘
                                            ▲
                                            │ HTTP + WebSocket + print claim/complete
                          Flutter Admin / Staff devices on the restaurant network
                                            │ raw TCP :9100 (LAN only)
                                            ▼
                                  Epson TM-m30II-compatible printer
```

Only Caddy publishes public ports. The API and PostgreSQL are reachable from the host on `127.0.0.1` for local development. The API server never connects to private printers; station devices on the restaurant LAN claim print jobs and send raw ESC/POS bytes directly to the configured printer (LAN/Wi-Fi TCP or native Bluetooth/USB channel). The kiosk terminal and waiter local receipt printer are the exception to the station queue: they print directly from the device over LAN TCP or Bluetooth/USB through the platform `pos_staff/printer` channel (Android Bluetooth SPP/USB, iOS Bluetooth BLE only, macOS/Linux CUPS queues, Windows print queues and paired Bluetooth COM ports, Linux `/dev/usb/lp*`/BlueZ) (see [printing.md](printing.md)).

## Components

### Caddy (`deploy/Caddyfile`)

Single public entry point: TLS termination, compression, `/api/*` reverse proxy to `api:8080`, and static serving of the two built customer apps under `/brasa-de-miraflores/` (`web/brasa-de-miraflores/dist`) and `/brasa-quente/` (`web/brasa-quente/dist`) with SPA fallback for direct deep links; `/` redirects to Miraflores.

### API (`backend/`)

- **Chi** provides routing and middleware (request ID, real IP, structured access logging, panic recovery).
- **Huma v2** registers typed operations and generates OpenAPI 3.1. Error responses use RFC 9457 problem details.
- **`cmd/api`** loads config → connects to PostgreSQL with retry → applies embedded migrations → starts HTTP/WS server → graceful shutdown.
- **`internal/api`** contains auth/setup (including owner/manager admin PIN verification for the kiosk and `kiosk` role support), restaurants/staff/dashboard, menus/modifiers, tables/zones/QR, ordering/sessions, KDS + WebSocket events, billing/payments/refunds/shifts, printers/print jobs/station settings, public customer ordering/tracking plus staff acceptance/collection (`customer.go`), public QR table ordering/session endpoints (`qr_ordering.go`), table reservations (`reservations.go`), management sales reports (`reports.go`), editable website content/schedules/preview (`website.go`), optimized media processing (`image_processing.go`, `binary.go`) and temporary service pauses (`service_pauses.go`).
- **`internal/database`** owns the pool, migrations and sqlc-generated queries.
- **`internal/money`** uses integer cents and basis-point VAT calculations.
- **`internal/printing`** renders ESC/POS/CP858 byte streams for station tickets, non-fiscal receipts and test pages without hardware; the kiosk customer ticket formatter lives in `apps/pos_staff/lib/src/printing/kiosk_printer.dart`.
- **`internal/qr`** builds table QR payloads and exports.

### PostgreSQL 18 (`db` service)

Plain PostgreSQL with persistent named volume `pgdata`. UUID primary keys use built-in `gen_random_uuid()`. Migrations are embedded via `//go:embed` and applied idempotently on boot; sqlc queries are generated from `backend/db/queries/*.sql`. No demo data is seeded.

### Key backend rules

- Server-calculated prices, VAT, discounts, payments, refunds and shifts in integer cents; order/bill items and receipts keep historical name/price snapshots.
- Order submission uses a unique `submission_id` for idempotency; payment/refund/reprint operations use idempotency keys. QR submissions are idempotent per submission and bind to the active `table_sessions` row; closed or bill-requested sessions reject new rounds, and QR activation shares the open session bill.
- Payments are recorded in-store only (cash, manual card terminal record, MB Way). No online payment processing, no card details.
- Live updates are persisted in `order_events`: staff `/api/v1/ws` streams restaurant-wide events; public `/api/v1/ws/public?session_id=&after=` filters events strictly by table session and replays from `after` for reconnect recovery.
- Bills can only be closed after full server-confirmed payment; KDS status is separate from payment status.
- Cancelling an order item already sent to the kitchen/bar is server-enforced: it requires an owner/manager admin PIN and must happen within 3 minutes of the order timestamp; otherwise the API returns 403/409 and the item, KDS ticket and bill stay unchanged.
- Merging or separating tables never updates `orders`, `order_items`, round numbers or KDS tickets: orders remain permanently attached to their original session/table, while merge/separate only change session merge links and move `bill_items` between the source and target bills (recomputing both bills). Separation selects items explicitly by `bill_item_ids` (an empty list separates the table with no items; omitting the field falls back to the source table's own orders).
- Refunds cannot exceed refundable payment amounts and require reason + authorization.
- Printing jobs never create or mutate orders/payments; uncertain print completions become `needs_review`.
- Receipts are non-fiscal development documents (`fiscal_status: pending_provider`); certified fiscal issuance is intentionally pending a provider integration.
- Public website visibility is gated by `website_published` and `archived_at`; hours/status are computed in the restaurant timezone from weekly opening periods, date overrides and legacy closures (`hours_pending` yields `open_status = unknown`). Active menus within their schedule are exposed or accepted for orders, reading the current live menu rows directly from the backend; there is no draft/publish step or menu version history, so edits appear immediately. Active temporary pauses override service status to `paused` and are enforced for pickup slots/orders, reservations and QR ordering.
- Uploaded product photos are bounded, thumbnailed and served with `Cache-Control: public, max-age=3600`; Admin Menus, the kiosk and customer sites may display them, while Waiter/Kitchen/Bar/Cashier screens never fetch product photos. Restaurant logos, hero, gallery and optional local product photos are bundled as fixed assets from each customer website's `pictures/` folder; legacy logo/cover backend routes remain only for API compatibility.
- Customer-facing prices/modifiers are recalculated server-side. Public submissions use `submission_id` idempotency and slot advisory locks; stock/availability, opening hours, closures, lead time and slot capacity are validated in transactions. Customer email (optional, validated format) and NIF (optional, 9 digits) are stored on the order. Pending website orders only create a bill, KDS tickets and print jobs on staff acceptance (or immediately when approval is disabled). In-store payment is required before collection. No online payments are accepted.
- Access control: restaurant memberships use roles `owner`, `manager`, `waiter`, `cashier`, `kitchen`, `bar` and `kiosk`. The `kiosk` role only sees the customer-facing Quiosque terminal, which submits public takeaway orders (pay at the counter) and prints its own customer ticket locally. Kiosk sign-out and printer settings require a valid owner/manager admin PIN verified by `POST /api/v1/restaurants/{restaurantId}/verify-admin-pin`; leaving the kiosk idle or the PIN dialog idle returns to the start screen without signing out.

## Flutter apps

```
  ┌────────────────────────┐        ┌────────────────────────┐
  │  pos_admin (desktop,   │        │  pos_staff (Android,   │
  │  tablet)               │        │  iOS, macOS, Linux,    │
  │                        │        │  Windows)              │
  │  setup, dashboard,     │        │  login, Waiter (Sala), │
  │  restaurants, menus,   │        │  Cashier (Caixa),      │
  │  tables/QR, reservations,│      │  Kitchen (Cozinha),    │
  │  staff, printers,      │        │  Bar, Kiosk (Quiosque) │
  │  shifts, reports       │        │                        │
  └───────────┬────────────┘        └───────────┬────────────┘
              │            package:pos_core      │
              ▼                                 ▼
  ┌──────────────────────────────────────────────────────────┐
  │ pos_core                                                 │
  │  PosTheme / widgets  ← design system (docs/design.md)   │
  │  PosApi + ApiConnectionMonitor + PosSocket               │
  │       │ generated client (lib/src/generated)             │
  │  AppDatabase (Drift: CachedMenus, LocalDrafts/prefs)     │
  │  PrintWorker (claim → local TCP :9100 → complete)        │
  └──────────────────────────────────────────────────────────┘
              │ HTTP/WS (API_BASE_URL) + printer TCP on LAN
              │ (kiosk also prints directly: LAN/Bluetooth/USB)
              ▼
        Go API (Huma) ──▶ PostgreSQL 18
```

### `pos_core`

- **Generated API client** (`lib/src/generated/`): produced from `openapi/openapi.json` with OpenAPI Generator CLI v7.28.0 in Docker (`scripts/generate-dart-client.sh`); never edited by hand.
- **API layer**: `PosApiConfig` reads `API_BASE_URL`; `PosApi` wraps generated/HTTP calls and maps errors to `PosApiException` with network/timeout flags; `ApiConnectionMonitor` polls health; `PosSocket` handles reconnecting WebSocket with status/message streams.
- **Local storage**: Drift SQLite with cached menu JSON per restaurant, local drafts (order baskets/submissions), and terminal/session preferences stored as `LocalDrafts` rows with `draftType = 'pref'` (including `kiosk_language`, `kiosk_printer` and per-restaurant waiter printer settings).
- **Printing**: `PrintWorker` claims a station job for a printer/station, persists a local attempt marker before sending, sends raw bytes over TCP port `9100` for LAN/Wi-Fi or the platform Bluetooth/USB channel for device printers, records completion, marks prior uncertain attempts `needs_review`, and never creates orders or payments. `tcpPrinterTransport` uses an injectable transport. Kiosk customer-ticket printing lives in `apps/pos_staff/lib/src/printing/kiosk_printer.dart` and waiter local receipt printing uses the shared `pos_core` device printer service. LAN TCP is implemented in Dart on every platform; Bluetooth/USB uses the native `pos_staff/printer` channel (`MainActivity.kt` on Android, `AppDelegate.swift` on iOS, `MainFlutterWindow.swift` on macOS, `printer_channel.cpp` on Windows, `printer_channel.cc` on Linux).
- **Design system**: `PosColors`, tokens, `PosTheme.light()` and shared widgets on `material_ui` (white workspace, dark navy navigation, blue actions).

### Apps

- **`pos_admin`**: first-run setup (organization, owner, first restaurant with hours), login, Dashboard (all-location/restaurant filter and real operations metrics), terminal modes shared from `pos_core/lib/src/ops` (**Sala & Caixa** waiter floor/bills/history/cash shifts/online takeaway, **Cozinha** kitchen KDS and **Bar** bar KDS), Restaurantes (details, PT/EN website content, estimated prep minutes, per-service weekly opening periods and date overrides, customer pickup/approval settings, reservation settings, temporary service pauses with expiry/reason/early end, preview and publish/hide), Menus (categories and subcategories, products with PT/EN fields/photos/modifiers/allergens/sold-out/published state/availability/daily special, menu schedule, bulk prices, shared products with independent prices), Mesas e QR (zones/tables/floor plan/QR exports), Reservas (calendar/list, filters/search, manual phone bookings, table assignment, edit/confirm/cancel/no-show/complete, blocked periods), Equipa (staff accounts and roles including the dedicated `kiosk` role), Impressoras (printers, test pages, station receiving/auto-print/sound/threshold settings and print-job review queue), Turnos (cash shifts), Relatórios (settled-only sales summary/daily, restaurant, payment-method, VAT and shift tables with restaurant/date/timezone filters and local CSV/XLSX exports) and Definições. Menus are current live rows saved directly — there is no draft/publish/archive workflow or version history. Restaurant logos and covers are bundled assets in the customer sites and are not edited in Admin. Responsive desktop/tablet layout.
- **`pos_staff`**: email/PIN login for operational roles only (owner/manager accounts are rejected and use `pos_admin`; the pages live once in `pos_core/lib/src/ops` behind the `OpsSession` interface implemented by both `StaffSession` and `AdminSession`), restaurant preference persistence, role-restricted modes: Waiter (today's reservation arrivals with Confirmar/Sentar opening the session/Não compareceu, tables/sessions/menu/basket/submission retry/offline cache), Kitchen and Bar KDS (WebSocket live state with reconnect catch-up, timers, ticket/item hold and release, added-item alerts, actions with duplicate-tap guards, reprint, local print panel, pending website order Accept/Reject, takeaway no-show/collected), Cashier (bills, discounts, split, payments with stable idempotency key, refunds, receipts, shifts, Takeaway online collection after full payment), and Kiosk (dedicated `kiosk`-role Quiosque terminal: PT/EN start screen, 1-minute idle return without sign-out/PIN, owner/manager admin PIN for sign-out and printer settings with idle dialog close, takeaway menu with photos, pickup slots, required pickup/name/phone, optional validated email/NIF, retry-safe `submission_id` checkout, pay at the counter, local LAN ESC/POS CP858 customer ticket auto-print with retry plus Bluetooth/USB via the platform `pos_staff/printer` channel (Android SPP/USB, iOS BLE only/no direct USB, macOS/Linux CUPS, Windows queues/COM, Linux `/dev/usb/lp*`/BlueZ), and waiter per-restaurant local receipt printing in **Ajustes → Impressora**). Owner/manager accounts have no modes in the Staff app (login is rejected with a message to use Admin); they run Waiter/Cashier/Kitchen/Bar as Admin sections. Waiter/Kitchen/Bar/Cashier remain text-only and never download product photos. Responsive phone/tablet/desktop layout across Android, iOS, macOS, Linux and Windows.

### Customer websites (`web/brasa-de-miraflores`, `web/brasa-quente`)

Two independent React 19 + React Router 7 + Vite 8 + TypeScript 7 + Tailwind CSS 4 apps in a warm cream/tomato-red/amber editorial style (fixed logo, hero, gallery and optional product pictures bundled from `pictures/`, with `site.ts` globbing and placeholders when missing) and served by Caddy under their own path prefixes (`/brasa-de-miraflores/`, `/brasa-quente/`). Each app pins its restaurant name/slug/base path in `src/site.ts` and filters the public restaurant list to that restaurant; React Router uses the base path and Vite uses the matching base for assets. PT/EN with persisted language, per-restaurant persisted cart and stable submission ID guard. Restaurant business content (descriptions, hours, products, menu) is read from the Go API; no restaurant names, descriptions, hours or products are hardcoded (logos, hero and gallery photos are bundled local assets). Pages: restaurant homepage (editorial hero, bundled logo, About, today's dine-in and takeaway hours/status including paused notices, gallery, weekly hours, special dates, Dine-In/Takeaway menu links, reservations and contact/map links), Dine-In/Takeaway menu/search/categories/optimized thumbnails/modifiers with full photo in the product modal, daily-special and scheduled-menu/unavailable-menu notices, cart/edit, checkout with pickup slot scheduling (required name/phone/email, optional NIF), confirmation/live tracking (5-second polling, estimated ready time, no-show state), QR table ordering (`/qr/:restaurantId?table=...`) and QR session page (`/qr/session/:sessionId`) with shared bill, rounds, Request Bill and public-WebSocket live updates plus periodic snapshot fallback, and table reservations (`/restaurants/:restaurantId/reserve`, `/reservation/:token`) with localized availability, disabled unavailable slots, pending/confirmed status and cancellation. Each app builds to its own `dist/` via `scripts/build-customer.sh` and is mounted into Caddy.
## Data model (migrations 1–20)

| Domain | Tables |
|--------|--------|
| Organization/restaurants | `organizations`, `restaurants` (including logo, estimated prep minutes, pickup lead/slot/capacity/max-ahead, customer/QR approval, reservation duration/buffer/slot/max-ahead/party/approval settings, PT/EN descriptions/About, website/map links, hours-pending flag/notes and website_published), `restaurant_opening_hours`, `restaurant_closures`, `restaurant_opening_periods` (per-service), `restaurant_date_overrides` (per-service), `restaurant_service_pauses` (temporary pauses with expiry/reason/ended_at), `restaurant_media` |
| Reservations | `reservations` (reference, cancel token, status, party, timezone-aware timestamps, duration/buffer snapshot, seated/cancelled metadata), `reservation_tables` (multi-table assignment), `reservation_blocks` (restaurant-wide or per-table unavailable periods) |
| Auth/staff | `users`, `sessions`, `restaurant_memberships` (roles `owner`, `manager`, `waiter`, `cashier`, `kitchen`, `bar`, `kiosk`) |
| Menu | `menus` (schedule active/date/day controls), `menu_categories` (with optional parent category for subcategories), `products` (availability windows, daily special, shared_key), `product_photos` (with thumbnail bytes/dimensions for optimized serving), `modifier_groups` (default required/limit settings), `modifier_options`, `product_modifier_groups` (per-product `required`/`min_selections`/`max_selections` settings) |
| Floor/QR | `dining_zones`, `dining_tables` (unique QR token, floor geometry, disabled flag) |
| Ordering/KDS | `table_sessions`, `orders` (channel, customer name/phone/email/NIF, pickup, public reference, session, round, status including `no_show`, rejection/collected timestamps), `order_items` (held/started/ready timestamps), `order_item_modifiers`, `kds_tickets` (held/hold timestamps), `order_events` (session-scoped index for public replay) |
| Billing | `cash_shifts`, `bills`, `bill_items`, `bill_discounts`, `payments`, `payment_allocations`, `refunds`, `cash_movements` |
| Printing | `printers`, `print_jobs` |

Historical names/prices/modifiers are snapshotted onto order items and bill items so later menu edits do not rewrite past orders or bills.

## API surface

128 versioned paths under `/api/v1` (see `openapi/openapi.yaml` or `/api/docs`):

| Group | Examples |
|-------|----------|
| Setup/auth | `GET /setup/status`, `POST /setup`, `POST /auth/login`, `GET /auth/me`, `POST /auth/logout`, `POST /restaurants/{id}/verify-admin-pin` |
| Restaurants/staff/dashboard | `/restaurants...`, `/restaurants/{id}/hours`, `/closures`, `/restaurants/{id}/service-pauses`, `/restaurants/{id}/service-pauses/{pauseId}/end`, `DELETE /restaurants/{id}/service-pauses/{pauseId}`, `/staff...`, `/dashboard` |
| Website content/media | `/restaurants/{id}/opening-periods`, `/restaurants/{id}/date-overrides`, `/restaurants/{id}/date-overrides/{date}`, `/restaurants/{id}/website-preview`, chi binary routes for `/restaurants/{id}/logo|cover` and `/products/{id}/photo` (`?size=full|thumb`) |
| Menus/modifiers | `/restaurants/{id}/menus`, `/menus/{id}/categories`, `/menus/{id}/schedule`, `/products/{id}`, `/clone`, `/share`, `/restaurants/{id}/product-prices`, `/modifier-groups...` |
| Tables/QR | `/restaurants/{id}/zones`, `/tables/{id}`, `/position`, `/disabled`, `/layout`, QR PNG/PDF/ZIP endpoints |
| Ordering/sessions | `/restaurants/{id}/floor`, `/tables/{id}/session`, `/sessions/{id}/guests|transfer|merge|separate|request-bill`, `/orders`, `/takeaway-orders`, `/order-items/{id}/cancel|status|hold` |
| Public/customer ordering | `/public/restaurants`, `/public/restaurants/{id}`, `/public/restaurants/{id}/menu`, `/public/restaurants/{id}/pickup-slots`, `/public/restaurants/{id}/takeaway-orders`, `/public/orders/{reference}`, `/public/qr/{restaurantId}`, `/public/qr/{restaurantId}/orders`, `/public/qr/sessions/{sessionId}`, `/public/qr/sessions/{sessionId}/request-bill`, `/restaurants/{id}/customer-orders`, `/customer-orders/{id}/accept|reject|collected|no-show` |
| Reservations | `/public/restaurants/{id}/reservation-availability`, `/public/restaurants/{id}/reservations`, `/public/reservations/{token}`, `/public/reservations/{token}/cancel`, `/restaurants/{id}/reservations`, `/reservations/{id}` update, `/confirm`, `/cancel`, `/no-show`, `/seat`, `/complete`, `/restaurants/{id}/reservation-blocks`, `/reservation-blocks/{id}` |
| KDS/events | `/restaurants/{id}/kds?station=`, `/kds/tickets/{id}/acknowledge|start|ready|complete|recall|reprint|hold|release`, `/events`, WS `/api/v1/ws`, WS `/api/v1/ws/public?session_id=&after=` |
| Billing | `/restaurants/{id}/bills`, `/bills/{id}`, `/discounts`, `/payments`, `/close`, `/refunds`, `/receipt`, `/print`, `/payments`, `/refunds` |
| Shifts | `/restaurants/{id}/shifts/current`, `/shifts`, `/shifts/{id}/movements`, `/close` |
| Reports | `GET /reports/sales?restaurantId=&from=&to=&timezone=` (settled sales summary, daily, restaurants, payment methods, VAT, shifts) |
| Printing | `/restaurants/{id}/printers`, `/printers/{id}`, `/enabled`, `/test`, `/printers`, `/restaurants/{id}/station-settings`, `/station-settings/{station}`, `/restaurants/{id}/print-jobs`, `/print-jobs/claim`, `/print-jobs/{id}/complete`, `/retry`, `/resolve` |

## Decisions

- **Cloud-first, one entry point.** Only Caddy is public; the API is stateless apart from PostgreSQL. Printing is deliberately local-LAN because cloud servers cannot reach private restaurant printers.
- **Migrations ship with the binary.** Embedded goose migrations avoid version skew; applied versions are tracked in `goose_db_version`.
- **SQL stays in SQL.** sqlc gives compile-time checked Go without an ORM.
- **OpenAPI is generated from code.** Huma derives the spec; the committed YAML/JSON are used for review and Dart client generation.
- **Integer money.** All amounts are integer cents; VAT uses basis points with explicit rounding; formatting happens at the UI/print edge.
- **Offline safety.** Staff can browse cached menus and prepare local drafts offline, but orders only count as sent after server confirmation, bills are never finalized offline, and uncertain print outcomes require staff review.
- **No demo data.** Every operational table starts empty; real data is entered through Admin.
- **Free software only.** Go, Chi, Huma, pgx, goose, sqlc, PostgreSQL, Caddy, Docker Compose and Flutter are open source.
- **Fiscal separation.** Non-fiscal receipt formatting/disclaimers are in place; certified invoice issuance awaits provider details and must be added separately.
- **Honest empty states and UI.** No fictional sales/statistics; empty states describe the real next step.
- **Reports derive from settled transactions.** Management reports read paid/closed bills, their payments, refunds and item VAT rates, plus cash shifts; open bills and archived restaurants are excluded. Day boundaries use restaurant timezones (with optional IANA override), and consolidated reports reject mixed currencies.
- **Exports are local and offline.** Admin writes CSV (UTF-8 BOM) and XLSX (stored ZIP workbook) directly on the device without an external runtime; exports never mutate business data.
- **Menus are served directly from current backend rows.** Edits to menus, categories, products, photos and modifier groups are saved directly in the backend and appear immediately on customer sites and ordering; there is no draft/publish step or version history. Public menus and order pricing/validation read the live rows while enforcing menu active/schedule, product enabled/in-stock/availability and modifier limits. Historical order/bill items keep their own name/price snapshots. Admin, kiosk and customer websites serve the current product photo endpoint; Waiter/Kitchen/Bar/Cashier remain text-only.
- **Kiosk is a dedicated terminal, not an owner mode.** The `kiosk` role sees only Quiosque and uses the public takeaway endpoints. Sign-out and printer settings require an owner/manager admin PIN; leaving the terminal idle clears the order and returns to the start screen without signing out. Customer tickets print locally from the kiosk device (LAN/Bluetooth/USB) and never create orders or payments.
- **Independent customer apps share one API.** Each restaurant has its own React app, base path and build; the backend computes table QR URLs from per-restaurant base URL configuration.

## Intentionally pending / later

- Certified fiscal document issuance provider integration.
- Automatic/background station print polling service (station printing is manual-triggered; claimed jobs support LAN/Wi-Fi TCP or the claiming device's Bluetooth/USB channel; kiosk customer tickets and waiter receipts print directly over LAN or the platform Bluetooth/USB channel).
- Real-hardware verification of Epson TM-m30II printing, CP858 accents/`€`, and physical Android/iOS/macOS/Windows/Linux printer flows (see [printing.md](printing.md)).
- Cloud deployment (nothing has been deployed to any cloud).
