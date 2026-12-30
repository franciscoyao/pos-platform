-- +goose Up
-- Read-only analytical schema mirroring settled-bill rules from reports.sql.
-- A restricted database role should be granted ONLY USAGE ON SCHEMA analytics
-- and SELECT on these views (never table write access or owner credentials).

CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.sales_daily AS
SELECT
    b.restaurant_id,
    r.name AS restaurant_name,
    r.currency,
    r.timezone,
    to_char(COALESCE(b.closed_at, b.updated_at, b.created_at) AT TIME ZONE r.timezone, 'YYYY-MM-DD') AS local_date,
    COALESCE(SUM(b.subtotal_cents), 0)::bigint AS gross_sales_cents,
    COALESCE(SUM(b.discount_cents), 0)::bigint AS discount_cents,
    COALESCE(SUM(b.total_cents), 0)::bigint AS net_sales_cents,
    COALESCE(SUM(b.vat_cents), 0)::bigint AS vat_cents,
    COUNT(*)::bigint AS paid_bills
FROM bills b
JOIN restaurants r ON r.id = b.restaurant_id
WHERE b.status IN ('paid', 'closed')
GROUP BY b.restaurant_id, r.name, r.currency, r.timezone, 5;

CREATE OR REPLACE VIEW analytics.sales_by_product AS
SELECT
    b.restaurant_id,
    r.timezone,
    to_char(COALESCE(b.closed_at, b.updated_at, b.created_at) AT TIME ZONE r.timezone, 'YYYY-MM-DD') AS local_date,
    bi.product_id,
    bi.name_pt,
    bi.name_en,
    b.type AS channel,
    SUM(bi.quantity)::bigint AS quantity,
    SUM(bi.line_total_cents)::bigint AS net_cents,
    SUM(bi.vat_cents)::bigint AS vat_cents
FROM bills b
JOIN restaurants r ON r.id = b.restaurant_id
JOIN bill_items bi ON bi.bill_id = b.id
WHERE b.status IN ('paid', 'closed')
GROUP BY b.restaurant_id, r.timezone, 3, bi.product_id, bi.name_pt, bi.name_en, b.type;

CREATE OR REPLACE VIEW analytics.sales_by_restaurant AS
SELECT
    b.restaurant_id,
    r.organization_id,
    r.name AS restaurant_name,
    r.currency,
    r.timezone,
    COALESCE(SUM(b.subtotal_cents), 0)::bigint AS gross_sales_cents,
    COALESCE(SUM(b.discount_cents), 0)::bigint AS discount_cents,
    COALESCE(SUM(b.total_cents), 0)::bigint AS net_sales_cents,
    COALESCE(SUM(b.vat_cents), 0)::bigint AS vat_cents,
    COUNT(*)::bigint AS paid_bills,
    CASE WHEN COUNT(*) > 0 THEN (SUM(b.total_cents) / COUNT(*))::bigint ELSE 0::bigint END AS average_ticket_cents
FROM bills b
JOIN restaurants r ON r.id = b.restaurant_id
WHERE b.status IN ('paid', 'closed')
GROUP BY b.restaurant_id, r.organization_id, r.name, r.currency, r.timezone;

-- Joins each settled sale line strictly against the recipe version effective at
-- the bill settlement timestamp so later recipe changes never rewrite history.
CREATE OR REPLACE VIEW analytics.recipe_consumption AS
SELECT
    b.restaurant_id,
    to_char(COALESCE(b.closed_at, b.updated_at, b.created_at) AT TIME ZONE r.timezone, 'YYYY-MM-DD') AS local_date,
    bi.product_id,
    rec.id AS recipe_id,
    rv.id AS recipe_version_id,
    rv.version_number,
    ri.ingredient_id,
    i.name AS ingredient_name,
    i.base_unit,
    SUM(
        (bi.quantity::numeric * ri.quantity)
        / NULLIF(rv.yield_portions, 0)
        * (10000::numeric / GREATEST(10000 - ri.prep_loss_bps, 1))
    )::numeric(18, 6) AS theoretical_qty
FROM bills b
JOIN restaurants r ON r.id = b.restaurant_id
JOIN bill_items bi ON bi.bill_id = b.id
JOIN recipes rec ON rec.restaurant_id = b.restaurant_id AND rec.product_id = bi.product_id
JOIN recipe_versions rv ON rv.recipe_id = rec.id
    AND rv.effective_from <= COALESCE(b.closed_at, b.updated_at, b.created_at)
    AND (rv.effective_to IS NULL OR COALESCE(b.closed_at, b.updated_at, b.created_at) < rv.effective_to)
JOIN recipe_items ri ON ri.recipe_version_id = rv.id
JOIN ingredients i ON i.id = ri.ingredient_id
WHERE b.status IN ('paid', 'closed')
GROUP BY b.restaurant_id, 2, bi.product_id, rec.id, rv.id, rv.version_number, ri.ingredient_id, i.name, i.base_unit;

