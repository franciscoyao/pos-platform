# Customer websites, takeaway, kiosk ordering, QR ordering and table reservations

The public, mobile-first restaurant websites are split into two independent
apps, `web/brasa-de-miraflores` and `web/brasa-quente`, with the Go API +
Flutter Admin/Staff flows behind them. Menus are served directly from current
live rows, and the Flutter Staff kiosk is a dedicated `kiosk`-role terminal
that submits the same public takeaway order endpoint. Payments remain strictly in-store: the website and
kiosk never process online payments or collect card details.

## Stack and structure

- `web/brasa-de-miraflores` and `web/brasa-quente`: independent React 19, React Router 7, TypeScript 7, Vite 8, Tailwind CSS 4 apps. Each has its own `site.ts` (slug, base path, restaurant name, brand), filters the public restaurant list to its restaurant, builds to its own `dist/` and is served by Caddy under `/brasa-de-miraflores/` and `/brasa-quente/`.
- `backend/internal/api/customer.go`: public catalogue, pickup slots, takeaway
  ordering/tracking and authenticated staff acceptance/collection.
- `backend/internal/api/qr_ordering.go`: public QR table resolution, QR round
  submission, live session snapshot and Request Bill.
- `backend/internal/api/ws.go`: staff `/api/v1/ws` and session-scoped public
  `/api/v1/ws/public?session_id=<id>&after=<eventId>`.
- `backend/internal/api/reservations.go`: reservation availability engine,
  public/booking/status/cancel endpoints, staff list/edit/confirm/cancel/no-show/
  seat/complete actions and blocked periods.
- `backend/db/migrations/00008_customer_ordering.sql`: restaurant ordering
  settings and order channel/customer/pickup/public-reference/status fields.
- `backend/db/migrations/00018_add_customer_email.sql`: customer email on orders.
- `backend/db/migrations/00019_add_kiosk_role.sql`: `kiosk` role on restaurant
  memberships.
- `backend/db/migrations/00020_add_customer_nif.sql`: customer NIF on orders.
- `backend/db/migrations/00021_kds_auto_accept.sql`: KDS auto-accept setting.
- `backend/db/migrations/00022_order_merged_from.sql` / `00023_drop_order_merged_from.sql`: temporary merge marker added then removed; merge/separate does not rewrite orders.
- `backend/db/migrations/00009_qr_table_ordering.sql`: index on
  `order_events (session_id, id)` for public session event replay.
- `backend/db/migrations/00010_table_reservations.sql`: reservation settings on
  restaurants, reservation reference/token/table/session/timing/status fields,
  `reservation_tables` and `reservation_blocks`.
- Flutter Admin: pickup lead/slot capacity/max-ahead days, QR ordering + QR
  approval settings, table QR PNG/PDF/all-tables sheets, and the **Reservas**
  workspace (calendar/list, filters/search, manual bookings, table assignment,
  edit/confirm/cancel/no-show/complete, blocks, settings). Restaurant logos and
  covers are bundled assets in the customer sites.
- Flutter Staff: pending online/QR order Accept/Reject in the Kitchen/Bar KDS
  (QR cards show `QR · Mesa <label>` and round), Waiter floor pending QR request
  banner and periodic refresh (shows `Conta pedida`), Waiter **Reservas e
  chegadas** panel (Confirmar, Sentar opens/selects the table session, Não
  compareceu), the **Takeaway online** tab in Cashier, and the dedicated
  **Quiosque** login for the `kiosk` role (PT/EN start screen, idle return,
  admin PIN controls, optional email/NIF checkout, local LAN/Bluetooth/USB
  customer ticket printing through the platform transports listed in
  [printing.md](printing.md)).

## Takeaway customer flow (Phase 9)

1. Choose a restaurant from the public list (`Open now` / `Closed now`, address,
   phone, actions). Only non-archived restaurants appear.
2. View the restaurant page with real opening hours, closures and contact
   details. Ordering is disabled when takeaway is unavailable.
3. Browse the Takeaway menu with categories, search, photos, allergens,
   descriptions, prices, modifiers/extras, available/sold-out states and PT/EN
   language toggle.
4. Add products through a mobile bottom sheet: required modifier validation,
   quantity selector and optional notes. The cart persists in localStorage per
   restaurant across refreshes.
5. Edit cart items (modifiers, quantity, notes), remove items and review
   subtotal/total.
