# Apps

Flutter applications for POS Platform (Phases 2–16). All three projects use **Flutter 3.50.4 / Dart 3.14.4** and share `pos_core`. The two independent React customer apps live separately in `web/brasa-de-miraflores` and `web/brasa-quente`.

| Directory | Purpose |
|-----------|---------|
| `packages/pos_core/` | Shared package: generated Dart API client, `PosApi`, connection monitor, WebSocket client, Drift SQLite menu cache and local drafts, local `PrintWorker`, design system and widgets |
| `pos_admin/` | Admin app for owners/managers: first-time setup and login, dashboard, restaurants/website content/media, hours/closures/date overrides/reservation settings, preview/publish, reservations calendar/list/manual bookings/blocks, menus/categories/products/photos, modifier groups, zones/tables/QR exports, staff accounts and multi-restaurant roles, printers, shifts, management reports with CSV/XLSX export, settings |
| `pos_staff/` | Staff app for phones/tablets/desktops: email/PIN login, terminal preferences, Waiter (Sala) with reservation arrivals, Cashier (Caixa), Kitchen (Cozinha) and Bar KDS modes, and owner/manager Kiosk (Quiosque) mode |

## What works

- **Auth and setup:** first-run setup creates the organization, owner and first restaurant with hours; staff log in with email + PIN; terminal restaurant/mode preferences are persisted locally.
- **Admin:** real CRUD against the Go API/PostgreSQL for restaurants and website content (PT/EN descriptions/About, website/map links, logo/cover uploads, multi-period weekly hours, holiday closures/date overrides, customer-page preview, publish/hide), hours/closures/reservation settings, reservations (calendar/list, filters/search, manual phone bookings, table assignment, edit/confirm/cancel/no-show/complete, blocked periods), menus/products/modifiers, tables/QR codes, staff/roles, printers and shifts. **Relatórios** renders settled-only sales summaries, daily net-sales chart and daily/restaurant/payment/VAT/shift tables with restaurant, date and timezone filters, honest empty states, and local CSV/XLSX exports saved without Python. Empty states are honest; no fictional data is bundled.
- **Waiter:** today's **Reservas e chegadas** panel (Confirmar, Sentar opens/selects the table session, Não compareceu, refreshed every 5 seconds), floor/table statuses (auto-refreshes every 5 seconds so QR bill requests appear), sessions/guests/transfer/merge, menu search/categories, modifiers, notes, courses, local drafts, server-priced totals, idempotent order submissions and safe retry after failed sends. Drift caches menus/drafts; bills are never finalized offline.
- **KDS:** separate Kitchen and Bar station views with live WebSocket updates, persisted-event recovery/reconnect, Incoming/Preparing/Ready/Completed, timers, allergens, audible alerts, item/ticket actions and reprinting. Pending customer website/QR orders appear in an amber strip for Accept/Reject (QR cards show table/round context; accepting creates or shares the table bill, KDS tickets and print jobs).
- **Cashier:** table/takeaway bills, discounts with reason, split by item/equally/amount, partial/mixed in-store payments (cash/manual card terminal/MB Way), cash tendered/change, close bill, refunds with authorization, non-fiscal receipt preview/print, payment history and cash shifts. A **Takeaway online** tab lists website orders and allows marking fully paid orders collected. No online payments or card details are collected.
- **Local printing:** Admin configures Epson TM-m30II-compatible printers; the API stores print jobs; the local Flutter `PrintWorker` claims jobs and sends ESC/POS bytes over TCP port 9100. Uncertain sends become `needs_review` instead of blind duplicates; printing never creates orders or payments. See [docs/printing.md](../docs/printing.md).
- **Product photos:** the customer website, Flutter Admin and Staff Kiosk (Quiosque) display product photos; Admin previews restaurant logos/covers and product photos. Waiter, Kitchen, Bar and Cashier screens are text-only and never download product photos.
- **Fiscal documents:** non-fiscal development receipts only; certified fiscal integration is pending provider details.

## Run

Start the backend first (from the repository root):

```sh
./scripts/start.sh
```

Then, in another terminal:

```sh
# Admin app on macOS or Linux desktop
cd apps/pos_admin
flutter pub get
flutter run -d macos            # or: flutter run -d linux (on Linux)

# Staff app on an Android emulator (host API reachable at 10.0.2.2)
cd apps/pos_staff
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080

# Physical Android tablet (host LAN IP) or desktop pointing at another host
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
```

Use `--dart-define=API_BASE_URL=http://localhost:8080` (the default) for macOS/Linux desktop and the iOS simulator.

## Analyze

```sh
cd apps/packages/pos_core && flutter analyze
cd apps/pos_admin        && flutter analyze
cd apps/pos_staff        && flutter analyze
```

## Shared rules

- Use widgets and tokens from `pos_core` instead of one-off styles (white workspace, dark navy navigation, blue actions).
- Never hard-code sample business data; drive every screen from the live API.
- Never finalize bills offline; never collect card details or process online payments; fiscal issuance stays separate.
- Staff ordering/KDS/cashier screens must stay text-only and must not request product photos; only Admin, Kiosk (Quiosque), and the React customer website display photos.
- Printing must never create another order or payment.
- Generated code under `pos_core/lib/src/generated/` and `pos_core/lib/src/local/app_database.g.dart` is not edited by hand.
