# POS Platform v2

Private repository: https://github.com/franciscoyao/pos-platform-v2

Clone with `git clone https://github.com/franciscoyao/pos-platform-v2.git` and follow [docs/getting-started.md](docs/getting-started.md).

This is the optimized continuation of `franciscoyao/pos-platform` (v1).

Multi-restaurant point-of-sale platform: Go API + PostgreSQL 18 + Caddy + Docker Compose, with Flutter Admin and Staff apps sharing `pos_core` and two independent React + Vite + TypeScript + Tailwind customer websites (Brasa de Miraflores and Brasa Quente). All payments happen in-store; real business data is entered through the Flutter Admin app.

## Performance and reliability (v2)

All existing API contracts and response formats, database data and business rules, UI design/navigation, offline recovery, real-time synchronization, order/payment/VAT/discount/refund/reservation/printing/KDS workflows, and compatibility with deployed apps are preserved.

Measured on ephemeral synthetic localhost test stacks only — no production data was used; full methodology and limitations are in [docs/performance-baseline.md](docs/performance-baseline.md) and [docs/performance-report.md](docs/performance-report.md):

- Batched N+1 database paths across public restaurants, menus, floor, sessions, order writes/resolution, bills, shifts, reports and printing jobs. Examples: public restaurants SQL calls `13 → 7`; session detail `21 → 17`; public takeaway submission `32 → 27`; dine-in order submission `45 → 41`; shift list `~150 → 4` calls for 58 shifts.
- Removed the bill-list per-bill order/table lookup: the 20-restaurant simulation's sustained SQL statements per request fell `20.51 → 11.14`, p95 latency `5,142.97 → 568.17 ms`, and p99 latency `6,372.58 → 773.20 ms`.
- Added additive hot-path indexes in migration `00024_hot_path_indexes.sql` and removed the takeaway/order-event row-lock deadlock using the existing per-restaurant advisory-lock pattern.
- Added negotiated JSON/problem-JSON gzip compression, reducing measured response payload `-89.2%` while preserving identity responses and WebSocket upgrades.
- Exposed optional `DB_MAX_CONNS` (default `32`) to cap PostgreSQL connections.
- Reduced cashier client requests `-9.4%` and payload `-38.1%`; reduced Flutter KDS rebuild churn; reduced React Home transfer by `-30.0%` (Miraflores) and `-7.1%` (Brasa Quente).
- Final 20-restaurant simulation across `normal`, `busy_lunch`, `busy_dinner`, `spike` and `sustained`: zero errors, zero deadlocks, zero rolled-back transactions and zero unexpected WebSocket reconnects. `normal` and `busy_lunch` were healthy; `busy_dinner`, `spike` and `sustained` remained functionally correct but degraded under high history/payload volume and a saturated single-process load generator.
- Speed is improved where queries/requests were reduced; several sub-millisecond microbenchmark differences are noise, response formats are unchanged, and heavy-scenario comfort still requires validation on the target Ryzen 5 7600 / 32 GB server with a non-saturating distributed generator.

## Current status

- **Backend:** Go 1.27 API (Chi + Huma), PostgreSQL 18 + pgx v5.14.1 + sqlc, embedded Goose migrations (`00001`–`00026`), OpenAPI 3.1 (129 `/api/v1` paths), WebSocket live updates, health endpoint and structured production logs.
- **Admin app:** first-time setup, login, live dashboard, restaurant/website content and schedules, current live menus, tables and QR exports, reservations, staff accounts and roles, printers and print-job review, shifts, and settled-only reports with CSV/XLSX export. Owner/manager terminal modes are built in: **Sala & Caixa** (waiter, cashier, online takeaway), **Cozinha** and **Bar** KDS.
- **Staff app:** email + PIN login for operational roles only (`waiter`, `cashier`, `kitchen`, `bar` and dedicated `kiosk`; owner/manager accounts are rejected and use Admin). Targets Android, iOS, macOS, Linux and Windows.
- **Waiter POS:** Mesa/Takeaway-first ordering, table number lookup, additional rounds on an existing session, merge/separate tables by bill items without altering orders or KDS tickets, local drafts, server-priced totals, idempotent sends, and sent-item cancellation restricted to 3 minutes with an owner/manager PIN.
- **Kiosk:** dedicated customer-facing PT/EN mode with photo menu, idle return to the start screen, owner/manager admin PIN for sign-out and printer settings, optional email/NIF checkout, and automatic local ESC/POS customer ticket printing.
- **Customer websites:** two independent PT/EN React sites with restaurant homepage, Dine-In/Takeaway menus, takeaway ordering and tracking, QR table ordering/shared sessions, and table reservations. No online payments or card data.
- **Printing:** server-side station print queue for Epson TM-m30II-compatible printers configured per station as LAN/Wi-Fi, Bluetooth or USB, plus local printer configuration on kiosk and waiter devices supporting LAN on every platform and native Bluetooth/USB transports per platform. Fiscal issuance remains separate and pending.
- **Deployment:** Docker Compose local stack and production overlay under `deploy/`; repository is private on GitHub. `scripts/configure-urls.sh` sets every public URL/API value in one command, and [docs/oracle-cloud-setup.md](docs/oracle-cloud-setup.md) covers a future Oracle Cloud deployment.

