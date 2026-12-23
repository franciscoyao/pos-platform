# pos_admin

POS Platform Admin app (Flutter). Built for owners and managers on desktop (macOS, Linux, Windows), with the same responsive layout working in a tablet-width window.

## Phase 2 scope

- Navigation: Overview, Restaurants, Menus, Tables, Staff, Orders, Reservations, Reports, Settings.
- Layout: permanent dark navy sidebar at `>= 1024` px; app bar + drawer below that.
- **Overview** calls `GET /api/v1/health` on start, polls every 10 seconds and on demand, and shows the API base URL, API version, database status, server time and last check time. Real dashboard metrics include sales plus tables, kitchen active/delayed tickets, open cash shifts and pending/ready customer orders, filtered by all locations or one restaurant.
- **Restaurantes** edits details, PT/EN website content, estimated preparation minutes, logo/cover, per-service (`all`/`dine_in`/`takeaway`/`reservation`) weekly periods and date overrides, pickup/reservation/QR settings, preview/publish.
- **Menus** edits categories/products, PT/EN fields, photos, modifiers/allergens, sold-out/published state, availability and daily special, menu schedules, bulk prices and shared products with independent prices. Menus support draft/published/archived state, publishing with version notes, immutable version history and restore-as-new-version.
- **Restaurantes** also manages temporary service pauses (all, dine-in, takeaway or reservations) with expiry, reason and early end, alongside weekly hours, closures and date overrides.
- The remaining workspaces (tables/QR, staff, printers, shifts, reports) are wired to the live API; no sample restaurants, menus, statistics or sales are shown.

## Run

Start the backend (from the repository root): `./scripts/start.sh`. Then:

```sh
cd apps/pos_admin
flutter pub get
flutter run -d macos                 # macOS desktop
flutter run -d linux                 # Linux desktop (run on Linux)
flutter run -d windows               # Windows desktop (run on Windows)
flutter run -d macos --dart-define=API_BASE_URL=http://localhost:8080
```

The API base URL defaults to `http://localhost:8080` (compile-time `API_BASE_URL` via `--dart-define`).

## Analyze and build

```sh
flutter analyze
flutter build macos        # on macOS
flutter build linux        # on Linux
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
        ├── menus_page.dart       # Menus, categories, products, modifiers, versions
        ├── tables_page.dart      # Zones, tables and QR exports
        ├── staff_page.dart       # Staff accounts and restaurant roles
        ├── printers_page.dart    # Printers and routing
        ├── shifts_page.dart      # Cash shifts
        ├── reports_page.dart     # Settlement reports and exports
        └── settings_page.dart    # Terminal/account settings
```
