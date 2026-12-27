#!/bin/sh
# Build both independent customer websites served by Caddy.
set -eu

cd "$(dirname "$0")/.."

if ! command -v npm >/dev/null 2>&1; then
  echo "error: npm is required to build the customer websites. Install Node.js ^20.19.0 or >=22.12.0 and retry." >&2
  exit 1
fi

for app in brasa-de-miraflores brasa-quente; do
  cd "web/$app"
  if [ ! -d node_modules ]; then
    npm ci
  fi
  npm run build
  cd ../..
  echo "Customer website built into web/$app/dist"
done