Intentionally outside scope: certified fiscal document issuance (see [docs/printing.md](docs/printing.md)), online card payments, and a hosted cloud deployment.

## Download prebuilt apps

Downloadable builds for **POS Admin** and **POS Staff** are published from the v2 repository: https://github.com/franciscoyao/pos-platform-v2/releases/latest. The release workflow (`.github/workflows/release-apps.yml`) builds them with the deployed API base URL compiled in.

- **POS Admin:** macOS, Windows, Linux
- **POS Staff:** macOS, Windows, Linux, and Android APK

Because the repository is private, downloads require a GitHub account with repository access. On macOS, if Gatekeeper blocks the first launch, run `bash scripts/macos-open-pos-app.sh pos_admin` (or `pos_staff`); see [docs/macos-app-install.md](docs/macos-app-install.md) and [docs/macos-signing.md](docs/macos-signing.md) for Apple ID / Developer ID signing. To build and publish a new release with a new API URL compiled in, run `./scripts/configure-urls.sh https://your-domain.example --release v0.2.0` (or dispatch the **Release downloadable apps** workflow `.github/workflows/release-apps.yml` with the API base URL and release tag).

## One-command URL setup

`scripts/configure-urls.sh` updates `SITE_ADDRESS`, `HTTP_PORT`, `HTTPS_PORT`, `APP_ENV`, all `CUSTOMER_BASE_URL*` values and `POSTGRES_PASSWORD` in `.env`, then optionally deploys and/or triggers an app release:

```sh
# On the server: write .env, build both websites, start the production stack
./scripts/configure-urls.sh https://pos.example.com --deploy

# On your Mac: publish downloads with that API URL compiled into the Flutter apps
./scripts/configure-urls.sh https://pos.example.com --release v0.2.0
```

Full Oracle Cloud walkthrough, verification, migration and troubleshooting: [docs/oracle-cloud-setup.md](docs/oracle-cloud-setup.md). A `--release`-only run does not modify your local `.env`; `--deploy` and `--env-file` runs do.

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
| Flutter core | `PosApi`, `ApiConnectionMonitor`, `PosSocket`, Drift cache/drafts, `PrintWorker`, shared device-printer service/dialog, shared terminal pages (Sala & Caixa, Cozinha, Bar KDS) | `apps/packages/pos_core/lib/src` |
| Flutter core | Design system: white workspace, dark navy navigation, blue actions, shared widgets | `apps/packages/pos_core/lib/src/theme`, `lib/src/widgets` |
| Flutter apps | Admin: setup/login, Dashboard, Sala & Caixa, Cozinha/Bar KDS, Restaurantes, Menus, Mesas e QR, Reservas, Equipa, Impressoras, Turnos, Relatórios, Definições | `apps/pos_admin` |
| Flutter apps | Staff: operational-role login, Waiter, Cashier, Kitchen, Bar, dedicated Quiosque kiosk, per-restaurant local waiter printer settings | `apps/pos_staff` |
| Scripts | Setup, start/stop, database backup and verified restore, code generation, customer website build and picture optimizer, URL configuration (`configure-urls.sh`), production deploy wrapper, macOS Gatekeeper helper (`macos-open-pos-app.sh`) and Developer ID sign/notarize helper (`sign-notarize-macos-app.sh`) | `scripts/` |
| Deployment | Caddy config, production Compose overlay, production env template and server runbook | `deploy/` |
| Customer websites | Two independent React + Vite + TypeScript + Tailwind apps (PT/EN): homepage, menus, takeaway cart/checkout/tracking, reservations and QR ordering/session pages | `web/brasa-de-miraflores`, `web/brasa-quente` |

