#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export AI_LOCAL_HOST="${AI_LOCAL_HOST:-127.0.0.1}"
export AI_LOCAL_PORT="${AI_LOCAL_PORT:-8765}"
exec .venv/bin/python -m ai_local.main
