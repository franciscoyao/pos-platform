-- name: ListIngredientsByRestaurant :many
SELECT * FROM ingredients
WHERE restaurant_id = $1
ORDER BY lower(name);

-- name: GetIngredient :one
SELECT * FROM ingredients
WHERE id = $1 AND restaurant_id = $2;

-- name: CreateIngredient :one
INSERT INTO ingredients (
    restaurant_id, catalog_product_id, name, category, base_unit,
    yield_bps, safety_stock_qty, par_level_qty, waste_allowance_bps,
    storage_state, specification, active
) VALUES (
    $1, $2, $3, $4, $5,
    $6, $7, $8, $9,
    $10, $11, $12
)
RETURNING *;

-- name: UpdateIngredient :one
UPDATE ingredients
SET catalog_product_id = $3,
    name = $4,
    category = $5,
    base_unit = $6,
    yield_bps = $7,
    safety_stock_qty = $8,
    par_level_qty = $9,
    waste_allowance_bps = $10,
    storage_state = $11,
    specification = $12,
    active = $13,
    updated_at = now()
WHERE id = $1 AND restaurant_id = $2
RETURNING *;

-- name: ListUnitConversionsByRestaurant :many
SELECT * FROM unit_conversions
WHERE restaurant_id = $1
ORDER BY lower(from_unit), lower(to_unit);

-- name: CreateUnitConversion :one
INSERT INTO unit_conversions (
    restaurant_id, ingredient_id, from_unit, to_unit, factor
) VALUES (
    $1, $2, $3, $4, $5
)
RETURNING *;

-- name: ListInventoryPositions :many
SELECT
    ip.id,
    ip.restaurant_id,
    ip.ingredient_id,
    i.name AS ingredient_name,
    i.category,
    i.base_unit,
    i.yield_bps,
    i.safety_stock_qty,
    i.par_level_qty,
    i.waste_allowance_bps,
    i.storage_state,
    ip.location,
    ip.on_hand_qty,
    ip.updated_at
FROM inventory_positions ip
JOIN ingredients i ON i.id = ip.ingredient_id
WHERE ip.restaurant_id = $1
ORDER BY lower(i.name), ip.location;

-- name: GetInventoryPositionForUpdate :one
SELECT * FROM inventory_positions
WHERE restaurant_id = $1 AND ingredient_id = $2 AND location = $3
FOR UPDATE;

-- name: UpsertInventoryPositionDelta :one
INSERT INTO inventory_positions (restaurant_id, ingredient_id, location, on_hand_qty, updated_at)
VALUES ($1, $2, $3, $4, now())
ON CONFLICT (restaurant_id, ingredient_id, location) DO UPDATE
SET on_hand_qty = inventory_positions.on_hand_qty + EXCLUDED.on_hand_qty,
    updated_at = now()
RETURNING *;

-- name: GetStockMovementByIdempotencyKey :one
SELECT * FROM stock_movements
WHERE idempotency_key = $1;

-- name: CreateStockMovement :one
INSERT INTO stock_movements (
    restaurant_id, ingredient_id, location, movement_type, quantity_delta,
    unit, unit_cost_cents, reason, source_type, source_ref, idempotency_key,
    occurred_at, created_by
) VALUES (
    $1, $2, $3, $4, $5,
    $6, $7, $8, $9, $10, $11,
    $12, $13
)
RETURNING *;

-- name: ListStockMovements :many
SELECT
    sm.*,
    i.name AS ingredient_name
FROM stock_movements sm
JOIN ingredients i ON i.id = sm.ingredient_id
WHERE sm.restaurant_id = sqlc.arg(restaurant_id)
  AND (sqlc.narg(ingredient_id)::uuid IS NULL OR sm.ingredient_id = sqlc.narg(ingredient_id))
  AND (sqlc.narg(movement_type)::text IS NULL OR sm.movement_type = sqlc.narg(movement_type))
  AND (sqlc.narg(since)::timestamptz IS NULL OR sm.occurred_at >= sqlc.narg(since))
  AND (sqlc.narg(until)::timestamptz IS NULL OR sm.occurred_at < sqlc.narg(until))
ORDER BY sm.occurred_at DESC, sm.created_at DESC
LIMIT sqlc.arg(row_limit);

-- name: CreateStocktake :one
INSERT INTO stocktakes (restaurant_id, location, status, counted_at, notes, created_by)
VALUES ($1, $2, 'draft', $3, $4, $5)
RETURNING *;

-- name: GetStocktake :one
SELECT * FROM stocktakes
WHERE id = $1 AND restaurant_id = $2;

-- name: ListStocktakes :many
SELECT * FROM stocktakes
WHERE restaurant_id = $1
ORDER BY counted_at DESC, created_at DESC
LIMIT $2;

-- name: InsertStocktakeItem :one
INSERT INTO stocktake_items (stocktake_id, ingredient_id, expected_qty, counted_qty, discrepancy_qty)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;

-- name: ListStocktakeItems :many
SELECT
    si.*,
    i.name AS ingredient_name,
    i.base_unit
FROM stocktake_items si
JOIN ingredients i ON i.id = si.ingredient_id
WHERE si.stocktake_id = $1
ORDER BY lower(i.name);

-- name: MarkStocktakeApplied :one
UPDATE stocktakes
SET status = 'applied', applied_by = $3, applied_at = now()
WHERE id = $1 AND restaurant_id = $2 AND status = 'draft'
RETURNING *;
