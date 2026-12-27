# Production deployment

The repository keeps local development at the root and groups server deployment files in `deploy/`:

```
deploy/
├── Caddyfile                  # HTTPS reverse proxy and static site routing
├── docker-compose.prod.yml    # Production overlay: private DB/API, JSON logs
├── env.production.example     # Production environment template
└── README.md
```

`docker-compose.yml` remains the shared base stack. The production overlay adds:

- Caddy as the only service published on host ports (`80`/`443`).
- API and PostgreSQL port mappings removed, so they are reachable only on the internal Compose network.
- `APP_ENV=production` on the API for structured logs.
- Docker log rotation (10 MB × 3 files per service).

## Server prerequisites

- Linux x86-64 or ARM64 server with Docker Engine and Docker Compose v2.24+ (for `!reset`).
- Node.js `^20.19.0 || >=22.12.0` and npm to build the two static customer websites.
- DNS `A`/`AAAA` record for your domain pointing to the server.
- Inbound firewall open only for `80/tcp` and `443/tcp` (plus SSH restricted to your admin address).

## First deployment

One-command setup (writes `.env` with a generated strong `POSTGRES_PASSWORD` and the public URLs, builds both websites and starts the production stack):

```sh
./scripts/configure-urls.sh https://pos.example.com --deploy
```

See [docs/oracle-cloud-setup.md](../docs/oracle-cloud-setup.md) for the full Oracle Cloud walkthrough and app release/signing steps. Manual equivalent:

```sh
# Copy the project to the server, then from the repository root:
cp deploy/env.production.example .env
# Edit .env: set SITE_ADDRESS, CUSTOMER_BASE_URL* URLs and a strong POSTGRES_PASSWORD.
# Generate a password locally with: openssl rand -base64 32

./scripts/deploy-prod.sh
```

The script refuses to run with the template placeholder password or local `:80` site address. It builds both customer websites, starts the production Compose overlay, and waits for health checks.

## Verify

```sh
curl -fsS https://pos.example.com/api/v1/health
curl -fsSI https://pos.example.com/brasa-de-miraflores/
curl -fsSI https://pos.example.com/brasa-quente/

docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml ps
docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml logs -f --tail=100
```

Open the two websites and `/api/docs` through the HTTPS domain. Caddy obtains and renews certificates automatically; certificate data lives in the `pos-platform_caddy_data` volume. The 128-path OpenAPI document is at `/api/openapi.json` and `/api/openapi.yaml`.

## Updates

```sh
./scripts/backup-db.sh
# Update code and rebuild the customer websites
docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml up -d --build --wait
```

Embedded Goose migrations run automatically when the API starts. Back up before upgrading and verify `/api/v1/health` afterwards.

## Backups and restore

```sh
./scripts/backup-db.sh
./scripts/restore-db.sh backups/<file>.dump --yes
```

The restore script targets a separate database by default and refuses to run without `--yes`; check `docs/operations.md` before restoring in place. Copy `backups/` off the server on a schedule and secure the backup directory.

## Stop

```sh
docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml down
```

`down` keeps the `pgdata` and Caddy volumes. Never add `-v` unless you intend to delete database data.

## Checklist

- [ ] `.env` is present on the server only and not committed.
- [ ] `POSTGRES_PASSWORD` is a long random value.
- [ ] `SITE_ADDRESS` and `CUSTOMER_BASE_URL*` use the public HTTPS domain.
- [ ] DNS resolves to the server and ports `80`/`443` are reachable.
- [ ] `deploy-prod.sh` completed and health/site checks pass.
- [ ] Backups are scheduled and copied off-server.
- [ ] Admin/Staff apps point at the HTTPS API address (`API_BASE_URL` dart-define or login setting).
- [ ] Kiosk tablets and waiter devices can reach the HTTPS API and, for local printing, their LAN/Bluetooth/USB printer (kiosk configured on-device behind the owner/manager admin PIN; waiter configured per restaurant in **Ajustes → Impressora**; no cloud printer access).
- [ ] Platform printer prerequisites checked: Android Bluetooth/USB permissions, iOS Bluetooth BLE (no direct USB) and local-network permission, macOS/Linux CUPS queues, Windows installed queues or paired Bluetooth COM ports, Linux `/dev/usb/lp*` or BlueZ RFCOMM as needed.
