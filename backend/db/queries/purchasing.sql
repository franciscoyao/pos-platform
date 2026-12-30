-- name: ListCatalogProducts :many
SELECT * FROM catalog_products
WHERE organization_id = $1 AND archived_at IS NULL
ORDER BY lower(name);

-- name: CreateCatalogProduct :one
INSERT INTO catalog_products (
    organization_id, name, category, brand, barcode, specification,
    storage_state, base_unit, notes
) VALUES (
    $1, $2, $3, $4, $5, $6,
    $7, $8, $9
)
RETURNING *;

-- name: ListSuppliersByRestaurant :many
SELECT * FROM suppliers
WHERE restaurant_id = $1
ORDER BY lower(name);

-- name: GetSupplier :one
SELECT * FROM suppliers
WHERE id = $1 AND restaurant_id = $2;

-- name: CreateSupplier :one
INSERT INTO suppliers (
    restaurant_id, name, tax_id, email, phone, lead_time_days,
    min_order_cents, delivery_fee_cents, free_delivery_threshold_cents,
    delivery_days, payment_terms, active
) VALUES (
    $1, $2, $3, $4, $5, $6,
    $7, $8, $9,
    $10, $11, $12
)
RETURNING *;

-- name: UpdateSupplier :one
UPDATE suppliers
SET name = $3,
    tax_id = $4,
    email = $5,
    phone = $6,
    lead_time_days = $7,
    min_order_cents = $8,
    delivery_fee_cents = $9,
    free_delivery_threshold_cents = $10,
    delivery_days = $11,
    payment_terms = $12,
    active = $13,
    updated_at = now()
WHERE id = $1 AND restaurant_id = $2
RETURNING *;

-- name: ListSupplierProductsByRestaurant :many
SELECT
    sp.*,
    s.name AS supplier_name,
    COALESCE(i.name, '')::text AS ingredient_name
FROM supplier_products sp
JOIN suppliers s ON s.id = sp.supplier_id
LEFT JOIN ingredients i ON i.id = sp.ingredient_id
WHERE sp.restaurant_id = $1
ORDER BY lower(s.name), lower(sp.description);

-- name: GetSupplierProduct :one
SELECT * FROM supplier_products
WHERE id = $1 AND restaurant_id = $2;

-- name: CreateSupplierProduct :one
INSERT INTO supplier_products (
    restaurant_id, supplier_id, ingredient_id, catalog_product_id, supplier_sku,
    description, pack_size, pack_unit, base_qty_per_pack, vat_rate_bps,
    discount_bps, yield_bps_override, storage_state, spec_grade, active
) VALUES (
    $1, $2, $3, $4, $5,
    $6, $7, $8, $9, $10,
    $11, $12, $13, $14, $15
)
RETURNING *;

-- name: UpdateSupplierProduct :one
UPDATE supplier_products
SET ingredient_id = $3,
    catalog_product_id = $4,
    supplier_sku = $5,
    description = $6,
    pack_size = $7,
    pack_unit = $8,
    base_qty_per_pack = $9,
    vat_rate_bps = $10,
    discount_bps = $11,
    yield_bps_override = $12,
    storage_state = $13,
    spec_grade = $14,
    active = $15,
    updated_at = now()
WHERE id = $1 AND restaurant_id = $2
RETURNING *;

-- name: GetPurchaseByIdempotencyKey :one
SELECT * FROM purchase_records
WHERE idempotency_key = $1;

-- name: CreatePurchaseRecord :one
INSERT INTO purchase_records (
    restaurant_id, supplier_id, status, invoice_reference, currency,
    ordered_at, delivered_at, subtotal_cents, discount_cents, delivery_fee_cents,
    vat_cents, total_cents, source_document_hash, notes, idempotency_key, created_by
) VALUES (
    $1, $2, $3, $4, $5,
    $6, $7, $8, $9, $10,
    $11, $12, $13, $14, $15, $16
)
RETURNING *;

-- name: InsertPurchaseItem :one
INSERT INTO purchase_items (
    purchase_id, supplier_product_id, ingredient_id, description, pack_count,
    pack_size, pack_unit, base_quantity, unit_price_cents, discount_bps,
    vat_rate_bps, vat_cents, line_total_cents
) VALUES (
    $1, $2, $3, $4, $5,
    $6, $7, $8, $9, $10,
    $11, $12, $13
)
RETURNING *;

-- name: ListPurchaseRecords :many
SELECT
    pr.*,
    s.name AS supplier_name
FROM purchase_records pr
JOIN suppliers s ON s.id = pr.supplier_id
WHERE pr.restaurant_id = $1
ORDER BY pr.created_at DESC
LIMIT $2;

-- name: ListPurchaseItems :many
SELECT
    pi.*,
    i.name AS ingredient_name
FROM purchase_items pi
JOIN ingredients i ON i.id = pi.ingredient_id
WHERE pi.purchase_id = $1
ORDER BY pi.id;

-- name: GetPriceObservationByIdempotencyKey :one
SELECT * FROM supplier_price_history
WHERE idempotency_key = $1;

-- name: CreatePriceObservation :one
INSERT INTO supplier_price_history (
    restaurant_id, supplier_id, supplier_product_id, ingredient_id, observed_at,
    price_cents, currency, pack_size, pack_unit, base_qty_per_pack,
    vat_rate_bps, discount_bps, delivery_fee_cents, source_type, source_ref, idempotency_key
) VALUES (
    $1, $2, $3, $4, $5,
    $6, $7, $8, $9, $10,
    $11, $12, $13, $14, $15, $16
)
RETURNING *;

-- name: ListPriceHistory :many
SELECT
    sph.*,
    s.name AS supplier_name,
    i.name AS ingredient_name,
    i.base_unit
FROM supplier_price_history sph
JOIN suppliers s ON s.id = sph.supplier_id
JOIN ingredients i ON i.id = sph.ingredient_id
WHERE sph.restaurant_id = sqlc.arg(restaurant_id)
  AND (sqlc.narg(ingredient_id)::uuid IS NULL OR sph.ingredient_id = sqlc.narg(ingredient_id))
  AND (sqlc.narg(supplier_id)::uuid IS NULL OR sph.supplier_id = sqlc.narg(supplier_id))
ORDER BY sph.observed_at DESC
LIMIT sqlc.arg(row_limit);
