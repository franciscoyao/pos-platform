.PHONY: setup start stop restart logs ps reset-db generate sqlc openapi dev-api import-profiles \
	dart-client customers-install customer-build customer-dev \
	prod-up prod-down prod-logs \
	flutter-get flutter-analyze admin-macos admin-linux admin-web staff-apk

setup:
	./scripts/setup.sh

start:
	./scripts/start.sh

stop:
	./scripts/stop.sh

restart:
	./scripts/stop.sh
	./scripts/start.sh

logs:
	docker compose logs -f --tail=100

ps:
	docker compose ps

# --- Production deploy (root .env required; see deploy/README.md) -----------

prod-up:
	./scripts/deploy-prod.sh

prod-down:
	docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml down

prod-logs:
	docker compose -f docker-compose.yml -f deploy/docker-compose.prod.yml logs -f --tail=100

reset-db:
	./scripts/reset-db.sh

generate:
	./scripts/generate.sh

sqlc:
	cd backend && "$$(go env GOPATH)/bin/sqlc" generate

openapi:
	cd backend && go run ./cmd/openapi -out ../openapi/openapi.yaml -json-out ../openapi/openapi.json

dart-client:
	./scripts/generate-dart-client.sh

dev-api:
	cd backend && go run ./cmd/api

import-profiles:
	./scripts/import-profiles.sh

# --- Customer websites (independent apps) ------------------------------------

customers-install:
	cd web/brasa-de-miraflores && npm ci
	cd web/brasa-quente && npm ci

customer-build:
	./scripts/build-customer.sh

customer-dev:
	@echo "Run each in a separate terminal:"
	@echo "  cd web/brasa-de-miraflores && npm run dev   # http://localhost:5173/brasa-de-miraflores/"
	@echo "  cd web/brasa-quente && npm run dev          # http://localhost:5174/brasa-quente/"

# --- Flutter (Phase 2) --------------------------------------------------------

flutter-get:
	cd apps/packages/pos_core && flutter pub get
	cd apps/pos_admin && flutter pub get
	cd apps/pos_staff && flutter pub get

flutter-analyze:
	cd apps/packages/pos_core && flutter analyze
	cd apps/pos_admin && flutter analyze
	cd apps/pos_staff && flutter analyze

# Desktop builds must run on the matching OS: macOS on a Mac, Linux on Linux.
admin-macos:
	cd apps/pos_admin && flutter build macos

admin-linux:
	cd apps/pos_admin && flutter build linux

admin-web:
	cd apps/pos_admin && flutter build web

# Needs an Android SDK with accepted licenses (see docs/getting-started.md).
staff-apk:
	cd apps/pos_staff && flutter build apk
