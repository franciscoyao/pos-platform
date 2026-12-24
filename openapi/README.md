# OpenAPI

`openapi.yaml` and `openapi.json` in this directory are the OpenAPI 3.1.0 documents for the POS Platform API. Both are generated from the Huma operation registry in `backend/internal/api` - do not edit them by hand. The current committed spec has 126 `/api/v1` paths (including `POST /api/v1/restaurants/{restaurantId}/verify-admin-pin` and customer `customer_nif` fields).

- `openapi.yaml` is for review and diffs.
- `openapi.json` is the input for the Dart client generator used by `apps/packages/pos_core`.

## Regenerate

```sh
./scripts/generate.sh     # sqlc + OpenAPI (YAML and JSON)
make openapi              # OpenAPI only (YAML and JSON)
```

The underlying command is:

```sh
cd backend
go run ./cmd/openapi -out ../openapi/openapi.yaml -json-out ../openapi/openapi.json
```

## Generate the Dart client

The Flutter shared package `apps/packages/pos_core` contains a generated Dart client (library `pos_core_api`) under `lib/src/generated/`. Regenerate it after `openapi/openapi.json` changes:

```sh
./scripts/generate-dart-client.sh
# or: make dart-client
```

The script runs OpenAPI Generator CLI **v7.28.0** in Docker (`openapitools/openapi-generator-cli:v7.28.0`, multi-arch) so no local Java install is needed. It uses the `dart` generator with `pubLibrary=pos_core_api` and ignores generated tests/docs. Treat `apps/packages/pos_core/lib/src/generated/` as read-only output; hand-written wrappers live in `lib/src/api/` (`PosApi`, `PosApiConfig`, `PosSocket`, `ApiConnectionMonitor`).

## Live endpoints

When the stack is running, the API serves the same document and interactive docs:

| URL | Content |
|-----|---------|
| http://localhost/api/openapi.yaml | OpenAPI 3.1 YAML |
| http://localhost/api/openapi.json | OpenAPI 3.1 JSON |
| http://localhost/api/docs | Interactive documentation UI |
| http://localhost/api/schemas/{name} | JSON Schema per API type |
