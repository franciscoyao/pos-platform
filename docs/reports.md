# Management reports and analytics (Phase 12)

The Admin app's **Relatórios** workspace and `GET /api/v1/reports/sales` expose management reporting based only on real settled transactions. No fictional sales or demo statistics are generated; an empty operational database renders honest empty states.

## Report API

`GET /api/v1/reports/sales` requires an authenticated staff session with restaurant access.

| Query parameter | Meaning |
|-----------------|---------|
| `restaurantId` | Optional restaurant UUID. Omit for a consolidated report across all non-archived restaurants the user may manage (owners: all; managers: assigned restaurants). Non-admin roles are rejected. |
| `from` / `to` | Inclusive local calendar dates in `YYYY-MM-DD`. Defaults to the last 7 local days ending today. `to` cannot precede `from`; ranges are capped at 366 days. |
| `timezone` | Optional IANA timezone override (for example `Europe/Lisbon`). Without it each restaurant uses its own timezone for day boundaries and grouping. All selected restaurants must share one currency. |

The response includes metadata (`restaurant_id`, `restaurant_count`, `from`, `to`, `timezone`, `currency`, `generated_at`) and these sections:

- `summary`: gross sales, discounts, net sales, VAT, payments, refunds, net received, paid bills and average ticket.
- `daily`: one row per local date, including zero-activity dates in the range.
- `by_restaurant`: totals per restaurant with its timezone and average ticket.
- `by_payment_method`: `cash`, `card`, `mb_way` (plus any other recorded method) with payments, refunds and net.
- `vat_breakdown`: settled-bill VAT per rate in basis points (`rate_bps`), with gross, VAT and net.
- `shifts`: shifts overlapping the range with opening float, cash sales/refunds, pay-in/pay-out, recomputed expected closing, recorded expected closing, counted closing and difference.

### Definitions and consistency rules

- Only bills with status `paid` or `closed` count. Open/unpaid bills and their partial payments or refunds are excluded from every metric.
- Sales metrics are grouped by the bill settlement time (`closed_at`, falling back to `updated_at`/`created_at`) in the restaurant timezone, or the timezone override.
- Payments count settled-bill payments; refunds count settled-bill refunds by refund creation time. `net_received = payments - refunds`.
- `average_ticket = net_sales / paid_bills` (zero when there are no paid bills).
- VAT is apportioned from each settled bill's discounted total across its item VAT rates using the same basis-point rounding as billing.
- Shift expected closing is recomputed from the shift's float, settled cash payments/refunds and cash movements (`opening_float + cash_sales - cash_refunds + pay_in - pay_out`); the stored value from closing is returned separately as `recorded_expected_closing_cents`.
- Archived restaurants are excluded from consolidated reports and from `by_restaurant`.
- Invalid dates, reversed ranges, ranges longer than 366 days, invalid timezones and mixed currencies in a consolidated report return `422`; unauthenticated calls return `401` and unauthorized roles `403`.

The dashboard endpoint remains consistent with the report: settled totals, payments, refunds and paid bills agree for the same date range and restaurant scope.

## Analytics API

`GET /api/v1/reports/analytics` shares the same authentication, filters, defaults and validation rules as `/api/v1/reports/sales` (same `restaurantId`, `from`, `to` and `timezone` parameters; unauthenticated `401`, unauthorized `403`, invalid input `422`). It is read-only and additive, and reuses the settled-only, timezone-aware and multi-restaurant batching rules above, so it adds no load to the billing hot path.

The response includes the same metadata as the sales report (`restaurant_id`, `restaurant_count`, `from`, `to`, `timezone`, `currency`, `generated_at`) and these sections:

- `top_products`: the ten best-selling settled line items in the range, aggregated by product id (falling back to the lowercased Portuguese name when a line has no product id), each with `name`, `name_en`, `quantity` and `net_cents`. Sorted by quantity descending, then net descending, then name.
- `hourly`: 24 fixed buckets (`hour` 0–23) of settled `net_cents` and `bills`, bucketed by settlement time in the restaurant timezone (or override). Empty hours are returned as zero.
- `weekday`: 7 fixed buckets (`weekday` 0–6, where 0 is Sunday, matching PostgreSQL `EXTRACT(DOW)`) of settled `net_cents` and `bills`.
- `channels`: per bill type (`dine_in` and `takeaway` are always present, plus any other recorded type), with `bills`, `net_cents` and `average_ticket_cents` (`net_cents / bills`, zero when there are no bills).

All sections honour settled-only filtering; open/unpaid bills are excluded and the totals agree with the equivalent sales report for the same scope.

## Admin UI

Admin navigation includes **Relatórios**. The page provides:

- Filters for restaurant (all active restaurants or one), `De`/`Até` dates, and optional timezone override, with validation feedback from the API.
- Summary cards for gross sales, discounts, net sales, VAT, payments, refunds, net received, paid bills and average ticket.
- A daily net-sales bar chart and detail tables for daily, restaurant, payment-method and VAT breakdowns.
- A shifts table with expected, recorded, counted and difference values.
- An analytics section (from `/api/v1/reports/analytics`): top-products ranking, a 24-bucket hourly bar chart, a 7-bucket weekday bar chart and a channel breakdown with average ticket. It is hidden when the period has no settled activity.
- Loading, error/retry and empty states. With no settled sales or shifts in the period, the page reports that there is no data and does not invent values.

## Local exports

**Exportar CSV** and **Exportar XLSX** save the currently loaded report locally without Python:

- CSV is UTF-8 with BOM and uses Portuguese headers/sections (`Resumo`, `Diário`, `Restaurantes`, `Pagamentos`, `IVA`, `Turnos`), decimal money values and proper quote/comma/newline escaping.
- XLSX is a valid ZIP workbook with six worksheets (`Resumo`, `Diário`, `Restaurantes`, `Pagamentos`, `IVA`, `Turnos`) containing numeric money cells and inline strings.
- Filenames are `relatorio-vendas_<from>_<to>.csv` and `relatorio-vendas_<from>_<to>.xlsx`.
- The default saver writes to `~/Downloads` when that directory exists (macOS/Linux), otherwise the system temporary directory, and shows the saved path in a notification.

## Verification

Use the static checks, builds and live health checks:

- `openapi/openapi.yaml`/`openapi.json` expose `GET /api/v1/reports/sales` and `GET /api/v1/reports/analytics` (129 `/api/v1` paths); the Dart client in `apps/packages/pos_core/lib/src/generated` is generated from `openapi/openapi.json`.
- Backend: `cd backend && gofmt -w . && go build ./... && go vet ./...`.
- Flutter Admin: `cd apps/pos_admin && flutter analyze && flutter build macos`.
- Flutter Staff: `cd apps/pos_staff && flutter analyze && flutter build macos` (or the matching platform build).
- Manual API checks cover settled-only filtering, discounts/VAT/payments/refunds, timezone boundaries and overrides, multi-restaurant consolidation, single-restaurant reports, dashboard consistency, validation/auth rules and archived-restaurant exclusion using real local data or a temporary database.
- Manual UI checks cover the Reports workspace (summary/charts/tables, filters and query parameters, CSV/XLSX export bytes and filenames) and the CSV/XLSX writers (UTF-8 BOM, ZIP/CRC32, sheets, escaping).
