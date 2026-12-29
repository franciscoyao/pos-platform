#!/bin/sh
# Host health check for the POS production stack. Logs one summary line per run
# and exits non-zero when a problem is found. Set ALERT_WEBHOOK_URL to send a
# JSON {"text": "..."} POST on failure.
#
# Environment:
#   HEALTHCHECK_LOG              log file (default: logs/healthcheck.log)
#   HEALTHCHECK_URL              optional public API health URL to probe
#   BACKUP_DIR                   backup directory (default: backups)
#   BACKUP_MAX_AGE_HOURS         fail when newest scheduled backup is older (default: 36)
#   DISK_MAX_PERCENT             fail when root disk usage is at/above (default: 85)
#   PRINTER_FAILURE_THRESHOLD    fail when failed/needs_review print jobs in the
#                                last 24h exceed this (default: 0)
#   ALERT_WEBHOOK_URL            optional webhook receiving JSON on failure
set -u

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
LOG_FILE="${HEALTHCHECK_LOG:-logs/healthcheck.log}"
BACKUP_DIR="${BACKUP_DIR:-backups}"
DISK_MAX_PERCENT="${DISK_MAX_PERCENT:-85}"
BACKUP_MAX_AGE_HOURS="${BACKUP_MAX_AGE_HOURS:-36}"
PRINTER_FAILURE_THRESHOLD="${PRINTER_FAILURE_THRESHOLD:-0}"

mkdir -p "$(dirname "$LOG_FILE")"
if [ -f "$LOG_FILE" ] && [ "$(wc -c < "$LOG_FILE" | tr -d ' ')" -gt 5242880 ]; then
  mv "$LOG_FILE" "$LOG_FILE.1"
fi

FAIL=0
PROBLEMS=""
WARNINGS=""
log() {
  printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" >> "$LOG_FILE"
}
problem() {
  FAIL=1
  if [ -z "$PROBLEMS" ]; then
    PROBLEMS="$1"
  else
    PROBLEMS="$PROBLEMS; $1"
  fi
  log "PROBLEM: $1"
}
warning() {
  if [ -z "$WARNINGS" ]; then
    WARNINGS="$1"
  else
    WARNINGS="$WARNINGS; $1"
  fi
  log "WARNING: $1"
}

# Container state and Docker healthchecks.
for svc in db api caddy; do
  cid="$(docker compose ps -q "$svc" 2>/dev/null | head -n 1 || true)"
  if [ -z "$cid" ]; then
    problem "$svc container is not running"
    continue
  fi
  state="$(docker inspect -f '{{.State.Status}}' "$cid" 2>/dev/null || echo unknown)"
  if [ "$state" != "running" ]; then
    problem "$svc container state=$state"
    continue
  fi
  health="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$cid" 2>/dev/null || echo none)"
  if [ "$health" != "none" ] && [ "$health" != "healthy" ]; then
    problem "$svc container health=$health"
  fi
done

# Internal API health probe (does not depend on the public network).
API_BODY="$(docker compose exec -T api wget -q -O - http://127.0.0.1:8080/api/v1/health 2>/dev/null || true)"
if ! printf '%s' "$API_BODY" | grep -Eq '"status"[[:space:]]*:[[:space:]]*"ok"' \
  || ! printf '%s' "$API_BODY" | grep -Eq '"database"[[:space:]]*:[[:space:]]*"ok"'; then
  problem "api internal health check failed"
fi

# Optional public URL probe (verifies Caddy/TLS/public routing).
if [ -n "${HEALTHCHECK_URL:-}" ]; then
  if ! command -v curl >/dev/null 2>&1; then
    problem "HEALTHCHECK_URL is set but curl is missing"
  else
    PUBLIC_BODY="$(curl -fsS --max-time 10 "$HEALTHCHECK_URL" 2>/dev/null || true)"
    if ! printf '%s' "$PUBLIC_BODY" | grep -Eq '"status"[[:space:]]*:[[:space:]]*"ok"' \
      || ! printf '%s' "$PUBLIC_BODY" | grep -Eq '"database"[[:space:]]*:[[:space:]]*"ok"'; then
      problem "public health check failed"
    fi
  fi
