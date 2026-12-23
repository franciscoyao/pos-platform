#!/bin/sh
# Add the two real restaurant profiles (Brasa de Miraflores, Brasa Quente)
# without overwriting any existing restaurant or business record.
set -eu

cd "$(dirname "$0")/.."
if [ -f .env ]; then
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
fi

cd backend
DB_HOST="${IMPORT_DB_HOST:-127.0.0.1}" \
DB_PORT="${POSTGRES_PORT:-5432}" \
DB_USER="${POSTGRES_USER:-pos}" \
DB_PASSWORD="${POSTGRES_PASSWORD:-pos_local_dev_password}" \
DB_NAME="${POSTGRES_DB:-pos_platform}" \
DB_SSLMODE="${DB_SSLMODE:-disable}" \
go run ./cmd/import-profiles "$@"
