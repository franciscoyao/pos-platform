# Future deployment on Oracle Cloud

This guide moves the POS Platform server (Go API, PostgreSQL, Caddy and both customer websites) to an Oracle Cloud VM and rebuilds the downloadable Flutter apps against the new API URL.

`scripts/configure-urls.sh` is the one-command entry point: it writes every URL/API-related value in `.env`, generates a strong database password when needed, and can deploy the stack and/or trigger a new GitHub app release. `scripts/deploy-prod.sh` builds the two Vite sites on the host (so Node.js/npm is required), then starts the production Compose overlay with `--wait`.

## What `configure-urls.sh` changes

| `.env` key | Value written | Purpose |
|------------|---------------|---------|
| `SITE_ADDRESS` | `pos.example.com` | Caddy site address; Caddy obtains the Let's Encrypt certificate for it |
| `HTTP_PORT` / `HTTPS_PORT` | `80` / `443` | Caddy host port mappings |
| `APP_ENV` | `production` | Production API mode and structured logs |
| `CUSTOMER_BASE_URL` | `https://pos.example.com` | Base URL used in generated table QR links |
| `CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES` | `https://pos.example.com/brasa-de-miraflores` | Brasa de Miraflores public site and QR prefix |
| `CUSTOMER_BASE_URL_BRASA_QUENTE` | `https://pos.example.com/brasa-quente` | Brasa Quente public site and QR prefix |
| `POSTGRES_USER` / `POSTGRES_DB` / `APP_VERSION` / `DB_SSLMODE` | Filled only when missing/placeholder | Safe production defaults |
| `POSTGRES_PASSWORD` | New 48-character random hex value when missing/placeholder; existing value kept otherwise | Database credentials; generated on the server, never printed |

The script also:

- creates `.env` from `deploy/env.production.example` if it does not exist and sets mode `600` (a release-only run — `--release` without `--deploy`/`--env-file` — leaves `.env` untouched, so it is safe on a development machine);
- rejects `localhost`, custom ports, non-`https://` URLs and URLs with paths or query parameters (a trailing slash is stripped; `--allow-http` exists only for non-TLS testing);
- prints the URLs and whether a password was generated or kept, never the password itself;
- accepts `--deploy` (runs `./scripts/deploy-prod.sh`) and `--release TAG` (runs the `Release downloadable apps` GitHub workflow with `api_base_url=<origin>` and `release_tag=TAG`).

Example `.env` result (secrets omitted):

```dotenv
POSTGRES_USER=pos
POSTGRES_PASSWORD=<generated on server>
POSTGRES_DB=pos_platform
APP_ENV=production
APP_VERSION=0.1.0
DB_SSLMODE=disable
SITE_ADDRESS=pos.example.com
HTTP_PORT=80
HTTPS_PORT=443
CUSTOMER_BASE_URL=https://pos.example.com
CUSTOMER_BASE_URL_BRASA_DE_MIRAFLORES=https://pos.example.com/brasa-de-miraflores
CUSTOMER_BASE_URL_BRASA_QUENTE=https://pos.example.com/brasa-quente
```

## 1. Create the Oracle Cloud instance

1. Create a Compute instance in your home region with an **Ubuntu 22.04/24.04** image (or Oracle Linux 8/9).
2. Choose an **Ampere A1 Flex (ARM64)** shape if available, ideally **2+ OCPUs and 8 GB memory**. The stack runs on ARM64 (PostgreSQL, Caddy and the Go API images are multi-arch, and Node builds on ARM64), but building the Go API plus two Vite sites needs roughly 2 GB RAM; a 1 GB shape may fail or need swap. An x86-64 shape works too.
3. Attach a public IPv4 address (and IPv6 only if you also configure DNS `AAAA`).
4. In the instance's **VCN → Security List** (or NSG), add stateful ingress rules:
   - TCP `22` — source restricted to your own IP where possible (or `0.0.0.0/0` initially)
   - TCP `80` — source `0.0.0.0/0`
   - TCP `443` — source `0.0.0.0/0`
   - Do **not** open `5432` (PostgreSQL) or `8080` (API); the production overlay keeps them private.
5. If the image runs an OS firewall, allow the same ports:
   - Ubuntu with ufw: `sudo ufw allow OpenSSH && sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw enable`
   - Oracle Linux with firewalld: `sudo firewall-cmd --permanent --add-service=http && sudo firewall-cmd --permanent --add-service=https && sudo firewall-cmd --reload`
   - Oracle Linux images that filter with iptables: inspect `sudo iptables -L INPUT -n --line-numbers` and insert `ACCEPT` rules for TCP `80` and `443` before the `REJECT` rule (then persist them, for example with `sudo service iptables save` or `sudo netfilter-persistent save`).

Opening ports only in the VCN is not enough if the OS firewall still blocks them, and vice versa.

## 2. Point DNS at the server

Create an `A` record for the hostname you will use, for example `pos.example.com` → the instance's public IPv4. Create `AAAA` only if IPv6 is configured on the instance.

