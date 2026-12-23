#!/bin/sh
# Stop the local stack. Containers and the network are removed; data volumes are kept.
set -eu

cd "$(dirname "$0")/.."
docker compose down
