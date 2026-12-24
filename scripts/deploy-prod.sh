#!/bin/sh
# Build the customer websites and start the production Compose overlay.
set -eu

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  echo "error: .env is missing. Run: cp deploy/env.production.example .env and edit it." >&2
  exit 1
fi

. ./.env

case "${POSTGRES_PASSWORD:-}" in
  ""|pos_local_dev_password|CHANGE_ME*)
    echo "error: set a strong POSTGRES_PASSWORD in .env before deploying to production." >&2
    exit 1
    ;;
esac

case "${SITE_ADDRESS:-}" in
  ""|:80|:443|localhost|localhost:*)
    echo "error: set SITE_ADDRESS to the public domain in .env before deploying to production." >&2
    exit 1
    ;;
esac

./scripts/build-customer.sh
docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml up -d --build --wait
docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml ps