Caddy needs ports `80`/`443` reachable from the public internet to obtain and renew its Let's Encrypt certificate. If you use Cloudflare DNS, start with the record **DNS only** (grey cloud), and only enable proxying if your SSL/TLS mode is **Full (strict)** and HTTP challenge traffic reaches the origin.

Verify DNS before deploying:

```sh
dig +short pos.example.com
```

The Caddy site address must be the hostname without a scheme (`SITE_ADDRESS=pos.example.com`). A bare IP cannot get a public Let's Encrypt certificate from Caddy, so use a domain name.

## 3. Install prerequisites on the server

SSH in (`ssh ubuntu@<public-ip>` or `ssh opc@<public-ip>` for Oracle Linux), then install Docker Engine + Compose plugin, Node.js, git and openssl.

Ubuntu example:

```sh
sudo apt-get update
sudo apt-get install -y ca-certificates curl git openssl gnupg
# Node.js 22 (needs ^20.19.0 or >=22.12.0 for the customer websites)
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt-get install -y nodejs
# Docker Engine + Compose plugin
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker "$USER"
```

Log out and back in so the `docker` group applies, then verify:

```sh
docker --version
docker compose version
node --version
npm --version
```

## 4. Clone the private repository

The repository is private, so use a GitHub account with access (HTTPS with a personal access token when prompted, or a read-only deploy key):

```sh
git clone https://github.com/franciscoyao/pos-platform.git
cd pos-platform
```

## 5. Configure URLs and deploy with one command

From the repository root on the server:

```sh
./scripts/configure-urls.sh https://pos.example.com
```

Review `.env` if you want (do not paste its contents into chat or logs; `POSTGRES_PASSWORD` is generated here and `.env` is `chmod 600`). Then deploy:

```sh
./scripts/configure-urls.sh https://pos.example.com --deploy
```

`--deploy` runs `./scripts/deploy-prod.sh`, which builds both customer websites (`npm ci` + `npm run build` on first run), builds the Go API image, starts the production Compose overlay, and waits for health checks. Embedded Goose migrations run automatically on API startup.

Re-running `configure-urls.sh` with the same or a new URL is safe: it preserves an existing strong `POSTGRES_PASSWORD`, comments and database data while updating the URL keys.

## 6. Verify the public server

```sh
curl -fsS https://pos.example.com/api/v1/health
curl -fsSI https://pos.example.com/brasa-de-miraflores/
curl -fsSI https://pos.example.com/brasa-quente/
curl -fsS https://pos.example.com/api/v1/setup/status
curl -fsS https://pos.example.com/api/openapi.json | head -c 100
echo
docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml ps
docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml logs -f --tail=100 caddy
```

Expected: health returns `{"status":"ok","database":"ok",...}`, both websites return `200`, Caddy logs show a successful certificate issuance for the domain, and only Caddy publishes host ports `80`/`443`.

If the health check fails from outside, check in this order: DNS resolves to the public IP, VCN ingress rules allow 80/443, OS firewall allows 80/443, `docker compose ... ps` shows all services healthy, and `logs caddy` shows any certificate error.

### First-time setup on a fresh database

