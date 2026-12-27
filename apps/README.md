# Apps

Flutter applications for POS Platform. All three projects use **Flutter 3.50.4 / Dart 3.14.4** and share `pos_core`. The two independent React customer apps live separately in `web/brasa-de-miraflores` and `web/brasa-quente`.

| Directory | Purpose |
|-----------|---------|
| `packages/pos_core/` | Shared package: generated Dart API client, `PosApi`, connection monitor, WebSocket client, Drift SQLite menu cache and local drafts, local `PrintWorker`, `DevicePrinterService`/`DevicePrinterDialog`, shared Waiter/Cashier/KDS pages, design system and widgets |
| `pos_admin/` | Admin app for owners/managers: first-time setup and login, dashboard, restaurants/website content/media, hours/closures/date overrides/reservation settings, preview/publish, reservations calendar/list/manual bookings/blocks, menus/categories/products/photos, modifier groups, zones/tables/QR exports, staff accounts and multi-restaurant roles, printers, shifts, management reports with CSV/XLSX export, settings, plus the built-in **Sala & Caixa**, **Cozinha** and **Bar** terminal modes |
| `pos_staff/` | Staff app for phones/tablets/desktops (Android, iOS, macOS, Linux, Windows): operational-role email/PIN login, terminal preferences, Waiter (Sala), Cashier (Caixa), Kitchen (Cozinha) and Bar KDS modes, a dedicated kiosk role/login (**Quiosque**), and per-restaurant local waiter printer settings |

## What works

- **Auth and setup:** first-run setup creates the organization, owner and first restaurant with hours; staff log in with email + PIN; terminal restaurant/mode preferences are persisted locally.
- **Admin:** real CRUD against the Go API/PostgreSQL for restaurants and website content (PT/EN descriptions/About, website/map links, multi-period weekly hours, holiday closures/date overrides, customer-page preview, publish/hide), hours/closures/reservation settings, reservations (calendar/list, filters/search, manual phone bookings, table assignment, edit/confirm/cancel/no-show/complete, blocked periods), menus/categories/subcategories/products/modifiers with current menus saved directly (no draft/publish/version step), tables/QR codes, staff/roles (including the `kiosk` role), printers/station settings and shifts. **Relatórios** renders settled-only sales summaries, daily net-sales chart and daily/restaurant/payment/VAT/shift tables with restaurant, date and timezone filters, honest empty states, and local CSV/XLSX exports saved without Python. Empty states are honest; no fictional data is bundled.
- **Shared terminal pages:** Waiter/Cashier, Kitchen and Bar KDS live in `pos_core/lib/src/ops` and are reused by both Admin and Staff apps.
- **Waiter:** today's **Reservas e chegadas** panel (Confirmar, Sentar opens/selects the table session, Não compareceu, refreshed every 5 seconds), floor/table statuses (auto-refreshes every 5 seconds so QR bill requests appear), Mesa/Takeaway-first ordering, table lookup, additional rounds, merge/separate by bill items without modifying orders, menu search/categories, modifiers, notes, courses, local drafts, server-priced totals, idempotent order submissions and safe retry after failed sends. Sent items require an owner/manager PIN and can only be cancelled within 3 minutes (server-enforced). Drift caches menus/drafts; bills are never finalized offline.
- **KDS:** separate Kitchen and Bar station views with live WebSocket updates, persisted-event recovery/reconnect, Incoming/Preparing/Ready/Completed, timers, allergens, audible alerts, item/ticket actions and reprinting. Pending customer website/QR orders appear in an amber strip for Accept/Reject (QR cards show table/round context; accepting creates or shares the table bill, KDS tickets and print jobs).
- **Cashier:** table/takeaway bills, discounts with reason, split by item/quantity/equally/amount, partial/mixed in-store payments (cash/manual card terminal/MB Way), cash tendered/change, close bill, refunds with authorization, non-fiscal receipt preview/print, payment history and cash shifts. A **Takeaway online** tab lists website orders and allows marking fully paid orders collected. No online payments or card details are collected.
- **Kiosk (Quiosque):** a dedicated staff account with the `kiosk` role gets only this mode. It opens on a PT/EN start screen ("Começar pedido / Start order"), returns to start after 1 minute of inactivity (clearing the cart without signing out), requires an owner/manager admin PIN to sign out or change printer settings (an idle PIN dialog also closes back to start), shows product photos, pickup slots and checkout with optional email/NIF, and auto-prints the customer ESC/POS ticket via a local LAN, Bluetooth or USB printer using the platform `pos_staff/printer` transports (iOS supports LAN and Bluetooth BLE only, with no direct USB) with safe retry. Payment remains at the counter.
- **Local printing:** Admin configures Epson TM-m30II-compatible station printers and station receiving/auto-print settings; the API stores print jobs; the local Flutter `PrintWorker` in the station pages claims jobs and sends ESC/POS bytes over TCP port 9100. Uncertain sends become `needs_review` instead of blind duplicates; printing never creates orders or payments. The kiosk prints customer tickets directly from its own device, and the waiter Staff app prints receipts locally to a per-restaurant printer configured in **Ajustes → Impressora**, using LAN on every platform plus Bluetooth/USB through the platform `pos_staff/printer` channel. See [docs/printing.md](../docs/printing.md).
- **Product photos:** the customer website, Flutter Admin and Staff Kiosk (dedicated `kiosk` role) display product photos; Admin previews product photos in Menus. Waiter, Kitchen, Bar and Cashier screens are text-only and never download product photos.
- **Fiscal documents:** non-fiscal development receipts only; certified fiscal integration is pending provider details.

