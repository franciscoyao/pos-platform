# POS Platform

Repository: https://github.com/franciscoyao/pos-platform

Clone with `git clone https://github.com/franciscoyao/pos-platform.git` and follow [docs/getting-started.md](docs/getting-started.md).

Multi-restaurant point-of-sale platform: Go API + PostgreSQL 18 + Caddy + Docker Compose, with Flutter Admin and Staff apps sharing `pos_core` and two independent React + Vite + TypeScript + Tailwind customer websites (Brasa de Miraflores and Brasa Quente). All payments happen in-store; real business data is entered later through the Flutter Admin app.

## Status — Phases 1–17 complete, plus kiosk terminal updates

- **Phase 1 (done):** Go API (Chi + Huma), PostgreSQL 18 + pgx + sqlc, Goose migrations, OpenAPI 3.1, Caddy + Docker Compose, persistent database volume, health endpoint.
- **Phase 2 (done):** shared Flutter package `pos_core` (generated OpenAPI Dart client, API/WebSocket connection handling, Drift SQLite cache + drafts, design system + widgets), Admin and Staff app shells.
- **Phase 3 (done):** first-time setup (organization, owner, first restaurant with lunch/dinner hours), Admin login, restaurant CRUD/archive/hours/closures/feature switches/switcher, staff accounts and multi-restaurant role assignments, real database dashboard with honest empty states.
- **Phase 4 (done):** dine-in/takeaway menus, categories and product CRUD/archive/clone, PT/EN names, VAT, photos, allergens/dietary info, kitchen/bar station, stock, per-restaurant/menu prices, modifier groups/options/assignment, dining zones, floor-plan tables, QR tokens with PNG/PDF/ZIP exports, historical name/price snapshots.
- **Phase 5 (done):** Flutter Waiter POS with email + PIN login, restaurant selection, remembered terminal preferences, floor/table states, sessions/guests/transfer/merge, menu search/categories, modifier validation, notes/courses, local drafts, server-priced totals, idempotent order submission, Drift offline menu cache and failed-submission retry. Bills are never finalized offline.
- **Phase 6 (done):** Kitchen and Bar KDS modes with station routing, Incoming/Preparing/Ready/Completed columns, table/pickup numbers, modifiers, notes, allergens, elapsed timers, audible alert, item/ticket actions, reprint, and live WebSocket events with persisted events, reconnect and full-state recovery.
- **Phase 7 (done):** Cashier billing for table and takeaway bills, search, itemized bills, discounts with reason, split by item/equally/amount, partial/mixed in-store payments (cash, manual card terminal, MB Way), cash tendered/change, bill close, payment history, full/partial refunds with authorization, cash shifts open/movements/close and Admin shift summaries. No online payments or card details are collected.
- **Phase 8 (done):** Admin printer configuration for Epson TM-m30II-compatible printers (name, IP, port, station, paper width, test page, enable/disable), server-side print job queue in PostgreSQL, local-network TCP ESC/POS printing from Flutter for kitchen/bar/takeaway tickets and non-fiscal receipts, reprinting, `Pending/Processing/Printed/Failed/Needs review` tracking, duplicate-print protection, and formatting tests without hardware. Physical TM-m30II output, CP858 accents/`€`, Linux PC build/run and physical Android tablet flows still require the on-site checklist in [docs/printing.md](docs/printing.md). Fiscal issuance remains separate and pending.

- **Phase 9 (done):** Customer websites in `web/brasa-de-miraflores` and `web/brasa-quente` (React 19, Vite 6, TypeScript, Tailwind CSS v4; mobile-first white/navy/blue branding, PT/EN): restaurant list and detail with real hours/closures/open status, takeaway menu with search/categories/photos/allergens/modifiers/sold-out states, persistent cart with quantities/modifier editing/notes, checkout with pickup date/slot scheduling, server-side opening-hours/capacity/product/price validation, duplicate-submission protection, order references and live tracking (`Received → Accepted → Preparing → Ready → Collected`). Staff KDS shows pending online orders with Accept/Reject (accepting creates the bill, KDS ticket and print job), Cashier records in-store payment and marks fully paid orders collected; Admin exposes logo, pickup lead/slot/capacity/max-ahead-days and customer/QR approval settings. No online payments. Caddy serves the built static bundle with SPA fallback for direct deep links.

- **Phase 10 (done):** QR table ordering in the customer React apps + Go API + Flutter: scanning a table QR resolves the restaurant/table, shows PT/EN Dine-In menu, modifiers, cart and rounds; binds to the active table session (never invents or attaches closed sessions), supports multiple guests, additional rounds, a shared table bill, Request Bill, guest tracking at `/qr/session/<sessionId>` and live public WebSocket updates scoped to the session with persisted-event recovery. QR orders use channel `qr`, route to the station KDS pending strip (with table/round context) and waiter floor tables (periodic refresh shows bill requests). Restaurants configure QR ordering and immediate-vs-approval in Admin; table QR PNG/PDF/printable sheets use `/qr/<restaurantId>?table=<token>`. Submission IDs are idempotent, pricing/VAT/availability are server-calculated, and payments remain in-store only.

