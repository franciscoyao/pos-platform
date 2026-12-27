# Restaurant website content and media (Phase 13)

Phase 13 makes the customer-facing website editable from **Flutter Admin → Restaurantes** while keeping the React customer apps (`web/brasa-de-miraflores`, `web/brasa-quente`) free of hardcoded business content. All content lives in PostgreSQL and is read through the Go API.

## What Admin can edit

- **Restaurant details:** name, address, phone, email, currency, timezone and the existing pickup/reservation/ordering settings.
- **Website content:** Portuguese and English description and About text, website URL, map link, “hours to be confirmed” flag and PT/EN note.
- **Opening hours:** multiple opening periods per weekday (for example lunch `11:30–15:00` and dinner `18:00–22:30`), saved per service (`all`, `dine_in`, `takeaway`, `reservation`). Service-specific rows fall back to `all`; legacy lunch/dinner rows are mirrored for `all`/`dine_in` only.
- **Holiday closures and date overrides:** close a specific date with a reason, or set special opening periods for that date, per service. Deleting an override removes the matching legacy closure too. Public dine-in and takeaway status are computed independently in the restaurant timezone.
- **Product photos:** choose a local image with the native file picker, preview, upload and delete in **Admin → Menus**; products also keep allergens, dietary info, modifiers, sold-out and published state. Restaurant logos and cover images are not edited in Admin: each customer website bundles its logo, home hero, gallery photos and optional local product photos from `web/*/pictures/`, so they stay on the site regardless of backend or Admin changes. A local product photo in `web/<site>/pictures/products/` (matched by dish name) is used only when the product has no Admin-uploaded photo. Legacy backend logo/cover endpoints remain only for API compatibility.
- **Preview and publishing:** **Pré-visualizar site** shows the same content the public API exposes (including the current saved menus; there is no menu publish step or version history). **Publicar site** / **Ocultar site** toggles `website_published`; hidden or archived restaurants are excluded from all public endpoints.

## Public API behaviour

- `GET /api/v1/public/restaurants` and `GET /api/v1/public/restaurants/{id}` return only published, non-archived restaurants and include website content, `opening_periods`, `date_overrides`, legacy media flags/URLs and `open_status` (`open`, `closed` or `unknown` when `hours_pending` is true).
- Public menu endpoints read the current live menu rows and return active menus within their schedule with enabled products; `has_photo` is exposed, never a photo URL in admin/staff DTOs. Products also expose `daily_special`, availability and shared-key metadata, and menus expose schedule fields (`active`, `menu_available`, `available_from`, `available_until`, `available_days`) — see [operations.md](operations.md). There is no menu draft/published status or version history. Public restaurant status can be `paused` during a temporary service pause. The customer site builds URLs itself:
  - Product photo: `/api/v1/products/{productId}/photo?size=thumb` (cards) or full photo without `size` (modal).
  - Restaurant logo/cover: bundled Vite assets in each site's `pictures/` folder (placeholder when missing); legacy `/api/v1/public/restaurants/{id}/logo?size=full|thumb` and `/cover?size=full|thumb` routes remain API-compatible.
- Public pickup, takeaway submission and reservation endpoints use the same publish gate and timezone-aware schedule (weekly periods, overrides, closures).
- Admin-only endpoints:
  - `PUT /api/v1/restaurants/{restaurantId}/opening-periods`
  - `PUT /api/v1/restaurants/{restaurantId}/date-overrides`
  - `DELETE /api/v1/restaurants/{restaurantId}/date-overrides/{date}`
  - `GET /api/v1/restaurants/{restaurantId}/website-preview`
  - `PUT|DELETE /api/v1/restaurants/{restaurantId}/logo|cover`
  - `PUT|DELETE /api/v1/products/{productId}/photo`

## Image rules and optimization

| Surface | Photos |
|---------|--------|
| React customer website | Yes — logo/hero/gallery from `pictures/`, product photos from Admin upload or `pictures/products/`; optimized thumbnails in lists, full photo in product modal |
| Flutter Admin | Yes — product photo previews only (logo/cover are bundled in the customer sites) |
| Flutter Kiosk (Staff app, dedicated `kiosk` role) | Yes — optimized product thumbnails (`size=thumb`) |
| Flutter Waiter / Kitchen / Bar / Cashier | Text-only; no product photo downloads |

Uploaded product photos (and legacy logo/cover uploads kept for API compatibility) are decoded where possible, bounded by maximum side length and given a thumbnail; non-PNG inputs are converted to JPEG (`logo` 512 px / 192 px thumb, `cover` 1600 px / 640 px thumb, `product` 1000 px / 480 px thumb). Undecodable legacy/synthetic bytes are stored unchanged. Media responses send `Cache-Control: public, max-age=3600`.

## Real restaurant profiles

`backend/cmd/import-profiles` adds the two supplied profiles using only the supplied information:

1. **Brasa de Miraflores** — Avenida das Tulipas 29D, 1495-161 Algés; +351 21 410 7080; https://www.brasamiraflores.pt/en/; “Grelhados no carvão em Algés.”; Monday–Sunday 11:30–15:00 and 18:00–22:30.
2. **Brasa Quente** — R. do Miradouro, Alfragide; +351 21 801 4047; “Grelhados na brasa, franguinho à Guia, carne e peixe fresco grelhado.”; open daily, exact hours pending confirmation (`hours_pending = true`, no invented periods).

It never overwrites an existing restaurant with the same case-insensitive name and does not create products, prices or photos. Run it from the repository root:

```sh
./scripts/import-profiles.sh
# On a fresh local database with no organization yet, bootstrap the first local owner:
./scripts/import-profiles.sh -organization "Restaurantes" -owner-name "Owner" -owner-email "owner@example.test" -owner-pin "1234"
```

The profiles are created published so they appear on their customer websites; use Admin to edit, hide or further complete them (for example confirm Brasa Quente’s hours).

## Verification on macOS

Use static checks, builds and live stack checks:

```sh
cd backend && gofmt -w . && go build ./... && go vet ./...
cd .. && make customer-build
cd apps/pos_admin && flutter analyze
cd ../pos_staff && flutter analyze && flutter build macos
```

Then rebuild the API and customer bundles and check the live local stack:

```sh
./scripts/build-customer.sh
docker compose build api && docker compose up -d api
curl -s http://localhost/api/v1/public/restaurants
curl -sS -o /dev/null -w '%{http_code}\n' http://localhost/brasa-de-miraflores/
curl -sS -o /dev/null -w '%{http_code}\n' http://localhost/brasa-quente/
```

Linux testing uses the same commands with Docker Engine + Compose; Flutter Admin builds on Linux with `flutter build linux` and the staff APK with `flutter build apk`. No cloud deployment is required or performed.