## Quick start (local)

Requirements: Docker Desktop on Mac, or Docker Engine + Compose plugin on Linux, plus Node.js `^20.19.0 || >=22.12.0` (npm) to build the static customer websites. Go and Flutter are only needed for development and running the apps — see [docs/getting-started.md](docs/getting-started.md).

### 1. Start the backend

```sh
cd pos-platform
./scripts/setup.sh
```

The script creates `.env` from `.env.example` if missing, builds both customer apps (`web/brasa-de-miraflores/dist` and `web/brasa-quente/dist`), builds the Docker images, starts PostgreSQL, the API and Caddy, and waits until healthy. Caddy serves each site at its own path prefix with SPA fallback, so direct URLs such as `/brasa-de-miraflores/restaurants/<id>/menu`, `/brasa-quente/order/<reference>` and `/brasa-quente/qr/<restaurantId>?table=<token>` load correctly.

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

Requires Flutter 3.50.4 stable (Dart 3.14.4). The apps default to `API_BASE_URL=http://localhost:8080` (macOS/Linux/Windows desktop and iOS simulator). Android emulators reach the host at `http://10.0.2.2:8080`; physical Android/iOS devices use the host LAN IP, e.g. `--dart-define=API_BASE_URL=http://192.168.1.10:8080`.

```sh
# Admin app (desktop)
cd apps/pos_admin
flutter pub get
flutter run -d macos        # or: flutter run -d linux / -d windows (on that OS)
# Physical/other API host: add --dart-define=API_BASE_URL=http://<host>:8080

# Staff terminal app (Android, iOS and desktop)
cd apps/pos_staff
flutter pub get
flutter run -d macos        # macOS desktop; use -d linux / -d windows on those OSes
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # Android emulator
# iOS simulator: flutter run --dart-define=API_BASE_URL=http://localhost:8080
# Physical device: replace with http://<host-lan-ip>:8080
```

In the Admin app, owners/managers get the terminal modes directly in the sidebar: **Sala & Caixa** (floor orders, bills, history, cash shifts and online takeaway collection), **Cozinha** (Kitchen KDS) and **Bar** (Bar KDS), alongside management sections.

In the Staff app, log in with the staff email + PIN. Available modes depend on the user's role/assignments: **Sala** (Waiter), **Caixa** (Cashier), **Cozinha** (Kitchen KDS), **Bar** (Bar KDS). Owner and manager accounts are rejected by the Staff app and use the Admin app instead; the same terminal pages are shared from `pos_core`. A dedicated account with the **kiosk** role sees only **Quiosque** and opens on the customer start screen. The selected restaurant is remembered locally.

### 3. Typical flow

1. **Admin** → setup/login → create restaurant, hours, zones/tables, menu/categories/products/modifiers, staff users and printer configuration.
2. **Staff → Sala**: choose **Mesa** (dine-in) or **Takeaway** first. For dine-in, enter the table number or tap a floor table: free tables open a new session, occupied tables reopen the existing account, and merged tables open their destination table. Add products with modifiers/notes/courses and send a round to kitchen/bar; use **Adicionar mais itens** to send another round to the same table later. **Juntar mesa** merges another open table into the current account and **Separar** opens an item picker to move selected bill items into that table's own session; merge/separate never rewrite orders, order items, round numbers or KDS tickets. Sent items can only be cancelled within 3 minutes and with an owner/manager PIN (enforced by the API). Menu and drafts are cached in Drift; orders are marked accepted only after server confirmation.
3. **Staff → Cozinha/Bar**: KDS updates live via WebSocket, with actions acknowledge/start/ready/complete/recall and reprint.
4. **Staff → Caixa**: open bill, discounts, split (by item, quantity, equally or amount), in-store payments, close bill, non-fiscal receipt preview/print, refunds, cash shift open/movements/close. The **Takeaway online** tab lists website orders and lets staff pay the bill and mark fully paid orders collected.
5. **Staff → Quiosque** (dedicated kiosk-role login): customer-facing takeaway kiosk with product photos, a PT/EN start screen, 1-minute idle return to start, pickup slots, idempotent checkout with optional email/NIF, and automatic ESC/POS customer ticket printing to a LAN/Bluetooth/USB printer configured behind the admin PIN; payment remains at the counter.
6. **Customer websites**: open the site for a restaurant (`/brasa-de-miraflores/` or `/brasa-quente/`), browse the takeaway menu, choose modifiers and notes, review the persistent cart, choose a pickup slot, enter name/phone/email and place the order (payment at the restaurant on collection only). The confirmation page tracks the reference live via polling.
7. **Admin → Impressoras**: configure the Epson TM-m30II-compatible station printer and print a test page; local devices claim and print queued jobs. The kiosk's customer-ticket printer is configured on the kiosk device via **Impressora** (admin PIN) with LAN, Bluetooth or USB, paper width, auto-print and test print. Waiters configure a per-restaurant printer in Staff **Ajustes → Impressora**.