- **Phase 11 (done):** Table reservations in the customer React apps, Go API and Flutter. Customers book at `/restaurants/<id>/reserve` in PT/EN: date/party picker, server-calculated availability from opening hours, closures, table capacity, existing reservations, duration and buffer; unavailable slots are disabled, multi-table groups are supported (smallest fitting table or minimum-capacity combination within a zone), and overlapping bookings are prevented with a per-restaurant PostgreSQL advisory lock. Public status/cancel page at `/reservation/<token>` shows pending/confirmed/seated/completed/cancelled/no-show with timezone-aware times and idempotent cancellation. Admin gains **Reservas** with calendar/list views, date-range/status/search filters, manual phone bookings, table assignment (or auto-assign), edit/confirm/cancel/no-show/complete and blocked periods; restaurant settings cover duration, buffer, slot step, max-ahead days, party bounds and manual approval. Staff Waiter shows today's arrivals with Confirmar/Sentar (opens the table session and selects it)/Não compareceu. Reservation status is separate from occupancy and payment; reservation events are persisted and published on the staff WebSocket.

- **Phase 12 (done):** Management reports and analytics in the Go API and Admin. `GET /api/v1/reports/sales` returns settled-only sales summaries, daily series, per-restaurant totals, payment-method breakdowns, VAT by rate and cash-shift reconciliations for all manageable restaurants or one restaurant, with local date ranges bounded in each restaurant timezone and an optional IANA timezone override. Open/unpaid bills and their partial payments are excluded; archived restaurants are omitted; mixed currencies are rejected. Admin gains **Relatórios** with filters, summary cards, a daily net-sales chart, breakdown tables, honest empty/error states, and local CSV/UTF-8-BOM and six-sheet `.xlsx` exports written without Python to Downloads or the temp directory. OpenAPI and the Dart client are regenerated (107 `/api/v1` paths).

- **Phase 13 (done):** editable real restaurant website content and media. Migration 11 adds PT/EN descriptions/about text, website and map links, hours-pending notes, publish/hide flag, multiple opening periods per weekday, date-specific overrides/holiday closures, restaurant logo/cover media and thumbnail metadata for product photos. Flutter Admin edits all content, uploads/removes logo and cover images (later moved to fixed bundled assets in the customer sites; Admin no longer edits logos/covers), edits multi-period weekly hours and date overrides, previews the customer pages, and publishes or hides the restaurant. The Go API validates URLs/content, computes live `open_status` (`open`/`closed`/`unknown`) with timezone-aware overrides, gates all public endpoints on `website_published`, and serves optimized media with caching. The React customer website renders a separate homepage for each restaurant with hero/cover, logo, About section, today's hours and live status, weekly hours, special dates, Dine-In/Takeaway menus, reservations, contact/map links, PT/EN and optimized product thumbnails (full photos in the product modal). Product photos remain hidden from staff/kitchen/cashier screens. A non-destructive `import-profiles` command adds the two real profiles (Brasa de Miraflores, Brasa Quente) using only the supplied details and never overwrites existing restaurants.

- **Phase 14 (done):** operations, menus, kiosk and reliability. Migration 12 adds estimated preparation minutes, per-service opening periods/date overrides (`all`, `dine_in`, `takeaway`, `reservation`), menu schedule controls, product availability/daily-special/shared-key fields, ticket/item holds and preparation timestamps, and the `no_show` order state. Flutter Admin edits service-specific schedules and overrides, scheduled menus, daily specials, bulk prices, shared products with independent location prices, and the overview location filter with real kitchen/cash/takeaway metrics. Flutter Staff gains Kiosk mode with product photos and PT/EN (later a dedicated `kiosk` role; Waiter/Kitchen/Bar/Cashier remain text-only), KDS ticket/item hold/release, preparation timers, added-item alerts, takeaway no-show/collected actions and ETA. The React customer site is service-aware for schedules, shows live takeaway status, daily specials, scheduled-menu unavailability, estimated ready time and no-show tracking. Backup/restore scripts verify restores into a separate database. See [docs/operations.md](docs/operations.md).

- **Phase 15 (done):** automatic station receiving/printing and KDS preparation timing. Migration 13 adds per-restaurant Kitchen/Bar/Cashier `station_settings` (Auto Receive, Auto Print, notification sound `alert`/`chime`/`none`, warning/critical thresholds) and product/order-item `prep_minutes`. Admin **Impressoras** edits station settings, keeps printer assignment/paper width/test print and reviews failed or uncertain print jobs (`Saiu` / `Não saiu` / `Reenviar`). Accepted orders route food to Kitchen and drinks to Bar automatically; disabled Auto Receive creates held tickets that do not print until released, and disabled Auto Print skips automatic station jobs while staff can still process them manually. Releasing a held ticket queues the station ticket once (idempotency key prevents duplicates); every automatic/reprint job stays in the PostgreSQL queue and never creates an order or payment. KDS snapshots expose the station sound/thresholds, show green/amber/red elapsed badges against the configured thresholds, estimated ready time from item prep minutes, and best-effort automatic processing of pending station jobs on new tickets/events when Auto Print is enabled. Print jobs that may have succeeded but lost confirmation remain `needs_review` until reviewed; manual reprints keep the reprint marker. See [docs/operations.md](docs/operations.md) and [docs/printing.md](docs/printing.md).

