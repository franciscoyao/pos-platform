-- name: CreateRestaurant :one
INSERT INTO restaurants (
    organization_id, name, address, phone, email, currency, timezone,
    takeaway_enabled, reservations_enabled, qr_ordering_enabled,
    logo_url, pickup_lead_minutes, pickup_slot_minutes, pickup_max_orders_per_slot,
    pickup_max_ahead_days, customer_orders_require_approval, qr_orders_require_approval,
    reservation_duration_minutes, reservation_buffer_minutes, reservation_slot_minutes,
    reservation_max_ahead_days, reservation_min_party_size, reservation_max_party_size,
    reservations_require_approval, estimated_prep_minutes
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17,
          $18, $19, $20, $21, $22, $23, $24, $25)
RETURNING *;

-- name: ListPublicRestaurants :many
SELECT * FROM restaurants
WHERE archived_at IS NULL AND website_published = TRUE
ORDER BY name, id;

-- name: GetRestaurant :one
SELECT * FROM restaurants
WHERE id = $1;

-- name: ListRestaurantsByOrganization :many
SELECT * FROM restaurants
WHERE organization_id = $1
ORDER BY archived_at NULLS FIRST, name, id;

-- name: UpdateRestaurant :one
UPDATE restaurants
SET name = $2,
    address = $3,
    phone = $4,
    email = $5,
    currency = $6,
    timezone = $7,
    takeaway_enabled = $8,
    reservations_enabled = $9,
    qr_ordering_enabled = $10,
    logo_url = $11,
    pickup_lead_minutes = $12,
    pickup_slot_minutes = $13,
    pickup_max_orders_per_slot = $14,
    pickup_max_ahead_days = $15,
    customer_orders_require_approval = $16,
    qr_orders_require_approval = $17,
    reservation_duration_minutes = $18,
    reservation_buffer_minutes = $19,
    reservation_slot_minutes = $20,
    reservation_max_ahead_days = $21,
    reservation_min_party_size = $22,
    reservation_max_party_size = $23,
    reservations_require_approval = $24,
    estimated_prep_minutes = $25,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: ArchiveRestaurant :one
UPDATE restaurants
SET archived_at = now(), updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: RestoreRestaurant :one
UPDATE restaurants
SET archived_at = NULL, updated_at = now()
WHERE id = $1 AND archived_at IS NOT NULL
RETURNING *;

-- name: DeleteOpeningHours :exec
DELETE FROM restaurant_opening_hours WHERE restaurant_id = $1;

-- name: InsertOpeningHour :exec
INSERT INTO restaurant_opening_hours (restaurant_id, day_of_week, service, opens_at, closes_at, closed)
VALUES ($1, $2, $3, $4, $5, $6);

-- name: ListOpeningHours :many
SELECT * FROM restaurant_opening_hours
WHERE restaurant_id = $1
ORDER BY day_of_week, service;

-- name: ListClosureDates :many
SELECT * FROM restaurant_closures
WHERE restaurant_id = $1
ORDER BY closure_date;

-- name: UpsertClosureDate :one
INSERT INTO restaurant_closures (restaurant_id, closure_date, reason)
VALUES ($1, $2, $3)
ON CONFLICT (restaurant_id, closure_date) DO UPDATE SET reason = EXCLUDED.reason
RETURNING *;

-- name: DeleteClosureDate :exec
DELETE FROM restaurant_closures WHERE id = $1 AND restaurant_id = $2;

-- name: CountRestaurantsByOrganization :one
SELECT count(*)::bigint FROM restaurants
WHERE organization_id = $1 AND archived_at IS NULL;

-- name: CountActiveStaff :one
SELECT count(DISTINCT u.id)::bigint
FROM users u
LEFT JOIN restaurant_memberships m ON m.user_id = u.id
WHERE u.organization_id = sqlc.arg(organization_id)
  AND u.active = TRUE
  AND (
    (sqlc.narg(restaurant_id)::uuid IS NOT NULL AND m.restaurant_id = sqlc.narg(restaurant_id)::uuid)
    OR (sqlc.narg(restaurant_id)::uuid IS NULL AND u.is_owner = FALSE)
  );

-- name: CountUpcomingReservations :one
SELECT count(*)::bigint FROM reservations
WHERE (sqlc.narg(restaurant_id)::uuid IS NULL OR restaurant_id = sqlc.narg(restaurant_id)::uuid)
  AND status = 'confirmed'
  AND starts_at >= now();

