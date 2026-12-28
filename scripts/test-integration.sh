#!/usr/bin/env bash
# Runs the Go test suite, including database integration tests, against an
# ephemeral local PostgreSQL container. It never connects to production data.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${POS_TEST_POSTGRES_IMAGE:-postgres:18-alpine}"
PORT="${POS_TEST_POSTGRES_PORT:-55432}"
CONTAINER="pos-integration-pg-$$"
DB_NAME="pos_test"
DB_USER="postgres"

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker CLI is required to start the ephemeral test database" >&2
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "error: Docker daemon is not running" >&2
  exit 1
fi

cleanup() {
  docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
}
trap cleanup EXIT INT TERM

docker run --rm -d --name "$CONTAINER" \
  -e POSTGRES_USER="$DB_USER" \
  -e POSTGRES_PASSWORD="test-only-password" \
  -e POSTGRES_DB="$DB_NAME" \
  -p "127.0.0.1:${PORT}:5432" \
  "$IMAGE" >/dev/null

ready=0
for _ in $(seq 1 60); do
  if docker exec "$CONTAINER" pg_isready -U "$DB_USER" -d "$DB_NAME" >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 0.5
done
if [ "$ready" -ne 1 ]; then
  echo "error: test PostgreSQL container did not become ready" >&2
  docker logs "$CONTAINER" >&2 || true
  exit 1
fi

export POS_TEST_DATABASE_URL="postgres://${DB_USER}:test-only-password@127.0.0.1:${PORT}/${DB_NAME}?sslmode=disable"

cd "$ROOT/backend"
go test ./... -count=1 "$@"
