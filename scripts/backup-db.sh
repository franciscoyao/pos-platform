#!/bin/sh
# Create a compressed PostgreSQL backup inside ./backups using the compose database container.
set -eu

cd "$(dirname "$0")/.."
# shellcheck disable=SC1091
. ./scripts/lib-compose.sh

if [ -f .env ]; then
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
fi

DB_USER="${POSTGRES_USER:-pos}"
DB_NAME="${POSTGRES_DB:-pos_platform}"
OUT_DIR="${1:-backups}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$OUT_DIR"
FILE="$OUT_DIR/${DB_NAME}_${STAMP}.dump"

ensure_db_running
docker compose exec -T db pg_dump -U "$DB_USER" -d "$DB_NAME" --format=custom --no-owner --no-acl > "$FILE"

if [ ! -s "$FILE" ]; then
  echo "Backup failed: $FILE is empty" >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  (cd "$OUT_DIR" && sha256sum "$(basename "$FILE")" > "$(basename "$FILE").sha256")
elif command -v shasum >/dev/null 2>&1; then
  (cd "$OUT_DIR" && shasum -a 256 "$(basename "$FILE")" > "$(basename "$FILE").sha256")
fi

echo "Backup written: $FILE"
