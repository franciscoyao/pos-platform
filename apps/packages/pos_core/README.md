# pos_core

Shared Flutter package for POS Platform apps: generated Dart API client, connection handling, local Drift/SQLite storage, the design system theme and reusable widgets.

## Contents

| Area | Files | Notes |
|------|-------|-------|
| Generated API client | `lib/src/generated/` | Produced from `openapi/openapi.json` by OpenAPI Generator CLI v7.28.0 (`dart` generator, library `pos_core_api`). Never edit by hand |
| API configuration | `lib/src/api/api_config.dart` | `PosApiConfig`: base URL normalisation, `API_BASE_URL` from `--dart-define`, health URI, WebSocket URI derivation |
| Typed API facade | `lib/src/api/pos_api.dart` | `PosApi` wraps the generated client. `checkHealth()` returns `HealthBody` or throws `PosApiException` (status code, network error, timeout) |
| Connection monitoring | `lib/src/api/connection_monitor.dart` | `ApiConnectionMonitor` (`ChangeNotifier`) polls `/api/v1/health`, exposes `ApiConnectionStatus` and `HealthSnapshot` |
| WebSocket transport | `lib/src/api/pos_socket.dart` | `PosSocket`: reconnecting WebSocket client with JSON decoding and status stream, used against the backend `/api/v1/ws` live updates endpoint |
| Local database | `lib/src/local/app_database.dart` (+ generated `.g.dart`) | Drift/SQLite with `CachedMenus` (menu snapshots as raw payload JSON) and `LocalDrafts` (unfinished local work plus preference payloads stored with `draftType = 'pref'`: session/terminal prefs, `kiosk_language`, `kiosk_printer`, `waiter_printer_<restaurantId>`). Open on device with `openAppDatabase()` |
| Printing | `lib/src/printing/` | `PrintWorker` for station print jobs (claim → TCP :9100 → complete), with injectable transport; `DevicePrinterService` + `DevicePrinterConfig` for local LAN/Bluetooth/USB printing through the platform `pos_staff/printer` channel; ESC/POS ticket helpers. Kiosk ticket formatting lives in `apps/pos_staff/lib/src/printing/kiosk_printer.dart` |
| Shared ops pages | `lib/ops.dart`, `lib/src/ops/` | Waiter, Cashier, Kitchen and Bar terminal UI shared by Admin and Staff: floor/table workflow, merge/separate by bill items, split payments, local receipt printing, KDS, online takeaway handling and printer setup |
| Design system | `lib/src/theme/` | `PosColors` (official palette), `PosSpacing`/`PosRadii`/`PosBreakpoints`, `PosTheme.light()` |
| Widgets | `lib/src/widgets/` | `PosButton`, `PosTextField`, `PosDropdown`, `PosCard`, `PosDialog`/`showPosConfirmDialog`, `PosSidebar`, `PosAppShell`, `PosStatusBadge`, `PosLoadingIndicator`, `PosEmptyState`, `PosErrorMessage`, `PosConnectionIndicator`, `PosPageHeader`, `DevicePrinterDialog` (LAN/Bluetooth/USB setup, paper width, test print) |

Core APIs, theme and widgets are exported from `package:pos_core/pos_core.dart`; shared terminal pages and device-printer helpers are exported from `package:pos_core/ops.dart`.

## Regenerating the Dart API client

After the Go API (and therefore `openapi/openapi.json`) changes:

```sh
# from the repository root
./scripts/generate.sh              # sqlc + OpenAPI YAML/JSON
./scripts/generate-dart-client.sh  # OpenAPI 3.1 JSON -> lib/src/generated/
```

`generate-dart-client.sh` runs `openapitools/openapi-generator-cli:v7.28.0` in Docker:

```sh
docker run --rm -v "$PWD/openapi:/spec:ro" -v "$tmp:/out" \
  openapitools/openapi-generator-cli:v7.28.0 generate \
  -i /spec/openapi.json -g dart -o /out \
  --additional-properties=pubName=pos_core,pubLibrary=pos_core_api,pubVersion=0.1.0,pubDescription="POS Platform API client" \
  --global-property=apiTests=false,modelTests=false,apiDocs=false,modelDocs=false
```

The script copies `lib/` from the generator output into `lib/src/generated/`.

## Regenerating Drift code

Only needed after changing tables in `lib/src/local/app_database.dart`:

```sh
cd apps/packages/pos_core
dart run build_runner build --delete-conflicting-outputs
```

## Analyze

```sh
cd apps/packages/pos_core
flutter analyze
```
