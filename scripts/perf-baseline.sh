#!/usr/bin/env bash
# Measures API latency and PostgreSQL query counts against an ephemeral local
# stack (Docker PostgreSQL 18 + compiled Go API). It never touches production.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${PERF_POSTGRES_IMAGE:-postgres:18-alpine}"
DB_NAME="pos_baseline_test"
DB_USER="postgres"
DB_PASSWORD="baseline-test-only-password"
CONTAINER="pos-baseline-pg-$$"

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker CLI is required" >&2
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "error: Docker daemon is not running" >&2
  exit 1
fi
if [[ "$DB_NAME" != *_test ]]; then
  echo "error: baseline database name must end in _test" >&2
  exit 1
fi

free_port() {
  python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()'
}

PG_PORT="${PERF_PG_PORT:-$(free_port)}"
API_PORT="${PERF_API_PORT:-$(free_port)}"
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/pos-perf-baseline.XXXXXX")"
API_PID=""

cleanup() {
  if [ -n "$API_PID" ] && kill -0 "$API_PID" >/dev/null 2>&1; then
    kill "$API_PID" >/dev/null 2>&1 || true
    wait "$API_PID" >/dev/null 2>&1 || true
  fi
  docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT INT TERM

echo "building backend binary..." >&2
(cd "$ROOT/backend" && go build -o "$WORK_DIR/api" ./cmd/api)

docker run --rm -d --name "$CONTAINER" \
  -e POSTGRES_USER="$DB_USER" \
  -e POSTGRES_PASSWORD="$DB_PASSWORD" \
  -e POSTGRES_DB="$DB_NAME" \
  -p "127.0.0.1:${PG_PORT}:5432" \
  "$IMAGE" \
  -c shared_preload_libraries=pg_stat_statements \
  -c pg_stat_statements.track=all >/dev/null

ready=0
for _ in $(seq 1 80); do
  if docker exec "$CONTAINER" pg_isready -U "$DB_USER" -d "$DB_NAME" >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 0.5
done
if [ "$ready" -ne 1 ]; then
  echo "error: baseline PostgreSQL container did not become ready" >&2
  docker logs "$CONTAINER" >&2 || true
  exit 1
fi

docker exec "$CONTAINER" psql -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 -c \
  "CREATE EXTENSION IF NOT EXISTS pg_stat_statements;" >/dev/null

echo "starting API on 127.0.0.1:${API_PORT}..." >&2
APP_ENV=development \
HTTP_ADDR="127.0.0.1:${API_PORT}" \
DB_HOST=127.0.0.1 \
DB_PORT="$PG_PORT" \
DB_USER="$DB_USER" \
DB_PASSWORD="$DB_PASSWORD" \
DB_NAME="$DB_NAME" \
DB_SSLMODE=disable \
CUSTOMER_BASE_URL="http://127.0.0.1:${API_PORT}" \
"$WORK_DIR/api" >"$WORK_DIR/api.log" 2>&1 &
API_PID=$!

api_ready=0
for _ in $(seq 1 100); do
  if curl -fsS "http://127.0.0.1:${API_PORT}/api/v1/health" >/dev/null 2>&1; then
    api_ready=1
    break
  fi
  if ! kill -0 "$API_PID" >/dev/null 2>&1; then
    break
  fi
  sleep 0.2
done
if [ "$api_ready" -ne 1 ]; then
  echo "error: baseline API did not become healthy" >&2
  cat "$WORK_DIR/api.log" >&2 || true
  exit 1
fi

export PERF_API_BASE="http://127.0.0.1:${API_PORT}"
export PERF_PG_CONTAINER="$CONTAINER"
export PERF_PG_USER="$DB_USER"
export PERF_PG_DB="$DB_NAME"

python3 "$ROOT/scripts/perf_baseline.py"
