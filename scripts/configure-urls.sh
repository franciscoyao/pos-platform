#!/usr/bin/env bash
# Configure the public URL/API settings for a production deployment.
set -euo pipefail

cd "$(dirname "$0")/.."

usage() {
  cat <<'EOF'
Usage:
  ./scripts/configure-urls.sh https://pos.example.com [options]

Writes the production .env values used by Caddy, the API and the customer
websites (SITE_ADDRESS, HTTP/HTTPS ports, CUSTOMER_BASE_URL*), generates a
strong POSTGRES_PASSWORD when one is missing or still a placeholder, and
optionally deploys the server stack and/or triggers a GitHub app release.

A release-only run (--release without --deploy/--env-file) does not read or
modify .env, so it is safe to run on a development machine.

Options:
  --deploy             Run ./scripts/deploy-prod.sh after writing .env
  --release TAG        Trigger the "Release downloadable apps" workflow with
                       the new API URL and release tag (needs gh auth)
  --env-file PATH      Write to PATH instead of .env
  --allow-http         Allow an http:// URL (non-TLS, for testing only)
  -h, --help           Show this help

Examples:
  # On the Oracle Cloud server: write .env, build websites, start the stack
  ./scripts/configure-urls.sh https://pos.example.com --deploy

  # On your Mac: trigger new downloads with the Oracle API URL compiled in
  ./scripts/configure-urls.sh https://pos.example.com --release v0.2.0
EOF
}

die() {
  echo "error: $*" >&2
  exit 1
}

base_url=""
do_deploy=false
release_tag=""
release_requested=false
env_file=""
env_file_explicit=false
allow_http=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --deploy)
      do_deploy=true
      shift
      ;;
    --release)
      [[ $# -ge 2 ]] || die "--release requires a tag, e.g. --release v0.2.0"
      release_tag="$2"
      release_requested=true
      shift 2
      ;;
    --release=*)
      release_tag="${1#*=}"
      release_requested=true
      shift
      ;;
    --env-file)
      [[ $# -ge 2 ]] || die "--env-file requires a path"
      env_file="$2"
      env_file_explicit=true
      shift 2
      ;;
    --env-file=*)
      env_file="${1#*=}"
      env_file_explicit=true
      shift
      ;;
    --allow-http)
      allow_http=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      [[ -z "$base_url" ]] || die "only one base URL may be given"
      base_url="$1"
      shift
      ;;
  esac
done

if [[ "$release_requested" == true && ! "$release_tag" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]]; then
  die "invalid release tag: '$release_tag' (use e.g. v0.2.0)"
fi
if [[ "$env_file_explicit" == true && -z "$env_file" ]]; then
  die "--env-file requires a non-empty path"
fi

[[ -n "$base_url" ]] || { usage >&2; exit 1; }

while [[ "$base_url" == */ ]]; do
  base_url="${base_url%/}"
done

