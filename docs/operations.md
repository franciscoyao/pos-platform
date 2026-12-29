# Operations, menus, pauses, kiosk terminal and backups

Phase 14 builds on the editable restaurant profiles (Brasa de Miraflores, Brasa Quente) without inventing prices, products, hours or photos. Menu, hours and contact content stays in PostgreSQL and is edited through Flutter Admin; the two customer websites remain independent React + Vite + TypeScript + Tailwind apps (`web/brasa-de-miraflores`, `web/brasa-quente`) with their logo and home hero photo bundled as fixed assets.

## Restaurant schedules and status

- **Restaurants → Editar** keeps names, addresses, phone, website, PT/EN descriptions and About text, map link and publish state, and adds **estimated preparation time** (`estimated_prep_minutes`, 0–240) used for takeaway ETA and shown on the restaurant page. Logos and covers are bundled fixed assets in each customer website; Admin no longer edits them.
- **Weekly opening periods** and **date overrides** are saved per service: `all`, `dine_in`, `takeaway` or `reservation`. A service-specific row for a weekday or date takes precedence and falls back to `all` when absent, matching `backend/internal/api/website.go` and the customer apps' `src/lib/hours.ts`.
- **Public open status** uses the restaurant timezone and date overrides:
  - `open_status` / `open_now` describe dine-in (and fall back to `all`).
  - `takeaway_open` / `takeaway_open_status` describe takeaway independently, so closing dine-in for a holiday does not close takeaway.
  - Reservations use the `reservation` service rows.
  - When a temporary pause covers the service, the public status becomes `paused` and the public restaurant payload exposes `dine_in_paused`, `takeaway_paused`, `reservation_paused` and active `service_pauses`.
- Legacy `opening_hours` and `closures` rows are mirrored for `all`/`dine_in` only so older screens and the importer keep working.

## Menu management

- Products support PT/EN names and descriptions, VAT, allergens, dietary info, station, sold-out (`in_stock`), hidden/published (`enabled`), photos, modifier groups, and availability fields: `available_from`, `available_until`, `available_days` (0=Sunday…6=Saturday), `available_start_time`, `available_end_time` (overnight windows supported), plus `daily_special`.
- Each product can be linked to one or more option groups with its own `required`, `min_selections` and `max_selections` settings per group (`PUT /api/v1/products/{productId}/modifier-groups` accepts `groups`; legacy `group_ids` falls back to group defaults). Group settings on `modifier_groups` act only as defaults for new links, so changing a dine-in product never changes a takeaway product.
- Menus support schedule controls: `active` (inactive hides the whole menu publicly), date bounds and available weekdays via `PUT /api/v1/menus/{menuId}/schedule`.
- **Current menus only:** there is no draft/published/archived menu workflow and no version history. Menus, categories, subcategories, products, photos and modifier groups are saved directly in the backend and served immediately on the customer sites and to ordering validation. Public menus and order pricing read the current live rows while enforcing menu active/schedule, product enabled/in-stock/availability and modifier limits. Admin **Menus** shows the currently selected restaurant and menu context while editing; Waiter/Kitchen/Bar/Cashier remain text-only.
- **Temporary service pauses:** `GET|POST /api/v1/restaurants/{restaurantId}/service-pauses`, `POST .../{pauseId}/end` and `DELETE .../{pauseId}` manage `all`/`dine_in`/`takeaway`/`reservation` pauses with `ends_at` expiry, optional PT/EN reasons, early end and permanent deletion. Admin **Restaurantes → Pausas temporárias** creates pauses by duration (max 31 days), shows active/scheduled/history status, ends them early and deletes pause records. The public site, pickup slots and takeaway submission, reservation availability/booking and QR order submission all reject or disable the paused service.
- **Bulk price editing** in Admin **Menus → Editar preços** calls `PUT /api/v1/restaurants/{restaurantId}/product-prices` with up to 500 distinct products of that restaurant; archived/foreign products and negative prices are rejected.
- **Shared products with independent location prices:** `POST /api/v1/products/{productId}/share` copies a product to target menus (optionally with photo) and links source/copies through a shared `shared_key`. Modifier group links and their per-product required/limit settings are copied only within the same restaurant as independent rows. Each product keeps its own price and option configuration, so editing a copy never changes the source or products on the other menu.
- Existing clone, sold-out/hidden/visible toggles and photo upload remain; **Pré-visualizar site** shows the customer-facing result using the current saved menu.

