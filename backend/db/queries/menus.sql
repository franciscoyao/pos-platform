-- name: UpsertMenu :one
INSERT INTO menus (restaurant_id, type, name)
VALUES ($1, $2, $3)
ON CONFLICT (restaurant_id, type) DO UPDATE
SET name = EXCLUDED.name, updated_at = now()
RETURNING *;

-- name: GetMenu :one
SELECT * FROM menus WHERE id = $1;

-- name: GetMenuByRestaurantType :one
SELECT * FROM menus WHERE restaurant_id = $1 AND type = $2;

-- name: ListMenusByRestaurant :many
SELECT * FROM menus
WHERE restaurant_id = $1
ORDER BY type;

-- name: UpdateMenu :one
UPDATE menus SET name = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeleteMenu :exec
DELETE FROM menus WHERE id = $1;

-- name: SetMenuSchedule :one
UPDATE menus
SET active = $2,
    available_from = $3,
    available_until = $4,
    available_days = $5,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: CreateCategory :one
INSERT INTO menu_categories (menu_id, parent_id, name_pt, name_en, sort_order)
VALUES ($1, $2, $3, $4, COALESCE((SELECT MAX(sort_order) + 1 FROM menu_categories WHERE menu_id = $1 AND archived_at IS NULL), 0))
RETURNING *;

-- name: SetCategoryParent :one
UPDATE menu_categories
SET parent_id = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: GetCategory :one
SELECT * FROM menu_categories WHERE id = $1;

-- name: ListCategoriesByMenu :many
SELECT * FROM menu_categories
WHERE menu_id = $1 AND archived_at IS NULL
ORDER BY sort_order, name_pt, id;

-- name: UpdateCategory :one
UPDATE menu_categories
SET name_pt = $2, name_en = $3, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: ArchiveCategory :one
UPDATE menu_categories
SET archived_at = now(), updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: DeleteCategory :exec
DELETE FROM menu_categories WHERE id = $1;

-- name: SetCategorySortOrder :exec
UPDATE menu_categories SET sort_order = $2, updated_at = now() WHERE id = $1;

-- name: CreateProduct :one
INSERT INTO products (
    menu_id, category_id, name_pt, name_en, description_pt, description_en,
    price_cents, vat_rate_bps, allergens, dietary, station, in_stock, enabled,
    sort_order, prep_minutes
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13,
    COALESCE((SELECT MAX(sort_order) + 1 FROM products WHERE menu_id = $1 AND archived_at IS NULL), 0),
    $14
)
RETURNING *;

-- name: GetProduct :one
SELECT p.*, EXISTS (SELECT 1 FROM product_photos ph WHERE ph.product_id = p.id) AS has_photo
FROM products p
WHERE p.id = $1;

-- name: ListProductsByMenu :many
SELECT p.*, EXISTS (SELECT 1 FROM product_photos ph WHERE ph.product_id = p.id) AS has_photo
FROM products p
WHERE p.menu_id = $1 AND p.archived_at IS NULL
ORDER BY p.sort_order, p.name_pt, p.id;

-- name: UpdateProduct :one
UPDATE products
SET category_id = $2,
    name_pt = $3,
    name_en = $4,
    description_pt = $5,
    description_en = $6,
    price_cents = $7,
    vat_rate_bps = $8,
    allergens = $9,
    dietary = $10,
    station = $11,
    in_stock = $12,
    enabled = $13,
    prep_minutes = $14,
    updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: ArchiveProduct :one
UPDATE products
SET archived_at = now(), enabled = FALSE, updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: DeleteProduct :exec
DELETE FROM products WHERE id = $1;

-- name: SetProductStock :one
UPDATE products
SET in_stock = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: SetProductEnabled :one
UPDATE products
SET enabled = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: SetProductSortOrder :exec
UPDATE products SET sort_order = $2, updated_at = now() WHERE id = $1;