- **Phase 16 (done, superseded in part by Phase 17):** central menu publishing/versioning and temporary service pauses. Migration 14 added menu `status` (`draft`/`published`/`archived`), published metadata and immutable `menu_versions` snapshots; Phase 17 removed that menu status/version workflow (migration 16) so menus are current live rows again. Admin **Restaurantes** manages temporary service pauses (`all`, `dine_in`, `takeaway`, `reservation`) with expiry, reason and early end; public status, takeaway slots/orders, reservations and QR ordering enforce active pauses. The customer frontend was split into two independent apps, `web/brasa-de-miraflores` (served at `/brasa-de-miraflores/`) and `web/brasa-quente` (served at `/brasa-quente/`), each with its own branding/config/build; Caddy redirects `/` to Miraflores, and table QR codes use per-restaurant base URLs. Most test files, test scripts and test-only dependencies were removed (kiosk tests were restored later in `apps/pos_staff/test`).

- **Phase 17 (done):** direct current menus, restaurant context and single homepage per site. Migration 16 drops `menu_versions` and the menu status/published columns while preserving `restaurant_service_pauses`. The backend, public menus, photos and ordering now read current live menu rows directly, so edits appear immediately with no draft/publish step or version history. Admin **Menus** clearly shows the selected restaurant in the page banner and edit dialogs; customer sites use the single `/` homepage (legacy `/restaurants/:id` redirects there) and serve current photos without a published-source flag.

- **Kiosk terminal and admin controls (post-Phase 17):** Kiosk is a dedicated staff role (`kiosk`, migration 19) with its own login and terminal mode: owners/managers no longer get Kiosk among their staff modes, and Admin **Equipa** can assign the `kiosk` role. The kiosk opens on a start screen where the customer chooses **Português/English** and presses **Começar pedido / Start order**; the language is remembered on the device. One minute without activity on the menu, cart or confirmation returns to the start screen and clears the cart without signing out; an idle admin-PIN dialog also closes back to the start screen (typing resets the countdown, and a valid PIN still signs out or opens printer settings). Sign out and printer settings require an owner/manager PIN verified by `POST /api/v1/restaurants/{restaurantId}/verify-admin-pin`. Printer settings are stored locally on the kiosk device and support LAN (host/port), Bluetooth and USB printers (Android native `pos_staff/printer` channel), 80/58 mm paper, an auto-print toggle and a test print; after checkout the kiosk auto-prints the customer ESC/POS CP858 ticket with retry. Checkout accepts optional email (`customer_email`, migration 18) and NIF (`customer_nif`, migration 20, 9 digits), and the customer ticket includes those details. The kiosk UI matches the customer websites' cream/red/amber palette. See [docs/printing.md](docs/printing.md) and [docs/operations.md](docs/operations.md).

**The schema ships without demo data** — no fictional restaurants, menus, staff, orders, bills or print jobs are seeded. The apps show honest empty states until real data is entered through Admin. The optional `./scripts/import-profiles.sh` command can add the two real restaurant profiles from the supplied details; it is opt-in, requires an organization (or `-owner-email`/`-owner-pin` on a fresh local database) and leaves existing restaurants untouched.

## What is in the repository