## Run

Start the backend first (from the repository root):

```sh
./scripts/start.sh
```

Then, in another terminal:

```sh
# Admin app on macOS, Linux or Windows desktop
cd apps/pos_admin
flutter pub get
flutter run -d macos            # or: -d linux / -d windows (on those OSes)

# Staff app on desktop, iOS simulator/Xcode, or Android emulator
cd apps/pos_staff
flutter pub get
flutter run -d macos            # or: -d linux / -d windows (on those OSes)
# flutter run -d <ios-simulator> --dart-define=API_BASE_URL=http://localhost:8080
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080

# Physical Android/iOS device (host LAN IP) or desktop pointing at another host
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
```

Use `--dart-define=API_BASE_URL=http://localhost:8080` (the default) for macOS/Linux/Windows desktop and the iOS simulator. Linux and Windows builds must be produced on their matching operating systems.

## Analyze and build

```sh
cd apps/packages/pos_core && flutter analyze
cd apps/pos_admin        && flutter analyze
cd apps/pos_staff        && flutter analyze

cd apps/pos_admin        && flutter build macos   # macOS; use linux/windows on those OSes
cd apps/pos_staff        && flutter build macos   # also: apk, ios --simulator, linux, windows
```

## Shared rules

- Use widgets and tokens from `pos_core` instead of one-off styles (white workspace, dark navy navigation, blue actions).
- Never hard-code sample business data; drive every screen from the live API.
- Never finalize bills offline; never collect card details or process online payments; fiscal issuance stays separate.
- Staff ordering/KDS/cashier screens must stay text-only and must not request product photos; only Admin, Kiosk (`kiosk` role), and the React customer website display photos.
- Printing must never create another order or payment.
- Kiosk checkout only submits the public takeaway order; no online payment or card details are ever collected on the kiosk.
- Kiosk sign-out and printer changes require an owner/manager PIN; the kiosk returns to the start screen after 1 minute without activity without signing out.
- Owner/manager accounts cannot sign in to the Staff app; they use the built-in terminal modes in Admin.
- Generated code under `pos_core/lib/src/generated/` and `pos_core/lib/src/local/app_database.g.dart` is not edited by hand.
