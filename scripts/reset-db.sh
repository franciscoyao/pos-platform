#!/bin/sh
# DESTRUCTIVE: stop the stack and delete all persistent volumes (database, Caddy state).
set -eu

cd "$(dirname "$0")/.."

if [ "${1:-}" != "--yes" ]; then
  printf 'This deletes the PostgreSQL database and all other stack data. Type "yes" to continue: '
  read -r answer
  if [ "$answer" != "yes" ]; then
    echo "Aborted."
    exit 1
  fi
fi

docker compose down -v
echo "Stack stopped and volumes removed."
