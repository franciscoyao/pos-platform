#!/bin/sh
# Restore a backup into an ephemeral <DB_NAME>_verify database, check core
# tables, then drop the verification database. Never touches the live database.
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

FILE="${1:-}"
if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
  echo "Backup file not found. Usage: scripts/verify-backup.sh <backup.dump>" >&2
  exit 2
fi

DB_USER="${POSTGRES_USER:-pos}"
DB_NAME="${POSTGRES_DB:-pos_platform}"
TARGET="${DB_NAME}_verify"

if [ "$TARGET" = "$DB_NAME" ]; then
  echo "Refusing to verify into the live database" >&2
  exit 1
fi

if [ -f "$FILE.sha256" ]; then
  if command -v sha256sum >/dev/null 2>&1; then
    (cd "$(dirname "$FILE")" && sha256sum -c "$(basename "$FILE").sha256")
  elif command -v shasum >/dev/null 2>&1; then
    expected="$(awk '{print $1}' "$FILE.sha256")"
    actual="$(shasum -a 256 "$FILE" | awk '{print $1}')"
    if [ "$expected" != "$actual" ]; then
      echo "Checksum mismatch for $FILE" >&2
      exit 1
    fi
  fi
fi

ensure_db_running

cleanup() {
  status=$?
  docker compose exec -T db psql -U "$DB_USER" -d postgres -v ON_ERROR_STOP=1 >/dev/null 2>&1 <<SQL || true
SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$TARGET' AND pid <> pg_backend_pid();
DROP DATABASE IF EXISTS "$TARGET";
SQL
  exit "$status"
}
trap cleanup EXIT INT TERM

docker compose exec -T db psql -U "$DB_USER" -d postgres -v ON_ERROR_STOP=1 >/dev/null <<SQL
SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$TARGET' AND pid <> pg_backend_pid();
DROP DATABASE IF EXISTS "$TARGET";
CREATE DATABASE "$TARGET" OWNER "$DB_USER";
SQL

docker compose exec -T db pg_restore -U "$DB_USER" -d "$TARGET" --no-owner --no-acl --exit-on-error < "$FILE"

RESTAURANTS="$(docker compose exec -T db psql -U "$DB_USER" -d "$TARGET" -Atc "SELECT count(*) FROM restaurants;")"
MIGRATIONS="$(docker compose exec -T db psql -U "$DB_USER" -d "$TARGET" -Atc "SELECT count(*) FROM goose_db_version WHERE is_applied;")"

case "$RESTAURANTS" in
  ''|*[!0-9]*)
    echo "Restore verification failed: restaurants count is invalid ($RESTAURANTS)" >&2
    exit 1
    ;;
esac
case "$MIGRATIONS" in
  ''|*[!0-9]*|0)
    echo "Restore verification failed: goose_db_version count is invalid ($MIGRATIONS)" >&2
    exit 1
    ;;
esac

echo "Backup verified: file=$FILE restaurants=$RESTAURANTS goose_versions=$MIGRATIONS"
