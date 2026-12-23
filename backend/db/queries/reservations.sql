-- name: GetReservation :one
SELECT * FROM reservations
WHERE id = $1;

-- name: GetReservationByCancelToken :one
SELECT * FROM reservations
WHERE cancel_token = $1;

-- name: ListReservationsForRestaurant :many
SELECT * FROM reservations
WHERE restaurant_id = sqlc.arg(restaurant_id)
  AND starts_at >= sqlc.arg(range_start)
  AND starts_at < sqlc.arg(range_end)
  AND (sqlc.narg(status)::text IS NULL OR status = sqlc.narg(status)::text)
  AND (
    sqlc.narg(search)::text IS NULL
    OR customer_name ILIKE '%' || sqlc.narg(search)::text || '%'
    OR phone ILIKE '%' || sqlc.narg(search)::text || '%'
    OR email ILIKE '%' || sqlc.narg(search)::text || '%'
    OR reference ILIKE '%' || sqlc.narg(search)::text || '%'
  )
ORDER BY starts_at, created_at;

-- name: CreateReservation :one
INSERT INTO reservations (
    restaurant_id, reference, customer_name, phone, email, party_size, starts_at,
    status, notes, table_id, duration_minutes, buffer_minutes
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
RETURNING *;

-- name: UpdateReservation :one
UPDATE reservations
SET customer_name = $2,
    phone = $3,
    email = $4,
    party_size = $5,
    starts_at = $6,
    notes = $7,
    table_id = $8,
    duration_minutes = $9,
    buffer_minutes = $10,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: UpdateReservationStatus :one
UPDATE reservations
SET status = $2,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: CancelReservation :one
UPDATE reservations
SET status = 'cancelled',
    cancelled_at = now(),
    cancellation_reason = $2,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: NoShowReservation :one
UPDATE reservations
SET status = 'no_show',
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: SeatReservation :one
UPDATE reservations
SET status = 'seated',
    seated_at = now(),
    session_id = $2,
    table_id = $3,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: CompleteReservation :one
UPDATE reservations
SET status = 'completed',
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: InsertReservationTable :exec
INSERT INTO reservation_tables (reservation_id, table_id)
VALUES ($1, $2)
ON CONFLICT DO NOTHING;

-- name: DeleteReservationTables :exec
DELETE FROM reservation_tables WHERE reservation_id = $1;

-- name: ListReservationTables :many
SELECT rt.reservation_id, dt.id AS table_id, dt.label, dt.zone_id, dz.name AS zone_name, dt.capacity
FROM reservation_tables rt
JOIN dining_tables dt ON dt.id = rt.table_id
JOIN dining_zones dz ON dz.id = dt.zone_id
WHERE rt.reservation_id = $1
ORDER BY dz.sort_order, dt.label;

-- name: ListReservationTablesForRange :many
SELECT rt.reservation_id, dt.id AS table_id, dt.label, dt.zone_id, dz.name AS zone_name, dt.capacity
FROM reservation_tables rt
JOIN reservations r ON r.id = rt.reservation_id
JOIN dining_tables dt ON dt.id = rt.table_id
JOIN dining_zones dz ON dz.id = dt.zone_id
WHERE r.restaurant_id = sqlc.arg(restaurant_id)
  AND r.starts_at >= sqlc.arg(range_start)
  AND r.starts_at < sqlc.arg(range_end)
ORDER BY dz.sort_order, dt.label;

-- name: ListReservationsOverlapping :many
SELECT * FROM reservations
WHERE restaurant_id = $1
  AND status IN ('pending', 'confirmed', 'seated')
  AND starts_at < sqlc.arg(range_end)
  AND starts_at + make_interval(mins => duration_minutes + buffer_minutes) > sqlc.arg(range_start)
ORDER BY starts_at;

-- name: ListReservationTablesOverlapping :many
SELECT rt.reservation_id, rt.table_id
FROM reservation_tables rt
JOIN reservations r ON r.id = rt.reservation_id
WHERE r.restaurant_id = sqlc.arg(restaurant_id)
  AND r.status IN ('pending', 'confirmed', 'seated')
  AND r.starts_at < sqlc.arg(range_end)
  AND r.starts_at + make_interval(mins => r.duration_minutes + r.buffer_minutes) > sqlc.arg(range_start);

-- name: ListReservationBlocksOverlapping :many
SELECT * FROM reservation_blocks
WHERE restaurant_id = $1
  AND starts_at < sqlc.arg(range_end)
  AND ends_at > sqlc.arg(range_start)
ORDER BY starts_at;

-- name: ListReservationBlocksForRestaurant :many
SELECT b.*, dt.label AS table_label
FROM reservation_blocks b
LEFT JOIN dining_tables dt ON dt.id = b.table_id
WHERE b.restaurant_id = $1
  AND b.ends_at > sqlc.arg(range_start)
  AND b.starts_at < sqlc.arg(range_end)
ORDER BY b.starts_at;

-- name: CreateReservationBlock :one
INSERT INTO reservation_blocks (restaurant_id, table_id, starts_at, ends_at, reason, created_by)
VALUES ($1, $2, $3, $4, $5, $6)
RETURNING *;

-- name: DeleteReservationBlock :exec
DELETE FROM reservation_blocks WHERE id = $1 AND restaurant_id = $2;
