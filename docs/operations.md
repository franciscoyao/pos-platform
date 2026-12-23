# Operations, menus, pauses and backups (Phases 14 and 16)

Phase 14 builds on the editable restaurant profiles (Brasa de Miraflores, Brasa Quente) without inventing prices, products, hours or photos. All content stays in PostgreSQL and is edited through Flutter Admin; the two customer websites remain independent React + Vite + TypeScript + Tailwind apps (`web/brasa-de-miraflores`, `web/brasa-quente`).

## Restaurant schedules and status

- **Restaurants → Editar** keeps names, addresses, phone, website, PT/EN descriptions and About text, logo/cover, map link and publish state, and adds **estimated preparation time** (`estimated_prep_minutes`, 0–240) used for takeaway ETA and shown on the restaurant page.
- **Weekly opening periods** and **date overrides** are saved per service: `all`, `dine_in`, `takeaway` or `reservation`. A service-specific row for a weekday or date takes precedence and falls back to `all` when absent, matching `backend/internal/api/website.go` and the customer apps' `src/lib/hours.ts`.
- **Public open status** uses the restaurant timezone and date overrides:
  - `open_status` / `open_now` describe dine-in (and fall back to `all`).
  - `takeaway_open` / `takeaway_open_status` describe takeaway independently, so closing dine-in for a holiday does not close takeaway.
  - Reservations use the `reservation` service rows.
  - When a temporary pause covers the service, the public status becomes `paused` and the public restaurant payload exposes `dine_in_paused`, `takeaway_paused`, `reservation_paused` and active `service_pauses`.
- Legacy `opening_hours` and `closures` rows are mirrored for `all`/`dine_in` only so older screens and the importer keep working.

## Menu management

- Products support PT/EN names and descriptions, VAT, allergens, dietary info, station, sold-out (`in_stock`), hidden/published (`enabled`), photos, modifier groups, and availability fields: `available_from`, `available_until`, `available_days` (0=Sunday…6=Saturday), `available_start_time`, `available_end_time` (overnight windows supported), plus `daily_special`.
- Menus support schedule controls: `active` (inactive hides the whole menu publicly), date bounds and available weekdays via `PUT /api/v1/menus/{menuId}/schedule`.
- **Menu publishing and versions:** menus have `status` (`draft`, `published`, `archived`), `published_at` and `published_version`. The live rows are the working copy; `PUT /api/v1/menus/{menuId}/status` publishes (writing an immutable `menu_versions` JSONB snapshot including the menu schedule, categories, products, product photos and modifier groups/options), moves to draft or archives. `GET /api/v1/menus/{menuId}/versions` lists versions and `POST /api/v1/menus/{menuId}/versions/{version}/restore` restores the full snapshot (including modifiers and photo presence/absence) and publishes it as a new version. Public menus, published photo URLs and order pricing/validation read the published snapshot, so working-copy edits remain private until the next publish. Existing published menus missing a snapshot are backfilled at API startup without changing working-copy rows; `cmd/import-profiles` publishes snapshots for imported menus. Admin **Menus** exposes the status panel, publish/draft/archive actions, version history and restore dialog.
- **Temporary service pauses:** `GET|POST /api/v1/restaurants/{restaurantId}/service-pauses` and `POST .../{pauseId}/end` manage `all`/`dine_in`/`takeaway`/`reservation` pauses with `ends_at` expiry, optional PT/EN reasons and early end. Admin **Restaurantes → Pausas temporárias** creates pauses by duration (max 31 days), shows active/scheduled/history status and ends them early. The public site, pickup slots and takeaway submission, reservation availability/booking and QR order submission all reject or disable the paused service.
- **Bulk price editing** in Admin **Menus → Editar preços** calls `PUT /api/v1/restaurants/{restaurantId}/product-prices` with up to 500 distinct products of that restaurant; archived/foreign products and negative prices are rejected.
- **Shared products with independent location prices:** `POST /api/v1/products/{productId}/share` copies a product to target menus (optionally with photo) and links source/copies through a shared `shared_key`. Modifier groups are copied only within the same restaurant. Each location keeps its own price, so editing a copy never changes the source.
- Existing clone, sold-out/hidden/published toggles and photo upload remain; **Pré-visualizar site** shows the customer-facing result before publishing.

## Image policy

| Surface | Product photos |
|---------|----------------|
| React customer website | Yes — optimized thumbnails in lists, full photo in the product modal |
| Flutter Kiosk (Staff app, owner/manager) | Yes — optimized `size=thumb` images |
| Flutter Admin | Yes — previews for products, logo and cover |
| Flutter Waiter, Kitchen, Bar, Cashier | No — text-only product buttons/tickets; these screens never request product photo URLs |

Uploaded images are bounded and thumbnailed (`product` 1000/480 px, `logo` 512/192 px, `cover` 1600/640 px), served with `Cache-Control: public, max-age=3600`. Public product DTOs expose `has_photo` rather than photo URLs.

## Kitchen and takeaway