-- name: SetProductPrice :one
UPDATE products SET price_cents = $2, updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: UpdateProductAvailability :one
UPDATE products
SET available_from = $2,
    available_until = $3,
    available_days = $4,
    available_start_time = $5,
    available_end_time = $6,
    daily_special = $7,
    updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: SetProductSharedKey :one
UPDATE products SET shared_key = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: UpsertProductPhoto :exec
WITH upsert AS (
    INSERT INTO product_photos (
        product_id, content_type, data, thumb_content_type, thumb_data, width, height, updated_at
    )
    VALUES ($1, $2, $3, $4, $5, $6, $7, now())
    ON CONFLICT (product_id) DO UPDATE
    SET content_type = EXCLUDED.content_type,
        data = EXCLUDED.data,
        thumb_content_type = EXCLUDED.thumb_content_type,
        thumb_data = EXCLUDED.thumb_data,
        width = EXCLUDED.width,
        height = EXCLUDED.height,
        updated_at = now()
    RETURNING product_id
)
UPDATE products SET updated_at = now() WHERE id = $1;

-- name: GetProductPhoto :one
SELECT content_type, data, thumb_content_type, thumb_data, width, height
FROM product_photos WHERE product_id = $1;

-- name: DeleteProductPhoto :exec
WITH deleted AS (
    DELETE FROM product_photos WHERE product_id = $1 RETURNING product_id
)
UPDATE products SET updated_at = now() WHERE id = $1;

-- name: CreateModifierGroup :one
INSERT INTO modifier_groups (restaurant_id, name_pt, name_en, required, min_selections, max_selections, sort_order)
VALUES ($1, $2, $3, $4, $5, $6, COALESCE((SELECT MAX(sort_order) + 1 FROM modifier_groups WHERE restaurant_id = $1 AND archived_at IS NULL), 0))
RETURNING *;

-- name: GetModifierGroup :one
SELECT * FROM modifier_groups WHERE id = $1;

-- name: ListModifierGroupsByRestaurant :many
SELECT * FROM modifier_groups
WHERE restaurant_id = $1 AND archived_at IS NULL
ORDER BY sort_order, name_pt, id;

-- name: UpdateModifierGroup :one
UPDATE modifier_groups
SET name_pt = $2, name_en = $3, required = $4, min_selections = $5, max_selections = $6, updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: ArchiveModifierGroup :one
UPDATE modifier_groups
SET archived_at = now(), updated_at = now()
WHERE id = $1 AND archived_at IS NULL
RETURNING *;

-- name: DeleteModifierGroup :exec
DELETE FROM modifier_groups WHERE id = $1;

-- name: CreateModifierOption :one
INSERT INTO modifier_options (group_id, name_pt, name_en, price_adjustment_cents, sort_order)
VALUES ($1, $2, $3, $4, COALESCE((SELECT MAX(sort_order) + 1 FROM modifier_options WHERE group_id = $1 AND archived_at IS NULL), 0))
RETURNING *;

-- name: ListModifierOptionsByGroup :many
SELECT * FROM modifier_options
WHERE group_id = $1 AND archived_at IS NULL
ORDER BY sort_order, name_pt, id;

-- name: ListModifierOptionsByRestaurant :many
SELECT o.*
FROM modifier_options o
JOIN modifier_groups g ON g.id = o.group_id
WHERE g.restaurant_id = $1 AND g.archived_at IS NULL AND o.archived_at IS NULL
ORDER BY o.sort_order, o.name_pt, o.id;

-- name: DeleteModifierOptionsForGroup :exec
DELETE FROM modifier_options WHERE group_id = $1;

-- name: DeleteProductModifierGroups :exec
DELETE FROM product_modifier_groups WHERE product_id = $1;

-- name: InsertProductModifierGroup :exec
INSERT INTO product_modifier_groups (product_id, group_id, sort_order, required, min_selections, max_selections)
VALUES ($1, $2, $3, $4, $5, $6)
ON CONFLICT (product_id, group_id) DO UPDATE
SET sort_order = EXCLUDED.sort_order,
    required = EXCLUDED.required,
    min_selections = EXCLUDED.min_selections,
    max_selections = EXCLUDED.max_selections;

