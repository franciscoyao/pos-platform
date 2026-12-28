-- name: CreateZone :one
INSERT INTO dining_zones (restaurant_id, name, sort_order)
VALUES ($1, $2, COALESCE((SELECT MAX(sort_order) + 1 FROM dining_zones WHERE restaurant_id = $1 AND archived_at IS NULL), 0))
RETURNING *;

-- name: GetZone :one
SELECT * FROM dining_zones WHERE id = $1;

-- name: ListZonesByRestaurant :many
SELECT * FROM dining_zones
WHERE restaurant_id = $1 AND archived_at IS NULL
ORDER BY sort_order, name, id;

-- name: UpdateZone :one
UPDATE dining_zones
SET name = $2, updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: ArchiveZone :one
UPDATE dining_zones
SET archived_at = now(), updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: CreateDiningTable :one
INSERT INTO dining_tables (restaurant_id, zone_id, label, capacity, position_x, position_y, width, height)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
RETURNING *;

-- name: GetDiningTable :one
SELECT * FROM dining_tables WHERE id = $1;

-- name: GetDiningTableByQRToken :one
SELECT * FROM dining_tables WHERE qr_token = $1;

-- name: ListTablesByRestaurant :many
SELECT * FROM dining_tables
WHERE restaurant_id = $1
ORDER BY zone_id, label, id;

-- name: ListTablesByZone :many
SELECT * FROM dining_tables
WHERE zone_id = $1
ORDER BY label, id;

-- name: UpdateDiningTable :one
UPDATE dining_tables
SET zone_id = $2, label = $3, capacity = $4, width = $5, height = $6, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: SetTableDisabled :one
UPDATE dining_tables
SET disabled = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: SetTablePosition :one
UPDATE dining_tables
SET position_x = $2, position_y = $3, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeleteDiningTable :exec
DELETE FROM dining_tables WHERE id = $1;

-- name: CountTablesByZone :one
SELECT count(*)::bigint FROM dining_tables WHERE zone_id = $1;

-- name: ListDiningTablesByIDs :many
SELECT * FROM dining_tables WHERE id = ANY(sqlc.arg(table_ids)::uuid[]);