## Image policy

| Surface | Product photos |
|---------|----------------|
| React customer website | Yes — optimized thumbnails in lists, full photo in the product modal |
| Flutter Kiosk (Staff app, dedicated `kiosk` role) | Yes — optimized `size=thumb` images |
| Flutter Admin | Yes — previews for products only |
| Flutter Waiter, Kitchen, Bar, Cashier | No — text-only product buttons/tickets; these screens never request product photo URLs |

Product photos are bounded and thumbnailed (`product` 1000/480 px), served with `Cache-Control: public, max-age=3600`. Public product DTOs expose `has_photo` rather than photo URLs. Each customer website bundles its restaurant logo and home hero image as fixed Vite assets from its own `pictures/` folder, so they stay on the site regardless of backend or Admin changes; Admin no longer exposes logo/cover upload, removal or URL controls. Legacy backend logo/cover endpoints remain only for API compatibility.

## Kitchen and takeaway

- **Course hold/release:** tickets and individual items have `held`/`held_at`. Hold/release endpoints are `POST /api/v1/kds/tickets/{ticketId}/hold|release` and `PUT /api/v1/order-items/{itemId}/hold`. Held tickets block start/ready/complete/recall actions (409) until released; held items cannot change status and are skipped by batch updates. Hold/release are idempotent and emit persisted events.
- **Preparation timers and allergy warnings:** KDS items carry `started_at`/`ready_at` and a `prep_minutes` snapshot; the ticket card shows time in preparation, estimated ready time, green/amber/red elapsed colors from the station thresholds, cancelled items, newly added items ("ADICIONADO" with alert), and allergen/notes badges.
- **Station receiving and printing (Phase 15):** per-restaurant Kitchen/Bar/Cashier settings control Auto Receive, Auto Print, notification sound and warning/critical minutes. Disabled Auto Receive holds tickets until release (release queues one idempotent station print); disabled Auto Print skips automatic station jobs. KDS auto-processes pending station jobs on new events when Auto Print is enabled, and staff/Admin can review uncertain jobs as `Saiu` / `Não saiu` / `Reenviar`.
- **Takeaway lifecycle:** staff accept/reject pending orders, reject requires a reason; `POST /api/v1/customer-orders/{orderId}/no-show` marks accepted/preparing/ready takeaway orders as `no_show` idempotently (and emits `order.no_show`); `collected` still requires the bill to be fully paid in-store. Public tracking shows `no_show`, `estimated_pickup_at` and pay-at-restaurant messaging; estimated pickup derives from takeaway opening periods, pickup capacity and preparation time.
- **Pickup capacity** remains restaurant-specific (`pickup_lead_minutes`, `pickup_slot_minutes`, `pickup_capacity_per_slot`, `pickup_max_ahead_days`).

## Customer websites