-- name: ListModifierGroupsForProduct :many
SELECT g.id, g.restaurant_id, g.name_pt, g.name_en,
       pg.required, pg.min_selections, pg.max_selections, pg.sort_order,
       g.archived_at, g.created_at, g.updated_at
FROM product_modifier_groups pg
JOIN modifier_groups g ON g.id = pg.group_id
WHERE pg.product_id = $1 AND g.archived_at IS NULL
ORDER BY pg.sort_order, g.sort_order, g.name_pt;

-- name: ListModifierGroupsForMenu :many
SELECT pg.product_id, g.id, g.restaurant_id, g.name_pt, g.name_en,
       pg.required, pg.min_selections, pg.max_selections, pg.sort_order,
       g.archived_at, g.created_at, g.updated_at
FROM product_modifier_groups pg
JOIN modifier_groups g ON g.id = pg.group_id
JOIN products p ON p.id = pg.product_id
WHERE p.menu_id = $1 AND p.archived_at IS NULL
  AND g.archived_at IS NULL AND g.restaurant_id = $2
ORDER BY pg.product_id, pg.sort_order, g.sort_order, g.name_pt;

-- name: ListModifierOptionsForMenu :many
SELECT o.id, o.group_id, o.name_pt, o.name_en, o.price_adjustment_cents,
       o.sort_order, o.archived_at, o.created_at
FROM modifier_options o
JOIN modifier_groups g ON g.id = o.group_id
WHERE o.archived_at IS NULL AND g.archived_at IS NULL AND g.restaurant_id = $2
  AND o.group_id IN (
    SELECT pg.group_id
    FROM product_modifier_groups pg
    JOIN products p ON p.id = pg.product_id
    WHERE p.menu_id = $1 AND p.archived_at IS NULL
  )
ORDER BY o.group_id, o.sort_order, o.name_pt, o.id;

-- name: ListProductModifierGroupIDs :many
SELECT group_id FROM product_modifier_groups WHERE product_id = $1
ORDER BY sort_order, group_id;

-- name: GetModifierOptionWithGroup :one
SELECT o.id, o.group_id, o.name_pt, o.name_en, o.price_adjustment_cents,
       o.sort_order, o.archived_at, o.created_at,
       g.name_pt AS group_name_pt, g.name_en AS group_name_en,
       g.restaurant_id, g.required, g.min_selections, g.max_selections
FROM modifier_options o
JOIN modifier_groups g ON g.id = o.group_id
WHERE o.id = $1 AND o.archived_at IS NULL AND g.archived_at IS NULL;



-- name: ListModifierGroupsForProducts :many
SELECT pg.product_id, g.id, g.restaurant_id, g.name_pt, g.name_en,
       pg.required, pg.min_selections, pg.max_selections, pg.sort_order,
       g.archived_at, g.created_at, g.updated_at
FROM product_modifier_groups pg
JOIN modifier_groups g ON g.id = pg.group_id
WHERE pg.product_id = ANY(sqlc.arg(product_ids)::uuid[]) AND g.archived_at IS NULL
ORDER BY pg.product_id, pg.sort_order, g.sort_order, g.name_pt;

-- name: GetModifierOptionsWithGroup :many
SELECT o.id, o.group_id, o.name_pt, o.name_en, o.price_adjustment_cents,
       o.sort_order, o.archived_at, o.created_at,
       g.name_pt AS group_name_pt, g.name_en AS group_name_en,
       g.restaurant_id, g.required, g.min_selections, g.max_selections
FROM modifier_options o
JOIN modifier_groups g ON g.id = o.group_id
WHERE o.id = ANY(sqlc.arg(option_ids)::uuid[])
  AND o.archived_at IS NULL AND g.archived_at IS NULL;

-- name: GetProductsForUpdateBatch :many
SELECT * FROM products
WHERE id = ANY(sqlc.arg(product_ids)::uuid[])
ORDER BY id
FOR UPDATE;
