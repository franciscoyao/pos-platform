#!/bin/sh
# Start the local stack (builds images if needed and waits until healthy).
set -eu

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

./scripts/build-customer.sh
docker compose up -d --build --wait
docker compose ps