6. Checkout: required name, phone and email, optional notes, pickup date and time slot. Only slots
   inside opening hours and outside closures with remaining capacity are offered.
   The page displays **"Pay at the restaurant when collecting your order."** and
   never collects payment or card details.
7. Submit places the order via the Go API. Retrying the same unchanged cart
   reuses the same `submission_id`, so duplicate submissions return the existing
   order instead of creating another.
8. The order confirmation page shows the reference and tracks status:
   `Received → Accepted → Preparing → Ready → Collected`, or `no_show` (or a
   rejection reason). Tracking shows the estimated ready time from restaurant
   preparation/pickup settings and polls every 5 seconds until a terminal state.
   The live takeaway status (open/closed/unknown) comes from service-specific
   takeaway hours and date overrides.

## Kiosk takeaway flow

The Flutter Staff app's kiosk is a dedicated terminal for users with the `kiosk`
role (owners/managers keep Sala, Caixa, Cozinha and Bar). It uses the same public
takeaway endpoints as the website:

1. **Start screen:** the customer chooses **Português** or **English** and taps
   **Começar pedido / Start order**. The language preference is stored locally;
   a closed-takeaway badge is shown when takeaway is closed.
2. **Idle return:** one minute without activity on the menu, cart or confirmation
   returns to the start screen and clears the cart/fields. It never signs out or
   asks for a PIN. An admin-PIN dialog left idle for one minute also closes back
   to the start screen.
3. **Ordering:** browse the takeaway menu with photos, categories, modifiers and
   sold-out states; choose a pickup slot; enter name, phone and optional
   **email** and **NIF** (validated, 9 digits). Submit uses a stable
   `submission_id` so retries return the same order.
4. **Confirmation:** shows the order reference, pickup time and total, payment
   at the counter, and the print status with a retry action if printing failed.
   **Novo pedido** returns to the menu.
5. **Printing:** if a printer is configured locally (LAN on every platform;
   Bluetooth/USB via the platform `pos_staff/printer` channel, with iOS limited
   to LAN and Bluetooth BLE; 80/58 mm, auto-print on), the customer ESC/POS
   CP858 ticket is auto-printed after submission. See [printing.md](printing.md).
6. **Admin PIN:** **Sair** and **Impressora** require an owner/manager PIN via
   `POST /api/v1/restaurants/{restaurantId}/verify-admin-pin`; a valid PIN is
   needed to sign out or change printer settings.

## QR table ordering flow (Phase 10)

1. Print a table QR from Admin (**Mesas** → PNG/PDF or all-tables sheet). The
   QR payload is `<customer-base-url>/qr/<restaurantId>?table=<tableToken>`
   (for example `/brasa-de-miraflores/qr/...` or `/brasa-quente/qr/...`); the
   token is stable for the table. The base URL comes from
   `CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES` / `CUSTOMER_BASE_URL_BRASA_QUENTE`
   (falling back to `CUSTOMER_BASE_URL/<slug>`).
2. Guest scans the QR and opens the page. The API resolves the restaurant and
   table, validates QR ordering is enabled, and returns the active table session
   if one exists.
3. **No active session:** the page shows the restaurant/table and explains that
   staff must open the table before ordering. It refreshes automatically and via
   **Verificar novamente / Check again**, and never invents a session or attaches
   a closed one. Staff open the table in Waiter (Sala) as usual.
4. **Active session:** the page shows the PT/EN **Dine-In menu** with
   categories, search, photos, allergens, sold-out states and reusable product
   modal (required modifier validation, quantity, notes). The cart persists per
   table session in localStorage (`pos_customer_qr_cart_v1:<sessionId>`) so a
   refresh does not lose the round.
5. Multiple guests at the same table can order independently. Each guest enters
   an optional name (stored locally) and sends a round. The server recalculates
   prices/VAT/modifiers from live menu data, assigns the next round number and
   creates a `qr` channel customer order.
6. If the restaurant requires QR approval, the round starts as `received` with
   no bill, KDS ticket or print job; staff Accept in the KDS pending strip
   creates/shares the table bill, KDS tickets and print jobs. If approval is not
   required, the round activates immediately as `accepted`. Rejecting a round
   records a reason shown on the session page.
