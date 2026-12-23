# pos_staff

POS Platform Staff app (Flutter), targeting phones and tablets (Android, iOS).

## Scope

- Responsive shell for staff modes: **Waiter (Sala), Kitchen (Cozinha), Bar, Cashier (Caixa)** and **Kiosk (Quiosque)**. Kiosk is available to owner/manager roles and is the only Staff mode that displays product photos (optimized thumbnails, PT/EN, pickup slots, retry-safe checkout).
- Phone layout uses an app bar; wider windows use the top mode bar with restaurant picker and connection indicator.
- Live backend connection indicator (Online / Checking / API degraded / Offline / Not checked) fed by the real `GET /api/v1/health` endpoint, with a refresh button and 10-second polling.
- Waiter, Kitchen, Bar and Cashier screens are text-only for products and never download product photos. KDS supports ticket/item hold/release, preparation timers, added-item alerts, takeaway ETA and no-show/collected actions, plus reconnect catch-up and duplicate-tap guards.

## Run

Start the backend (from the repository root): `./scripts/start.sh`.

```sh
cd apps/pos_staff
flutter pub get

# Android emulator: the host machine is reachable at 10.0.2.2
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080

# iOS simulator
flutter run --dart-define=API_BASE_URL=http://localhost:8080

# USB-connected Android device: forward the host port, then use the default URL
adb reverse tcp:8080 tcp:8080
flutter run
```

The API base URL defaults to `http://localhost:8080` (compile-time `API_BASE_URL` via `--dart-define`). The compose file binds the API to `127.0.0.1` on the host, so emulators, simulators and `adb reverse` are the supported local paths.

## Analyze and build

```sh
flutter analyze
flutter build apk            # needs Android SDK with accepted licenses
```

If `flutter build apk` reports missing `cmdline-tools` or unknown Android licenses, install Android Studio (or the Android command-line tools) and run `flutter doctor --android-licenses`; see `docs/getting-started.md`.

## Layout

```
lib/
├── main.dart
└── src/
    ├── staff_app.dart            # PosStaffApp: config, PosApi, ApiConnectionMonitor
    ├── staff_shell.dart          # Responsive shell + connection indicator
    ├── staff_sections.dart       # StaffMode enum (Waiter, Cashier, Kitchen, Bar, Kiosk)
    └── pages/
        └── kiosk_page.dart       # Customer-facing kiosk (photos, PT/EN, pickup slots, checkout)
```