- Two independent apps, `web/brasa-de-miraflores` (served at `/brasa-de-miraflores/`) and `web/brasa-quente` (served at `/brasa-quente/`), each scoped to its own restaurant with independent package.json, Vite base, branding and build. Caddy redirects `/` to Miraflores.
- Each homepage uses the restaurant's fixed bundled logo and home hero photo in a warm appetite-driven editorial layout inspired by Street Smash: warm cream `#FFF7EA` surfaces, tomato-red `#C1121F` headline/CTA accents, orange/amber highlights, olive accents, full-width hero photo with a red-orange scrolling ticker card, large editorial About statement, bold action rows for menu/takeaway/reservations, a gallery section, butter-toned hours, dark warm contact card with amber CTA, red-orange footer, PT/EN toggle and responsive desktop/mobile layouts.
- **Pictures folder (logo, hero, gallery, product photos):** each website has its own drop-in folder `web/<site>/pictures/` (see the README inside): `logo.(png|jpg|webp)` and `hero.(jpg|png|webp)` at the root, up to four gallery photos in `gallery/` sorted by filename (e.g. `01-grelhados.jpg`, `02-sala.jpg`, `03-takeaway.jpg`, `04-detalhe.jpg`; the first four fill the large, two small and wide homepage slots), and optional per-dish photos in `products/` named after the product with spaces/accents/punctuation ignored (`frango-assado.jpg` matches `Frango Assado`). The site discovers files automatically in any JPG/JPEG/PNG/WebP/AVIF format; missing pictures fall back to a red initials logo badge, a warm gradient hero, the labelled gallery placeholders (`Grelhados na brasa`, `À mesa`, `Takeaway`, `Sabor da casa`) or the dish initial. Admin-uploaded product photos take priority over local product files, and local product files are bundled only into the customer website (Admin/kiosk keep using uploaded photos). `./scripts/site-pictures.sh` (or `make site-pictures`) reports what is set or missing; `./scripts/site-pictures.sh optimize [--build]` resizes/compresses pictures in place (logo 512 px, hero/gallery 1600 px, products 1000 px) and optionally rebuilds both sites. Recommended: logo 512×512, hero ~1600×900 landscape, gallery ~1600×1200, products ~1000×750, under ~500 KB each. Street Smash imagery is style reference only; do not copy its photos.
- Caddy serves `index.html` with `no-store` so a fresh build is always picked up, caches hashed `/assets/*` as immutable (missing assets return 404 instead of HTML), and redirects the legacy `/restaurants/<id>` homepage path to the site root.
- Takeaway pages show live takeaway status, today's takeaway hours when configured, estimated preparation minutes, daily-special badges, unavailable/out-of-schedule-menu notices and sold-out states.
- Tracking handles `Estimated ready time` and the no-show panel explaining that the order was not collected and to contact the restaurant.
- Table QR payloads use `CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES` / `CUSTOMER_BASE_URL_BRASA_QUENTE` (falling back to `CUSTOMER_BASE_URL/<slug>`) so each restaurant's QR opens its own app path.

## Management overview

`GET /api/v1/dashboard` now returns `total_tables`, `occupied_tables`, `kitchen_active_tickets`, `kitchen_delayed_tickets`, `kitchen_oldest_minutes`, `open_cash_shifts`, `open_shift_float_cents`, `open_shift_cash_sales_cents`, `pending_customer_orders` and `ready_takeaway_orders` alongside sales data. Admin **Dashboard** adds a location filter (`Todos` or one restaurant), and every metric is scoped to that filter. All figures come from real database rows; empty states remain honest.

## Kiosk terminal

Kiosk is a dedicated staff role and login rather than an owner/manager mode:

- **Role and access:** migration 19 adds `kiosk` to the allowed restaurant
  roles; Admin **Equipa** can assign it. A user whose role for the restaurant is
  `kiosk` sees only **Quiosque**; owners/managers keep Sala, Caixa, Cozinha and
  Bar. The kiosk page reads the public restaurant/menu/pickup-slots endpoints
  and submits public takeaway orders with an idempotent `submission_id`.
- **Start screen and language:** the kiosk opens on a start screen with
  **Português / English** cards and **Começar pedido / Start order**. The chosen
  language is stored locally (`kiosk_language`); the start screen closes with a
  pill showing takeaway is closed when applicable and states that payment is at
  the counter with no online payment.
- **Idle return (no PIN, no logout):** one minute without pointer activity or
  typing on the menu, cart or confirmation screen returns to the start screen
  and clears the cart, selected slot and customer fields. It never signs out and
  never asks for a PIN.
- **Admin PIN controls:** **Sair** (sign out) and **Impressora** (printer
  settings) require an owner/manager PIN verified by
  `POST /api/v1/restaurants/{restaurantId}/verify-admin-pin`. The dialog closes
  itself after one minute without typing and returns to the start screen without
  signing out; typing restarts that timer. A valid PIN signs out only from
  **Sair**.
- **Checkout:** pickup slot, name and phone are required; **email** and **NIF**
  are optional and validated (email format, 9-digit NIF). They are sent as
  `customer_email` and `customer_nif` (migration 20) and shown on the customer
  ticket. Payment is always at the counter; no card details or online payment
  are collected.
