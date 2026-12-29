# Printing (Phases 8, 15 and kiosk terminal)

Phase 8 adds local-network thermal printing for Epson TM-m30II-compatible
ESC/POS printers. The cloud/API server never connects to a private printer: it
stores station print jobs in PostgreSQL, and a device on the restaurant LAN
claims, sends and reports each job. The customer kiosk and the Staff waiter
terminal can also print directly from the local device to a LAN, Bluetooth or
USB printer (see "Kiosk customer ticket printing" and "Waiter local receipt
printer").

## Supported setup

| Item | Status |
|------|--------|
| Printer class | Epson TM-m30II compatible, ESC/POS, raw TCP port `9100` |
| Paper width | 80 mm (48 columns) and 58 mm (32 columns) layout |
| Stations | `kitchen`, `bar`, `cashier` |
| Admin configuration | `Impressoras` page: name, connection type (LAN/Wi-Fi/Bluetooth/USB), host/port or device target, station, paper width, active/inactive, test page, station receiving/auto-print settings |
| Local transports | TCP socket (LAN/Wi-Fi) or platform Bluetooth/USB channel from Flutter (`PrintWorker`), no cloud dependency |
| Kiosk printer | Local to the kiosk device, configured behind the owner/manager admin PIN: **LAN** (host/port) on every platform, plus **Bluetooth** and **USB** through the platform `pos_staff/printer` channel (see "Platform transports" below); 80/58 mm, auto-print toggle, test print |
| Kiosk ticket | ESC/POS CP858 customer ticket auto-printed after order submission, with retry on failure |
| Waiter printer | Local to the waiter device, configured in Staff **Ajustes → Impressora** per restaurant (pref key `waiter_printer_<restaurantId>`): **LAN** on every platform, plus **Bluetooth** and **USB** through the same platform channel; 80/58 mm, test print. Used for waiter receipt printing; falls back to the server queue when not configured |
| Waiter receipt | Direct local ESC/POS non-fiscal receipt rendered by `POST /api/v1/bills/{billId}/receipt-payload` (not queued); server `POST /api/v1/bills/{billId}/print` remains the fallback |
| Fiscal invoice printing | **Not implemented** - separate certified provider integration is pending |

The TM-m30II is the reference model requested for this project. The formatter
targets its ESC/POS command set and 80 mm paper; verify the physical printer
model, paper width and character encoding on the actual device before
production use (see "Unverified on real hardware" below).

## Architecture and safety rules

```
Waiter / KDS / Cashier / Admin
        │ HTTP (create jobs, claim, complete, retry)
        ▼
Go API ──▶ PostgreSQL print_jobs (pending → processing → printed / failed / needs_review)
        │
        ▼ claim returns payload_base64 + printer_ip + printer_port
Flutter station device on restaurant Wi-Fi ── raw TCP :9100 ──▶ Epson TM-m30II

Kiosk (pos_staff)
        │ public takeaway order (idempotent submission_id)
        ▼
Go API ──▶ order created (no payment)
        │
        ▼ local printer settings (pref kiosk_printer)
Kiosk device ── raw TCP :9100 (LAN) / platform Bluetooth or USB channel ──▶ local printer

Staff waiter (pos_staff)
        │ POST /api/v1/bills/{billId}/receipt-payload (cashier roles)
        ▼
Go API ── ESC/POS bytes (base64) ──▶ waiter device
        │
        ▼ local printer settings (pref waiter_printer_<restaurantId>)
Waiter device ── raw TCP :9100 (LAN) / platform Bluetooth or USB channel ──▶ local printer
```

- **Printing never creates another order or payment.** Print jobs only render
  stored order/bill data; completing or retrying a job cannot mutate orders,
  bills or payments. Kiosk printing happens after the order was created and only
  sends the already-created order's ticket bytes; a failed print never creates a
  second order.
- **No duplicate printing on reconnect.** A claimed job is processed once.
  Before sending bytes the device writes a local `print_attempt_<jobId>` marker.
  If the process crashes or the network drops mid-send, the next claim marks
  the job `needs_review` instead of blindly printing again.
- **Uncertain result → staff review.** Jobs in `needs_review` are shown in the
  local printing panel and Admin; staff check whether paper came out, then use
  **Reenviar** / retry deliberately. A failed TCP connection (printer offline,
  wrong IP/port) records `failed`; staff can fix the printer and retry.
- **Idempotent retries/reprints.** KDS reprint and receipt print accept an
  idempotency key; retrying the same key returns the same job.
- **Manual worker trigger (station jobs).** Printing runs when staff press
  **Processar pendentes** in the station panel (KDS/Bar/Cashier) or **Imprimir
  pendentes** on the Admin Printers page, plus best-effort station processing on
  new KDS tickets/events when Auto Print is enabled. There is no background OS
  service yet. The kiosk customer ticket is sent automatically right after a
  successful order submission (or manually with the reprint action).

## Printed documents

| Trigger | Job type | Content |
|---------|----------|---------|
| Waiter sends an order | `kitchen_ticket` / `bar_ticket` | Station header, restaurant, table or pickup number, order ref, round, received time, quantities, modifiers, course, prominent allergens, notes |
| Takeaway order | `takeaway_ticket` | `TAKEAWAY`, pickup number, order ref, items/modifiers/notes |
| KDS reprint | ticket job | Same ticket content with `*** REIMPRESSÃO ***` marker |
| Receipt print from cashier | `receipt` | Non-fiscal receipt: restaurant data, table/takeaway, item lines, subtotal, discount, VAT, total, paid, VAT breakdown, payments/tender/change, explicit non-fiscal disclaimer |
| Admin test page | `test_page` | Portuguese accents, `€`, symbols, uppercase/lowercase, width check |
| Kiosk order confirmation | direct kiosk ticket (not queued) | Customer ticket: restaurant, "Encomenda para levar / Takeaway", reference, pickup time, customer name/phone/email/NIF, item lines, total, "Talão", non-fiscal notice |

## ESC/POS formatting

- Encoded as **CP858** (CP850 plus `€` at `0xD5`) and selects code page 19 with
  `ESC t 19`; text at 48 columns for 80 mm and 32 columns for 58 mm.
- Initializes with `ESC @`, uses bold/double-size/alignment commands, feeds and
  cuts at the end (`GS V B 0`).
- Receipts always say `RECIBO (NÃO FISCAL)`, `Documento de desenvolvimento`,
  `Recibo não válido para efeitos fiscais.` and `Emissão de fatura por
  integração fiscal pendente.`
- Kiosk customer tickets and waiter local receipts use the same CP858 code
  page 19 and 48/32-column layout; Portuguese accents (`é`, `ã`, `ç`, `€`, …)
  are mapped explicitly in
  `apps/packages/pos_core/lib/src/printing/device_printer.dart` (the kiosk
  wrapper remains at `apps/pos_staff/lib/src/printing/kiosk_printer.dart`).

## Platform transports (`pos_staff/printer`)

The kiosk and waiter printer dialogs call the same method channel,
`pos_staff/printer`, with methods `listBluetoothDevices`, `printBluetooth`,
`listUsbDevices` and `printUsb`. The shared Dart service lives in
`apps/packages/pos_core/lib/src/printing/device_printer.dart` and the dialog in
`apps/packages/pos_core/lib/src/widgets/device_printer_dialog.dart`.

| Platform | LAN | Bluetooth | USB |
|----------|-----|-----------|-----|
| Android | Raw TCP `host:port` (default `9100`) | Paired Classic SPP device (UUID `00001101-...`), 12-second socket watchdog; requests `BLUETOOTH_CONNECT` on Android 12+ | USB host bulk OUT in 4096-byte chunks (5-second transfer timeout); system USB permission prompt |
| iOS | Raw TCP `host:port` | **BLE only** via CoreBluetooth (3-second scan, 25-second session timeout, prefers known ESC/POS service/characteristic UUIDs); Classic SPP is not available | **Not supported** - returns `UNSUPPORTED_USB`; use LAN or a Bluetooth BLE printer |
| macOS | Raw TCP `host:port` | CUPS queue whose device URI uses `bluetooth://` (added in system printer settings) | CUPS queue whose device URI uses `usb://`, `ippusb://` or `parallel://` |
| Windows | Raw TCP `host:port` | Paired Bluetooth serial port (`COMx`, 115200 8N1, 5-second write timeout) | Installed Windows print queue through the raw spooler (`winspool`); Microsoft/Fax/OneNote virtual queues are filtered out |
| Linux | Raw TCP `host:port` | Paired BlueZ device (direct RFCOMM channel 1, 10-second connect/write timeouts) or CUPS `bluetooth://` queue | Direct write to `/dev/usb/lp*` (10-second timeout) or CUPS `usb://`/`ippusb://`/`parallel://` queue |

Platform details and prerequisites:

- **Timeouts and permissions:** the Dart client bounds local printer operations
  to 30 seconds (`devicePrinterTimeout`), except that Android Bluetooth/USB and
  iOS Bluetooth wait for the operating-system permission prompt. Native layers
  also enforce their own socket/process/port timeouts. Error codes
  (`UNSUPPORTED`, `UNSUPPORTED_USB`, `UNSUPPORTED_BLUETOOTH`, `DISABLED`,
  `PERMISSION`, `NOT_FOUND`, `TIMEOUT`, `PRINT_FAILED`) are mapped to localized
  messages in the Staff UI.
- **Android:** pair the Bluetooth printer in Android settings first; for USB use
  an OTG-capable device and accept the USB permission prompt. The manifest
  declares Bluetooth permissions and optional Bluetooth/USB host features.
  Implementation: `apps/pos_staff/android/app/src/main/kotlin/com/posplatform/pos_staff/MainActivity.kt`.
- **iOS:** Bluetooth printing requires a BLE-capable ESC/POS printer; pair
  through the app's scan list (not just iOS Bluetooth settings). `Info.plist`
  declares `NSBluetoothAlwaysUsageDescription`,
  `NSBluetoothPeripheralUsageDescription` and
  `NSLocalNetworkUsageDescription`. Direct raw USB is blocked by iOS, so the
  dialog shows an explicit unsupported-USB message. Implementation:
  `apps/pos_staff/ios/Runner/AppDelegate.swift`.
- **macOS:** add the printer as a CUPS queue in **System Settings → Printers &
  Scanners** first. Staff lists the queue and prints with
  `/usr/bin/lp -o raw -d <queue>` (15-second timeout, 5-second queue listing
  timeout). Both Debug and Release entitlements include the App Sandbox and
  `com.apple.security.print` plus `com.apple.security.network.client`.
  Implementation: `apps/pos_staff/macos/Runner/MainFlutterWindow.swift`.
- **Windows:** install the printer queue in Windows first, or pair the Bluetooth
  printer so Windows exposes a `COMx` port. The app lists non-virtual installed
  print queues and Bluetooth COM ports; raw queues use `winspool` and COM ports
  open `\\.\COMx`. Implementation:
  `apps/pos_staff/windows/runner/printer_channel.cpp`.
- **Linux:** install CUPS (`lpstat`/`lp`) and/or BlueZ (`bluetoothctl`), pair the
  Bluetooth printer, and ensure the user can print (`lp` group), write
  `/dev/usb/lp*` (`lp`/`dialout` group), and use Bluetooth. Implementation:
  `apps/pos_staff/linux/runner/printer_channel.cc`.
- **LAN:** raw TCP works on all five platforms (8-second connect timeout, shared
  ESC/POS byte stream). Station print jobs configured in Admin still use LAN
  TCP port `9100`; the platform Bluetooth/USB channel is only for the local
  kiosk and waiter printer.

## Kiosk customer ticket printing

The kiosk uses its own printer configuration, stored on the kiosk device (pref
key `kiosk_printer`) rather than in the server print queue:

- **Access:** printer settings and sign-out are protected by the owner/manager
  admin PIN (`POST /api/v1/restaurants/{restaurantId}/verify-admin-pin`). After
  a valid PIN the **Impressora** dialog offers LAN, Bluetooth, USB, paper width
  (80 or 58 mm), auto-print and **Testar** (test print).
- **LAN:** raw TCP to `host:port` (default `9100`) with an 8-second connect
  timeout; uses the same ESC/POS byte stream.
- **Bluetooth:** lists available devices for the current platform and prints
  through the native channel: paired Classic SPP devices on Android, BLE scans
  on iOS, CUPS `bluetooth://` queues on macOS/Linux, and paired Bluetooth COM
  ports on Windows. Pair the printer with the operating system (or through the
  app's scan list on iOS) before selecting it.
- **USB:** Android writes to the first bulk OUT endpoint and requests USB
  permission; macOS/Linux use installed CUPS USB queues (or `/dev/usb/lp*` on
  Linux); Windows uses installed print queues. iOS has no direct USB printing
  and returns `UNSUPPORTED_USB`, showing a message to use LAN or Bluetooth BLE.
  On unsupported hardware the dialog shows a platform-specific error instead of
  a generic failure.
- **Auto-print:** when a printer is configured, is configured/valid and auto-print
  is on, the ticket is sent automatically after the order is accepted by the API.
  Failures show an error with a **Reimprimir** (retry) action — the order is not
  re-submitted and no duplicate order is created. Turning auto-print off skips the
  automatic send; the confirmation screen still offers a manual print/reprint.
- The ticket includes restaurant name, reference, pickup time, customer
  name/phone/email/NIF (when provided), items with quantities/prices, total and a
  non-fiscal notice. It contains no payment data because payment happens at the
  counter.

## Waiter local receipt printer

The Staff waiter app stores a printer configuration per restaurant in the
device database (pref key `waiter_printer_<restaurantId>`), so switching
restaurants never reuses another restaurant's printer:

- **Access:** Staff waiter **Ajustes → Impressora** (the Staff shell enables
  this; Admin's waiter view keeps using the server queue and does not show the
  tile). The dialog offers LAN, Bluetooth, USB, paper width (80 or 58 mm) and
  **Testar**. No admin PIN is required because the device is already logged in
  as staff (unlike the public-facing kiosk).
- **LAN:** raw TCP to `host:port` (default `9100`) using the same shared ESC/POS
  byte stream and 8-second connect timeout as the kiosk.
- **Bluetooth/USB:** the same cross-platform `pos_staff/printer` channel as the
  kiosk (see "Platform transports"). Device lists are cleared while loading so
  switching tabs cannot show stale results. Native sockets, CUPS calls and COM
  writes have bounded timeouts; Android Bluetooth/USB and iOS Bluetooth wait for
  the system permission prompt. iOS supports LAN and Bluetooth BLE only (no
  direct USB); macOS/Windows/Linux support their installed CUPS/spooler queues,
  Windows Bluetooth COM ports and Linux BlueZ/`/dev/usb/lp*` as listed above.
  Unsupported combinations show localized `UNSUPPORTED`, `UNSUPPORTED_USB` or
  `UNSUPPORTED_BLUETOOTH` messages.
- **Receipt printing:** in the waiter's **Contas** cashier view, **Imprimir
  recibo (não fiscal)** renders the receipt through
  `POST /api/v1/bills/{billId}/receipt-payload` (roles `cashier`, `waiter`,
  `manager`; body `paper_width_mm` 58 or 80) and sends the ESC/POS bytes
  directly to the configured printer. Double taps are blocked while a print is
  in flight. If the send fails, the UI reports the error and does **not** queue a
  server job, avoiding duplicate receipts; staff fix the printer and press again.
  When no waiter printer is configured for the current restaurant, the existing
  `POST /api/v1/bills/{billId}/print` + `PrintWorker` queue flow runs unchanged.
- **Scope and limitations:** the local waiter printer is used only for receipt
  and test printing. Kitchen/bar tickets, KDS reprints and Admin test pages still
  use the server `print_jobs` queue with LAN printers configured in Admin.
  Locally printed receipts are not recorded as server print jobs and therefore
  do not appear in Admin print history. iOS supports LAN and Bluetooth BLE only
  (direct raw USB is not available); macOS, Windows and Linux require an
  installed print queue or paired device as described in "Platform transports".

## Fiscal documents — pending

Fiscal document issuance is intentionally separate from this POS. No provider
details (certified software, AT communication, signing certificates, series
numbering) are configured, so:

- Receipts are clearly labelled development / non-fiscal.
- The receipt API returns `non_fiscal: true` and
  `fiscal_status: "pending_provider"` with a disclaimer.
- No electronic invoice is generated, signed, communicated or reported to the
  tax authority.
- Do not use these receipts as legal fiscal documents. A later integration with
  a certified provider must be added separately without changing order/payment
  history.

## Unverified on real hardware

The following must still be verified with a physical printer and real devices:

- Actual printing on an Epson TM-m30II (or compatible) over Ethernet port 9100.
- CP858 code page 19 rendering of Portuguese accented characters and `€` on the
  specific printer firmware (test page and kiosk printer **Testar** included for
  this check).
- Auto-cutter behavior and 58 mm layout on the actual paper/width.
- Kiosk/waiter local printing on physical hardware: Bluetooth and USB on an
  Android tablet with a real ESC/POS printer; Bluetooth BLE and LAN on an
  iPhone/iPad; CUPS Bluetooth/USB queues on macOS; an installed print queue and
  a paired Bluetooth COM printer on Windows; `/dev/usb/lp*`, BlueZ RFCOMM and a
  CUPS raw queue on Linux; and LAN printing from every platform.
- Wi-Fi/VLAN reachability between each device, the API host and the LAN printer
  (guest/client isolation must be off).
- Full desktop runtime and release packaging on Windows and Linux, plus physical
  Android/iOS/macOS device runs. Local verification ran on a macOS host
  (Dart analyze, macOS debug builds, iOS simulator build, Android debug APK)
  and syntax-checked the Windows/Linux runner C++ against Flutter engine headers
  in Linux containers; it did not run a Windows/Linux desktop app or connect a
  real printer.
- Station printing over physical USB/Bluetooth/CUPS/spooler hardware: station
  print jobs now carry the configured connection type, so `PrintWorker` uses the
  same platform Bluetooth/USB channel as the kiosk and waiter printer when the
  printer is configured that way. Physical hardware runs are still pending, and
  the station device that claims the job must be able to reach/print to the
  configured device (USB/Bluetooth are local to that claiming device). Cloud
  printing is not implemented.
- Background/automatic station print polling while the app is idle: not
  implemented; the KDS performs best-effort processing of pending station jobs
  when new tickets/events arrive and Auto Print is enabled, and staff can always
  trigger **Processar pendentes** manually. A dedicated unattended print service
  is not included. The kiosk ticket prints automatically after checkout.

## Station settings and review (Phase 15)

Each restaurant configures Kitchen, Bar and Cashier independently in Admin:

- **Auto Receive** — when off, new tickets for that station are created held;
  they cannot be started until a staff member releases them. Releasing queues
  the station ticket once (the print job idempotency key prevents duplicates).
- **Auto Print** — when off, accepting an order does not create automatic print
  jobs for that station. Printer assignment, paper width, enable/disable and
  test print remain per printer.
- **Notification sound** — `alert`, `chime` or `none`; KDS uses it for new
  tickets/items.
- **Preparation warning/critical thresholds** — minutes used for the KDS
  green/amber/red elapsed badge and estimated ready display (item
  `prep_minutes`, falling back to station thresholds when zero).

Print jobs that may have succeeded but lost confirmation stay `needs_review`.
Staff/Admin can confirm **Saiu** (`POST /api/v1/print-jobs/{jobId}/resolve`
with `status: printed`), mark **Não saiu** (`status: failed`) before retrying
with **Reenviar**, or retry directly. Reviewing never creates an order, bill or
payment.

## Verification without hardware

Static checks and builds:

```sh
cd backend && gofmt -w . && go build ./... && go vet ./...
cd apps/packages/pos_core && flutter analyze
cd ../pos_admin && flutter analyze
cd ../pos_staff && flutter analyze
```

Manual checks on the live stack cover printer CRUD, test-page enqueue,
claim/complete, duplicate complete rejection, `needs_review` + retry, idempotent
KDS reprint, kiosk/waiter local printer settings (LAN/Bluetooth/USB, paper
width, test print, retry), and confirm that completing print jobs never changes
order or bill counts.

## Checklist on a Linux PC

1. Install Flutter Linux desktop prerequisites (Clang, CMake, Ninja,
   pkg-config, GTK 3 development headers) and run `flutter doctor`.
2. Start the stack (`./scripts/start.sh`) and make sure the printer is on the
   same LAN as the Linux PC.
3. In Admin (`cd apps/pos_admin && flutter run -d linux` or a built
   `flutter build linux` app), create the restaurant printer with its real IP,
   station and paper width; press **Página de teste** and then **Imprimir
   pendentes**.
4. Confirm accents and `€` on the test page. If characters are wrong, record
   the firmware/code-page behavior before adjusting the formatter.
5. Print a real kitchen/bar ticket and a non-fiscal receipt, then verify the
   reprint and `needs_review` flows by disconnecting the printer mid-flow.
6. For local printing, install CUPS (`lpstat`/`lp`) and BlueZ (`bluetoothctl`),
   add the user to `lp` (plus `dialout` for `/dev/usb/lp*` and `bluetooth` for
   BlueZ) and pair the Bluetooth printer. In Staff **Ajustes → Impressora** (or
   kiosk **Impressora**) verify a CUPS USB/Bluetooth queue, `/dev/usb/lp*`, a
   paired BlueZ device and LAN all print and appear in the device lists.

## Checklist on a macOS desktop

1. Run the Staff app (`flutter run -d macos` or a built `.app` with the same
   sandbox entitlements; a bare binary without the `.app` bundle cannot use
   sandboxed printing).
2. Confirm `com.apple.security.print` and `com.apple.security.network.client` are
   enabled in `macos/Runner/DebugProfile.entitlements` and
   `Release.entitlements`.
3. Add the USB or Bluetooth printer as a CUPS queue in **System Settings →
   Printers & Scanners**; for Bluetooth, verify the device URI uses `bluetooth://`.
4. In Staff **Ajustes → Impressora** (or kiosk **Impressora**), check that the
   queue appears under USB/Bluetooth, press **Testar**, and confirm accents,
   `€` and the cut. Test LAN from the same dialog.
5. Verify a paid waiter receipt prints locally and that clearing the waiter
   printer setting falls back to the server queue.

## Checklist on a Windows PC

1. Build on Windows (`flutter build windows`) and start the backend with
   `./scripts/start.sh` (or the Windows equivalent).
2. Install the printer queue in Windows (or pair the Bluetooth printer and
   confirm a `COMx` port appears in Device Manager).
3. In Staff **Ajustes → Impressora** (or kiosk **Impressora**), verify the queue
   appears under USB/Bluetooth, or the `COMx` port appears under Bluetooth;
   press **Testar** and confirm the raw ESC/POS output, accents, `€` and cut.
4. Test LAN, then print a paid waiter receipt and confirm fallback to the server
   queue after clearing the local printer setting.

## Checklist on an iPhone/iPad

1. Build/run on a physical device (`flutter build ios --no-codesign`, then install
   and sign) with the Bluetooth and local-network usage descriptions in
   `Info.plist`.
2. Connect the device to the same network as the API host and LAN printer; grant
   Bluetooth permission when prompted.
3. In Staff **Ajustes → Impressora** (or kiosk **Impressora → Bluetooth**), scan
   for a BLE-capable ESC/POS printer, select it, press **Testar**, and confirm
   output. Classic Bluetooth SPP-only printers cannot be used from iOS.
4. Under **USB**, confirm the explicit unsupported message appears (iOS has no
   direct raw USB printing), then verify LAN printing works.

## Checklist on an Android tablet

1. Ensure the tablet and printer are on the same network and that the tablet
   can reach the API host (use the host LAN IP or an HTTPS domain):
   `flutter build apk --dart-define=API_BASE_URL=http://<host-lan-ip>:8080`.
   The main Android manifest includes `INTERNET`, `ACCESS_NETWORK_STATE`,
   cleartext HTTP support for local/self-hosted testing, Bluetooth permissions
   (`BLUETOOTH`/`BLUETOOTH_ADMIN` up to Android 11, `BLUETOOTH_CONNECT` on
   Android 12+) and optional Bluetooth/USB-host features.
2. Install the APK on the tablet and log in as staff with a role for the
   restaurant (use a dedicated user with the `kiosk` role for kiosk terminals).
3. Configure/confirm the station printer in Admin, then in Kitchen/Bar/Cashier use
   **Processar pendentes**. Confirm a ticket prints once, reprinting adds the
   reprint marker, and an unreachable printer becomes `failed` (retryable)
   rather than printing twice.
4. On a kiosk device, tap **Impressora**, enter an owner/manager PIN and configure
   the LAN, Bluetooth (pair the printer in Android settings first) or USB printer,
   paper width and auto-print; press **Testar**. Submit a kiosk order and confirm
   the customer ticket prints once with accents, reference and customer details;
   disconnect the printer and confirm the failure offers a retry without creating
   another order.
5. On a Staff waiter device, open **Ajustes → Impressora**, configure LAN,
   Bluetooth (paired first) or USB, paper width and **Testar**, then print a
   paid bill receipt from **Contas** and confirm it prints once locally; clear the
   waiter printer setting and confirm the receipt falls back to the server queue.
6. If the tablet cannot see the printer, check Wi-Fi AP/client isolation, that
   the printer's IP is static/reserved, and (for USB) that the OTG adapter and
   printer support USB host printing.