fi

# Disk usage.
DISK_USED="$(df -P / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')"
case "$DISK_USED" in
  ''|*[!0-9]*) warning "could not read disk usage" ;;
  *)
    if [ "$DISK_USED" -ge "$DISK_MAX_PERCENT" ]; then
      problem "disk usage ${DISK_USED}% >= ${DISK_MAX_PERCENT}%"
    fi
    ;;
esac

# Newest scheduled backup age and checksum presence.
LATEST_BACKUP="$(ls -1t "$BACKUP_DIR"/${DB_NAME}_????????T??????Z.dump 2>/dev/null | head -n 1 || true)"
if [ -z "$LATEST_BACKUP" ]; then
  problem "no scheduled backup found in $BACKUP_DIR"
else
  MTIME="$(stat -c %Y "$LATEST_BACKUP" 2>/dev/null || stat -f %m "$LATEST_BACKUP" 2>/dev/null || echo 0)"
  NOW="$(date +%s)"
  if [ "$MTIME" -gt 0 ]; then
    AGE_HOURS=$(( (NOW - MTIME) / 3600 ))
    if [ "$AGE_HOURS" -gt "$BACKUP_MAX_AGE_HOURS" ]; then
      problem "newest scheduled backup is ${AGE_HOURS}h old (max ${BACKUP_MAX_AGE_HOURS}h)"
    fi
  else
    warning "could not read backup timestamp for $LATEST_BACKUP"
  fi
  if [ ! -f "$LATEST_BACKUP.sha256" ]; then
    problem "checksum missing for $LATEST_BACKUP"
  fi
fi

# Print job health in the last 24 hours (printer reliability visibility).
PRINT_COUNTS="$(docker compose exec -T db psql -U "$DB_USER" -d "$DB_NAME" -Atc \
  "SELECT (SELECT count(*) FROM print_jobs WHERE status IN ('failed','needs_review') AND created_at >= now() - interval '24 hours') || '|' || (SELECT count(*) FROM print_jobs WHERE status = 'pending' AND created_at < now() - interval '30 minutes')" 2>/dev/null || true)"
if [ -n "$PRINT_COUNTS" ]; then
  FAILED_JOBS="${PRINT_COUNTS%%|*}"
  PENDING_JOBS="${PRINT_COUNTS#*|}"
  case "$FAILED_JOBS" in
    ''|*[!0-9]*) warning "could not parse print job failure count" ;;
    *)
      if [ "$FAILED_JOBS" -gt "$PRINTER_FAILURE_THRESHOLD" ]; then
        problem "print jobs failed/needs_review in last 24h: ${FAILED_JOBS}"
      fi
      ;;
  esac
  case "$PENDING_JOBS" in
    ''|*[!0-9]*) ;;
    *)
      if [ "$PENDING_JOBS" -gt 0 ]; then
        warning "pending print jobs older than 30m: ${PENDING_JOBS}"
      fi
      ;;
  esac
else
  warning "could not query print job health"
fi

if [ "$FAIL" = "0" ]; then
  if [ -n "$WARNINGS" ]; then
    log "OK warnings: $WARNINGS"
  else
    log "OK"
  fi
  exit 0
fi

log "FAIL: $PROBLEMS"
if [ -n "${ALERT_WEBHOOK_URL:-}" ] && command -v curl >/dev/null 2>&1; then
  curl -fsS --max-time 10 -X POST -H 'Content-Type: application/json' \
    --data "{\"text\":\"POS platform health check failed: ${PROBLEMS}\"}" \
    "$ALERT_WEBHOOK_URL" >/dev/null 2>&1 || log "WARNING: alert webhook delivery failed"
fi
exit 1
