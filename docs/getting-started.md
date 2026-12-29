# Getting started

A step-by-step guide for setting up POS Platform on your machine. You do not need to know Go to run the stack - Docker does everything.

## 1. What you need

| Tool | Needed for | Install |
|------|-----------|---------|
| Docker Desktop (Mac) or Docker Engine + Compose plugin (Linux) | Running the whole stack; regenerating the Dart API client | See below |
| Git | Getting the code | `brew install git` or `sudo apt install git` |
| Node.js `^20.19.0 \|\| >=22.12.0` (npm) | Building the two customer websites (`web/brasa-de-miraflores`, `web/brasa-quente`) | `brew install node` or https://nodejs.org/ |
| Go 1.27+ | Optional: running the API on your host, static checks, installing sqlc/goose | `brew install go` or https://go.dev/dl/ |
| Flutter 3.50.4 (stable, includes Dart 3.14.4) | Optional: running the Admin and Staff apps, analysis and builds | https://docs.flutter.dev/get-started/install |
| Xcode + CocoaPods | Optional: macOS Admin/Staff builds, iOS runs | Mac App Store + `brew install cocoapods` |
| Android Studio + Android SDK | Optional: Android Admin/Staff builds | https://developer.android.com/studio |
| Linux desktop toolchain | Optional: Linux desktop builds | Clang, CMake, Ninja, GTK 3 (`flutter doctor` lists missing packages) |
| Visual Studio (Desktop C++) | Optional: Windows desktop builds | Install the C++ desktop workload on Windows |

`sqlc` and `goose` CLIs are **optional** and only used when you change the database schema. The migration files are applied automatically by the API, and sqlc-generated code is already committed.

### Install Docker

**Mac**