## Customer ordering and tracking

The two customer websites (`web/brasa-de-miraflores` and `web/brasa-quente`) are independent React, Vite, TypeScript and Tailwind CSS apps; each is PT/EN with a language toggle remembered in the browser and is scoped to its own restaurant. The cart, language and in-flight submission ID are stored locally so refresh/retry is safe. The API recalculates prices and VAT, enforces availability, opening hours/closures and pickup-slot capacity inside transactions, and returns the same order for duplicate submission IDs. Pending orders appear in the station KDS (Kitchen or Bar) for Accept/Reject; acceptance activates the bill, KDS ticket and print jobs. Collection is blocked until the bill is fully paid in-store. Tracking polls the public order endpoint every 5 seconds and stops at terminal states. No online payment or card details are ever collected. See [docs/customer-ordering.md](docs/customer-ordering.md) for the flow, deployment and verification checklists.

**QR table ordering:** printed table QR codes point to `<customer-base-url>/qr/<restaurantId>?table=<token>` (for example `/brasa-de-miraflores/qr/...` or `/brasa-quente/qr/...`, configured with `CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES` / `CUSTOMER_BASE_URL_BRASA_QUENTE`). Guests can order only while staff have an active table session; otherwise the page explains that staff must open the table and never attaches to a closed session. Guests browse the Dine-In menu, choose required modifiers, add notes, send multiple rounds under a shared table session/bill, request the bill, and follow live order/bill updates over `/api/v1/ws/public?session_id=...&after=...` (with snapshot refresh/fallback when the connection drops). The restaurant setting controls whether QR orders require staff approval or go straight to the kitchen. QR orders appear in the KDS pending strip with table/round context; accepting creates/shares the session bill and KDS tickets. No online payment is taken.

**Table reservations:** customers open `<customer-base-url>/restaurants/<restaurantId>/reserve` from the restaurant page, pick a date and party size, choose an available slot and submit name/phone (email and notes optional). Availability and booking are evaluated in the restaurant timezone against opening hours, closures, table capacity, blocks, and active reservation occupancy (`starts_at + duration + buffer`); concurrent requests are serialized so the same table group cannot be double-booked. New bookings are confirmed immediately or remain pending when the restaurant enables manual approval. The confirmation/status page (`/reservation/<cancelToken>`) shows the reference, localized date/time, party, assigned table(s), status and cancellation reason, and lets the customer cancel pending/confirmed reservations. Staff receive persisted reservation events over the WebSocket; Admin manages all bookings/blocks and Waiter can confirm, seat (opening the table session) or mark no-show. Reservations never take payment. See [docs/customer-ordering.md](docs/customer-ordering.md).