[[ "$base_url" =~ ^([A-Za-z][A-Za-z0-9+.-]*)://([^/?#]+)$ ]] ||
  die "base URL must look like https://pos.example.com (no path or query)"

scheme="$(printf '%s' "${BASH_REMATCH[1]}" | tr '[:upper:]' '[:lower:]')"
authority="${BASH_REMATCH[2]}"
[[ "$authority" != *@* ]] || die "base URL must not contain credentials"

host="$authority"
port=""
if [[ "$authority" == *:* ]]; then
  host="${authority%%:*}"
  port="${authority##*:}"
  [[ "$port" =~ ^[0-9]+$ ]] || die "invalid port in base URL: $port"
fi
host="$(printf '%s' "$host" | tr '[:upper:]' '[:lower:]')"

[[ "$host" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$ && "$host" != *..* ]] ||
  die "invalid host in base URL: $host"
case "$host" in
  localhost|127.*|0.0.0.0|::1)
    die "use the public domain or IP of the Oracle Cloud server, not $host"
    ;;
esac

if [[ "$scheme" != "https" ]]; then
  [[ "$allow_http" == true && "$scheme" == "http" ]] ||
    die "use an https:// URL (pass --allow-http only for non-TLS testing)"
fi

if [[ -n "$port" ]]; then
  if [[ "$scheme" == "https" && "$port" != "443" ]] || [[ "$scheme" == "http" && "$port" != "80" ]]; then
    die "use the standard ports (80/443); custom ports are not supported by the production Compose overlay"
  fi
fi

if [[ "$host" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "warning: Caddy cannot obtain a public Let's Encrypt certificate for a bare IP; point a domain at this address for HTTPS." >&2
fi

origin="$scheme://$host"
if [[ "$scheme" == "http" ]]; then
  site_address="http://$host"
else
  site_address="$host"
fi

write_env=true
if [[ "$release_requested" == true && "$do_deploy" != true && "$env_file_explicit" != true ]]; then
  write_env=false
fi

if [[ "$write_env" != true ]]; then
  echo "Release-only run: leaving .env unchanged (pass --env-file PATH or --deploy to also update URL settings)."
else
env_file="${env_file:-.env}"
if [[ ! -f "$env_file" ]]; then
  cp deploy/env.production.example "$env_file"
  echo "Created $env_file from deploy/env.production.example"
fi
chmod 600 "$env_file"

set_kv() {
  local key="$1" value="$2" tmp
  tmp="$(mktemp "${env_file}.XXXXXX")"
  awk -v k="$key" -v v="$value" '
    BEGIN { FS = OFS = "="; done = 0 }
    $1 == k { print k "=" v; done = 1; next }
    { print }
    END { if (!done) print k "=" v }
  ' "$env_file" > "$tmp"
  cat "$tmp" > "$env_file"
  rm -f "$tmp"
}

get_kv() {
  local key="$1"
  awk -v k="$key" -F= '$1 == k { sub(/^[^=]*=/, ""); print; exit }' "$env_file"
}

if [[ -z "$(get_kv POSTGRES_USER)" || "$(get_kv POSTGRES_USER)" == CHANGE_ME* ]]; then
  set_kv POSTGRES_USER pos
fi
if [[ -z "$(get_kv POSTGRES_DB)" || "$(get_kv POSTGRES_DB)" == CHANGE_ME* ]]; then
  set_kv POSTGRES_DB pos_platform
fi
if [[ -z "$(get_kv APP_VERSION)" ]]; then
  set_kv APP_VERSION 0.1.0
fi
if [[ -z "$(get_kv DB_SSLMODE)" ]]; then
  set_kv DB_SSLMODE disable
fi

password_state="kept the existing POSTGRES_PASSWORD"
current_password="$(get_kv POSTGRES_PASSWORD)"
case "$current_password" in
  ""|pos_local_dev_password|CHANGE_ME*)
    if command -v openssl >/dev/null 2>&1; then
      new_password="$(openssl rand -hex 24)"
    else
      new_password="$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')"
    fi
    [[ -n "$new_password" ]] || die "could not generate a database password"
    set_kv POSTGRES_PASSWORD "$new_password"
    password_state="generated a new random value"
    unset new_password
    ;;
esac
unset current_password

set_kv APP_ENV production
set_kv SITE_ADDRESS "$site_address"
set_kv HTTP_PORT 80
set_kv HTTPS_PORT 443
set_kv CUSTOMER_BASE_URL "$origin"
set_kv CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES "$origin/brasa-de-miraflores"
set_kv CUSTOMER_BASE_URL_BRASA_QUENTE "$origin/brasa-quente"
chmod 600 "$env_file"

cat <<EOF
Updated $env_file
  Public URL:  $origin
  API base:    $origin/api/v1
  Websites:    $origin/brasa-de-miraflores/ and $origin/brasa-quente/
  Caddy site:  $site_address (ports 80/443)
  Database password: $password_state
EOF
fi

if [[ "$do_deploy" == true ]]; then
  echo
  echo "Running production deploy..."
  ./scripts/deploy-prod.sh
fi

if [[ -n "$release_tag" ]]; then
  command -v gh >/dev/null 2>&1 || die "gh CLI is required for --release"
  gh auth status >/dev/null 2>&1 || die "gh is not authenticated; run: gh auth login"
  echo
  echo "Triggering GitHub release workflow for $release_tag..."
  gh workflow run release-apps.yml --ref main \
    -f api_base_url="$origin" \
    -f release_tag="$release_tag"
  echo "Triggered. Track progress with: gh run list --workflow release-apps.yml --limit 1"
fi

if [[ "$do_deploy" != true && -z "$release_tag" ]]; then
  cat <<EOF

Next steps:
  Server deploy:     ./scripts/configure-urls.sh $origin --deploy
  App release build: ./scripts/configure-urls.sh $origin --release v0.2.0
EOF
fi