CREATE OR REPLACE VIEW analytics.stock_movements AS
SELECT
    sm.id,
    sm.restaurant_id,
    sm.ingredient_id,
    i.name AS ingredient_name,
    sm.location,
    sm.movement_type,
    sm.quantity_delta,
    sm.unit,
    sm.unit_cost_cents,
    sm.reason,
    sm.source_type,
    sm.source_ref,
    sm.occurred_at,
    to_char(sm.occurred_at AT TIME ZONE r.timezone, 'YYYY-MM-DD') AS local_date
FROM stock_movements sm
JOIN ingredients i ON i.id = sm.ingredient_id
JOIN restaurants r ON r.id = sm.restaurant_id;

CREATE OR REPLACE VIEW analytics.waste_history AS
SELECT
    sm.id,
    sm.restaurant_id,
    sm.ingredient_id,
    i.name AS ingredient_name,
    sm.location,
    ABS(sm.quantity_delta)::numeric(18, 6) AS waste_qty,
    sm.unit,
    sm.unit_cost_cents,
    sm.reason,
    sm.occurred_at,
    to_char(sm.occurred_at AT TIME ZONE r.timezone, 'YYYY-MM-DD') AS local_date
FROM stock_movements sm
JOIN ingredients i ON i.id = sm.ingredient_id
JOIN restaurants r ON r.id = sm.restaurant_id
WHERE sm.movement_type = 'waste';

CREATE OR REPLACE VIEW analytics.supplier_price_history AS
SELECT
    sph.id,
    sph.restaurant_id,
    sph.supplier_id,
    s.name AS supplier_name,
    sph.supplier_product_id,
    sph.ingredient_id,
    i.name AS ingredient_name,
    i.base_unit,
    sph.observed_at,
    to_char(sph.observed_at AT TIME ZONE r.timezone, 'YYYY-MM-DD') AS local_date,
    sph.price_cents,
    sph.currency,
    sph.pack_size,
    sph.pack_unit,
    sph.base_qty_per_pack,
    sph.vat_rate_bps,
    sph.discount_bps,
    sph.delivery_fee_cents,
    sph.source_type,
    sph.source_ref
FROM supplier_price_history sph
JOIN suppliers s ON s.id = sph.supplier_id
JOIN ingredients i ON i.id = sph.ingredient_id
JOIN restaurants r ON r.id = sph.restaurant_id;

CREATE OR REPLACE VIEW analytics.purchase_history AS
SELECT
    pr.id AS purchase_id,
    pr.restaurant_id,
    pr.supplier_id,
    s.name AS supplier_name,
    pr.status,
    pr.invoice_reference,
    pr.currency,
    pr.ordered_at,
    pr.delivered_at,
    to_char(COALESCE(pr.delivered_at, pr.ordered_at, pr.created_at) AT TIME ZONE r.timezone, 'YYYY-MM-DD') AS local_date,
    pi.ingredient_id,
    i.name AS ingredient_name,
    pi.pack_count,
    pi.pack_size,
    pi.pack_unit,
    pi.base_quantity,
    pi.unit_price_cents,
    pi.discount_bps,
    pi.vat_rate_bps,
    pi.vat_cents,
    pi.line_total_cents,
    pr.delivery_fee_cents AS order_delivery_fee_cents,
    pr.total_cents AS order_total_cents
FROM purchase_records pr
JOIN suppliers s ON s.id = pr.supplier_id
JOIN purchase_items pi ON pi.purchase_id = pr.id
JOIN ingredients i ON i.id = pi.ingredient_id
JOIN restaurants r ON r.id = pr.restaurant_id;

CREATE OR REPLACE VIEW analytics.inventory_position AS
SELECT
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
    (ip.on_hand_qty * i.yield_bps / 10000.0)::numeric(18, 6) AS usable_qty,
    (ip.on_hand_qty < i.safety_stock_qty) AS below_safety_stock,
    ip.updated_at
FROM inventory_positions ip
JOIN ingredients i ON i.id = ip.ingredient_id;

-- +goose Down
DROP VIEW IF EXISTS analytics.inventory_position;
DROP VIEW IF EXISTS analytics.purchase_history;
DROP VIEW IF EXISTS analytics.supplier_price_history;
DROP VIEW IF EXISTS analytics.waste_history;
DROP VIEW IF EXISTS analytics.stock_movements;
DROP VIEW IF EXISTS analytics.recipe_consumption;
DROP VIEW IF EXISTS analytics.sales_by_restaurant;
DROP VIEW IF EXISTS analytics.sales_by_product;
DROP VIEW IF EXISTS analytics.sales_daily;
DROP SCHEMA IF EXISTS analytics;