**Restaurant content and media:** Admin **Restaurantes** edits each restaurant's PT/EN description and About text, website URL, map link, hours-pending flag/note, weekly opening periods (multiple per day, lunch/dinner), date-specific overrides and holiday closures, and previews the customer website before publishing or hiding the restaurant. All content is stored in PostgreSQL and served through the Go API; the React website contains no hardcoded business content. The public API only exposes restaurants where `website_published` is true and returns timezone-aware `open_status` (`open`, `closed` or `unknown` when hours are pending). Uploaded images are bounded and get thumbnails (`product` 1000/480 px, `logo` 512/192 px, `cover` 1600/640 px, JPEG where appropriate) with `Cache-Control: public, max-age=3600`; the customer site uses thumbnails in lists and the full photo in the modal, while Admin displays previews and Staff/Kitchen/Bar/Cashier screens never download product photos. Restaurant logos, hero and gallery pictures live in `web/<site>/pictures/` — see the README there and run `./scripts/site-pictures.sh`. The optional profile importer adds the supplied real profiles without overwriting existing records:

```sh
./scripts/import-profiles.sh -organization "Restaurantes" -owner-name "Owner" -owner-email "owner@example.test" -owner-pin "1234"
```

**Management reports:** Admin **Relatórios** and `GET /api/v1/reports/sales` calculate real summaries from settled bills only: gross/discount/net sales, VAT, payments, refunds, net received, paid bills, average ticket, daily series, per-restaurant totals, payment methods, VAT by rate and shifts with recomputed expected closing. Filters cover all manageable non-archived restaurants (or one), local date ranges (last 7 days by default, max 366) evaluated in each restaurant timezone, and an optional IANA timezone override; consolidated reports require a single currency. Unpaid bills and their partial payments never affect reports. The page includes summary cards, a daily chart, tables and empty states, plus **Exportar CSV** (UTF-8 with BOM) and **Exportar XLSX** (six-sheet workbook) saved locally without Python. See [docs/reports.md](docs/reports.md).

**Operations, menus and kiosk:** restaurant schedules and date overrides are service-aware (`all`, `dine_in`, `takeaway`, `reservation`) with per-restaurant timezone status; Admin adds estimated prep time, scheduled menus, product availability/daily specials, bulk price editing and shared products with independent location prices; Staff KDS adds ticket/item hold/release, preparation timers, added-item alerts, takeaway no-show/collected actions and ETA. Menus are current live rows saved directly — there is no draft/publish/version workflow or version history. Admin **Restaurantes** creates temporary pauses for all/dine-in/takeaway/reservation services with an expiry and optional PT/EN reason, and can end them early; the public site, pickup slots/orders, reservations and QR ordering reflect and enforce active pauses. Reliability includes connection indicators, same-submission retries, KDS catch-up/reconnect and in-flight action guards. `scripts/backup-db.sh` and `scripts/restore-db.sh` create custom-format dumps with checksums and verify restores into `<POSTGRES_DB>_restore` unless `--database`/`--yes` explicitly name another target; `scripts/backup-scheduled.sh` adds retention and weekly restore verification into an ephemeral `_verify` database, and `scripts/healthcheck.sh` monitors containers, health endpoints, disk, backup age and print-job failures. See [docs/operations.md](docs/operations.md).

**Kiosk terminal:** The kiosk is a dedicated staff role (`kiosk`) with its own login and terminal mode; Admin **Equipa** assigns it. The kiosk opens on a PT/EN start screen where the customer presses **Começar pedido / Start order**; the language is remembered on the device. One minute without activity on the menu, cart or confirmation returns to the start screen and clears the cart without signing out; an idle admin-PIN dialog also closes back to the start screen (typing resets the countdown, and a valid PIN still signs out or opens printer settings). Sign out and printer settings require an owner/manager PIN verified by `POST /api/v1/restaurants/{restaurantId}/verify-admin-pin`. Printer settings are stored locally on the device and support LAN (host/port), Bluetooth and USB through the platform `pos_staff/printer` channel (Android Bluetooth SPP/USB, iOS Bluetooth BLE only with no direct USB, macOS/Linux CUPS queues, Windows print queues and paired Bluetooth COM ports, Linux `/dev/usb/lp*`/BlueZ), 80/58 mm paper, an auto-print toggle and a test print; after checkout the kiosk auto-prints the customer ESC/POS CP858 ticket with retry. Checkout accepts optional email (`customer_email`) and NIF (`customer_nif`, 9 digits), and the customer ticket includes those details.

## Printing and fiscal documents

