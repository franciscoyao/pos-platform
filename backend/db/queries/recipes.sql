-- name: ListRecipesByRestaurant :many
SELECT
    r.*,
    p.name_pt AS product_name_pt,
    p.name_en AS product_name_en
FROM recipes r
JOIN products p ON p.id = r.product_id
WHERE r.restaurant_id = $1
ORDER BY lower(COALESCE(NULLIF(r.name, ''), p.name_pt));

-- name: GetRecipe :one
SELECT
    r.*,
    p.name_pt AS product_name_pt,
    p.name_en AS product_name_en
FROM recipes r
JOIN products p ON p.id = r.product_id
WHERE r.id = $1 AND r.restaurant_id = $2;

-- name: CreateRecipe :one
INSERT INTO recipes (restaurant_id, product_id, name, notes, active)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;

-- name: UpdateRecipe :one
UPDATE recipes
SET name = $3,
    notes = $4,
    active = $5,
    updated_at = now()
WHERE id = $1 AND restaurant_id = $2
RETURNING *;

-- name: ListRecipeVersions :many
SELECT * FROM recipe_versions
WHERE recipe_id = $1
ORDER BY version_number DESC;

-- name: GetLatestRecipeVersion :one
SELECT * FROM recipe_versions
WHERE recipe_id = $1
ORDER BY version_number DESC
LIMIT 1;

-- name: CloseOpenRecipeVersion :exec
UPDATE recipe_versions
SET effective_to = $2
WHERE id = $1 AND effective_to IS NULL;

-- name: CreateRecipeVersion :one
INSERT INTO recipe_versions (recipe_id, version_number, yield_portions, effective_from, effective_to, notes, created_by)
VALUES ($1, $2, $3, $4, $5, $6, $7)
RETURNING *;

-- name: InsertRecipeItem :one
INSERT INTO recipe_items (recipe_version_id, ingredient_id, quantity, unit, prep_loss_bps)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;

-- name: ListRecipeItemsByVersion :many
SELECT
    ri.*,
    i.name AS ingredient_name,
    i.base_unit
FROM recipe_items ri
JOIN ingredients i ON i.id = ri.ingredient_id
WHERE ri.recipe_version_id = $1
ORDER BY lower(i.name);

-- name: ListRecipeConsumption :many
SELECT
    restaurant_id,
    local_date::text AS local_date,
    product_id,
    recipe_id,
    recipe_version_id,
    version_number,
    ingredient_id,
    ingredient_name,
    base_unit,
    theoretical_qty::text AS theoretical_qty
FROM analytics.recipe_consumption
WHERE restaurant_id = sqlc.arg(restaurant_id)
  AND local_date >= sqlc.arg(from_date)::text
  AND local_date <= sqlc.arg(to_date)::text
ORDER BY local_date, ingredient_name;
