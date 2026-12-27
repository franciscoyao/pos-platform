# pos_staff

POS Platform Staff app (Flutter), targeting Android, iOS, macOS, Linux and Windows.

## Scope

- Responsive shell for operational staff roles: **Waiter/Cashier (Sala & Caixa), Kitchen (Cozinha), Bar**, plus a dedicated **Kiosk (Quiosque)** mode for accounts with the `kiosk` role.
- Owner and manager accounts cannot sign in to this app; they use the Admin app for management and terminal work (`Sala & Caixa`, `Cozinha`, `Bar`). The Staff app rejects them at login and clears any cached owner/manager session.
- Kiosk is its own role. Admin **Equipa** assigns the `kiosk` role; that user sees only Quiosque.
- Phone layout uses an app bar; wider windows use the top bar with restaurant picker, current-mode badge and connection indicator.
- Live backend connection indicator (Online / Checking / API degraded / Offline / Not checked) fed by the real `GET /api/v1/health` endpoint, with a refresh button and 10-second polling.
- **Sala & Caixa** starts by choosing **Mesa** (dine-in) or **Takeaway**. Dine-in accepts a table number (`20`, `Mesa 20`, `#20`) or floor selection: free tables open a session, occupied tables reopen the existing account, and merged tables resolve to their destination. When a table already has orders, **Adicionar mais itens** sends another round to the same session. **Juntar mesa** merges a second open table by moving its bill items into the shared bill, and **Separar** moves that table's bill items back into a reactivated session; existing orders keep their original session, table, round number and KDS tickets untouched. The floor shows merged tables as **Juntada** with the destination table. Cancelling an item already sent to the kitchen/bar requires an owner/manager PIN and is only allowed within 3 minutes of sending (enforced by the API, not just the UI); the PIN dialog explains the rule and the server validates both the PIN and the time window.
- Waiter, Kitchen, Bar and Cashier screens are text-only for products and never download product photos. KDS supports ticket/item hold/release, preparation timers, added-item alerts, takeaway ETA and no-show/collected actions, plus reconnect catch-up and duplicate-tap guards.

## Kiosk (Quiosque)

- Opens on a start screen with **Português / English** language cards and **Começar pedido / Start order** (the chosen language is stored in `kiosk_language`).
- The menu/cart/confirmation stay on screen while the customer interacts. **1 minute without activity** (no touches or typing) returns to the start screen and clears the cart/fields without signing out and without asking for a PIN.
- **Sair (sign out)** and **Impressora (printer settings)** always require an owner/manager PIN verified by `POST /api/v1/restaurants/{restaurantId}/verify-admin-pin`. If the PIN dialog is left idle for 1 minute it closes and returns to the start screen without signing out; typing restarts the countdown.
- Menu shows optimized product thumbnails, categories, PT/EN names/descriptions and sold-out states. Checkout collects pickup slot, name, phone and optional **email** and **NIF** (9 digits); orders go to the public takeaway endpoint with an idempotent `submission_id`, and payment stays at the counter (no online payment).
- Printer settings are local to the device (preference `kiosk_printer`): **LAN** (host/port, default 9100), **Bluetooth** and **USB** through the platform `pos_staff/printer` channel, paper width **80/58 mm**, **auto-print** toggle and **test print**. After order submission the kiosk auto-prints a customer ESC/POS (CP858) ticket with restaurant, reference, pickup time, customer name/phone/email/NIF, items and total; a failed print shows a retry action. Printing never creates an order or payment.
- Bluetooth/USB printing uses the native `pos_staff/printer` method channel implemented per platform: `android/app/src/main/kotlin/com/posplatform/pos_staff/MainActivity.kt` (Bluetooth SPP + USB bulk OUT), `ios/Runner/AppDelegate.swift` (Bluetooth BLE only; direct USB returns `UNSUPPORTED_USB`), `macos/Runner/MainFlutterWindow.swift` (CUPS raw queues), `windows/runner/printer_channel.cpp` (installed print queue + paired Bluetooth COM port) and `linux/runner/printer_channel.cc` (CUPS raw queues, `/dev/usb/lp*` and BlueZ RFCOMM). LAN TCP works on every platform. The Android manifest declares Bluetooth permissions and optional Bluetooth/USB host features; iOS `Info.plist` declares Bluetooth and local-network usage descriptions; macOS entitlements include `com.apple.security.print`. See `docs/printing.md` for the full transport matrix and setup checklists.