-- name: DashboardSales :one
SELECT
    COALESCE((SELECT SUM(b.total_cents) FROM bills b
              JOIN restaurants r ON r.id = b.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND b.status IN ('paid', 'closed')
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR b.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS total_cents,
    COALESCE((SELECT SUM(b.vat_cents) FROM bills b
              JOIN restaurants r ON r.id = b.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND b.status IN ('paid', 'closed')
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR b.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS vat_cents,
    COALESCE((SELECT SUM(p.amount_cents) FROM payments p
              JOIN bills b ON b.id = p.bill_id
              JOIN restaurants r ON r.id = p.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND b.status IN ('paid', 'closed')
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR p.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS payments_cents,
    COALESCE((SELECT SUM(rf.amount_cents) FROM refunds rf
              JOIN bills b ON b.id = rf.bill_id
              JOIN restaurants r ON r.id = rf.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND b.status IN ('paid', 'closed')
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR rf.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS refunds_cents,
    (SELECT count(*) FROM bills b
     JOIN restaurants r ON r.id = b.restaurant_id
     WHERE r.organization_id = sqlc.arg(organization_id)
       AND b.status IN ('paid', 'closed')
       AND (sqlc.narg(restaurant_id)::uuid IS NULL OR b.restaurant_id = sqlc.narg(restaurant_id)::uuid))::bigint AS paid_bills;

-- name: CountActiveOrders :one
SELECT count(DISTINCT t.order_id)::bigint
FROM kds_tickets t
JOIN restaurants r ON r.id = t.restaurant_id
WHERE r.organization_id = sqlc.arg(organization_id)
  AND t.status NOT IN ('completed', 'cancelled')
  AND (sqlc.narg(restaurant_id)::uuid IS NULL OR t.restaurant_id = sqlc.narg(restaurant_id)::uuid);


-- name: UpdateRestaurantContent :one
UPDATE restaurants
SET description_pt = $2,
    description_en = $3,
    about_pt = $4,
    about_en = $5,
    website_url = $6,
    map_url = $7,
    hours_pending = $8,
    hours_note_pt = $9,
    hours_note_en = $10,
    website_published = $11,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeleteOpeningPeriods :exec
DELETE FROM restaurant_opening_periods WHERE restaurant_id = $1;

-- name: DeleteOpeningPeriodsForService :exec
DELETE FROM restaurant_opening_periods WHERE restaurant_id = $1 AND service = $2;

-- name: InsertOpeningPeriod :one
INSERT INTO restaurant_opening_periods (restaurant_id, day_of_week, opens_at, closes_at, sort_order, service)
VALUES ($1, $2, $3, $4, $5, $6)
RETURNING *;

-- name: ListOpeningPeriods :many
SELECT * FROM restaurant_opening_periods
WHERE restaurant_id = $1
ORDER BY service, day_of_week, opens_at, sort_order, id;

-- name: DeleteDateOverridesForDate :exec
DELETE FROM restaurant_date_overrides
WHERE restaurant_id = $1 AND override_date = $2;

-- name: DeleteDateOverridesForDateAndService :exec
DELETE FROM restaurant_date_overrides
WHERE restaurant_id = $1 AND override_date = $2 AND service = $3;

-- name: InsertDateOverride :one
INSERT INTO restaurant_date_overrides (
    restaurant_id, override_date, closed, opens_at, closes_at, reason, sort_order, service
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
RETURNING *;

-- name: ListDateOverrides :many
SELECT * FROM restaurant_date_overrides
WHERE restaurant_id = $1
ORDER BY override_date, sort_order, opens_at, service;

-- name: DashboardOperations :one
SELECT
    COALESCE((SELECT count(*) FROM dining_tables dt
              JOIN restaurants r ON r.id = dt.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND dt.disabled = FALSE
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR dt.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS total_tables,
    COALESCE((SELECT count(DISTINCT ts.table_id) FROM table_sessions ts
              JOIN restaurants r ON r.id = ts.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND ts.status IN ('open', 'bill_requested')
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR ts.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS occupied_tables,
    COALESCE((SELECT count(*) FROM kds_tickets t
              JOIN restaurants r ON r.id = t.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND t.status NOT IN ('completed', 'cancelled')
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR t.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS kitchen_active_tickets,
    COALESCE((SELECT count(*) FROM kds_tickets t
              JOIN restaurants r ON r.id = t.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND t.status NOT IN ('completed', 'cancelled')
                AND t.created_at < now() - interval '15 minutes'
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR t.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS kitchen_delayed_tickets,
    COALESCE((SELECT COALESCE(MAX(EXTRACT(EPOCH FROM (now() - t.created_at)) / 60), 0)::bigint FROM kds_tickets t
              JOIN restaurants r ON r.id = t.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND t.status NOT IN ('completed', 'cancelled')
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR t.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS kitchen_oldest_minutes,
    COALESCE((SELECT count(*) FROM cash_shifts s
              JOIN restaurants r ON r.id = s.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND s.status = 'open'
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR s.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS open_cash_shifts,
    COALESCE((SELECT SUM(s.opening_float_cents) FROM cash_shifts s
              JOIN restaurants r ON r.id = s.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND s.status = 'open'
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR s.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS open_shift_float_cents,
    COALESCE((SELECT SUM(p.amount_cents) FROM payments p
              JOIN cash_shifts s ON s.id = p.shift_id
              JOIN bills b ON b.id = p.bill_id
              JOIN restaurants r ON r.id = p.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND s.status = 'open'
                AND p.method = 'cash'
                AND b.status IN ('paid', 'closed')
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR p.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS open_shift_cash_sales_cents,
    COALESCE((SELECT count(*) FROM orders o
              JOIN restaurants r ON r.id = o.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND o.channel <> 'staff'
                AND o.status = 'received'
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR o.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS pending_customer_orders,
    COALESCE((SELECT count(*) FROM orders o
              JOIN restaurants r ON r.id = o.restaurant_id
              WHERE r.organization_id = sqlc.arg(organization_id)
                AND o.channel <> 'staff'
                AND o.type = 'takeaway'
                AND o.status = 'ready'
                AND (sqlc.narg(restaurant_id)::uuid IS NULL OR o.restaurant_id = sqlc.narg(restaurant_id)::uuid)), 0)::bigint AS ready_takeaway_orders;

-- name: UpsertRestaurantMedia :exec
INSERT INTO restaurant_media (
    restaurant_id, kind, content_type, data, thumb_content_type, thumb_data, width, height, updated_at
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, now())
ON CONFLICT (restaurant_id, kind) DO UPDATE
SET content_type = EXCLUDED.content_type,
    data = EXCLUDED.data,
    thumb_content_type = EXCLUDED.thumb_content_type,
    thumb_data = EXCLUDED.thumb_data,
    width = EXCLUDED.width,
    height = EXCLUDED.height,
    updated_at = now();

-- name: GetRestaurantMedia :one
SELECT * FROM restaurant_media
WHERE restaurant_id = $1 AND kind = $2;

-- name: DeleteRestaurantMedia :exec
DELETE FROM restaurant_media
WHERE restaurant_id = $1 AND kind = $2;

-- name: ListRestaurantMediaKinds :many
SELECT kind, width, height, updated_at FROM restaurant_media
WHERE restaurant_id = $1
ORDER BY kind;

-- name: GetClosureDate :one
SELECT * FROM restaurant_closures
WHERE id = $1 AND restaurant_id = $2;

-- name: DeleteClosureDateByDate :exec
DELETE FROM restaurant_closures
WHERE restaurant_id = $1 AND closure_date = $2;

-- name: ListServicePauses :many
SELECT * FROM restaurant_service_pauses
WHERE restaurant_id = $1
ORDER BY starts_at DESC, created_at DESC, id;

-- name: ListActiveServicePauses :many
SELECT * FROM restaurant_service_pauses
WHERE restaurant_id = $1
  AND ended_at IS NULL
  AND starts_at <= now()
  AND ends_at > now()
ORDER BY ends_at, service, id;

-- name: GetServicePause :one
SELECT * FROM restaurant_service_pauses
WHERE id = $1 AND restaurant_id = $2;

-- name: CreateServicePause :one
INSERT INTO restaurant_service_pauses (
    restaurant_id, service, reason_pt, reason_en, starts_at, ends_at, created_by
) VALUES (sqlc.arg(restaurant_id), sqlc.arg(service), sqlc.arg(reason_pt), sqlc.arg(reason_en),
          sqlc.arg(starts_at), sqlc.arg(ends_at), sqlc.narg(created_by))
RETURNING *;

-- name: EndServicePause :one
UPDATE restaurant_service_pauses
SET ended_at = now()
WHERE id = $1 AND restaurant_id = $2 AND ended_at IS NULL
RETURNING *;

-- name: DeleteServicePause :execrows
DELETE FROM restaurant_service_pauses
WHERE id = $1 AND restaurant_id = $2;

-- name: ListRestaurantMediaKindsForRestaurants :many
SELECT restaurant_id, kind, width, height, updated_at FROM restaurant_media
WHERE restaurant_id = ANY(sqlc.arg(restaurant_ids)::uuid[])
ORDER BY restaurant_id, kind;

-- name: ListOpeningHoursForRestaurants :many
SELECT * FROM restaurant_opening_hours
WHERE restaurant_id = ANY(sqlc.arg(restaurant_ids)::uuid[])
ORDER BY restaurant_id, day_of_week, service;

-- name: ListClosureDatesForRestaurants :many
SELECT * FROM restaurant_closures
WHERE restaurant_id = ANY(sqlc.arg(restaurant_ids)::uuid[])
ORDER BY restaurant_id, closure_date;

-- name: ListOpeningPeriodsForRestaurants :many
SELECT * FROM restaurant_opening_periods
WHERE restaurant_id = ANY(sqlc.arg(restaurant_ids)::uuid[])
ORDER BY restaurant_id, service, day_of_week, opens_at, sort_order, id;

-- name: ListDateOverridesForRestaurants :many
SELECT * FROM restaurant_date_overrides
WHERE restaurant_id = ANY(sqlc.arg(restaurant_ids)::uuid[])
ORDER BY restaurant_id, override_date, sort_order, opens_at, service;

-- name: ListServicePausesForRestaurants :many
SELECT * FROM restaurant_service_pauses
WHERE restaurant_id = ANY(sqlc.arg(restaurant_ids)::uuid[])
ORDER BY restaurant_id, starts_at DESC, created_at DESC, id;