| Area | Item | Where |
|------|------|-------|
| Backend | Go API (Chi + Huma, logging, graceful shutdown) | `backend/cmd/api`, `backend/internal/api` |
| Backend | PostgreSQL connection (pgx pool), Goose migrations, sqlc queries | `backend/internal/database`, `backend/db` |
| Backend | Auth, setup, restaurants, staff, admin PIN verification, dashboard | `backend/internal/api` |
| Backend | Menus, modifiers, tables, zones, QR exports | `backend/internal/api` |
| Backend | Ordering, sessions, KDS + WebSocket events | `backend/internal/api` |
| Backend | Public customer catalogue, pickup slots, takeaway ordering/tracking and staff acceptance/collection | `backend/internal/api/customer.go` |
| Backend | Public QR table ordering/session API and session-scoped public WebSocket | `backend/internal/api/qr_ordering.go`, `backend/internal/api/ws.go` |
| Backend | Table reservations, availability engine, table assignment, blocks and staff actions | `backend/internal/api/reservations.go` |
| Backend | Billing, payments, refunds, shifts, non-fiscal receipts | `backend/internal/api` |
| Backend | Management sales reports (settled sales, VAT, payments, shifts) | `backend/internal/api/reports.go` |
| Backend | Editable website content, opening periods, date overrides and preview | `backend/internal/api/website.go` |
| Backend | Current menus, modifiers and temporary service pauses | `backend/internal/api/menus.go`, `backend/internal/api/service_pauses.go` |
| Backend | Optimized logo/cover/product image processing and cached media serving | `backend/internal/api/image_processing.go`, `backend/internal/api/binary.go` |
| Backend | Non-destructive real restaurant profile importer | `backend/cmd/import-profiles`, `scripts/import-profiles.sh` |
| Backend | Printing jobs + ESC/POS formatter | `backend/internal/api`, `backend/internal/printing` |
| Backend | OpenAPI 3.1 generation (`openapi.yaml`, `openapi.json`) | `backend/cmd/openapi`, `openapi/` |
| Infra | Docker Compose with API, PostgreSQL and Caddy | `docker-compose.yml`, `deploy/` |
| Flutter core | Generated Dart client from `openapi/openapi.json` | `apps/packages/pos_core/lib/src/generated` |
| Flutter core | `PosApi`, `ApiConnectionMonitor`, `PosSocket`, Drift cache/drafts, `PrintWorker` | `apps/packages/pos_core/lib/src` |
| Flutter core | Design system: white workspace, dark navy navigation, blue actions, shared widgets | `apps/packages/pos_core/lib/src/theme`, `lib/src/widgets` |
| Flutter apps | Admin: setup/login, overview, restaurants/website content/media, opening periods/date overrides, preview/publish, menus/modifiers/photos, tables/QR, staff, printers, shifts, reports with CSV/XLSX export, settings | `apps/pos_admin` |
| Flutter apps | Staff: login, Waiter (Sala), Cashier (Caixa), Kitchen (Cozinha), Bar, dedicated kiosk role (start/language screen, idle return, admin PIN controls, LAN/Bluetooth/USB ticket printing); pending website order acceptance/no-show/collection, KDS holds/timers, text-only staff ordering | `apps/pos_staff` |
| Scripts | Database backup and verified restore into a separate target database; production deployment wrapper | `scripts/backup-db.sh`, `scripts/restore-db.sh`, `scripts/deploy-prod.sh` |
| Deployment | Caddy config, production Compose overlay, production env template and server runbook | `deploy/` |
| Customer websites | Two independent React + Vite + TypeScript + Tailwind apps for Brasa de Miraflores and Brasa Quente: restaurant homepage (hero, About, hours/status, contact), Dine-In/Takeaway menus, cart, checkout, tracking, reservations and QR table ordering/session page (PT/EN) | `web/brasa-de-miraflores`, `web/brasa-quente` |

Still intentionally outside these phases: certified fiscal document issuance (see [docs/printing.md](docs/printing.md)), online card payments, and cloud deployment.

## Quick start (local)

Requirements: Docker Desktop on Mac, or Docker Engine + Compose plugin on Linux, plus Node.js 20+ (npm) to build the static customer website. Go and Flutter are only needed for development and running the apps — see [docs/getting-started.md](docs/getting-started.md).

### 1. Start the backend

```sh
cd pos-platform
./scripts/setup.sh
```

The script creates `.env` from `.env.example` if missing, builds both customer apps (`web/brasa-de-miraflores/dist` and `web/brasa-quente/dist`), builds the images, starts PostgreSQL, the API and Caddy, and waits until healthy. Caddy serves each app at its own path prefix with SPA fallback, so direct URLs such as `/brasa-de-miraflores/restaurants/<id>/menu`, `/brasa-de-miraflores/order/<reference>` and `/brasa-quente/qr/<restaurantId>?table=<token>` load correctly.

| URL | What |
|-----|------|
| http://localhost/ | Redirects to the Brasa de Miraflores customer website |
| http://localhost/brasa-de-miraflores/ | Brasa de Miraflores customer website (served by Caddy) |
| http://localhost/brasa-quente/ | Brasa Quente customer website (served by Caddy) |
| http://localhost/api/docs | Interactive API documentation |
| http://localhost/api/v1/health | Health check |
| http://localhost/api/openapi.yaml | OpenAPI 3.1 document |

On a completely empty database, the Admin app opens **first-time setup** to create the organization, owner account and first restaurant. No demo data is created.

### 2. Run the Flutter apps

Requires Flutter 3.50.4 stable (Dart 3.14.4). The apps default to `API_BASE_URL=http://localhost:8080` (macOS/Linux desktop and iOS simulator). Android emulators reach the host at `http://10.0.2.2:8080`; physical Android tablets use the host LAN IP, e.g. `--dart-define=API_BASE_URL=http://192.168.1.10:8080`.

```sh
# Admin app (desktop)
cd apps/pos_admin
flutter pub get
flutter run -d macos        # or: flutter run -d linux   (on Linux)
# Physical/other API host: add --dart-define=API_BASE_URL=http://<host>:8080

# Staff terminal app (Android tablet or emulator)
cd apps/pos_staff
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # emulator
# Physical tablet: replace with http://<host-lan-ip>:8080
```

