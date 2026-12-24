# pos_staff

POS Platform Staff app (Flutter), targeting phones and tablets (Android, iOS).

## Scope

- Responsive shell for staff modes: **Waiter (Sala), Kitchen (Cozinha), Bar, Cashier (Caixa)** for owners/managers and station roles, plus a dedicated **Kiosk (Quiosque)** mode for accounts with the `kiosk` role.
- Kiosk is its own login/role (owner/manager modes no longer include Kiosk). Admin **Equipa** assigns the `kiosk` role; that user sees only Quiosque.
- Phone layout uses an app bar; wider windows use the top mode bar with restaurant picker and connection indicator.
- Live backend connection indicator (Online / Checking / API degraded / Offline / Not checked) fed by the real `GET /api/v1/health` endpoint, with a refresh button and 10-second polling.
- Waiter, Kitchen, Bar and Cashier screens are text-only for products and never download product photos. KDS supports ticket/item hold/release, preparation timers, added-item alerts, takeaway ETA and no-show/collected actions, plus reconnect catch-up and duplicate-tap guards.

## Kiosk (Quiosque)

- Opens on a start screen with **Português / English** language cards and **Começar pedido / Start order** (the chosen language is stored in `kiosk_language`).
- The menu/cart/confirmation stay on screen while the customer interacts. **1 minute without activity** (no touches or typing) returns to the start screen and clears the cart/fields without signing out and without asking for a PIN.
- **Sair (sign out)** and **Impressora (printer settings)** always require an owner/manager PIN verified by `POST /api/v1/restaurants/{restaurantId}/verify-admin-pin`. If the PIN dialog is left idle for 1 minute it closes and returns to the start screen without signing out; typing restarts the countdown.
- Menu shows optimized product thumbnails, categories, PT/EN names/descriptions and sold-out states. Checkout collects pickup slot, name, phone and optional **email** and **NIF** (9 digits); orders go to the public takeaway endpoint with an idempotent `submission_id`, and payment stays at the counter (no online payment).
- Printer settings are local to the device (preference `kiosk_printer`): **LAN** (host/port, default 9100), **Bluetooth** (paired devices, Android native channel), **USB** (connected devices, Android native channel), paper width **80/58 mm**, **auto-print** toggle and **test print**. After order submission the kiosk auto-prints a customer ESC/POS (CP858) ticket with restaurant, reference, pickup time, customer name/phone/email/NIF, items and total; a failed print shows a retry action. Printing never creates an order or payment.
- Bluetooth/USB printing is implemented in `android/app/src/main/kotlin/com/posplatform/pos_staff/MainActivity.kt` on the `pos_staff/printer` method channel; the Android manifest declares Bluetooth permissions and optional Bluetooth/USB host features. On non-Android targets only LAN is available.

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

The API base URL defaults to `http://localhost:8080` (compile-time `API_BASE_URL` via `--dart-define`). The compose file binds the API to `127.0.0.1` on the host, so emulators, simulators and `adb reverse` are the supported local paths. On a physical Android tablet use the host LAN IP: `--dart-define=API_BASE_URL=http://<host-lan-ip>:8080`.

## Analyze, test and build

```sh
flutter analyze
flutter test                 # kiosk widget tests + kiosk printer tests
flutter build apk            # needs Android SDK with accepted licenses
```

`test/kiosk_page_test.dart` covers the kiosk start/language screen, idle and admin-PIN-dialog return to start, checkout validation (email/NIF), admin PIN sign-out, LAN/Bluetooth/USB printer settings, auto-print and print retry. `test/kiosk_printer_test.dart` covers config round-trip, ESC/POS CP858 ticket formatting for 80/58 mm and LAN transport.

If `flutter build apk` reports missing `cmdline-tools` or unknown Android licenses, install Android Studio (or the Android command-line tools) and run `flutter doctor --android-licenses`; see `docs/getting-started.md`.

## Layout

```
lib/
├── main.dart
└── src/
    ├── staff_app.dart                # PosStaffApp: config, PosApi, ApiConnectionMonitor
    ├── staff_sections.dart           # StaffMode enum (Waiter, Cashier, Kitchen, Bar, Kiosk)
    ├── staff_shell.dart              # Responsive shell + connection indicator
    ├── state/
    │   └── staff_session.dart        # Auth, role->mode mapping, terminal prefs
    ├── printing/
    │   └── kiosk_printer.dart        # Kiosk printer config, ESC/POS CP858 ticket, LAN/BT/USB transport
    └── pages/
        ├── login_page.dart
        ├── waiter_page.dart
        ├── kds_page.dart
        ├── cashier_page.dart
        └── kiosk_page.dart           # Kiosk terminal (start screen, menu, cart, confirmation, printing)
test/
├── kiosk_page_test.dart
└── kiosk_printer_test.dart
android/app/src/main/kotlin/com/posplatform/pos_staff/MainActivity.kt  # pos_staff/printer channel (Bluetooth/USB)
```