- **Course hold/release:** tickets and individual items have `held`/`held_at`. Hold/release endpoints are `POST /api/v1/kds/tickets/{ticketId}/hold|release` and `PUT /api/v1/order-items/{itemId}/hold`. Held tickets block start/ready/complete/recall actions (409) until released; held items cannot change status and are skipped by batch updates. Hold/release are idempotent and emit persisted events.
- **Preparation timers and allergy warnings:** KDS items carry `started_at`/`ready_at` and a `prep_minutes` snapshot; the ticket card shows time in preparation, estimated ready time, green/amber/red elapsed colors from the station thresholds, cancelled items, newly added items ("ADICIONADO" with alert), and allergen/notes badges.
- **Station receiving and printing (Phase 15):** per-restaurant Kitchen/Bar/Cashier settings control Auto Receive, Auto Print, notification sound and warning/critical minutes. Disabled Auto Receive holds tickets until release (release queues one idempotent station print); disabled Auto Print skips automatic station jobs. KDS auto-processes pending station jobs on new events when Auto Print is enabled, and staff/Admin can review uncertain jobs as `Saiu` / `Não saiu` / `Reenviar`.
- **Takeaway lifecycle:** staff accept/reject pending orders, reject requires a reason; `POST /api/v1/customer-orders/{orderId}/no-show` marks accepted/preparing/ready takeaway orders as `no_show` idempotently (and emits `order.no_show`); `collected` still requires the bill to be fully paid in-store. Public tracking shows `no_show`, `estimated_pickup_at` and pay-at-restaurant messaging; estimated pickup derives from takeaway opening periods, pickup capacity and preparation time.
- **Pickup capacity** remains restaurant-specific (`pickup_lead_minutes`, `pickup_slot_minutes`, `pickup_capacity_per_slot`, `pickup_max_ahead_days`).

## Customer websites

- Two independent apps, `web/brasa-de-miraflores` (served at `/brasa-de-miraflores/`) and `web/brasa-quente` (served at `/brasa-quente/`), each scoped to its own restaurant with independent package.json, Vite base, branding and build. Caddy redirects `/` to Miraflores.
- Each homepage has hero/cover, logo, About, today's hours, live dine-in/takeaway status (including paused notices and reasons), weekly hours, special dates, Dine-In/Takeaway menus, reservations, contact/map/click-to-call links, PT/EN toggle and white/dark-navy mobile-first design.
- Takeaway pages show live takeaway status, today's takeaway hours when configured, estimated preparation minutes, daily-special badges, unavailable/draft/archived-menu notices and sold-out states.
- Tracking handles `Estimated ready time` and the no-show panel explaining that the order was not collected and to contact the restaurant.
- Table QR payloads use `CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES` / `CUSTOMER_BASE_URL_BRASA_QUENTE` (falling back to `CUSTOMER_BASE_URL/<slug>`) so each restaurant's QR opens its own app path.

## Management overview

`GET /api/v1/dashboard` now returns `total_tables`, `occupied_tables`, `kitchen_active_tickets`, `kitchen_delayed_tickets`, `kitchen_oldest_minutes`, `open_cash_shifts`, `open_shift_float_cents`, `open_shift_cash_sales_cents`, `pending_customer_orders` and `ready_takeaway_orders` alongside sales data. Admin **Visão geral** adds a location filter (`Todos` or one restaurant), and every metric is scoped to that filter. All figures come from real database rows; empty states remain honest.

## Reliability

- **Connection status:** Admin, Staff and Kiosk show API health/online/offline state; Kiosk refreshes silently and shows a connection indicator.
- **Pending actions and recovery:** Waiter keeps local Drift drafts and retries with the same `submission_id`; KDS reconnects the WebSocket and catches up missed events, refreshes on reconnect/periodic polling, and guards in-flight actions against duplicate taps; Cashier uses a stable idempotency key per payment attempt; Kiosk retries checkout with the same submission ID.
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
```

- `backup-db.sh` runs `pg_dump --format=custom --no-owner --no-acl`, fails on an empty file and writes a SHA-256 checksum when `sha256sum`/`shasum` is available.
- `restore-db.sh` refuses to run without `--yes`, validates the target name, verifies the checksum when present, terminates connections, drops/recreates the target, restores with `--exit-on-error`, then verifies `restaurants` and applied `goose_db_version` counts. The default target `pos_platform_restore` means production/local data is not replaced unless explicitly named.
- **Local macOS verification (done):** backup wrote `pos_platform_20261223T134641Z.dump`, checksum verified, restore into `pos_platform_restore` reported `restaurants=2 goose_versions=15` (all 14 migrations) with 4 published menus and 4 snapshots, and the temporary restore database was dropped. Existing local data was untouched.
- **Linux testing checklist (pending, requires Linux PC):**
  1. `docker compose up -d --build --wait`
  2. `./scripts/backup-db.sh` and confirm the `.dump`/`.sha256` files are non-empty.
  3. `./scripts/restore-db.sh backups/<file>.dump --yes`
  4. Confirm `Restore verified: database=pos_platform_restore restaurants=<N> goose_versions=<expected>` (15 for migration 14) and compare `restaurants`, menu/product counts and `goose_db_version` with the source database.
  5. Drop the temporary restore database and repeat after a planned API upgrade to confirm restore compatibility.
  6. Restore must not target the live database without `--database` and `--yes`; test first on a copy.

## Verification

Automated test files and test-only scripts were removed from the repository. Use static checks and builds:

```sh
cd backend && gofmt -w . && go build ./... && go vet ./...
cd .. && make customer-build
cd apps/pos_admin && flutter analyze --no-fatal-infos && flutter build macos
cd ../pos_staff && flutter analyze --no-fatal-infos
```

Manual checks for Phase 16: publish a menu in Admin and confirm only the published snapshot appears publicly; edit the working copy and confirm the public menu does not change until publishing again; restore a previous version and confirm a new version is created; create an active pause and confirm the customer site/order/reservation/QR paths reject or disable that service until expiry or early end.
Not yet verified: running the backup/restore scripts on a Linux host; manual browser interaction on the customer site and manual device/tablet testing of KDS hold/release, kiosk checkout, station release/auto-print and print review flows; physical Epson TM-m30II output, CP858 accents/€, paper widths and Wi-Fi/VLAN reachability remain subject to the on-site checklist in [printing.md](printing.md). No cloud deployment was performed and no real printer hardware was available for automated tests.