7. After sending, the browser opens the **live table session page**
   (`/qr/session/<sessionId>?table=<token>`): shared bill (subtotal, VAT, total,
   paid, remaining), every round/order with status, and links to order more.
   Staff KDS progress (`start`/`ready`/...) and billing updates are delivered
   live via the public WebSocket, scoped to that session and replayed from the
   last persisted event ID after Wi-Fi interruptions; a periodic snapshot
   refresh is the fallback.
8. **Request Bill** calls the public request-bill endpoint (idempotent). It
   marks the session `bill_requested`, ensures/recomputes the shared bill,
   notifies staff via the persisted `bill.requested` event, and blocks further
   QR ordering. Staff see `Conta pedida` in the floor/table views and pending QR
   rounds in the Waiter banner / KDS strip, then record
   in-store payment as usual. The session page shows paid/remaining and closes
   once staff close the bill; closed sessions never reopen through QR.
9. Duplicate submits with the same `submission_id` return the original order
   (the browser reuses the submission ID for the same unchanged cart and clears
   it after success).

## Table reservations flow (Phase 11)

1. On the restaurant page, **Reservar Mesa** opens
   `/restaurants/<restaurantId>/reserve` (PT/EN). If reservations are disabled
   the page explains why and offers the restaurant phone link.
2. Choose a date (bounded by today and `reservation_max_ahead_days` in the
   restaurant timezone) and party size (bounded by min/max party settings).
3. The API computes slots from opening hours (lunch/dinner intervals), skips
   closures, steps by `reservation_slot_minutes`, skips past times and marks a
   slot available only when the whole reservation plus buffer fits: the smallest
   fitting single table is preferred, otherwise a same-zone multi-table
   combination (dynamic programming minimizing total capacity) is chosen.
4. Unavailable slots are disabled. Enter name and phone (email/notes optional)
   and submit. The API validates the requested time/party again inside a
   transaction protected by a per-restaurant PostgreSQL advisory lock, assigns
   table(s), stores an `RSV-` reference and returns the cancel token.
5. The browser navigates to `/reservation/<cancelToken>` showing the status
   (pending when `reservations_require_approval` is enabled, otherwise
   confirmed), localized date/time, party, assigned table(s), notes and the
   cancellation reason when cancelled. Customers can cancel pending/confirmed
   reservations idempotently.
6. Admin **Reservas** lists and calendars real reservations in the chosen local
   date range with status filter and search (name, phone, email, reference),
   creates manual phone bookings (choosing an available slot and optional table
   or automatic assignment), edits pending/confirmed bookings, confirms,
   cancels with reason, marks no-show, completes seated bookings, and creates
   or deletes blocked periods (all tables or one table).
7. Staff **Sala** shows pending/confirmed arrivals for today with reference,
   local time, customer, party and table. Confirmar confirms pending bookings;
   Sentar opens the table session with the reservation's table and party size
   (idempotent if already seated) and selects that session; Não compareceu marks
   the booking no-show. Reservation status stays separate from table occupancy
   and payment; seating links the reservation to the opened session.
8. Reservation events (`reservation.created/updated/confirmed/cancelled/seated/
   no_show/completed/blocked/unblocked`) are persisted in `order_events` and
   published to the restaurant's staff WebSocket room. Admin and Staff show
   timezone-local dates/times from the API (`local_date`/`local_time`).

## API surface

Public (no bearer token; `/api/v1/public/*` is whitelisted in auth middleware):

| Method | Path | Purpose |
|--------|------|---------|
| `GET` | `/api/v1/public/restaurants` | Public restaurant list with open state and capabilities |
| `GET` | `/api/v1/public/restaurants/{restaurantId}` | Restaurant details, hours and closures |
| `GET` | `/api/v1/public/restaurants/{restaurantId}/menu?type=takeaway\|dine_in` | Public menu with modifiers and availability |
| `GET` | `/api/v1/public/restaurants/{restaurantId}/pickup-slots?date=YYYY-MM-DD` | Available pickup slots and remaining capacity |
| `POST` | `/api/v1/public/restaurants/{restaurantId}/takeaway-orders` | Submit a takeaway order with pickup time, customer email (optional) and NIF (optional, 9 digits) |
| `GET` | `/api/v1/public/orders/{reference}` | Track a takeaway order by public reference |
| `GET` | `/api/v1/public/qr/{restaurantId}?table={token}` | Resolve table QR to restaurant, table and active session (or `requires_staff_open`) |
| `POST` | `/api/v1/public/qr/{restaurantId}/orders` | Submit a QR round to the open table session (idempotent `submission_id`) |
| `GET` | `/api/v1/public/qr/sessions/{sessionId}` | Shared session snapshot: orders, table, session status and bill |
| `POST` | `/api/v1/public/qr/sessions/{sessionId}/request-bill` | Idempotent request bill; marks `bill_requested` and notifies staff |
| WS | `/api/v1/ws/public?session_id={sessionId}&after={eventId}` | Session-scoped live events with persisted replay |
| `GET` | `/api/v1/public/restaurants/{restaurantId}/reservation-availability?date=YYYY-MM-DD&party_size=N` | Localized reservation slots with availability |
| `POST` | `/api/v1/public/restaurants/{restaurantId}/reservations` | Create a reservation (confirmed or pending when approval is required) |
| `GET` | `/api/v1/public/reservations/{token}` | View a reservation by cancel token |
| `POST` | `/api/v1/public/reservations/{token}/cancel` | Idempotently cancel a pending/confirmed reservation |