- **Customer ticket printing:** local to the kiosk device (pref `kiosk_printer`):
  LAN (host/port) on all platforms, or Bluetooth/USB through the platform
  `pos_staff/printer` channel (Android Bluetooth SPP/USB, iOS Bluetooth BLE
  only with no direct USB, macOS/Linux CUPS queues, Windows print queues and
  paired Bluetooth COM ports, Linux `/dev/usb/lp*`/BlueZ), 80/58 mm paper,
  auto-print toggle and test print. After a successful order the
  ESC/POS CP858 ticket (restaurant, reference, pickup time, customer details,
  items, total, non-fiscal notice) is auto-printed; failures show a retry action
  and never re-submit the order. See [printing.md](printing.md).
- **Reliability:** the menu refreshes silently every 45 seconds; the kiosk
  retries checkout with the same submission ID after a failed send and shows
  print errors with a retry action.

## Waiter local printer

- **Configuration:** Staff waiter **Ajustes → Impressora** stores a printer per
  restaurant (pref `waiter_printer_<restaurantId>`) with LAN, Bluetooth or USB,
  80/58 mm paper and test print. No admin PIN is required because the device is
  already logged in as staff.
- **Printing and fallback:** waiter receipt printing renders the non-fiscal
  receipt through `POST /api/v1/bills/{billId}/receipt-payload` and sends it
  locally using the same platform transports as the kiosk (iOS supports LAN and
  Bluetooth BLE only, not direct USB). If no waiter printer is configured for the
  restaurant, the server `POST /api/v1/bills/{billId}/print` queue flow is used.
  A failed local send shows an error and is not queued, avoiding duplicates. See
  [printing.md](printing.md).

## Reliability

- **Connection status:** Admin, Staff and Kiosk show API health/online/offline state; Kiosk refreshes silently and shows a connection indicator.
- **Pending actions and recovery:** Waiter keeps local Drift drafts and retries with the same `submission_id`; KDS reconnects the WebSocket and catches up missed events, refreshes on reconnect/periodic polling, and guards in-flight actions against duplicate taps; Cashier uses a stable idempotency key per payment attempt; Kiosk retries checkout with the same submission ID and offers print retry without re-creating the order.
- **Separation:** payments (in-store only, no card details), non-fiscal fiscal documents (`fiscal_status: pending_provider`) and print jobs stay separate. Printing never creates an order or payment; bills are never finalized offline; no online payments are taken.

## Backup and restore

Scripts live in `scripts/` and use the Compose `db` container and `.env` credentials:

```sh
# Create backups/pos_platform_<UTC timestamp>.dump (+ .sha256)
./scripts/backup-db.sh
./scripts/backup-db.sh /path/to/backups

# Restore into a separate database by default (<POSTGRES_DB>_restore)
./scripts/restore-db.sh backups/pos_platform_<timestamp>.dump --yes

# Restore into an explicitly named target (destructive for that database)
./scripts/restore-db.sh backups/<file>.dump --database pos_platform_restore --yes

# Verify a backup by restoring into an ephemeral <POSTGRES_DB>_verify database,
# checking restaurants + goose_db_version, then dropping the temporary database
./scripts/verify-backup.sh backups/<file>.dump

# Scheduled wrapper: backup + checksum + weekly restore verify + retention prune
./scripts/backup-scheduled.sh
```