In the Staff app, log in with the staff email + PIN. Available modes depend on the user's role/assignments: **Sala** (Waiter), **Caixa** (Cashier), **Cozinha** (Kitchen KDS), **Bar** (Bar KDS). A dedicated account with the **kiosk** role sees only **Quiosque** and opens on the customer start screen. Terminal restaurant/mode preferences are remembered locally.

### 3. Typical flow

1. **Admin** → setup/login → create restaurant, hours, zones/tables, menu/categories/products/modifiers, staff users and printer configuration.
2. **Staff → Sala**: open a table session (or Takeaway), add products with modifiers/notes/courses, send to kitchen/bar. Menu and drafts are cached in Drift; orders are marked accepted only after server confirmation.
3. **Staff → Cozinha/Bar**: KDS updates live via WebSocket, with actions acknowledge/start/ready/complete/recall and reprint.
4. **Staff → Caixa**: open bill, discounts, split, in-store payments, close bill, non-fiscal receipt preview/print, refunds, cash shift open/movements/close. The **Takeaway online** tab lists website orders and lets staff pay the bill and mark fully paid orders collected.
5. **Staff → Quiosque** (dedicated kiosk-role login): customer-facing takeaway kiosk with product photos, a PT/EN start screen, 1-minute idle return to start, pickup slots, idempotent checkout with optional email/NIF, and automatic ESC/POS customer ticket printing to a LAN/Bluetooth/USB printer configured behind the admin PIN; payment remains at the counter.
6. **Customer websites**: open the site for a restaurant (`/brasa-de-miraflores/` or `/brasa-quente/`), browse the takeaway menu, choose modifiers and notes, review the persistent cart, choose a pickup slot, enter name/phone/email and place the order (payment at the restaurant on collection only). The confirmation page tracks the reference live via polling.
7. **Admin → Impressoras**: configure the Epson TM-m30II-compatible station printer and print a test page; local devices claim and print queued jobs. The kiosk's own customer-ticket printer is configured on the kiosk device via **Impressora** (admin PIN) with LAN, Bluetooth or USB, paper width, auto-print and test print.

## Customer ordering and tracking

The two customer websites (`web/brasa-de-miraflores` and `web/brasa-quente`) are independent React, Vite, TypeScript and Tailwind CSS apps; each is PT/EN with a language toggle remembered in the browser and is scoped to its own restaurant. The cart, language and in-flight submission ID are stored locally so refresh/retry is safe. The API recalculates prices and VAT, enforces availability, opening hours/closures and pickup-slot capacity inside transactions, and returns the same order for duplicate submission IDs. Pending orders appear in the station KDS (Kitchen or Bar) for Accept/Reject; acceptance activates the bill, KDS ticket and print jobs. Collection is blocked until the bill is fully paid in-store. Tracking polls the public order endpoint every 5 seconds and stops at terminal states. No online payment or card details are ever collected. See [docs/customer-ordering.md](docs/customer-ordering.md) for the flow, deployment and Mac/Linux verification steps.

**QR table ordering (Phase 10):** printed table QR codes point to `<customer-base-url>/qr/<restaurantId>?table=<token>` (for example `/brasa-de-miraflores/qr/...` or `/brasa-quente/qr/...`, configured with `CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES` / `CUSTOMER_BASE_URL_BRASA_QUENTE`). Guests can order only while staff have an active table session; otherwise the page explains that staff must open the table and never attaches to a closed session. Guests browse the Dine-In menu, choose required modifiers, add notes, send multiple rounds under a shared table session/bill, request the bill, and follow live order/bill updates over `/api/v1/ws/public?session_id=...&after=...` (with snapshot refresh/fallback when the connection drops). The restaurant setting controls whether QR orders require staff approval or go straight to the kitchen. QR orders appear in the KDS pending strip with table/round context; accepting creates/shares the session bill and KDS tickets. No online payment is taken. See [docs/customer-ordering.md](docs/customer-ordering.md) for endpoints, rules and phone/Linux verification.

**Table reservations (Phase 11):** customers open `<customer-base-url>/restaurants/<restaurantId>/reserve` from the restaurant page, pick a date and party size, choose an available slot and submit name/phone (email and notes optional). Availability and booking are evaluated in the restaurant timezone against opening hours, closures, table capacity, blocks, and active reservation occupancy (`starts_at + duration + buffer`); concurrent requests are serialized so the same table group cannot be double-booked. New bookings are confirmed immediately or remain pending when the restaurant enables manual approval. The confirmation/status page (`/reservation/<cancelToken>`) shows the reference, localized date/time, party, assigned table(s), status and cancellation reason, and lets the customer cancel pending/confirmed reservations. Staff receive persisted reservation events over the WebSocket; Admin manages all bookings/blocks and Waiter can confirm, seat (opening the table session) or mark no-show. Reservations never take payment. See [docs/customer-ordering.md](docs/customer-ordering.md).

