# Printing (Phases 8, 15 and kiosk terminal)

Phase 8 adds local-network thermal printing for Epson TM-m30II-compatible
ESC/POS printers. The cloud/API server never connects to a private printer: it
stores station print jobs in PostgreSQL, and a device on the restaurant LAN
claims, sends and reports each job. The customer kiosk additionally prints its
own customer ticket directly from the kiosk device to a local LAN, Bluetooth or
USB printer after checkout (see "Kiosk customer ticket printing").

## Supported setup

| Item | Status |
|------|--------|
| Printer class | Epson TM-m30II compatible, ESC/POS, raw TCP port `9100` |
| Paper width | 80 mm (48 columns) and 58 mm (32 columns) layout |
| Stations | `kitchen`, `bar`, `cashier` |
| Admin configuration | `Impressoras` page: name, IP/host, port, station, paper width, active/inactive, test page, station receiving/auto-print settings |
| Local transports | TCP socket from Flutter (`PrintWorker`), no cloud dependency |
| Kiosk printer | Local to the kiosk device, configured behind the owner/manager admin PIN: **LAN** (host/port), **Bluetooth** (paired devices) and **USB** (connected devices) via the Android `pos_staff/printer` channel; 80/58 mm, auto-print toggle, test print |
| Kiosk ticket | ESC/POS CP858 customer ticket auto-printed after order submission, with retry on failure |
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
Kiosk device ── raw TCP :9100 (LAN) / Bluetooth SPP / USB bulk OUT ──▶ local printer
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
- Kiosk customer tickets use the same CP858 code page 19 and 48/32-column layout;
  Portuguese accents (`é`, `ã`, `ç`, `€`, …) are mapped explicitly in
  `apps/pos_staff/lib/src/printing/kiosk_printer.dart`.

## Kiosk customer ticket printing

The kiosk uses its own printer configuration, stored on the kiosk device (pref
key `kiosk_printer`) rather than in the server print queue:

- **Access:** printer settings and sign-out are protected by the owner/manager
  admin PIN (`POST /api/v1/restaurants/{restaurantId}/verify-admin-pin`). After
  a valid PIN the **Impressora** dialog offers LAN, Bluetooth, USB, paper width
  (80 or 58 mm), auto-print and **Testar** (test print).
- **LAN:** raw TCP to `host:port` (default `9100`) with an 8-second connect
  timeout; uses the same ESC/POS byte stream.
- **Bluetooth:** lists paired devices and prints over the Android Bluetooth SPP
  channel (`MainActivity.kt`, UUID `00001101-...`); requires `BLUETOOTH_CONNECT`
  on Android 12+ (the app requests it on first use).
- **USB:** lists attached USB devices and writes to the first bulk OUT endpoint in
  4096-byte chunks; asks for USB permission through the Android broadcast flow.
  Bluetooth/USB return `UNSUPPORTED` on non-Android platforms; LAN works everywhere.
- **Auto-print:** when a printer is configured, is configured/valid and auto-print
  is on, the ticket is sent automatically after the order is accepted by the API.
  Failures show an error with a **Reimprimir** (retry) action — the order is not
  re-submitted and no duplicate order is created. Turning auto-print off skips the
  automatic send; the confirmation screen still offers a manual print/reprint.
- The ticket includes restaurant name, reference, pickup time, customer
  name/phone/email/NIF (when provided), items with quantities/prices, total and a
  non-fiscal notice. It contains no payment data because payment happens at the
  counter.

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

Formatting, TCP transport, retry/review logic and server job state machine were
previously covered by automated tests (removed in Phase 16); the kiosk ticket
formatter, config and LAN transport are covered by the restored kiosk tests in
`apps/pos_staff/test`. The following must still be verified with a physical
printer and real devices:

- Actual printing on an Epson TM-m30II (or compatible) over Ethernet port 9100.
- CP858 code page 19 rendering of Portuguese accented characters and `€` on the
  specific printer firmware (test page and kiosk printer **Testar** included for
  this check).
- Auto-cutter behavior and 58 mm layout on the actual paper/width.
- Kiosk Bluetooth SPP and USB bulk OUT printing on a physical Android kiosk
  tablet with a real Bluetooth/USB ESC/POS printer; LAN printing from the kiosk.
- Wi-Fi/VLAN reachability between the Android tablet (or Linux PC), the API
  host and the printer (guest/client isolation must be off).
- Printing from a built Android release APK on a physical tablet and from a
  built Linux desktop app on a Linux PC; previous automated verification ran on
  macOS hosts only.
- Station printing over USB, Bluetooth, CUPS or cloud: not implemented (only the
  kiosk prints over Bluetooth/USB, via Android).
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

Automated test files and scripts were removed from the repository in Phase 16;
the kiosk widget/printer tests are the exception and can be run with:

```sh
cd apps/pos_staff && flutter test
```

Static checks and builds:

```sh
cd backend && gofmt -w . && go build ./... && go vet ./...
cd apps/packages/pos_core && flutter analyze --no-fatal-infos
cd ../pos_admin && flutter analyze --no-fatal-infos
cd ../pos_staff && flutter analyze --no-fatal-infos && flutter test
```

`test/kiosk_printer_test.dart` exercises config JSON, the ESC/POS CP858 ticket
(start/code-page/cut commands, accents, 80/58 mm columns) and the LAN transport
against a local TCP server. `test/kiosk_page_test.dart` exercises kiosk
auto-print, failed-print retry and LAN/Bluetooth/USB printer settings behind the
admin PIN.

Manual API verification can still exercise printer CRUD, test-page job enqueue,
claim/complete, duplicate complete rejection, `needs_review` + retry, idempotent
KDS reprint, and confirm that completing print jobs never changes order or bill
counts.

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
5. If the tablet cannot see the printer, check Wi-Fi AP/client isolation, that
   the printer's IP is static/reserved, and (for USB) that the OTG adapter and
   printer support USB host printing.
