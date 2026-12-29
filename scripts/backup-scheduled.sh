#!/bin/sh
# Scheduled backup wrapper: creates a backup, verifies its checksum, optionally
# restores it into an ephemeral database, and prunes old scheduled backups.
#
# Environment:
#   BACKUP_DIR                backup directory (default: backups)
#   BACKUP_RETENTION_DAYS     keep scheduled dumps newer than this (default: 14)
#   VERIFY_RESTORE            auto (default, weekly), always, or never
#   BACKUP_VERIFY_WEEKDAY     ISO weekday for auto verify, 1=Mon..7=Sun (default: 7)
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

DB_NAME="${POSTGRES_DB:-pos_platform}"
OUT_DIR="${BACKUP_DIR:-backups}"
RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-14}"
VERIFY_RESTORE="${VERIFY_RESTORE:-auto}"
VERIFY_WEEKDAY="${BACKUP_VERIFY_WEEKDAY:-7}"
mkdir -p "$OUT_DIR"

RESULT="$(./scripts/backup-db.sh "$OUT_DIR")"
echo "$RESULT"
FILE="${RESULT#Backup written: }"
if [ -z "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "Scheduled backup failed: no dump file produced" >&2
  exit 1
fi

if [ ! -f "$FILE.sha256" ]; then
  echo "Scheduled backup failed: checksum file missing" >&2
  exit 1
fi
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

DOW="$(date -u +%u)"
if [ "$VERIFY_RESTORE" = "always" ] || [ "$VERIFY_RESTORE" = "1" ]; then
  ./scripts/verify-backup.sh "$FILE"
elif [ "$VERIFY_RESTORE" = "auto" ] && [ "$DOW" = "$VERIFY_WEEKDAY" ]; then
  ./scripts/verify-backup.sh "$FILE"
fi

find "$OUT_DIR" -maxdepth 1 -type f -name "${DB_NAME}_????????T??????Z.dump" -mtime +"$RETENTION_DAYS" | while IFS= read -r old; do
  rm -f "$old" "$old.sha256"
  echo "Pruned old backup: $old"
done
