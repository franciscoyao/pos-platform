#!/bin/sh
# Regenerate sqlc query code and the committed OpenAPI 3.1 documents.
set -eu

cd "$(dirname "$0")/../backend"
PATH="$(go env GOPATH)/bin:$PATH"
export PATH

if ! command -v sqlc >/dev/null 2>&1; then
  echo "error: sqlc not found. Run ./scripts/install-dev-tools.sh first." >&2
  exit 1
fi

sqlc generate
go run ./cmd/openapi -out ../openapi/openapi.yaml -json-out ../openapi/openapi.json

echo "OpenAPI documents updated. If the API surface changed, regenerate the Dart client with:"
echo "  ./scripts/generate-dart-client.sh"