- `backup-db.sh` runs `pg_dump --format=custom --no-owner --no-acl`, fails on an empty file and writes a SHA-256 checksum when `sha256sum`/`shasum` is available. It reuses a running `db` container instead of recreating it, so a backup cannot apply a different Compose overlay to production.
- `restore-db.sh` refuses to run without `--yes`, validates the target name, verifies the checksum when present, terminates connections, drops/recreates the target, restores with `--exit-on-error`, then verifies `restaurants` and applied `goose_db_version` counts. The default target `pos_platform_restore` means production/local data is not replaced unless explicitly named.
- `verify-backup.sh` always targets `<POSTGRES_DB>_verify`, refuses to run against the live database, checks the checksum when present, restores with `--exit-on-error`, validates the row counts, and drops the verification database on exit.
- `backup-scheduled.sh` creates a backup, verifies the checksum, runs `verify-backup.sh` on Sundays (`VERIFY_RESTORE=auto`, or `always`/`never`), and deletes scheduled dumps older than `BACKUP_RETENTION_DAYS` (default 14). Manual `*_pre_*.dump` backups are never pruned.
- **Production cron (server, with the prod Compose overlay):**

  ```cron
  30 3 * * * cd ~/pos-platform && COMPOSE_FILE=docker-compose.yml:deploy/docker-compose.prod.yml ./scripts/backup-scheduled.sh >> logs/backup.log 2>&1
  */5 * * * * cd ~/pos-platform && COMPOSE_FILE=docker-compose.yml:deploy/docker-compose.prod.yml HEALTHCHECK_URL=https://<public-origin>/api/v1/health ./scripts/healthcheck.sh >> logs/healthcheck.cron.log 2>&1
  ```

  Set `ALERT_WEBHOOK_URL` in the cron environment (or `.env`) to receive a JSON `{"text": "..."}` POST when `healthcheck.sh` finds a problem. The script checks container states/health, internal and public API/database health, root disk usage, scheduled backup age/checksum, and `failed`/`needs_review` print jobs in the last 24 hours (`PRINTER_FAILURE_THRESHOLD`, default 0). It logs one line per run to `logs/healthcheck.log` and rotates that log at 5 MB.
- **Local macOS verification (historical):** an earlier backup/restore round-trip verified the checksum and restored into `pos_platform_restore` with the expected restaurants and migration counts, then dropped the temporary restore database without touching local data. Re-run `backup-db.sh` and `verify-backup.sh <dump>` after schema changes; the current schema has migrations `00001`–`00026`.
- **Linux verification checklist:**
  1. `docker compose up -d --wait`
  2. `./scripts/backup-db.sh` and confirm the `.dump`/`.sha256` files are non-empty.
  3. `./scripts/verify-backup.sh backups/<file>.dump` or `./scripts/restore-db.sh backups/<file>.dump --yes`.
  4. Confirm `Backup verified: ... restaurants=<N> goose_versions=<expected>` matches the source database's applied migrations (`00001`–`00026`) and compare `restaurants`, menu/product counts and `goose_db_version`.
  5. Restore must not target the live database without `--database` and `--yes`; test first on a copy.

## Monitoring and scheduled maintenance

`scripts/healthcheck.sh` is the host-level monitor. It is safe to run manually at any time:

```sh
COMPOSE_FILE=docker-compose.yml:deploy/docker-compose.prod.yml ./scripts/healthcheck.sh
tail -n 20 logs/healthcheck.log
```

- Exit code is `0` when healthy (warnings allowed) and `1` when a problem is found.
- `ALERT_WEBHOOK_URL` is optional; without it problems are recorded in `logs/healthcheck.log`.
- Container logs use Docker `json-file` rotation (`10m` × 3 files) from `deploy/docker-compose.prod.yml`.
- Backups live under `backups/`; retention is handled by `backup-scheduled.sh` (`BACKUP_RETENTION_DAYS`).

## Verification

Use static checks, builds and live stack health checks:

```sh
cd backend && gofmt -w . && go build ./... && go vet ./...
cd .. && make customer-build
cd apps/pos_admin && flutter analyze && flutter build macos
cd ../pos_staff && flutter analyze && flutter build macos
```

Manual checks: edit a product, category, photo or modifier group in Admin and confirm it appears immediately on the customer site and is accepted by ordering; confirm Admin clearly shows the selected restaurant while editing and exposes no version/publish controls; confirm the customer `/` homepage is the only homepage and `/restaurants/:id` redirects to it; create an active pause and confirm the customer site/order/reservation/QR paths reject or disable that service until expiry or early end. Kiosk checks: log in with a `kiosk`-role user, confirm the PT/EN start screen, 1-minute idle return without PIN/logout, admin PIN required for sign-out/printer settings, PIN dialog idle return, optional email/NIF validation, ticket auto-print and print retry.
Not yet verified: manual browser interaction on the customer site and manual device/tablet testing of KDS hold/release, kiosk checkout/printing, station release/auto-print and print review flows; physical Epson TM-m30II output, CP858 accents/€, paper widths, kiosk/waiter/station Bluetooth/USB printing on Android/iOS/macOS/Windows/Linux and Wi-Fi/VLAN reachability remain subject to the on-site checklists in [printing.md](printing.md). No real printer hardware was available for verification.