**Restaurant content and media (Phase 13):** Admin **Restaurantes** edits each restaurant's PT/EN description and About text, website URL, map link, hours-pending flag/note, logo and cover image, weekly opening periods (multiple per day, lunch/dinner), date-specific overrides and holiday closures, and previews the customer website before publishing or hiding the restaurant. All content is stored in PostgreSQL and served through the Go API; the React website contains no hardcoded business content. The public API only exposes restaurants where `website_published` is true and returns timezone-aware `open_status` (`open`, `closed` or `unknown` when hours are pending). Uploaded images are bounded and get thumbnails (`product` 1000/480 px, `logo` 512/192 px, `cover` 1600/640 px, JPEG where appropriate) with `Cache-Control: public, max-age=3600`; the customer site uses thumbnails in lists and the full photo in the modal, while Admin displays previews and Staff/Kitchen/Bar/Cashier screens never download product photos. The optional profile importer adds the supplied real profiles without overwriting existing records:

```sh
./scripts/import-profiles.sh
# Fresh local database (no organization yet): create the initial local owner first
./scripts/import-profiles.sh -organization "Restaurantes" -owner-name "Owner" -owner-email "owner@example.test" -owner-pin "1234"
```

See [docs/website-content.md](docs/website-content.md) for fields, endpoints, image rules and verification.

**Management reports (Phase 12):** Admin **Relatórios** and `GET /api/v1/reports/sales` calculate real summaries from settled bills only: gross/discount/net sales, VAT, payments, refunds, net received, paid bills, average ticket, daily series, per-restaurant totals, payment methods, VAT by rate and shifts with recomputed expected closing. Filters cover all manageable non-archived restaurants (or one), local date ranges (last 7 days by default, max 366) evaluated in each restaurant timezone, and an optional IANA timezone override; consolidated reports require a single currency. Unpaid bills and their partial payments never affect reports. The page includes summary cards, a daily chart, tables and empty states, plus **Exportar CSV** (UTF-8 with BOM) and **Exportar XLSX** (six-sheet workbook) saved locally without Python. See [docs/reports.md](docs/reports.md).

**Operations, menus, kiosk and reliability (Phase 14):** restaurant schedules and date overrides are service-aware (`all`, `dine_in`, `takeaway`, `reservation`) with per-restaurant timezone status; Admin adds estimated prep time, scheduled menus, product availability/daily specials, bulk price editing and shared products with independent location prices; Staff KDS adds ticket/item hold/release, preparation timers, added-item alerts, takeaway no-show/collected actions and ETA, and Staff adds a photo-capable PT/EN **Quiosque** mode (later moved to the dedicated `kiosk` role) while Waiter/Kitchen/Bar/Cashier stay text-only; the React site shows live takeaway status, daily specials, scheduled/unavailable-menu notices, estimated ready time and no-show tracking; Admin **Dashboard** supports all-location or single-restaurant views with real kitchen, table, cash-shift and takeaway metrics. Reliability includes connection indicators, same-submission retries, KDS catch-up/reconnect and in-flight action guards; payments, fiscal documents and print jobs remain separate. `scripts/backup-db.sh` and `scripts/restore-db.sh` create custom-format dumps with checksums and verify restores into `<POSTGRES_DB>_restore` unless `--database`/`--yes` explicitly name another target. See [docs/operations.md](docs/operations.md).

**Menus and temporary pauses (Phases 16–17, current):** Phase 16 introduced menu `draft`/`published`/`archived` status with immutable `menu_versions` snapshots and temporary service pauses; Phase 17 (migration 16) removed the menu status/version workflow so Admin **Menus** edits current live rows directly and public menus, photos and ordering read those rows immediately (no publish step or version history). Admin **Restaurantes** creates temporary pauses for all/dine-in/takeaway/reservation services with an expiry and optional PT/EN reason, and can end them early; the public site, pickup slots/orders, reservations and QR ordering reflect and enforce active pauses. Customer sites are split into independent apps at `/brasa-de-miraflores/` and `/brasa-quente/`. Most automated test files were removed in Phase 16; the kiosk widget/printer tests were restored in `apps/pos_staff/test`.

## Printing and fiscal documents

Station printing is local-network only: the API queues jobs in PostgreSQL, and a Flutter device on the restaurant LAN claims the job and sends raw ESC/POS bytes to port `9100`. The kiosk also prints customer tickets directly from the kiosk device to a local LAN, Bluetooth or USB printer after checkout (configurable with the admin PIN, with test print and retry on failure). Printing never creates another order or payment; uncertain station sends become **Needs review** instead of blind reprints. See [docs/printing.md](docs/printing.md) for the job flow, kiosk ticket printing, CP858/`€` formatting, hardware compatibility notes, Linux PC and Android tablet checklists, and unverified hardware items.

Receipts are explicitly **non-fiscal development documents** (`fiscal_status: pending_provider`). Certified fiscal invoice integration is pending external provider details and must remain separate from order/payment history.

## Stop and start

