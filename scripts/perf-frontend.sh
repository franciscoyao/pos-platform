#!/usr/bin/env bash
# Builds both customer websites and measures bundle sizes plus headless Chrome
# render timings against an ephemeral local API + PostgreSQL stack. It never
# touches production data.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${PERF_POSTGRES_IMAGE:-postgres:18-alpine}"
DB_USER="postgres"
DB_PASSWORD="frontend-test-only-password"
CONTAINER="pos-frontend-pg-$$"
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/pos-perf-frontend.XXXXXX")"
API_PID=""

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker CLI is required" >&2
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "error: Docker daemon is not running" >&2
  exit 1
fi
CHROME_BIN="${CHROME_BIN:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
if [ ! -x "$CHROME_BIN" ]; then
  echo "error: Chrome binary not found at $CHROME_BIN (set CHROME_BIN)" >&2
  exit 1
fi

free_port() {
  python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()'
}

stop_api() {
  if [ -n "$API_PID" ] && kill -0 "$API_PID" >/dev/null 2>&1; then
    kill "$API_PID" >/dev/null 2>&1 || true
    wait "$API_PID" >/dev/null 2>&1 || true
  fi
  API_PID=""
}

cleanup() {
  stop_api
  docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT INT TERM

echo "building backend binary..." >&2
(cd "$ROOT/backend" && go build -o "$WORK_DIR/api" ./cmd/api)

for site in brasa-de-miraflores brasa-quente; do
  echo "building website $site..." >&2
  (cd "$ROOT/web/$site" && npm run build >/dev/null)
done

PG_PORT="$(free_port)"
echo "starting temporary PostgreSQL on 127.0.0.1:${PG_PORT}..." >&2
docker run --rm -d --name "$CONTAINER" \
  -e POSTGRES_USER="$DB_USER" \
  -e POSTGRES_PASSWORD="$DB_PASSWORD" \
  -e POSTGRES_DB="pos_frontend_miraflores_test" \
  -p "127.0.0.1:${PG_PORT}:5432" \
  "$IMAGE" >/dev/null

ready=0
for _ in $(seq 1 80); do
  if docker exec "$CONTAINER" pg_isready -U "$DB_USER" -d pos_frontend_miraflores_test >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 0.5
done
if [ "$ready" -ne 1 ]; then
  echo "error: frontend PostgreSQL container did not become ready" >&2
  docker logs "$CONTAINER" >&2 || true
  exit 1
fi
docker exec "$CONTAINER" createdb -U "$DB_USER" pos_frontend_quente_test

measure_site() {
  local site="$1"
  local db_name="$2"
  local restaurant_name="$3"
  local api_port
  api_port="$(free_port)"
  echo "starting API for $site on 127.0.0.1:${api_port}..." >&2
  APP_ENV=development \
  HTTP_ADDR="127.0.0.1:${api_port}" \
  DB_HOST=127.0.0.1 \
  DB_PORT="$PG_PORT" \
  DB_USER="$DB_USER" \
  DB_PASSWORD="$DB_PASSWORD" \
  DB_NAME="$db_name" \
  DB_SSLMODE=disable \
  CUSTOMER_BASE_URL="http://127.0.0.1:${api_port}" \
  "$WORK_DIR/api" >"$WORK_DIR/api-${site}.log" 2>&1 &
  API_PID=$!

  local api_ready=0
  for _ in $(seq 1 100); do
    if curl -fsS "http://127.0.0.1:${api_port}/api/v1/health" >/dev/null 2>&1; then
      api_ready=1
      break
    fi
    if ! kill -0 "$API_PID" >/dev/null 2>&1; then
      break
    fi
    sleep 0.2
  done
  if [ "$api_ready" -ne 1 ]; then
    echo "error: API for $site did not become healthy" >&2
    cat "$WORK_DIR/api-${site}.log" >&2 || true
    stop_api
    return 1
  fi

  local seed_file="$WORK_DIR/seed-${site}.json"
  PERF_API_BASE="http://127.0.0.1:${api_port}" \
  PERF_RESTAURANT_NAME="$restaurant_name" \
  PERF_SEED_OUT="$seed_file" \
  python3 "$ROOT/scripts/perf_baseline.py" --seed-only
  local restaurant_id
  restaurant_id="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["restaurant_id"])' "$seed_file")"

  node "$ROOT/scripts/perf_frontend.mjs" \
    --dist="$ROOT/web/$site/dist" \
    --base-path="/$site" \
    --api-base="http://127.0.0.1:${api_port}" \
    --restaurant-id="$restaurant_id" \
    --label="$site" \
    --runs="${PERF_FRONTEND_RUNS:-5}" \
    --warmup="${PERF_FRONTEND_WARMUP:-1}"

  stop_api
}

measure_site brasa-de-miraflores pos_frontend_miraflores_test "Brasa de Miraflores"
measure_site brasa-quente pos_frontend_quente_test "Brasa Quente"