Station printing is device-local: the API queues jobs in PostgreSQL, and a Flutter device on the restaurant LAN claims the job and sends raw ESC/POS bytes to the printer configured for that station (LAN/Wi-Fi TCP port `9100`, or Bluetooth/USB through the platform `pos_staff/printer` channel when the station device supports it). The kiosk (configurable with the admin PIN) and the Staff waiter terminal (configured per restaurant in **Ajustes → Impressora**) also print directly from the local device to a LAN, Bluetooth or USB printer through the platform `pos_staff/printer` channel: Android Bluetooth SPP/USB, iOS Bluetooth BLE only (no direct USB), macOS/Linux CUPS queues, Windows installed print queues and paired Bluetooth COM ports, and Linux `/dev/usb/lp*`/BlueZ RFCOMM; LAN TCP works on every platform. Kiosk tickets and waiter receipts include test print and retry/error handling. Printing never creates another order or payment; uncertain station sends become **Needs review** instead of blind reprints. See [docs/printing.md](docs/printing.md) for the job flow, platform transports and setup checklists, CP858/`€` formatting, hardware compatibility notes and unverified hardware items.

Receipts are explicitly **non-fiscal development documents** (`fiscal_status: pending_provider`). Certified fiscal invoice integration is pending external provider details and must remain separate from order/payment history.

## Stop and start

```sh
./scripts/stop.sh      # or: make stop      - stop containers, KEEP data
./scripts/start.sh     # or: make start     - start again
./scripts/reset-db.sh  # DESTRUCTIVE: stop and delete all data volumes

# Backup / verified restore (default target is <POSTGRES_DB>_restore)
./scripts/backup-db.sh
./scripts/restore-db.sh backups/<file>.dump --yes
./scripts/verify-backup.sh backups/<file>.dump
./scripts/backup-scheduled.sh
./scripts/healthcheck.sh
```

Data lives in the Docker named volume `pos-platform_pgdata`, so it survives `stop.sh` / `start.sh`. Only `reset-db.sh` removes it. `.env` and `backups/` stay local and git-ignored.

## Verification and code generation

Use the following static checks, builds and health checks to verify changes locally:

```sh
# Backend static checks
cd backend && gofmt -l . && go build ./... && go vet ./...

# Backend tests (ephemeral local Docker PostgreSQL, database pos_test)
./scripts/test-integration.sh

# Flutter
cd apps/packages/pos_core && flutter analyze && flutter test
cd apps/pos_admin && flutter analyze && flutter build macos
cd apps/pos_staff && flutter analyze && flutter build macos
# Also available on matching toolchains: flutter build apk / flutter build ios --simulator
# Linux/Windows desktop builds must run on their matching operating systems.

# Customer websites
make customer-build
# or individually:
cd web/brasa-de-miraflores && npm test && npm run build
cd web/brasa-quente && npm test && npm run build

# Performance benchmarks (ephemeral localhost *_test databases; never production)
./scripts/perf-baseline.sh
./scripts/perf-frontend.sh
./scripts/perf-simulation.sh

# Stack health
docker compose ps
curl -fsS http://localhost/api/v1/health
curl -fsSI http://localhost/brasa-de-miraflores/
curl -fsSI http://localhost/brasa-quente/
```

Useful commands:

| Command | Purpose |
|---------|---------|
| `make setup` | First-time setup and start |
| `make start` / `make stop` / `make restart` | Control the stack |
| `make logs` / `make ps` | Follow logs / show container status |
| `make dev-api` | Run the Go API on the host against compose PostgreSQL |
| `make customers-install` / `make customer-build` / `make customer-dev` | Install dependencies, build both customer websites, and print their Vite dev server commands |
| `make site-pictures` / `make site-pictures-optimize` | Show/missing website pictures, or optimize and rebuild them |
| `make import-profiles` / `./scripts/import-profiles.sh` | Add the two real restaurant profiles without overwriting existing restaurants (organization must exist, or pass `-owner-email`/`-owner-pin` on a fresh database) |
| `./scripts/backup-db.sh` / `./scripts/restore-db.sh <dump> --yes` | Create a compressed database backup with checksum / verify restore into `<POSTGRES_DB>_restore` |
| `./scripts/backup-scheduled.sh` / `./scripts/verify-backup.sh <dump>` / `./scripts/healthcheck.sh` | Scheduled backup with retention and weekly restore verification / isolated restore test / host health + backup + print-job monitor |
| `make sqlc` / `make openapi` / `make generate` | Regenerate sqlc code and `openapi/openapi.{yaml,json}` |
| `make dart-client` | Regenerate the Dart API client in `pos_core` (Docker) |
| `make flutter-get` / `make flutter-analyze` | Flutter dependencies and static analysis |
| `make admin-macos` / `make admin-linux` / `make admin-web` | Build Admin for available targets |
| `make staff-apk` / `make staff-ios` / `make staff-macos` / `make staff-linux` / `make staff-windows` | Build Staff for each platform (use its matching OS/toolchain) |

