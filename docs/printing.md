# Printing (Phase 8)

Phase 8 adds local-network thermal printing for Epson TM-m30II-compatible
ESC/POS printers. The cloud/API server never connects to a private printer: it
stores print jobs in PostgreSQL, and a device on the restaurant LAN claims,
sends and reports each job.

## Supported setup

| Item | Status |
|------|--------|
| Printer class | Epson TM-m30II compatible, ESC/POS, raw TCP port `9100` |
| Paper width | 80 mm (48 columns) and 58 mm (32 columns) layout |
| Stations | `kitchen`, `bar`, `cashier` |
| Admin configuration | `Impressoras` page: name, IP/host, port, station, paper width, active/inactive, test page |
| Local transports | TCP socket from Flutter (`PrintWorker`), no cloud dependency |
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
Flutter device on restaurant Wi-Fi ── raw TCP :9100 ──▶ Epson TM-m30II
```

- **Printing never creates another order or payment.** Print jobs only render
  stored order/bill data; completing or retrying a job cannot mutate orders,
  bills or payments.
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
- **Manual worker trigger.** Printing runs when staff press **Processar
  pendentes** in the station panel (KDS/Bar/Cashier) or **Imprimir pendentes**
  on the Admin Printers page. There is no background OS service yet.

## Enqueued documents

| Trigger | Job type | Content |
|---------|----------|---------|
| Waiter sends an order | `kitchen_ticket` / `bar_ticket` | Station header, restaurant, table or pickup number, order ref, round, received time, quantities, modifiers, course, prominent allergens, notes |
| Takeaway order | `takeaway_ticket` | `TAKEAWAY`, pickup number, order ref, items/modifiers/notes |
| KDS reprint | ticket job | Same ticket content with `*** REIMPRESSÃO ***` marker |
| Receipt print from cashier | `receipt` | Non-fiscal receipt: restaurant data, table/takeaway, item lines, subtotal, discount, VAT, total, paid, VAT breakdown, payments/tender/change, explicit non-fiscal disclaimer |
| Admin test page | `test_page` | Portuguese accents, `€`, symbols, uppercase/lowercase, width check |

## ESC/POS formatting

- Encoded as **CP858** (CP850 plus `€` at `0xD5`) and selects code page 19 with
  `ESC t 19`; text at 48 columns for 80 mm and 32 columns for 58 mm.
- Initializes with `ESC @`, uses bold/double-size/alignment commands, feeds and
  cuts at the end (`GS V B 0`).
- Receipts always say `RECIBO (NÃO FISCAL)`, `Documento de desenvolvimento`,
  `Recibo não válido para efeitos fiscais.` and `Emissão de fatura por
  integração fiscal pendente.`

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
previously covered by automated tests (removed in Phase 16). The following must
still be verified with a physical printer and real devices:

- Actual printing on an Epson TM-m30II (or compatible) over Ethernet port 9100.
- CP858 code page 19 rendering of Portuguese accented characters and `€` on the
  specific printer firmware (test page included for this check).
- Auto-cutter behavior and 58 mm layout on the actual paper/width.
- Wi-Fi/VLAN reachability between the Android tablet (or Linux PC), the API
  host and the printer (guest/client isolation must be off).
- Printing from a built Android release APK on a physical tablet and from a
  built Linux desktop app on a Linux PC; previous automated verification ran on
  macOS hosts only.
- USB, Bluetooth, CUPS or cloud printing: not implemented.
- Background/automatic print polling while the app is idle: not implemented;
  the KDS performs best-effort processing of pending station jobs when new
  tickets/events arrive and Auto Print is enabled, and staff can always trigger
  **Processar pendentes** manually. A dedicated unattended print service is not
  included.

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

Automated test files and scripts were removed from the repository. Use the static
checks and builds instead:

```sh
cd backend && gofmt -w . && go build ./... && go vet ./...
cd apps/packages/pos_core && flutter analyze --no-fatal-infos
cd ../pos_admin && flutter analyze --no-fatal-infos
cd ../pos_staff && flutter analyze --no-fatal-infos
```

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
   The main Android manifest now includes `INTERNET`, `ACCESS_NETWORK_STATE`
   and cleartext HTTP support for local/self-hosted testing.
2. Install the APK on the tablet and log in as staff with a role for the
   restaurant.
3. Configure/confirm the printer in Admin, then in Kitchen/Bar/Cashier use
   **Processar pendentes**. Confirm a ticket prints once, reprinting adds the
   reprint marker, and an unreachable printer becomes `failed` (retryable)
   rather than printing twice.
4. If the tablet cannot see the printer, check Wi-Fi AP/client isolation and
   that the printer's IP is static/reserved.