```sh
./scripts/stop.sh      # or: make stop      - stop containers, KEEP data
./scripts/start.sh     # or: make start     - start again
./scripts/reset-db.sh  # DESTRUCTIVE: stop and delete all data volumes

# Backup / verified restore (default target is <POSTGRES_DB>_restore)
./scripts/backup-db.sh
./scripts/restore-db.sh backups/<file>.dump --yes
```

Data lives in the Docker named volume `pos-platform_pgdata`, so it survives `stop.sh` / `start.sh`. Only `reset-db.sh` removes it. Nothing has been deployed to any cloud.

## Verification and code generation

Automated test suites were intentionally removed from this repository in Phase 16, except for the kiosk widget and printer tests added in `apps/pos_staff/test`. Use the following static checks, builds and kiosk tests to verify changes locally:

```sh
# Backend
cd backend && gofmt -w . && go build ./... && go vet ./...

# Flutter
cd apps/packages/pos_core && flutter analyze --no-fatal-infos
cd apps/pos_admin && flutter analyze --no-fatal-infos && flutter build macos
cd apps/pos_staff && flutter analyze --no-fatal-infos && flutter test

# Customer websites
make customer-build
# or individually:
cd web/brasa-de-miraflores && npm run build
cd web/brasa-quente && npm run build
```

Customer website checks:

```sh
make customer-build         # builds both apps with TypeScript + Vite
make customer-dev           # prints the two Vite dev server commands
```

Useful commands:

| Command | Purpose |
|---------|---------|
| `make setup` | First-time setup and start |
| `make start` / `make stop` / `make restart` | Control the stack |
| `make logs` / `make ps` | Follow logs / show container status |
| `make dev-api` | Run the Go API on the host against compose PostgreSQL |
| `make customers-install` / `make customer-build` / `make customer-dev` | Install dependencies, build both customer websites, and print their Vite dev server commands |
| `make import-profiles` / `./scripts/import-profiles.sh` | Add the two real restaurant profiles without overwriting existing restaurants (organization must exist, or pass `-owner-email`/`-owner-pin` on a fresh database) |
| `./scripts/backup-db.sh` / `./scripts/restore-db.sh <dump> --yes` | Create a compressed database backup with checksum / verify restore into `<POSTGRES_DB>_restore` |
| `make sqlc` / `make openapi` / `make generate` | Regenerate sqlc code and `openapi/openapi.{yaml,json}` |
| `make dart-client` | Regenerate the Dart API client in `pos_core` (Docker) |
| `make flutter-get` / `make flutter-analyze` | Flutter dependencies and static analysis |
| `make admin-macos` / `make admin-linux` / `make admin-web` / `make staff-apk` | Builds for available targets |

Regenerating code after API/schema changes:

```sh
./scripts/generate.sh              # sqlc + openapi/openapi.yaml + openapi/openapi.json
./scripts/generate-dart-client.sh  # OpenAPI 3.1 JSON -> apps/packages/pos_core/lib/src/generated (Docker, generator v7.28.0)
cd apps/packages/pos_core && dart run build_runner build --delete-conflicting-outputs   # only after Drift table changes
```

## Design and rules

The design system is documented in [docs/design.md](docs/design.md): White `#FFFFFF`, Dark navy `#102A43`, Secondary navy `#163B65`, Blue `#2563EB`, Background `#F5F7FA`, Border `#DCE3EB`, Success `#15803D`, Warning `#D97706`, Error `#DC2626`.

Key constraints preserved throughout: no fictional/demo business data in the operational database; never finalize bills offline; no online payments/card data collection; fiscal issuance separate and pending; printing never creates orders/payments; preserve existing records; local development only, no cloud deployment.

## Repository layout