Regenerating code after API/schema changes:

```sh
./scripts/generate.sh              # sqlc + openapi/openapi.yaml + openapi/openapi.json
./scripts/generate-dart-client.sh  # OpenAPI 3.1 JSON -> apps/packages/pos_core/lib/src/generated (Docker, generator v7.28.0)
cd apps/packages/pos_core && dart run build_runner build --delete-conflicting-outputs   # only after Drift table changes
```

## Design and rules

The design system is documented in [docs/design.md](docs/design.md): White `#FFFFFF`, Dark navy `#102A43`, Secondary navy `#163B65`, Blue `#2563EB`, Background `#F5F7FA`, Border `#DCE3EB`, Success `#15803D`, Warning `#D97706`, Error `#DC2626`.

Key constraints preserved throughout: no fictional/demo business data in the operational database; never finalize bills offline; no online payments/card data collection; fiscal issuance separate and pending; printing never creates orders/payments; preserve existing records; local development unless deployed via the production runbook.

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
│   │   ├── lib/ops.dart                   # Public ops library (shared terminal pages)
│   │   ├── lib/src/generated/             # Generated Dart API client (do not edit)
│   │   ├── lib/src/api/                   # PosApiConfig, PosApi, ApiConnectionMonitor, PosSocket
│   │   ├── lib/src/local/                 # Drift AppDatabase (CachedMenus, LocalDrafts)
│   │   ├── lib/src/ops/                   # Shared Waiter/Cashier/KDS pages and waiter flow
│   │   ├── lib/src/printing/              # Station PrintWorker + DevicePrinterService
│   │   ├── lib/src/theme/                 # PosColors, tokens, PosTheme
│   │   └── lib/src/widgets/               # Shared widgets + DevicePrinterDialog
│   ├── pos_admin/            # Flutter Admin app (macOS, Linux, Windows)
│   └── pos_staff/            # Flutter Staff app (Android, iOS, macOS, Linux, Windows) with kiosk + local printer channels
├── web/brasa-de-miraflores/  # Independent React customer website (served at /brasa-de-miraflores/)
├── web/brasa-quente/         # Independent React customer website (served at /brasa-quente/)
├── openapi/                  # Generated openapi.yaml + openapi.json (128 /api/v1 paths)
├── scripts/                  # setup/start/stop, generate, build-customer, site-pictures, import-profiles, backup/restore, deploy-prod, configure-urls, macOS signing helpers, test-integration, perf-baseline/frontend/simulation
├── docs/
│   ├── getting-started.md    # Step-by-step beginner guide
│   ├── architecture.md       # How the pieces fit together
│   ├── printing.md           # Station and local kiosk/waiter LAN/Bluetooth/USB printing, hardware caveats, checklists
│   ├── customer-ordering.md  # Customer websites, takeaway, kiosk ordering, QR ordering, reservations, deployment and verification
│   ├── reports.md            # Management reports, filters, definitions and exports
│   ├── website-content.md    # Editable website content, media, profiles and verification
│   ├── operations.md         # Schedules, current menus, pauses, kiosk terminal, KDS holds, dashboard, backups
│   ├── oracle-cloud-setup.md # One-command URL/API setup and future Oracle Cloud deployment guide
│   ├── macos-app-install.md  # Opening ad-hoc signed macOS releases (Gatekeeper helper)
│   ├── macos-signing.md      # Apple ID vs Developer ID, signing, notarization, stapling and CI secrets
│   ├── versions.md           # Pinned versions and verification environment
│   ├── performance-baseline.md # Pre-optimization measurements and methodology
│   ├── performance-report.md # Optimization results, tests, bottlenecks and real-hardware checklist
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
| Development | Mac (Apple Silicon or Intel) | Docker Desktop; Flutter Admin on macOS; Staff on Android emulator/device, iOS simulator or macOS desktop |
| Testing / initial server | Linux x86-64 | Docker Engine + Compose plugin; set a real `POSTGRES_PASSWORD`; Flutter Admin/Staff on Linux desktop (`flutter build linux` runs on Linux only) |
| Future deployment | Oracle Cloud ARM64 | Same stack; `linux/arm64` images are published for every dependency; follow [docs/oracle-cloud-setup.md](docs/oracle-cloud-setup.md) |