A fresh Oracle database is empty. Open the newly built Admin app (see next step), complete **first-time setup** (organization, owner, first restaurant), then change any temporary/default credentials. Restoring a backup from the current server keeps the existing organization, users and data instead (see [Migrating from the current server](#migrating-from-the-current-server)).

## 7. Build downloadable apps that use the Oracle URL

The Flutter apps read `API_BASE_URL` at compile time (`--dart-define`). Existing release downloads still point at the old Tailscale URL until you publish a new release.

On your workstation (with `gh` authenticated and this repository cloned):

```sh
./scripts/configure-urls.sh https://pos.example.com --release v0.2.0
```

This triggers `.github/workflows/release-apps.yml` with `api_base_url=https://pos.example.com` and `release_tag=v0.2.0`. A release-only run does not touch your local `.env` (pass `--env-file PATH` only if you explicitly want to write a file). Use a **new tag** for the Oracle deployment (for example `v0.2.0` or `oracle-v1`) so the existing `v0.1.0` downloads keep their old URL; reusing a tag overwrites that release's assets.

Track and inspect the run:

```sh
gh run list --workflow release-apps.yml --limit 3
gh run watch
gh release view v0.2.0
```

The workflow builds POS Admin and POS Staff for macOS, Windows, Linux and the Staff Android APK, uploads the assets plus `SHA256SUMS`, `macos-open-pos-app.sh` and `macos-app-install.md` to the release. Download the new release, install, log in and confirm the apps reach `https://pos.example.com`. On macOS the same Gatekeeper helper applies until the apps are Developer ID signed and notarized — see [macOS app signing](macos-signing.md).

The customer websites need no URL rebuild: they call the API on their own origin through Caddy, so they automatically follow the new domain.

### Table QR codes after a domain change

Printed table QR codes encode `CUSTOMER_BASE_URL*` values from `.env`. Moving from the Tailscale hostname to `https://pos.example.com` invalidates previously printed QR codes. After switching domains, regenerate/reprint the table QR codes from Admin **Mesas e QR**.

## Migrating from the current server

To keep existing data (organization, restaurants, menu, users, orders):

1. On the current server, take a fresh backup and copy the dump and checksum off the server:
   ```sh
   ./scripts/backup-db.sh
   ls -lh backups/          # copy the newest .dump and .dump.sha256 via scp
   ```
2. On the Oracle server, clone the repo and deploy once:
   ```sh
   ./scripts/configure-urls.sh https://pos.example.com --deploy
   ```
3. Copy the backup files into `~/pos-platform/backups/` on Oracle and restore into the live database:
   ```sh
   ./scripts/restore-db.sh backups/<file>.dump --database pos_platform --yes
   ```
   `restore-db.sh` drops and recreates the target database, verifies checksum when the `.sha256` file is present, and prints a verification line showing restaurant and migration counts. Run this while no customers are ordering; after the restore, bring the production overlay back so the database and API run with the production settings:
   ```sh
   docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml up -d --wait
   curl -fsS https://pos.example.com/api/v1/health
   ```
4. Publish a new app release against `https://pos.example.com` (`--release <new-tag>`), install it on terminals, and reprint table QR codes.
5. Keep the old server running read-only for a short verification window, then stop it. Do not run both servers against separate databases and expect data to be shared.

## Updating the server later

```sh
cd ~/pos-platform
./scripts/backup-db.sh
git pull
./scripts/configure-urls.sh https://pos.example.com --deploy
curl -fsS https://pos.example.com/api/v1/health
```

Back up before every upgrade; migrations run automatically when the API starts. If the domain changes, rerun with the new URL, rebuild the apps with a new release tag, and reprint QR codes.

## Backups and maintenance

```sh
./scripts/backup-db.sh                 # writes backups/<db>_<UTC timestamp>.dump + .sha256
```

Copy backups off the server on a schedule (cron example, adjust paths/user):

```cron
0 3 * * * cd /home/ubuntu/pos-platform && ./scripts/backup-db.sh >> /home/ubuntu/pos-backup.log 2>&1
```

Test a restore before you need it: restore to the default scratch database with `./scripts/restore-db.sh backups/<file>.dump` (without `--database`) and inspect the verification line.

Stop the stack without deleting data:

```sh
docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml down
```

Never add `-v` unless you intend to delete the PostgreSQL and Caddy volumes.

## Security checklist

- [ ] VCN ingress and OS firewall allow only `22`, `80`, `443` (SSH restricted to your IP where possible); `5432` and `8080` are not reachable from the internet.
- [ ] `.env` exists only on the server, is mode `600`, and is never committed or pasted into logs/chat.
- [ ] `SITE_ADDRESS` and `CUSTOMER_BASE_URL*` use the public HTTPS domain; DNS points to the Oracle public IP.
- [ ] `POSTGRES_PASSWORD` is a strong generated value kept across reconfigurations.
- [ ] First admin login uses a strong PIN; temporary/default credentials are changed immediately.
- [ ] Backups are scheduled and copied off the server.
- [ ] Table QR codes were regenerated after the domain change.
- [ ] Downloadable apps were rebuilt with `--release <new-tag>` against the Oracle URL.
- [ ] macOS apps use the Gatekeeper helper until Developer ID signing/notarization is configured ([macos-signing.md](macos-signing.md)).

## Troubleshooting

| Symptom | Likely cause / fix |
|---------|--------------------|
| Caddy logs `no such host`, `NXDOMAIN` or ACME challenge failures | DNS record missing or not propagated, or Cloudflare proxy/SSL mode blocking the challenge. Fix DNS (`dig +short pos.example.com`) and retry; check `logs caddy`. |
| Certificate issuance times out | Ports 80/443 blocked by VCN security list or OS firewall. Open both and verify from outside. |
| `error: npm is required to build the customer websites` | Install Node.js `^20.19.0 || >=22.12.0` and npm on the server. |
| `permission denied` on `/var/run/docker.sock` | Add the user to the `docker` group, then log out and back in. |
| `address already in use` on 80/443 | Another web server (nginx/apache/caddy) is running. Stop it or use a fresh instance. |
| Build killed / out of memory | Use a larger shape (2+ GB RAM) or add swap space. |
| Apps show connection errors after the move | Installed app build still has the old API URL. Publish and install a release built with the Oracle URL. |
| QR code opens the old domain | Env URLs were updated after printing; regenerate/reprint QR codes in Admin **Mesas e QR**. |
| `restore-db.sh` verification fails | Checksum mismatch (re-copy files) or incompatible dump; run `docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml logs api db`. |

## ARM64 notes

- The server stack is fully multi-arch: `postgres:18-alpine`, `caddy:2.11.9-alpine` and the Go API image built by Compose work on Oracle Ampere A1 (ARM64); Node builds both websites natively.
- The Linux desktop app asset published by the release workflow is built on x64 (`pos-admin-linux-x64.tar.gz`, `pos-staff-linux-x64.tar.gz`). It does not run natively on ARM64 Linux desktops; build Flutter locally on that ARM64 desktop if needed. macOS, Windows, Android and the server are unaffected.
- If Ampere A1 capacity is unavailable in your region/availability domain, retry later, try another availability domain, or use an x86-64 shape; the same commands apply.