Staff (authenticated):

| Method | Path | Purpose |
|--------|------|---------|
| `GET` | `/api/v1/restaurants/{restaurantId}/customer-orders?status=` | List website/QR customer orders (includes table/round/session) |
| `POST` | `/api/v1/customer-orders/{orderId}/accept` | Accept a pending order; creates/shares bill, KDS tickets and print jobs |
| `POST` | `/api/v1/customer-orders/{orderId}/reject` | Reject a pending order with a reason |
| `POST` | `/api/v1/customer-orders/{orderId}/collected` | Mark a fully paid takeaway order collected |
| `POST` | `/api/v1/customer-orders/{orderId}/no-show` | Mark accepted/preparing/ready takeaway order no-show (idempotent) |
| `GET` | `/api/v1/restaurants/{restaurantId}/reservations?from=&to=&status=&search=` | List/search reservations in a restaurant-local date range |
| `POST` | `/api/v1/restaurants/{restaurantId}/reservations` | Manual reservation (admin role; optional `table_ids`/status) |
| `GET` | `/api/v1/reservations/{reservationId}` | Reservation details |
| `PUT` | `/api/v1/reservations/{reservationId}` | Edit pending/confirmed reservation details/time/table assignment |
| `POST` | `/api/v1/reservations/{reservationId}/confirm` | Confirm a pending reservation (idempotent) |
| `POST` | `/api/v1/reservations/{reservationId}/cancel` | Cancel with optional reason (pending/confirmed, idempotent) |
| `POST` | `/api/v1/reservations/{reservationId}/no-show` | Mark no-show (pending/confirmed, idempotent) |
| `POST` | `/api/v1/reservations/{reservationId}/seat` | Seat a confirmed reservation; opens/links and returns a table session |
| `POST` | `/api/v1/reservations/{reservationId}/complete` | Complete a seated reservation (idempotent) |
| `GET`/`POST` | `/api/v1/restaurants/{restaurantId}/reservation-blocks` | List/create blocked periods (all tables or one table) |
| `DELETE` | `/api/v1/reservation-blocks/{blockId}` | Remove a blocked period |

## Server-side rules

- The server recalculates item prices and modifiers from live menu data; client
  prices are never trusted.
- Required modifiers, missing/sold-out products, takeaway availability, opening
  hours, closures, pickup lead time, max-ahead days and slot capacity are
  validated in a transaction with PostgreSQL advisory locks.
- Duplicate `submission_id` submissions for the same restaurant return the
  original order; the same pickup slot filled by another submission returns
  `409 Conflict`.
- When `customer_orders_require_approval` is true, the takeaway order starts as
  `received` with no bill, KDS ticket or print job. Accepting activates them.
  When false, activation happens immediately and the order starts as `accepted`.
- QR rounds require an `open` table session matching the table token/restaurant.
  Missing/closed/wrong-table sessions return `404`/`409`; `bill_requested` and
  `closed` sessions block new rounds with `409`; disabled QR ordering returns
  `422`. A session from another table is never attached.
- When `qr_orders_require_approval` is true, the QR round starts as `received`
  with no bill/KDS ticket/print job; accepting creates the session bill (shared
  by all rounds/guests) and activates it. When false, the round starts
  `accepted`, creates/shares the bill and KDS tickets immediately.
- `Request Bill` is idempotent, recomputes the shared bill, emits a persisted
  `bill.requested` event with table context, and never reopens a closed session.
