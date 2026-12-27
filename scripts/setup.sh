#!/bin/sh
# First-time local setup: checks Docker, creates .env, builds images and starts the stack.
set -eu

cd "$(dirname "$0")/.."

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker is not installed. See docs/getting-started.md." >&2
  exit 1
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "error: the docker compose plugin is not available. See docs/getting-started.md." >&2
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "error: Docker is not running. Start Docker Desktop (Mac) or the docker service (Linux), then retry." >&2
  exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
  echo "error: npm is required to build the customer websites. Install Node.js ^20.19.0 or >=22.12.0 (see docs/getting-started.md)." >&2
  exit 1
fi

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

./scripts/build-customer.sh
docker compose up -d --build --wait

. ./.env
http_port="${HTTP_PORT:-80}"
api_port="${API_PORT:-8080}"

echo
echo "POS Platform is running."
echo "  Brasa Miraflores: http://localhost:${http_port}/brasa-de-miraflores/"
echo "  Brasa Quente   : http://localhost:${http_port}/brasa-quente/"
echo "  API docs      : http://localhost:${http_port}/api/docs"
echo "  API health    : http://localhost:${http_port}/api/v1/health"
echo "  OpenAPI YAML  : http://localhost:${http_port}/api/openapi.yaml"
echo "  API direct    : http://localhost:${api_port}/api/v1/health"
echo
echo "Stop with: ./scripts/stop.sh  (or: make stop)"