To run on a Linux server, follow [deploy/README.md](deploy/README.md) or the Oracle Cloud walkthrough in [docs/oracle-cloud-setup.md](docs/oracle-cloud-setup.md). In short: install Node.js `^20.19.0 || >=22.12.0` and Docker Engine + Compose plugin (v2.24+), copy the repository, then run `./scripts/configure-urls.sh https://your-domain.example --deploy` (writes `.env` with a generated strong `POSTGRES_PASSWORD` and all URL values, builds the websites and starts the stack) or configure `.env` manually from `deploy/env.production.example` and run `./scripts/deploy-prod.sh` (or `make prod-up`). The production overlay removes published DB/API ports and Caddy obtains HTTPS certificates automatically. No paid services are required.

## Versions

Pinned and recorded in [docs/versions.md](docs/versions.md): Go 1.27, Chi v5.5.0, Huma v2.41.0, pgx v5.14.1, Goose v3.30.2, sqlc v1.31.1, PostgreSQL 18, Caddy 2.11.9, Alpine 3.25, OpenAPI 3.1.0, Flutter 3.50.4, Dart 3.14.4, Drift 2.36.0, `web_socket_channel` 3.0.3, `material_ui` 1.14.0, OpenAPI Generator CLI v7.28.0, React 19, Vite 8.4.6, TypeScript 7.1.2, Tailwind CSS 4.

## Documentation

- [Getting started](docs/getting-started.md) — install tools, start the stack, run the Flutter apps, verify, stop, troubleshoot, schema and client regeneration
- [Architecture](docs/architecture.md) — backend and Flutter layers, request flow, data model, decisions
- [Customer ordering](docs/customer-ordering.md) — customer websites, takeaway (email/NIF), kiosk ordering, QR table ordering and reservations, API, deployment/Caddy, phone and Linux verification checklists
- [Management reports](docs/reports.md) — report definitions, API filters/timezones, Admin charts/tables, CSV and XLSX exports
- [Website content](docs/website-content.md) — editable restaurant content, opening periods/overrides, media optimization, profiles and publish preview
- [Operations](docs/operations.md) — per-service schedules, current menus, temporary pauses, kiosk terminal and admin PIN controls, menu availability/sharing/bulk prices, image policy, KDS holds/takeaway states, dashboard, reliability, backup/restore and verification
- [Printing](docs/printing.md) — Epson TM-m30II compatibility, station print flow, kiosk and waiter LAN/Bluetooth/USB printing, platform setup checklists, hardware caveats, fiscal pending
- [Oracle Cloud setup](docs/oracle-cloud-setup.md) — one-command URL/API configuration (`scripts/configure-urls.sh`), Oracle VM setup, DNS/firewall, deploy, verification, migration, app release, backups and troubleshooting
- [Opening POS apps on macOS](docs/macos-app-install.md) — Gatekeeper workaround for ad-hoc signed releases
- [macOS signing and notarization](docs/macos-signing.md) — free Apple ID vs paid Developer ID, certificate creation, notarytool, stapling, helper script and GitHub Actions secrets
- [Performance baseline](docs/performance-baseline.md) — pre-optimization API, database, frontend and simulation methodology
- [Performance report](docs/performance-report.md) — measured improvements, 20-restaurant simulation, hardware profile, remaining bottlenecks and real-hardware tests
- [Versions](docs/versions.md) — pinned versions and verification environment
- [Design](docs/design.md) — palette, typography, spacing, components and usage rules
- [OpenAPI](openapi/README.md) — generated spec and how to refresh it and the Dart client
- [Apps](apps/README.md) — Flutter projects overview