- Public WebSocket clients are scoped strictly to one session ID; they receive
  only events for that session (including persisted replay after reconnect) and
  never staff-only restaurant events.
- Customers track orders only through the unguessable public reference/session
  capability; staff endpoints remain authenticated and restaurant-scoped.
- Collection is rejected until the bill is fully paid or closed in-store.
- KDS ticket progress (`start`/`ready`) updates the customer-facing status; all
  tickets completed can move a QR order to collected.
- Server-side validation also checks customer email format when provided and
  the 9-digit NIF format (`customer_nif`, stored on the order and returned in
  customer order DTOs).
- Phase 14 adds KDS ticket/item holds (held tickets reject actions until
  released), preparation timestamps, added/cancelled item clarity, takeaway
  no-show (blocked once collected) and estimated pickup time. The Flutter
  **Quiosque** mode (dedicated `kiosk` role) submits the same public
  takeaway-order endpoint with photos, optional email/NIF and prompt payment at
  the restaurant, printing its customer ticket locally. See [operations.md](operations.md)
  and [printing.md](printing.md).
- Reservations require an enabled restaurant, valid party/time within opening
  hours and closures, and no overlap with existing active reservations, buffers
  or blocks. Overlaps return `409 Conflict`; concurrent requests are serialized
  per restaurant with `pg_advisory_xact_lock`.
- Editing/confirming/cancelling applies only to valid statuses; seating requires
  `confirmed`, opens a dining table session with the reservation's table and
  party size, and cannot seat a table with an active session; public cancel is
  rejected after seating.
- No online payments, no card details, no fiscal document issuance.

## Current menus and temporary pauses (Phases 16–17)

- Public menus and order submission read the current live menu rows directly
  (Phase 17 removed the menu draft/published/archived status and version
  history). Active menus within their schedule are exposed; inactive or
  out-of-schedule menus return an unavailable state on the customer site with a
  clear notice.
- Temporary pauses (`all`, `dine_in`, `takeaway`, `reservation`) are managed in Admin **Restaurantes → Pausas temporárias** with an expiry (maximum 31 days), optional PT/EN reason and early end.
- While a pause is active, public status shows `paused`, pickup slots and takeaway submission reject paused times, reservation availability/booking rejects paused times, and QR order submission rejects paused dine-in service.

## Deployment (Caddy)

Both customer apps are built statically into their own `dist/` folders:

```sh
./scripts/build-customer.sh    # npm ci when node_modules is absent, then build both apps
```

`docker-compose.yml` mounts `./web/brasa-de-miraflores/dist` at
`/srv/brasa-de-miraflores` and `./web/brasa-quente/dist` at
`/srv/brasa-quente`. `deploy/Caddyfile` serves each under its path prefix with
`try_files {path} /index.html`, so direct navigation to deep links such as
`/brasa-de-miraflores/restaurants/<id>/menu`, `/brasa-de-miraflores/order/<reference>`,
`/brasa-quente/qr/<restaurantId>?table=<token>`,
`/brasa-de-miraflores/restaurants/<id>/reserve` and
`/brasa-quente/reservation/<token>` returns the SPA. `/` redirects to
`/brasa-de-miraflores/`. `./scripts/setup.sh` and `./scripts/start.sh` run the
customer build before starting Compose.

For development, `npm run dev` runs Vite for each app (ports 5173 and 5174) and
proxies `/api` to `http://localhost:8080`. Set `VITE_API_BASE_URL` at build time
only when the API is hosted on a different origin. Set
`CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES` / `CUSTOMER_BASE_URL_BRASA_QUENTE` on the
API so QR codes embed the correct site URL.

For a public server, use `./scripts/deploy-prod.sh` with `deploy/docker-compose.prod.yml`;
it removes published DB/API ports and serves the sites over HTTPS through Caddy. See
[deploy/README.md](../deploy/README.md).

## Local verification on macOS

1. Start the stack:

   ```sh
   ./scripts/start.sh
   ```

2. Confirm Caddy serves both SPAs and the API:

   ```sh
   curl -sS -o /dev/null -w '%{http_code}\n' http://localhost/brasa-de-miraflores/
   curl -sS -o /dev/null -w '%{http_code}\n' http://localhost/brasa-quente/
   curl -sS -o /dev/null -w '%{http_code}\n' http://localhost/brasa-de-miraflores/restaurants/example/menu
   curl -sS http://localhost/api/v1/public/restaurants
   ```

   The first three should return `200` with `text/html`; the last returns `[]` on a
   fresh database (no demo data is seeded).