1. Install Docker Desktop: `brew install --cask docker` (or download from https://www.docker.com/products/docker-desktop/).
2. Open Docker Desktop once and wait until it says "Docker Desktop is running".
3. Check in a terminal:

```sh
docker --version
docker compose version
```

**Linux (x86-64 or ARM64)**

Install Docker Engine and the Compose plugin by following https://docs.docker.com/engine/install/ for your distribution, then make sure your user can run Docker without `sudo` (add yourself to the `docker` group and log in again). Check with `docker --version` and `docker compose version`.

### Install Go (optional)

```sh
# macOS
brew install go

# verify (1.27 or newer)
go version
```

On Linux, download the archive for your architecture from https://go.dev/dl/ and follow the install instructions there.

### Install sqlc and goose (optional, only for schema work)

```sh
./scripts/install-dev-tools.sh
```

This installs the pinned versions (sqlc v1.31.1, goose v3.30.2) into `$(go env GOPATH)/bin`. Add that directory to your PATH if the scripts say the command is not found:

```sh
export PATH="$(go env GOPATH)/bin:$PATH"
```

## 2. Start the stack

```sh
cd pos-platform
./scripts/setup.sh
```

What the script does:

1. Checks that Docker, the Compose plugin and npm are installed and that Docker is running.
2. Copies `.env.example` to `.env` if you do not have a `.env` yet (`.env` is git-ignored).
3. Runs `./scripts/build-customer.sh`, which installs npm dependencies when needed (`npm ci`) and builds both static customer websites into `web/brasa-de-miraflores/dist` and `web/brasa-quente/dist`.
4. Runs `docker compose up -d --build --wait`, which builds the API image and starts `db`, `api` and `caddy` in dependency order, waiting until the health checks pass.
5. Prints the URLs to open.

The first run takes a few minutes because Docker downloads and builds images. Later runs are fast.

## 3. Verify it works

Open http://localhost/api/v1/health in a browser, or run:

```sh
curl http://localhost/api/v1/health
```

Expected response:

```json
{"status":"ok","database":"ok","version":"0.1.0","time":"2026-12-23T03:35:54.758486386Z"}
```

Other things to check:

- http://localhost/brasa-de-miraflores/ - the Brasa de Miraflores customer website (homepage, menus, cart, checkout, tracking, reservations and QR ordering), served by Caddy from `web/brasa-de-miraflores/dist`.
- http://localhost/brasa-quente/ - the independent Brasa Quente customer website, served from `web/brasa-quente/dist`. `http://localhost/` redirects to Miraflores. Direct deep links such as `/brasa-de-miraflores/restaurants/<id>/menu` and `/brasa-quente/order/<reference>` load thanks to the SPA fallback.
- http://localhost/api/docs - interactive OpenAPI documentation.
- http://localhost/api/openapi.yaml - the OpenAPI 3.1 document.

On first start the API applies all embedded migrations (organizations, restaurants, staff including the `kiosk` role, menus/modifiers, tables, ordering, billing, printing and customer ordering settings). The operational tables are intentionally empty until you complete first-time setup in Admin and enter real data. You can confirm:

```sh
docker compose exec db psql -U pos -d pos_platform \
  -c "SELECT count(*) AS organizations FROM organizations;" \
  -c "SELECT count(*) AS restaurants FROM restaurants;" \
  -c "SELECT count(*) AS orders FROM orders;"
```

## 4. Everyday commands

```sh
./scripts/start.sh      # start (builds if needed, waits for health)
./scripts/stop.sh       # stop containers; database data is kept in the pgdata volume
./scripts/reset-db.sh   # DESTRUCTIVE: also deletes the database and Caddy volumes
docker compose logs -f api
docker compose ps
```

The same commands are available through `make start`, `make stop`, `make logs`, `make ps`, `make reset-db`.

Your data survives `stop.sh` and `start.sh` because PostgreSQL stores it in the Docker named volume `pos-platform_pgdata`.

## 5. Configuration

All settings have working local defaults. Edit `.env` to change them; `.env` is read automatically by Docker Compose.

| Variable | Default | Used by | Meaning |
|----------|---------|---------|---------|
| `POSTGRES_USER` | `pos` | db, api | Database user |
| `POSTGRES_PASSWORD` | `pos_local_dev_password` | db, api | Database password - **change for any shared/server use** |
| `POSTGRES_DB` | `pos_platform` | db, api | Database name |
| `POSTGRES_PORT` | `5432` | compose | Host port for direct DB access (bound to 127.0.0.1) |
| `APP_ENV` | `development` | api | `development` = text logs; anything else = JSON logs |
| `APP_VERSION` | `0.1.0` | api build | Build version reported by `/api/v1/health` |
| `API_PORT` | `8080` | compose | Host port for the API container directly (bound to 127.0.0.1) |
| `DB_SSLMODE` | `disable` | api | PostgreSQL TLS mode (`require` for managed databases) |
| `SITE_ADDRESS` | `:80` | caddy | Public site address; a domain name enables automatic HTTPS |
| `HTTP_PORT` | `80` | compose | Host port mapped to Caddy's port 80 |
| `HTTPS_PORT` | `443` | compose | Host port mapped to Caddy's port 443 |

When running the API directly on your host (`go run ./cmd/api`), it reads `APP_ENV`, `HTTP_ADDR`, `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` and `DB_SSLMODE`. The defaults already point at `localhost:5432` with the compose credentials, so no environment variables are required for local work.

## 6. Developing the backend

Run the database in Docker and the API on your host for a quick edit-run cycle:

```sh
docker compose up -d --wait db
cd backend
go run ./cmd/api
```

The API listens on `:8080`, connects to `localhost:5432`, applies pending migrations and logs every request. Use `HTTP_ADDR=:8090 go run ./cmd/api` if port 8080 is taken. Stop it with Ctrl+C.

Run the static checks:

```sh
cd backend
gofmt -w .
go build ./...
go vet ./...
```

No automated test suite is shipped in this deployment-ready tree; use the static checks, platform builds and live health checks below.

## 7. Changing the database schema

1. Add a new migration file to `backend/db/migrations/`, e.g. `00024_add_example.sql` (the current schema includes migrations `00001`–`00023`). Always create both sections:

   ```sql
   -- +goose Up
   CREATE TABLE ...;

   -- +goose Down
   DROP TABLE ...;
   ```

2. Add or edit queries in `backend/db/queries/` (sqlc annotations such as `-- name: ListMenuItems :many`).
3. Regenerate the Go code and the OpenAPI document:

   ```sh
   ./scripts/generate.sh
   ```

4. Restart the API (`./scripts/start.sh`, or restart `go run`). The new migration is applied automatically and logged. Already applied migrations are never re-run.

You can also use the goose CLI for manual control, for example:

```sh
export PATH="$(go env GOPATH)/bin:$PATH"
export DB_URL="postgres://pos:pos_local_dev_password@127.0.0.1:5432/pos_platform?sslmode=disable"
goose -dir backend/db/migrations postgres "$DB_URL" status
goose -dir backend/db/migrations postgres "$DB_URL" down
goose -dir backend/db/migrations postgres "$DB_URL" up
```

## 8. Troubleshooting

**"Docker is not running"** - start Docker Desktop on Mac, or `sudo systemctl start docker` on Linux.

**Port 80 already in use** - another web server is running. Set `HTTP_PORT=8081` in `.env`, run `./scripts/start.sh` again and use http://localhost:8081. Similarly set `API_PORT` or `POSTGRES_PORT` if 8080 or 5432 are taken.

**API container is unhealthy** - look at `docker compose logs api`. Typical causes: database password in `.env` changed after the volume was created (either restore the old password or run `./scripts/reset-db.sh` to start fresh), or the database is still starting (wait and check `docker compose ps`).

**`/api/v1/health` returns 503** - the API is running but cannot reach PostgreSQL. Check `docker compose ps` and `docker compose logs db`.

**Changes to the API are not visible** - `./scripts/start.sh` rebuilds images. If you only ran `docker compose up -d`, add `--build`.

**`sqlc: command not found`** - run `./scripts/install-dev-tools.sh` and add `$(go env GOPATH)/bin` to your PATH.

**Flutter app shows "Offline"** - the app cannot reach the API. Start the backend with `./scripts/start.sh`, then confirm `curl http://localhost:8080/api/v1/health` works and that the app was started with the right `API_BASE_URL` (Android emulators use `http://10.0.2.2:8080`). Press **Refresh** in the app after fixing the cause.

**Flutter app shows "API degraded"** - the API answered with an error (for example HTTP 503 because PostgreSQL is not healthy). Check `docker compose ps` and `docker compose logs db api`.

**`flutter build apk` fails with `cmdline-tools component is missing` or unknown Android licenses** - run `flutter doctor --android-licenses` and accept the licenses; if `sdkmanager` is missing, install Android Studio (or the Android command-line tools) and open it once. `flutter doctor -v` shows what is still missing. The macOS Admin build and static analysis do not need the Android SDK.

**`flutter build linux` / `flutter build windows` is unavailable on macOS** - desktop builds must run on the matching operating system (Linux needs Clang, CMake, Ninja and GTK 3; Windows needs Visual Studio with the Desktop C++ workload). On macOS use `flutter build macos`.

**Dart client generation fails** - `./scripts/generate-dart-client.sh` needs Docker running and `openapi/openapi.json` present. Regenerate the spec first with `make openapi`.

**Full reset** - `./scripts/reset-db.sh` deletes the containers and all volumes. The next `./scripts/start.sh` recreates an empty, migrated database.

## 9. Customer websites

There are two independent customer apps, both React 19 + Vite 8 + TypeScript 7 + Tailwind CSS:

- `web/brasa-de-miraflores` — served by Caddy at http://localhost/brasa-de-miraflores/
- `web/brasa-quente` — served by Caddy at http://localhost/brasa-quente/

Each has its own package.json, Vite config, base path, branding and build output; `http://localhost/` redirects to Miraflores.

```sh
cd web/brasa-de-miraflores && npm ci && npm run build
cd ../brasa-quente && npm ci && npm run build
# or from the repo root: make customers-install, make customer-build
```

For frontend development with hot reload:

```sh
cd web/brasa-de-miraflores && npm run dev   # http://localhost:5173/brasa-de-miraflores/
cd web/brasa-quente && npm run dev          # http://localhost:5174/brasa-quente/
```

Both dev servers proxy `/api` to `http://localhost:8080`. Each site uses a warm cream/tomato-red/amber editorial style with its restaurant logo, hero, gallery and optional product pictures bundled from `web/<site>/pictures/` and PT/EN language switching. The takeaway flow is: restaurant homepage → menu (search, categories, modifiers, allergens, sold-out, scheduled menus) → persistent cart → checkout with pickup date/time slot, name, phone and email → confirmation/tracking. Payment is always at the restaurant on collection; no card data or online payment is collected. Duplicate submission IDs are prevented in the browser and server. Menus are served from current live rows and inactive/out-of-schedule menus and temporary service pauses are reflected on the sites. The dedicated Staff **Quiosque** login offers the same takeaway ordering with optional email/NIF and local ticket printing (section 12a).

Staff handling:

- **Cozinha/Bar KDS**: pending website orders appear in an amber strip at the top. **Aceitar** creates the bill, KDS tickets and print jobs; **Rejeitar** asks for a reason shown to the customer. Accepted orders continue through normal KDS columns, which updates customer tracking.
- **Caixa → Takeaway online**: lists website orders. Pay the bill under **Contas** first; **Marcar recolhido** stays disabled until the bill is fully paid.

Deployment notes: `./scripts/build-customer.sh` builds both dist folders; `docker-compose.yml` mounts them into Caddy at `/srv/brasa-de-miraflores` and `/srv/brasa-quente`; `deploy/Caddyfile` serves each under its path prefix with `try_files {path} /index.html` for direct deep links. `./scripts/start.sh` also rebuilds them before starting Compose. Full checklist, API endpoints and Mac/Linux verification are in [customer-ordering.md](customer-ordering.md); server deployment steps are in [deploy/README.md](../deploy/README.md).

## 10. QR table ordering (Phase 10)

QR table ordering uses the same customer website and API. In Admin open a restaurant and enable **Pedidos por QR**; choose whether QR orders require staff approval (`Aprovar manualmente pedidos QR`). In **Mesas**, download a table's PNG/PDF or generate the all-tables printable sheet; the QR payload points to the restaurant's configured customer base URL plus `/qr/<restaurantId>?table=<token>` (for example `/brasa-de-miraflores/qr/...` or `/brasa-quente/qr/...`, via `CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES` / `CUSTOMER_BASE_URL_BRASA_QUENTE`).

Guest flow: scan the QR → the page shows the restaurant, table number and Dine-In menu (modifiers, notes, sold out, PT/EN). If no table session is open, the page explains that staff must open the table and refreshes when they do; it never joins a closed session. Once open, any number of guests can add rounds to the same table session and shared bill. **Request bill** marks the table `bill_requested`, notifies staff, blocks further ordering, and shows paid/remaining after staff record in-store payment. Keep the session page open for live order/bill updates over the public WebSocket; if Wi-Fi drops, the page shows a reconnecting warning and catches up from the last persisted event ID and snapshot refresh.

Staff flow: pending QR orders (when approval is required) appear in the Kitchen/Bar KDS pending strip with a `QR · Mesa <label>` badge, table/round line and Accept/Reject actions. Accepted QR rounds share the table bill and generate KDS tickets/print jobs. The Waiter floor refreshes periodically so tables needing attention show `Conta pedida`; Cashier records payment and closes the bill as usual. No online payment or card details are ever collected.

Admin QR exports use the same printable cards; the QR token stays stable unless the table is changed. Mobile/LAN test: open `/brasa-de-miraflores/qr/<restaurantId>?table=<token>` (or the matching site path) on a phone on the same Wi-Fi or scan the printed PDF. Linux server: use the same `./scripts/start.sh` flow; Caddy serves the static SPA for `/qr/...` deep links. Full API, rules and checklists are in [customer-ordering.md](customer-ordering.md).

## 11. Table reservations (Phase 11)

Customers open their restaurant site and choose **Reservar Mesa** (`/restaurants/<id>/reserve` under the site's base path) to pick a date and party size, see server-calculated available times in the restaurant timezone, and book with name and phone (email/notes optional). The confirmation/status page at `/reservation/<token>` shows the reference, table(s), status and cancellation option.

In Admin open **Reservas** to see the calendar or list for a local date range, filter by status and search by name/phone/email/reference, create phone bookings, assign tables (or let the server auto-assign, including same-zone combinations), edit/confirm/cancel/no-show/complete, and manage blocked periods. Reservation duration/buffer/slot step/max-ahead days/party bounds and manual approval are configured in **Restaurantes → Editar**.

In Staff **Sala**, the **Reservas e chegadas** panel lists pending/confirmed arrivals for today. **Confirmar** confirms pending bookings, **Sentar** opens the table session (and selects it), and **Não compareceu** marks no-show. Reservation status never finalizes a bill or takes payment; payments remain in-store.

Verification from the browser: create a reservation, open `/reservation/<token>` and cancel it, or use `curl` against `/api/v1/public/restaurants/<id>/reservation-availability?date=...&party_size=2`. Active reservation pauses disable booking and return a clear notice.

## 12. Management reports and analytics (Phase 12)

In Admin open **Relatórios**. The page loads `GET /api/v1/reports/sales` for the last 7 local days across all active restaurants by default. Filter by restaurant, `De`/`Até` dates (`AAAA-MM-DD`) and an optional IANA timezone (for example `Europe/Lisbon`), then press **Aplicar filtros**. With several restaurants and no timezone override, each restaurant's own timezone defines its day boundaries and consolidated reports require the restaurants to share a currency.

The report counts only settled bills (`paid`/`closed`): unpaid bills and their partial payments are excluded. It shows gross sales, discounts, net sales, VAT, payments, refunds, net received, paid bills, average ticket, a daily net-sales chart and daily, restaurant, payment-method and VAT tables, plus shifts with expected/recorded/counted closing and difference. If the period has no settled sales or shifts, the page shows an honest empty state.

**Exportar CSV** saves `relatorio-vendas_<from>_<to>.csv` (UTF-8 with BOM) and **Exportar XLSX** saves a six-sheet workbook `relatorio-vendas_<from>_<to>.xlsx` locally, without Python, to `~/Downloads` when it exists or the system temporary directory. See [reports.md](reports.md) for metric definitions, the API and verification.

## 12a. Operations, kiosk and backups (Phases 14–17 and kiosk terminal)

- **Admin → Restaurantes → Editar:** set `Tempo de preparação (min)` and edit weekly hours/date overrides per service (`all`, `dine_in`, `takeaway`, `reservation`). The public API computes dine-in and takeaway open status independently in the restaurant timezone. Logo and cover images stay bundled in the customer websites.
- **Admin → Menus:** edits categories/subcategories, products (PT/EN fields, photos, modifiers, sold-out/published, availability dates/days/time windows, **Especial do dia**), **Horário do menu** (active/date range/weekdays), **Editar preços** (bulk pricing) and shared products with independent prices. Menus are current live rows saved directly — there is no draft/publish/archive step or version history, and edits appear immediately on the customer sites and ordering.
- **Admin → Dashboard:** choose `Todos` or one restaurant; cards show real tables, kitchen active/delayed tickets, oldest ticket minutes, open cash shifts/float/cash sales, pending customer orders and ready takeaway orders.
- **Staff → Cozinha/Bar:** tickets/items can be held/released; held tickets block actions until released. Timers show time in preparation; newly added items are flagged; takeaway cards show estimated pickup and allow no-show/collected actions.
- **Staff → Quiosque** (dedicated `kiosk` role, assigned in **Admin → Equipa**): PT/EN start screen, customer-facing takeaway ordering with photos, pickup slots, required name/phone and optional validated email/NIF, and retry-safe checkout with payment at the counter. One minute idle returns to the start screen and clears the cart without signing out or asking for a PIN. **Sair** and **Impressora** require an owner/manager admin PIN (`POST /api/v1/restaurants/{id}/verify-admin-pin`); the PIN dialog closes back to the start screen after one idle minute. Local printer settings support LAN, Bluetooth and USB through the platform `pos_staff/printer` channel (Android Bluetooth SPP/USB, iOS Bluetooth BLE only with no direct USB, macOS/Linux CUPS queues, Windows installed print queues and paired Bluetooth COM ports, Linux `/dev/usb/lp*`/BlueZ), 80/58 mm, auto-print and test print; the ESC/POS CP858 customer ticket auto-prints after checkout with retry on failure and never re-creates the order. Waiter/Kitchen/Bar/Cashier remain text-only.
- **Backups:** `./scripts/backup-db.sh` writes a custom-format dump plus checksum; `./scripts/restore-db.sh <dump> --yes` restores into `<POSTGRES_DB>_restore` by default and verifies row/migration counts. See [operations.md](operations.md) for the Linux checklist.

Temporary pauses are managed in **Admin → Restaurantes → Pausas temporárias**. Verify with `make customer-build`, `cd apps/pos_staff && flutter analyze`, and the manual browser checks in [customer-ordering.md](customer-ordering.md).

## 13. Flutter apps

Three Flutter projects (Flutter 3.50.4 stable / Dart 3.14.4):

| Project | Purpose |
|---------|---------|
| `apps/packages/pos_core/` | Shared package: generated API client, API + WebSocket connection handling, Drift SQLite menu cache/drafts/preferences, local `PrintWorker`, theme, widgets and shared terminal pages (Sala & Caixa, Cozinha, Bar KDS) |
| `apps/pos_admin/` | Admin app: setup/login, Dashboard, Sala & Caixa (waiter floor, bills, history, cash shifts, online takeaway), Cozinha and Bar KDS, Restaurantes, Menus, Mesas e QR, Reservas, Equipa (including `kiosk` role), Impressoras, Turnos, Relatórios (CSV/XLSX export), Definições (macOS, Linux, Windows targets) |
| `apps/pos_staff/` | Staff app: email/PIN login for operational roles (owner/manager accounts are rejected and use Admin), Waiter/Sala POS with reservation arrivals, Kitchen/Bar KDS, Cashier billing/shifts/printing (shared terminal pages) and Kiosk/Quiosque terminal (Android, iOS, macOS, Linux and Windows targets) |

Everything is driven by the live Go API and PostgreSQL. No fictional restaurants, menus, staff, orders or sales are bundled. An empty database opens first-time setup in Admin.

### Install Flutter

1. Install Flutter from https://docs.flutter.dev/get-started/install (stable channel).
2. Verify:

   ```sh
   flutter --version        # Flutter 3.50.4, Dart 3.14.4
   flutter doctor           # fix anything marked with an [X] for the targets you need
   flutter devices
   ```

For macOS desktop builds you need Xcode with its command-line tools and CocoaPods. For Android builds you need Android Studio / the Android SDK and accepted licenses (`flutter doctor --android-licenses`). For Linux desktop builds you need Linux with the desktop toolchain installed; for Windows desktop builds you need Windows with Visual Studio's Desktop C++ workload.

### Run the Admin app

Start the backend first (section 2), then:

```sh
cd apps/pos_admin
flutter pub get
flutter run -d macos                                   # macOS desktop
# flutter run -d linux                                 # Linux desktop (on Linux)
# flutter run -d windows                               # Windows desktop (on Windows)
# flutter run -d macos --dart-define=API_BASE_URL=http://localhost:8080
```

The default API base URL is `http://localhost:8080`, so the app connects to the stack running on the same machine. On a fresh database it shows first-time setup (organization, owner account, first restaurant and lunch/dinner hours). After login it shows the real dashboard, the operational terminal sections (**Sala & Caixa**, **Cozinha**, **Bar**) and the management pages. The sidebar footer and app bar show the connection indicator.

### Run the Staff app

```sh
cd apps/pos_staff
flutter pub get

# Android emulator: 10.0.2.2 is the host machine as seen from the emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080

# iOS simulator (on macOS)
flutter run --dart-define=API_BASE_URL=http://localhost:8080

# Desktop: macOS on macOS, Linux on Linux, Windows on Windows
flutter run -d macos
# flutter run -d linux
# flutter run -d windows

# USB-connected Android device: forward the host port, then run with the default URL
adb reverse tcp:8080 tcp:8080
flutter run
```

`API_BASE_URL` is read at compile time through `--dart-define` (the default stays `http://localhost:8080`). On a physical Android or iOS device use the host LAN IP (for example `http://192.168.1.10:8080`); the main Android manifest includes internet/network permissions, Bluetooth/USB permissions for kiosk/waiter printing and cleartext support for local testing. macOS Staff builds include the App Sandbox `com.apple.security.network.client` and `com.apple.security.print` entitlements plus a local-network usage description, and iOS builds declare Bluetooth and local-network usage descriptions so the app can reach the API and Bluetooth/LAN printers.

After login with a staff email and PIN, select the restaurant and mode: **Sala** (waiter POS: choose Mesa or Takeaway, enter or tap a table number, add rounds to an existing table, merge tables and separate a merged table back into its own account; sent items can only be cancelled within 3 minutes and with an owner/manager PIN, and merge/separate keeps every order on its original session/table/round), **Caixa** (bills, in-store payments, refunds, receipts, shifts), **Cozinha** or **Bar** (KDS). Owner and manager accounts cannot sign in to the Staff app; they run these same modes inside the Admin app (**Sala & Caixa**, **Cozinha**, **Bar**). Users with the dedicated `kiosk` role see only **Quiosque**. The staff app caches menus/drafts locally for offline browsing and draft creation, but an order only counts as sent after server confirmation and bills are never finalized offline.

Admin printer setup and local-network printing (Epson TM-m30II-compatible) are documented in [printing.md](printing.md), including unverified hardware items and Linux PC / Android tablet checklists. Receipts are non-fiscal development documents; certified fiscal issuance remains pending a provider integration.

### Analyze and build

```sh
cd apps/packages/pos_core && flutter analyze
cd apps/pos_admin        && flutter analyze
cd apps/pos_staff        && flutter analyze

# Admin builds
cd apps/pos_admin && flutter build macos  # on macOS -> build/macos/Build/Products/Release/pos_admin.app
cd apps/pos_admin && flutter build linux  # on Linux
cd apps/pos_admin && flutter build web

# Staff builds (run each on its matching OS/toolchain)
cd apps/pos_staff && flutter build apk    # Android, needs SDK + accepted licenses
cd apps/pos_staff && flutter build ios --release --no-codesign   # iOS, on macOS with Xcode
cd apps/pos_staff && flutter build macos  # macOS desktop
cd apps/pos_staff && flutter build linux  # Linux desktop
cd apps/pos_staff && flutter build windows  # Windows desktop
```

Or from the repository root: `make flutter-get`, `make flutter-analyze`, `make admin-macos`, `make admin-linux`, `make admin-web`, `make staff-apk`, `make staff-ios`, `make staff-macos`, `make staff-linux`, `make staff-windows`.

### Local printing requirements

Station printing (Admin/Staff): the printer is configured in Admin as LAN/Wi-Fi, Bluetooth or USB and must be reachable from the device running the Staff/Admin app that claims the job (raw TCP port `9100` for LAN/Wi-Fi, or the platform Bluetooth/USB channel local to that device); the API server never connects to the private printer directly. Configure the printer in Admin first, print a test page, then use the station **Processar pendentes** action. On physical devices confirm Wi-Fi AP client isolation is disabled. Kiosk ticket printing and waiter local receipt printing are configured locally on the device (kiosk behind the owner/manager admin PIN; waiter in Staff **Ajustes → Impressora** per restaurant) and support LAN on every platform plus Bluetooth/USB through the platform `pos_staff/printer` channel: Android Bluetooth SPP/USB, iOS Bluetooth BLE only (direct USB is not supported), macOS/Linux CUPS queues, Windows installed print queues and paired Bluetooth COM ports, and Linux `/dev/usb/lp*`/BlueZ. They print directly without the server queue. See [printing.md](printing.md) for the transport matrix and platform checklists.

### Regenerating the Dart API client

The Dart client in `apps/packages/pos_core/lib/src/generated/` is generated from `openapi/openapi.json`:

```sh
./scripts/generate.sh              # sqlc + openapi.yaml + openapi.json
./scripts/generate-dart-client.sh  # OpenAPI Generator CLI v7.28.0 in Docker -> Dart client
# or: make dart-client
```

The generator runs in Docker, so no local Java installation is required. Do not edit files under `lib/src/generated/` by hand; hand-written wrappers live in `lib/src/api/`. Drift database code (`lib/src/local/app_database.g.dart`) is regenerated with:

```sh
cd apps/packages/pos_core
dart run build_runner build --delete-conflicting-outputs
```

## 14. Running on a Linux server (x86-64 or ARM64)

The same repository and images work on both architectures.

```sh
# On the server, in the repository directory (install Node.js ^20.19.0 or >=22.12.0 first):
cp .env.example .env
# Edit .env: set a strong POSTGRES_PASSWORD and SITE_ADDRESS=your.domain.com
./scripts/build-customer.sh
docker compose up -d --build --wait
```

With a real domain in `SITE_ADDRESS`, Caddy listens on 443 and obtains/renews TLS certificates automatically (ports 80 and 443 must be reachable from the internet). For initial testing on a LAN, keep `SITE_ADDRESS=:80` and browse to the server's IP address.

For Oracle Cloud ARM64, install Docker Engine + Compose plugin for aarch64, copy the repository and run the same command. Every image used (`postgres:18-alpine`, `caddy:2.11.9-alpine`, `golang:1.27-alpine`, `alpine:3.25`) is published for `linux/arm64`.
