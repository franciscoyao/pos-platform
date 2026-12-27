#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/macos-open-pos-app.sh pos_admin
  ./scripts/macos-open-pos-app.sh pos_staff
  ./scripts/macos-open-pos-app.sh /path/to/pos_admin.app
  ./scripts/macos-open-pos-app.sh /path/to/pos-admin-macos-universal.zip
  ./scripts/macos-open-pos-app.sh all

Removes the macOS download quarantine flag from the downloaded release app and
opens it. Gatekeeper stays enabled; sudo is not required.
EOF
}

extract_zip() {
  local zip="$1"
  local destination="$HOME/Downloads"
  local entry
  entry="$(unzip -Z1 "$zip" | awk -F/ '/\.app\/$/{print $1; exit}')"
  if [[ -z "$entry" ]]; then
    echo "error: no .app bundle found inside $zip" >&2
    return 1
  fi
  mkdir -p "$destination"
  unzip -q -o "$zip" -d "$destination"
  printf '%s/%s\n' "$destination" "$entry"
}

find_app() {
  local name="$1"
  local dir found
  for dir in "$HOME/Downloads" "$HOME/Desktop" "$HOME/Applications" "$PWD"; do
    [[ -d "$dir" ]] || continue
    found="$(find "$dir" -maxdepth 5 -type d -name "${name}.app" -print -quit 2>/dev/null || true)"
    if [[ -n "$found" ]]; then
      printf '%s\n' "$found"
      return 0
    fi
  done
  return 1
}

find_zip() {
  local name="$1"
  local zip
  for zip in \
    "$HOME/Downloads"/pos-*macos*.zip \
    "$HOME/Downloads"/pos_*macos*.zip \
    "$PWD"/pos-*macos*.zip \
    "$PWD"/pos_*macos*.zip; do
    [[ -f "$zip" ]] || continue
    if unzip -Z1 "$zip" 2>/dev/null | grep -q "^${name}\\.app/$"; then
      printf '%s\n' "$zip"
      return 0
    fi
  done
  return 1
}

resolve_named_app() {
  local name="$1"
  local app zip
  if app="$(find_app "$name")"; then
    printf '%s\n' "$app"
    return 0
  fi
  if zip="$(find_zip "$name")"; then
    extract_zip "$zip"
    return 0
  fi
  return 1
}

open_one() {
  local target="$1"
  local app=""

  if [[ "$target" == *.zip ]]; then
    [[ -f "$target" ]] || { echo "error: zip not found: $target" >&2; return 1; }
    app="$(extract_zip "$target")"
  elif [[ "$target" == *.app ]]; then
    if [[ -d "$target" ]]; then
      app="$target"
    elif [[ -f "$target" ]]; then
      echo "error: expected an .app bundle directory, got a file: $target" >&2
      return 1
    else
      echo "error: app not found: $target" >&2
      return 1
    fi
  else
    app="$(resolve_named_app "$target")" || {
      echo "error: ${target}.app not found, and no matching macOS zip was found in Downloads or the current directory. Unzip the release archive first, or pass the .app/.zip path." >&2
      return 1
    }
  fi

  echo "Found: $app"
  xattr -dr com.apple.quarantine "$app" 2>/dev/null || true
  echo "Removed the macOS quarantine flag. Opening..."
  open "$app"
  echo "If macOS still blocks it, open System Settings -> Privacy & Security -> Open Anyway."
}

target="${1:-}"
if [[ -z "$target" ]]; then
  usage
  exit 1
fi

case "$target" in
  -h|--help)
    usage
    ;;
  all)
    for name in pos_admin pos_staff; do
      if app="$(resolve_named_app "$name")"; then
        open_one "$app"
      else
        echo "Skipping $name: ${name}.app and matching macOS zip not found." >&2
      fi
    done
    ;;
  pos_admin|pos_staff|*.app|*.zip)
    open_one "$target"
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac
