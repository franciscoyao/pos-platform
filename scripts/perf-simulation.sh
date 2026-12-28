#!/usr/bin/env bash
# Runs the multi-restaurant load simulation against an ephemeral local
# PostgreSQL 18 container and a compiled API. Never touches production.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${SIM_POSTGRES_IMAGE:-postgres:18-alpine}"
DB_NAME="${SIM_DB_NAME:-pos_simulation_test}"
DB_USER="${SIM_PG_USER_NAME:-postgres}"
DB_PASSWORD="simulation-test-only-password"
CONTAINER="pos-simulation-pg-$$"

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker CLI is required" >&2
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "error: Docker daemon is not running" >&2
  exit 1
fi
if [[ "$DB_NAME" != *_test ]]; then
  echo "error: simulation database name must end in _test (got '$DB_NAME')" >&2
  exit 1
fi

free_port() {
  python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()'
}

PG_PORT="${SIM_PG_PORT:-$(free_port)}"
API_PORT="${SIM_API_PORT:-$(free_port)}"
if [ "$PG_PORT" = "$API_PORT" ]; then
  API_PORT="$(free_port)"
fi

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/pos-simulation.XXXXXX")"
API_PID=""

cleanup() {
  if [[ "${SIM_KEEP_LOGS:-0}" == "1" ]]; then
    if [ -f "$WORK_DIR/api.log" ]; then
      cp "$WORK_DIR/api.log" "${TMPDIR:-/tmp}/pos-simulation-api.log" >/dev/null 2>&1 || true
    fi
    docker logs "$CONTAINER" >"${TMPDIR:-/tmp}/pos-simulation-pg.log" 2>&1 || true
  fi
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

echo "starting ephemeral PostgreSQL container (${IMAGE})..." >&2
docker run --rm -d --name "$CONTAINER" \
  -e POSTGRES_USER="$DB_USER" \
  -e POSTGRES_PASSWORD="$DB_PASSWORD" \
  -e POSTGRES_DB="$DB_NAME" \
  -p "127.0.0.1:${PG_PORT}:5432" \
  "$IMAGE" \
  -c shared_preload_libraries=pg_stat_statements \
  -c pg_stat_statements.track=all \
  -c max_connections=200 >/dev/null

ready=0
for _ in $(seq 1 100); do
  if docker exec "$CONTAINER" pg_isready -U "$DB_USER" -d "$DB_NAME" >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 0.5
done
if [ "$ready" -ne 1 ]; then
  echo "error: simulation PostgreSQL container did not become ready" >&2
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
for _ in $(seq 1 120); do
  if curl -fsS "http://127.0.0.1:${API_PORT}/api/v1/health" >/dev/null 2>&1; then
    api_ready=1
    break
  fi
  if ! kill -0 "$API_PID" >/dev/null 2>&1; then
    break
  fi
  sleep 0.25
done
if [ "$api_ready" -ne 1 ]; then
  echo "error: simulation API did not become healthy" >&2
  cat "$WORK_DIR/api.log" >&2 || true
  exit 1
fi

export SIM_API_BASE="http://127.0.0.1:${API_PORT}"
export SIM_PG_CONTAINER="$CONTAINER"
export SIM_PG_USER="$DB_USER"
export SIM_PG_DB="$DB_NAME"
export SIM_API_PID="$API_PID"

node "$ROOT/scripts/perf_simulation.mjs"
