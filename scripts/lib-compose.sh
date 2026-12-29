#!/bin/sh
# Shared Docker Compose helpers for maintenance scripts. Source after cd repo root.
# The database container is never started through a possibly incomplete Compose
# overlay: when it is already running we just use it; when stopped we start it
# with the caller's Compose configuration.

db_container_running() {
  [ -n "$(docker compose ps --status running -q db 2>/dev/null || true)" ]
}

ensure_db_running() {
  if ! db_container_running; then
    docker compose up -d --wait db
  fi
}