3. Build both customer apps:

   ```sh
   make customer-build
   ```

4. Manual browser/phone check with real data entered in Admin:

   - Open `http://localhost/brasa-de-miraflores/` and
     `http://localhost/brasa-quente/` on the Mac and on a phone on the same LAN
     (`http://<mac-lan-ip>/...`); use browser responsive mode for narrow widths.
     Confirm each site only shows its own restaurant and that `/` redirects to Miraflores.
   - Create restaurants, hours, takeaway + dine-in menus/products/modifiers, a
     staff user and at least one zone/table in Admin (no sample data). Enable
     **Pedidos por QR**; choose approval on/off. Download/print the table QR and
     confirm it points at the matching site path.
   - Edit a menu/product in Admin **Menus** and confirm the change appears
     immediately on the customer site (current menus only; no publish step or
     version history).
   - Create a temporary pause and confirm the site shows the paused notice and
     disables checkout/reservation/QR ordering for that service until expiry or early end.
   - Place a takeaway order from the match site (or both), confirm the cart survives refresh,
     complete checkout and note the reference.
   - In Staff → Cozinha/Bar (KDS), accept or reject the pending order. Accepted
     orders should appear as KDS tickets; the tracking page should move through
     Prepared/Ready as KDS actions are taken.
   - In Staff → Caixa, open the takeaway bill, record full in-store payment,
     then use **Takeaway online → Marcar recolhido**. Tracking should show
     Collected. Collection must remain disabled while unpaid.
   - **QR flow:** scan the printed table QR with the phone camera (or open the
     URL printed on the PDF). Before staff open the table, confirm the
     "staff must open" message. Open the table in Staff → Sala; confirm the
     phone loads the Dine-In menu (refresh if needed).
   - Add a dish with a required modifier, increase quantity, enter a guest name,
     send the round, and confirm the shared session page. Accept the pending QR
     order in KDS (or verify it went straight to the kitchen when approval is
     off). Observe the order status change live; send a second round from
     another phone/guest and confirm both rounds share one bill.
   - Tap **Pedir conta**: check the table shows `Conta pedida` in Waiter,
     further ordering is blocked, and after recording payment in Cashier the
     phone shows paid/remaining updating. Close the bill and confirm the phone
     shows the closed session and cannot attach to it again.
   - Turn Wi-Fi off/on on the phone mid-session: confirm the page shows the
     reconnecting warning and catches up when the network returns. Turn QR
     ordering off in Admin and confirm the QR page/submit are rejected.

## Local verification on a Linux PC/server

1. Install Node.js `^20.19.0 || >=22.12.0` (`node --version`, `npm --version`) and Docker Engine +
   Compose plugin.
2. From the repository root:

   ```sh
   ./scripts/build-customer.sh
   docker compose up -d --build --wait
   ```

   For a LAN-only test keep `SITE_ADDRESS=:80` in `.env` and browse to the
   server IP. For HTTPS set a real domain in `SITE_ADDRESS`; Caddy obtains and
   renews certificates automatically (ports 80/443 reachable).
3. Verify with the same `curl` checks above, run the browser/API manual checks, and exercise the staff flow from the Flutter apps pointing at `http://<server-ip>:8080` (or through Caddy on port 80).
4. **Real QR phone check on the LAN:** generate/print a table QR while
   `SITE_ADDRESS` points at the LAN IP/local hostname reachable by the phone
   (the QR embeds the configured public base URL). Scan with the phone camera,
   complete the guest flow above while staff operate KDS/Waiter/Cashier, and
   verify live updates and bill requests. If the printed PDF was generated with
   a different base URL, regenerate the QR after updating the site address.
5. No cloud deployment is required or performed; everything runs locally/LAN.

## Known limits

- Takeaway tracking uses 5-second polling; QR table sessions use the public
  WebSocket with persisted-event replay plus a 5-second snapshot fallback.
- Reservation availability is computed from opening intervals and whole slot
  steps rather than arbitrary minute starts; customers cannot pick a custom
  duration (restaurant settings apply).
- No online payments or card storage.
- Physical phone/tablet and printer hardware checks are environment-specific;
  see [printing.md](printing.md).
