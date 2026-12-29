#!/bin/sh
# Restore a pg_dump custom-format backup into a target database.
# Usage: scripts/restore-db.sh <backup.dump> [--database NAME] [--yes]
# Default target is <DB_NAME>_restore so production/local data is never replaced
# unless --database names it explicitly. The target database is dropped and
# recreated, so --yes is required for any non-empty or existing target.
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

FILE=""
TARGET=""
CONFIRMED=0
while [ $# -gt 0 ]; do
  case "$1" in
    --database)
      TARGET="${2:-}"
      shift 2
      ;;
    --yes)
      CONFIRMED=1
      shift
      ;;
    -h|--help)
      sed -n '2,7p' "$0"
      exit 0
      ;;
    *)
      if [ -z "$FILE" ]; then
        FILE="$1"
      else
        echo "Unexpected argument: $1" >&2
        exit 2
      fi
      shift
      ;;
  esac
done

if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
  echo "Backup file not found. Usage: scripts/restore-db.sh <backup.dump> [--database NAME] [--yes]" >&2
  exit 2
fi

if [ -z "$TARGET" ]; then
  TARGET="${POSTGRES_DB:-pos_platform}_restore"
fi

case "$TARGET" in
  *[!A-Za-z0-9_]*)
    echo "Invalid target database name: $TARGET" >&2
    exit 2
    ;;
esac

DB_USER="${POSTGRES_USER:-pos}"
if [ "$CONFIRMED" != "1" ]; then
  echo "This will DROP and recreate database '$TARGET' and restore $FILE." >&2
  echo "Re-run with --yes to confirm (use --database to pick another target)." >&2
  exit 1
fi

if [ -f "$FILE.sha256" ] && command -v sha256sum >/dev/null 2>&1; then
  (cd "$(dirname "$FILE")" && sha256sum -c "$(basename "$FILE").sha256")
elif [ -f "$FILE.sha256" ] && command -v shasum >/dev/null 2>&1; then
  expected="$(awk '{print $1}' "$FILE.sha256")"
  actual="$(shasum -a 256 "$FILE" | awk '{print $1}')"
  if [ "$expected" != "$actual" ]; then
    echo "Checksum mismatch for $FILE" >&2
    exit 1
  fi
fi

ensure_db_running

# Terminate connections, recreate target DB, then restore in one transaction.
docker compose exec -T db psql -U "$DB_USER" -d postgres -v ON_ERROR_STOP=1 <<SQL
SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$TARGET' AND pid <> pg_backend_pid();
DROP DATABASE IF EXISTS "$TARGET";
CREATE DATABASE "$TARGET" OWNER "$DB_USER";
SQL

docker compose exec -T db pg_restore -U "$DB_USER" -d "$TARGET" --no-owner --no-acl --exit-on-error < "$FILE"

COUNT="$(docker compose exec -T db psql -U "$DB_USER" -d "$TARGET" -Atc "SELECT count(*) FROM restaurants;")"
MIGRATIONS="$(docker compose exec -T db psql -U "$DB_USER" -d "$TARGET" -Atc "SELECT count(*) FROM goose_db_version WHERE is_applied;")"
echo "Restore verified: database=$TARGET restaurants=$COUNT goose_versions=$MIGRATIONS"