```
pos-platform/
├── backend/
│   ├── cmd/api/              # API server entrypoint
│   ├── cmd/openapi/          # Writes openapi/openapi.yaml and openapi/openapi.json
│   ├── db/
│   │   ├── migrations/       # Goose SQL migrations (embedded into the binary)
│   │   ├── queries/          # sqlc SQL queries
│   │   └── embed.go
│   ├── internal/
│   │   ├── api/              # Router, auth, business endpoints, WebSocket
│   │   ├── buildinfo/        # Version injected at build time
│   │   ├── config/           # Environment-variable configuration
│   │   ├── database/         # pgx pool, goose runner, sqlc-generated code
│   │   ├── money/            # Integer cents and VAT helpers
│   │   ├── printing/         # ESC/POS/CP858 formatter
│   │   └── qr/               # QR token/payload helpers
│   ├── sqlc.yaml
│   ├── Dockerfile
│   └── go.mod
├── apps/
│   ├── packages/pos_core/    # Shared Flutter package
│   │   ├── lib/src/generated/    # Generated Dart API client (do not edit)
│   │   ├── lib/src/api/          # PosApiConfig, PosApi, ApiConnectionMonitor, PosSocket
│   │   ├── lib/src/local/        # Drift AppDatabase (CachedMenus, LocalDrafts)
│   │   ├── lib/src/printing/     # Local PrintWorker
│   │   ├── lib/src/theme/        # PosColors, tokens, PosTheme
│   │   └── lib/src/widgets/      # Shared widgets
│   ├── pos_admin/            # Flutter Admin app (macOS, Linux, Windows)
│   └── pos_staff/            # Flutter Staff app (Android, iOS) with kiosk terminal and local kiosk printer
├── web/brasa-de-miraflores/  # Independent React customer website (served at /brasa-de-miraflores/)
├── web/brasa-quente/         # Independent React customer website (served at /brasa-quente/)
├── openapi/                  # Generated openapi.yaml + openapi.json
├── scripts/                  # setup, start, stop, reset-db, generate, generate-dart-client, build-customer, import-profiles, backup/restore, deploy-prod
├── docs/
│   ├── getting-started.md    # Step-by-step beginner guide
│   ├── architecture.md       # How the pieces fit together
│   ├── printing.md           # Station printing and kiosk LAN/Bluetooth/USB ticket printing, hardware caveats, checklists
│   ├── customer-ordering.md  # Customer websites, takeaway, kiosk ordering, QR ordering, reservations, deployment and verification
│   ├── reports.md            # Phase 12 management reports, filters, definitions, exports and verification
│   ├── website-content.md    # Phase 13 editable website content, media, profiles and verification
│   ├── operations.md         # Schedules, current menus, pauses, kiosk terminal, KDS holds, dashboard, backups and verification
│   ├── versions.md           # Pinned versions
│   └── design.md             # Palette, typography, spacing, components
├── deploy/
│   ├── Caddyfile                  # HTTPS reverse proxy and static site routing
│   ├── docker-compose.prod.yml    # Production overlay: private DB/API, JSON logs
│   ├── env.production.example     # Production environment template
│   └── README.md                  # Server deployment, update and backup runbook
├── docker-compose.yml        # Shared/local Compose stack
├── Makefile
└── .env.example              # Local development environment template
```

## Environments

| Environment | Machine | Notes |
|-------------|---------|-------|
| Development | Mac (Apple Silicon or Intel) | Docker Desktop; Flutter Admin on macOS; Staff on Android emulator/device |
| Testing / initial server | Linux x86-64 | Docker Engine + Compose plugin; set a real `POSTGRES_PASSWORD`; Flutter Admin on Linux desktop (`flutter build linux` runs on Linux only) |
| Future deployment | Oracle Cloud ARM64 | Same stack; `linux/arm64` images are published for every dependency |

To run on a Linux server, follow [deploy/README.md](deploy/README.md). In short: install Node.js 20+ and Docker Engine + Compose plugin (v2.24+), copy the repository, create `.env` from `deploy/env.production.example` with a strong `POSTGRES_PASSWORD`, set `SITE_ADDRESS` to your domain and the per-restaurant customer base URLs, then run `./scripts/deploy-prod.sh` (or `make prod-up`). The production overlay removes published DB/API ports and Caddy obtains HTTPS certificates automatically. Nothing has been deployed to any cloud and no paid services are required.

## Versions

Pinned and recorded in [docs/versions.md](docs/versions.md): Go 1.27, Chi v5.5.0, Huma v2.41.0, pgx v5.13.0, Goose v3.30.2, sqlc v1.31.1, PostgreSQL 18, Caddy 2.11.9, Alpine 3.25, OpenAPI 3.1.0, Flutter 3.50.4, Dart 3.14.4, Drift 2.36.0, `web_socket_channel` 3.0.3, `material_ui` 1.14.0, OpenAPI Generator CLI v7.28.0, React 19, Vite 6, TypeScript 5.8, Tailwind CSS 4.

## Documentation

- [Getting started](docs/getting-started.md) — install tools, start the stack, run the Flutter apps, verify, stop, troubleshoot, schema and client regeneration
- [Architecture](docs/architecture.md) — backend and Flutter layers, request flow, data model, decisions
- [Customer ordering](docs/customer-ordering.md) — customer websites, takeaway (email/NIF), kiosk ordering, QR table ordering and reservations, API, deployment/Caddy, phone and Linux verification checklists
- [Management reports](docs/reports.md) — Phase 12 report definitions, API filters/timezones, Admin charts/tables, CSV and XLSX exports
- [Website content](docs/website-content.md) — Phase 13 editable restaurant content, opening periods/overrides, media optimization, profiles and publish preview
- [Operations](docs/operations.md) — per-service schedules, current menus, temporary pauses, kiosk terminal and admin PIN controls, menu availability/sharing/bulk prices, image policy, KDS holds/takeaway states, dashboard, reliability, backup/restore and verification
- [Printing](docs/printing.md) — Epson TM-m30II compatibility, station print flow, kiosk LAN/Bluetooth/USB ticket printing, hardware caveats, Linux PC and Android tablet checklists, fiscal pending
- [Versions](docs/versions.md) — pinned versions and upgrade notes
- [Design](docs/design.md) — palette, typography, spacing, components and usage rules
- [OpenAPI](openapi/README.md) — generated spec and how to refresh it and the Dart client
- [Apps](apps/README.md) — Flutter projects overview