## Waiter local printer

- **Ajustes → Impressora** configures a printer per restaurant (pref `waiter_printer_<restaurantId>`): **LAN** (host/port, default 9100), **Bluetooth**/**USB** via the same platform channel, paper width **80/58 mm** and **test print**.
- Waiter receipts use `POST /api/v1/bills/{billId}/receipt-payload` and print locally to the configured printer; when no printer is configured for the restaurant, the server print queue is used as fallback.

## Run

Start the backend (from the repository root): `./scripts/start.sh`.

```sh
cd apps/pos_staff
flutter pub get

# Android emulator: the host machine is reachable at 10.0.2.2
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080

# iOS simulator (on macOS)
flutter run --dart-define=API_BASE_URL=http://localhost:8080

# Desktop: macOS on macOS, Linux on Linux, Windows on Windows
flutter run -d macos
# flutter run -d linux
# flutter run -d windows

# USB-connected Android device: forward the host port, then use the default URL
adb reverse tcp:8080 tcp:8080
flutter run
```

The API base URL defaults to `http://localhost:8080` (compile-time `API_BASE_URL` via `--dart-define`). The compose file binds the API to `127.0.0.1` on the host, so desktop apps, emulators, simulators and `adb reverse` are the supported local paths. On a physical Android/iOS device use the host LAN IP: `--dart-define=API_BASE_URL=http://<host-lan-ip>:8080`.

macOS builds enable the App Sandbox with outgoing network client and print entitlements (`macos/Runner/*.entitlements`) so the app can reach the local API, LAN printers and CUPS queues, plus a local-network usage description. iOS builds declare Bluetooth and local-network usage descriptions. Linux and Windows use the generated CMake runners; build them on their matching operating systems.

## Analyze and build

```sh
flutter analyze
flutter build apk            # Android; needs SDK with accepted licenses
flutter build ios            # iOS device release; --no-codesign for CI, or use --simulator for the simulator
flutter build macos          # macOS desktop (on macOS)
flutter build linux          # Linux desktop (on Linux)
flutter build windows        # Windows desktop (on Windows)
```

If `flutter build apk` reports missing `cmdline-tools` or unknown Android licenses, install Android Studio (or the Android command-line tools) and run `flutter doctor --android-licenses`; see `docs/getting-started.md`. Linux/Windows desktop builds cannot be produced from macOS; run them on their respective operating systems.

## Layout

```
lib/
├── main.dart
└── src/
    ├── staff_app.dart                # PosStaffApp: config, PosApi, ApiConnectionMonitor
    ├── staff_sections.dart           # StaffMode enum (Sala & Caixa, Cozinha, Bar, Quiosque)
    ├── staff_shell.dart              # Responsive shell + connection indicator
    ├── printing/
    │   └── kiosk_printer.dart        # Kiosk printer config, ESC/POS CP858 ticket, LAN/BT/USB transport
    # shared device printer service/dialog lives in apps/packages/pos_core/lib/src/printing/device_printer.dart
    └── pages/
        ├── login_page.dart
        └── kiosk_page.dart           # Kiosk terminal (start screen, menu, cart, confirmation, printing)
android/app/src/main/kotlin/com/posplatform/pos_staff/MainActivity.kt  # pos_staff/printer (Bluetooth SPP/USB)
ios/Runner/AppDelegate.swift                                          # pos_staff/printer (Bluetooth BLE; no direct USB)
macos/Runner/MainFlutterWindow.swift                                  # pos_staff/printer (CUPS raw queues)
windows/runner/printer_channel.cpp                                    # pos_staff/printer (print queue/COM)
linux/runner/printer_channel.cc                                       # pos_staff/printer (CUPS/USB/BlueZ)
macos/, linux/, windows/        # desktop runners; macOS includes network.client + print entitlements
```

Waiter, Cashier, Kitchen and Bar UI live in `apps/packages/pos_core/lib/src/ops/` and are shared with the Admin app; session/auth/mode mapping for the Staff app lives in `apps/packages/pos_core/lib/src/ops/terminal_session.dart`.
