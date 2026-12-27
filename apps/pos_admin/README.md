# pos_admin

POS Platform Admin app (Flutter). Built for owners and managers on desktop (macOS, Linux, Windows), with the same responsive layout working in a tablet-width window.

## Scope

- Navigation: **Dashboard**, **Restaurantes**, **Menus**, **Mesas e QR**, **Reservas**, **Equipa**, **Impressoras**, **Turnos**, **Relatórios**, **Definições**.
- Layout: permanent dark navy sidebar at `>= 1024` px; app bar + drawer below that.
- **Dashboard** calls `GET /api/v1/health` on start, polls every 10 seconds and on demand, and shows the API base URL, API version, database status, server time and last check time. Real dashboard metrics include sales plus tables, kitchen active/delayed tickets, open cash shifts and pending/ready customer orders, filtered by all locations or one restaurant.
- **Restaurantes** edits details, PT/EN website content, estimated preparation minutes, per-service (`all`/`dine_in`/`takeaway`/`reservation`) weekly periods and date overrides, pickup/reservation/QR settings, temporary service pauses, preview and publish/hide. Restaurant logos and covers are bundled in each customer website; Admin does not edit them.
- **Menus** edits categories and subcategories, products, PT/EN fields, photos, modifiers/allergens, sold-out/published state, availability and daily special, menu schedules, bulk prices and shared products with independent prices. Menus are current/live rows saved directly — there is no draft/publish/archive workflow or version history.
- **Reservas** manages calendar/list reservations, filters/search, manual phone bookings, table assignment, edit/confirm/cancel/no-show/complete and blocked periods.
- **Equipa** manages staff accounts and restaurant roles, including the dedicated `kiosk` role used by kiosk terminals. Owner/manager accounts use the built-in terminal modes here; they cannot sign in to the Staff app.
- **Impressoras** configures station printers (Epson TM-m30II-compatible over LAN), station receiving/auto-print/sound/threshold settings, test pages and the print-job review queue. Kiosk and waiter devices configure their own local LAN/Bluetooth/USB printers on-device.
- **Built-in terminal modes** in the sidebar: **Sala & Caixa** (waiter floor/order/bills/cash shifts/online takeaway), **Cozinha** and **Bar** KDS, sharing the `pos_core` ops pages with Staff.
- The remaining workspaces (tables/QR, shifts, reports) are wired to the live API; no sample restaurants, menus, statistics or sales are shown.

## Run

Start the backend (from the repository root): `./scripts/start.sh`. Then:

```sh
cd apps/pos_admin
flutter pub get
flutter run -d macos                 # macOS desktop
flutter run -d linux                 # Linux desktop (run on Linux)
flutter run -d windows               # Windows desktop (run on Windows)
# Other API host: add --dart-define=API_BASE_URL=http://<host>:8080
```

The API base URL defaults to `http://localhost:8080` (compile-time `API_BASE_URL` via `--dart-define`).

## Analyze and build

```sh
flutter analyze
flutter build macos        # on macOS
flutter build linux        # on Linux
flutter build windows      # on Windows
```

## Layout

```
lib/
├── main.dart
└── src/
    ├── admin_app.dart            # PosAdminApp: config, PosApi, ApiConnectionMonitor
    ├── admin_shell.dart          # Responsive shell + connection indicator
    ├── admin_sections.dart       # Section enum (labels, icons, summaries)
    ├── reports/
    │   └── report_exports.dart   # Local CSV/XLSX report exports
    ├── state/
    │   └── admin_session.dart    # Session, terminal prefs and API access
    ├── ui/
    │   └── ui_helpers.dart       # Shared Admin widgets/helpers
    └── pages/
        ├── setup_page.dart       # First-run organization/owner setup
        ├── login_page.dart       # Email/PIN login
        ├── overview_page.dart    # Live dashboard and status
        ├── restaurants_page.dart # Website content, media, hours and settings
        ├── reservations_page.dart# Reservation calendar/list and manual actions
        ├── menus_page.dart       # Categories/subcategories, products, modifiers and prices
        ├── tables_page.dart      # Zones, tables and QR exports
        ├── staff_page.dart       # Staff accounts and restaurant roles (owner/manager/waiter/cashier/kitchen/bar/kiosk)
        ├── printers_page.dart    # Printers, station settings and print queue
        ├── shifts_page.dart      # Cash shifts
        ├── reports_page.dart     # Settlement reports and exports
        └── settings_page.dart    # Terminal/account settings
```
