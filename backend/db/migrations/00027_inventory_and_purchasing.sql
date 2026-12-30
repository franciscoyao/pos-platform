-- +goose Up
-- Inventory, versioned recipes, purchasing, supplier price history and AI sync
-- foundation. Monetary values are integer cents (BIGINT), rates/factors are
-- basis points (INTEGER, 10000 = 100%), and physical quantities use NUMERIC(18,6)
-- to avoid floating-point rounding drift.

CREATE TABLE catalog_products (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID        NOT NULL REFERENCES organizations (id) ON DELETE CASCADE,
    name            TEXT        NOT NULL CHECK (length(btrim(name)) > 0),
    category        TEXT        NOT NULL DEFAULT '',
    brand           TEXT        NOT NULL DEFAULT '',
    barcode         TEXT        NOT NULL DEFAULT '',
    specification   TEXT        NOT NULL DEFAULT '',
    storage_state   TEXT        NOT NULL DEFAULT 'other'
                    CHECK (storage_state IN ('fresh', 'frozen', 'chilled', 'dry', 'ambient', 'liquid', 'other')),
    base_unit       TEXT        NOT NULL CHECK (base_unit IN ('kg', 'g', 'l', 'ml', 'unit')),
    notes           TEXT        NOT NULL DEFAULT '',
    archived_at     TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX catalog_products_org_idx ON catalog_products (organization_id, name);
CREATE INDEX catalog_products_barcode_idx ON catalog_products (organization_id, barcode) WHERE barcode <> '';

CREATE TABLE ingredients (
    id                  UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id       UUID           NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    catalog_product_id  UUID           REFERENCES catalog_products (id) ON DELETE SET NULL,
    name                TEXT           NOT NULL CHECK (length(btrim(name)) > 0),
    category            TEXT           NOT NULL DEFAULT '',
    base_unit           TEXT           NOT NULL CHECK (base_unit IN ('kg', 'g', 'l', 'ml', 'unit')),
    yield_bps           INTEGER        NOT NULL DEFAULT 10000 CHECK (yield_bps BETWEEN 1 AND 10000),
    safety_stock_qty    NUMERIC(18, 6) NOT NULL DEFAULT 0 CHECK (safety_stock_qty >= 0),
    par_level_qty       NUMERIC(18, 6) NOT NULL DEFAULT 0 CHECK (par_level_qty >= 0),
    waste_allowance_bps INTEGER        NOT NULL DEFAULT 0 CHECK (waste_allowance_bps BETWEEN 0 AND 10000),
    storage_state       TEXT           NOT NULL DEFAULT 'other'
                        CHECK (storage_state IN ('fresh', 'frozen', 'chilled', 'dry', 'ambient', 'liquid', 'other')),
    specification       TEXT           NOT NULL DEFAULT '',
    active              BOOLEAN        NOT NULL DEFAULT TRUE,
    created_at          TIMESTAMPTZ    NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ    NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX ingredients_restaurant_name_idx ON ingredients (restaurant_id, lower(name));
CREATE INDEX ingredients_restaurant_active_idx ON ingredients (restaurant_id, active);

CREATE TABLE unit_conversions (
    id            UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID           NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    ingredient_id UUID           REFERENCES ingredients (id) ON DELETE CASCADE,
    from_unit     TEXT           NOT NULL CHECK (length(btrim(from_unit)) > 0),
    to_unit       TEXT           NOT NULL CHECK (length(btrim(to_unit)) > 0),
    factor        NUMERIC(18, 8) NOT NULL CHECK (factor > 0),
    created_at    TIMESTAMPTZ    NOT NULL DEFAULT now()
);

CREATE INDEX unit_conversions_restaurant_idx ON unit_conversions (restaurant_id, ingredient_id);
CREATE UNIQUE INDEX unit_conversions_unique_idx
    ON unit_conversions (restaurant_id, COALESCE(ingredient_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(from_unit), lower(to_unit));

CREATE TABLE recipes (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    product_id    UUID        NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    name          TEXT        NOT NULL DEFAULT '',
    notes         TEXT        NOT NULL DEFAULT '',
    active        BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (restaurant_id, product_id)
);

CREATE INDEX recipes_restaurant_idx ON recipes (restaurant_id, active);

CREATE TABLE recipe_versions (
    id             UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    recipe_id      UUID           NOT NULL REFERENCES recipes (id) ON DELETE CASCADE,
    version_number INTEGER        NOT NULL CHECK (version_number > 0),
    yield_portions NUMERIC(18, 6) NOT NULL DEFAULT 1 CHECK (yield_portions > 0),
    effective_from TIMESTAMPTZ    NOT NULL,
    effective_to   TIMESTAMPTZ,
    notes          TEXT           NOT NULL DEFAULT '',
    created_by     UUID           REFERENCES users (id) ON DELETE SET NULL,
    created_at     TIMESTAMPTZ    NOT NULL DEFAULT now(),
    UNIQUE (recipe_id, version_number),
    CHECK (effective_to IS NULL OR effective_to > effective_from)
);

CREATE INDEX recipe_versions_lookup_idx ON recipe_versions (recipe_id, effective_from, effective_to);

CREATE TABLE recipe_items (
    id                UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    recipe_version_id UUID           NOT NULL REFERENCES recipe_versions (id) ON DELETE CASCADE,
    ingredient_id     UUID           NOT NULL REFERENCES ingredients (id) ON DELETE RESTRICT,
    quantity          NUMERIC(18, 6) NOT NULL CHECK (quantity > 0),
    unit              TEXT           NOT NULL CHECK (unit IN ('kg', 'g', 'l', 'ml', 'unit')),
    prep_loss_bps     INTEGER        NOT NULL DEFAULT 0 CHECK (prep_loss_bps BETWEEN 0 AND 9999),
    UNIQUE (recipe_version_id, ingredient_id)
);

CREATE INDEX recipe_items_version_idx ON recipe_items (recipe_version_id);
CREATE INDEX recipe_items_ingredient_idx ON recipe_items (ingredient_id);

CREATE TABLE inventory_positions (
    id            UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID           NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    ingredient_id UUID           NOT NULL REFERENCES ingredients (id) ON DELETE CASCADE,
    location      TEXT           NOT NULL DEFAULT 'main' CHECK (length(btrim(location)) > 0),
    on_hand_qty   NUMERIC(18, 6) NOT NULL DEFAULT 0,
    updated_at    TIMESTAMPTZ    NOT NULL DEFAULT now(),
    UNIQUE (restaurant_id, ingredient_id, location)
);

CREATE INDEX inventory_positions_restaurant_idx ON inventory_positions (restaurant_id, location);

CREATE TABLE stock_movements (
    id              UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id   UUID           NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    ingredient_id   UUID           NOT NULL REFERENCES ingredients (id) ON DELETE RESTRICT,
    location        TEXT           NOT NULL DEFAULT 'main' CHECK (length(btrim(location)) > 0),
    movement_type   TEXT           NOT NULL
                    CHECK (movement_type IN ('purchase', 'sale_consumption', 'waste', 'return', 'adjustment', 'stocktake_adjustment', 'transfer_in', 'transfer_out')),
    quantity_delta  NUMERIC(18, 6) NOT NULL CHECK (quantity_delta <> 0),
    unit            TEXT           NOT NULL CHECK (unit IN ('kg', 'g', 'l', 'ml', 'unit')),
    unit_cost_cents BIGINT         CHECK (unit_cost_cents IS NULL OR unit_cost_cents >= 0),
    reason          TEXT           NOT NULL DEFAULT '',
    source_type     TEXT           NOT NULL DEFAULT 'manual',
    source_ref      TEXT           NOT NULL DEFAULT '',
    idempotency_key TEXT           NOT NULL UNIQUE,
    occurred_at     TIMESTAMPTZ    NOT NULL DEFAULT now(),
    created_by      UUID           REFERENCES users (id) ON DELETE SET NULL,
    created_at      TIMESTAMPTZ    NOT NULL DEFAULT now()
);

CREATE INDEX stock_movements_restaurant_occurred_idx ON stock_movements (restaurant_id, occurred_at);
CREATE INDEX stock_movements_ingredient_idx ON stock_movements (ingredient_id, occurred_at);
CREATE INDEX stock_movements_type_idx ON stock_movements (restaurant_id, movement_type, occurred_at);

CREATE TABLE stocktakes (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    location      TEXT        NOT NULL DEFAULT 'main' CHECK (length(btrim(location)) > 0),
    status        TEXT        NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'applied', 'cancelled')),
    counted_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    notes         TEXT        NOT NULL DEFAULT '',
    created_by    UUID        REFERENCES users (id) ON DELETE SET NULL,
    applied_by    UUID        REFERENCES users (id) ON DELETE SET NULL,
    applied_at    TIMESTAMPTZ,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX stocktakes_restaurant_idx ON stocktakes (restaurant_id, counted_at DESC);

CREATE TABLE stocktake_items (
    id              UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    stocktake_id    UUID           NOT NULL REFERENCES stocktakes (id) ON DELETE CASCADE,
    ingredient_id   UUID           NOT NULL REFERENCES ingredients (id) ON DELETE RESTRICT,
    expected_qty    NUMERIC(18, 6) NOT NULL,
    counted_qty     NUMERIC(18, 6) NOT NULL CHECK (counted_qty >= 0),
    discrepancy_qty NUMERIC(18, 6) NOT NULL,
    UNIQUE (stocktake_id, ingredient_id)
);

CREATE INDEX stocktake_items_stocktake_idx ON stocktake_items (stocktake_id);

CREATE TABLE suppliers (
    id                          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id               UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    name                        TEXT        NOT NULL CHECK (length(btrim(name)) > 0),
    tax_id                      TEXT        NOT NULL DEFAULT '',
    email                       TEXT        NOT NULL DEFAULT '',
    phone                       TEXT        NOT NULL DEFAULT '',
    lead_time_days              INTEGER     NOT NULL DEFAULT 1 CHECK (lead_time_days >= 0),
    min_order_cents             BIGINT      NOT NULL DEFAULT 0 CHECK (min_order_cents >= 0),
    delivery_fee_cents          BIGINT      NOT NULL DEFAULT 0 CHECK (delivery_fee_cents >= 0),
    free_delivery_threshold_cents BIGINT    CHECK (free_delivery_threshold_cents IS NULL OR free_delivery_threshold_cents >= 0),
    delivery_days               SMALLINT[]  NOT NULL DEFAULT '{0,1,2,3,4}',
    payment_terms               TEXT        NOT NULL DEFAULT '',
    active                      BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at                  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at                  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX suppliers_restaurant_name_idx ON suppliers (restaurant_id, lower(name));

CREATE TABLE supplier_products (
    id                 UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id      UUID           NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    supplier_id        UUID           NOT NULL REFERENCES suppliers (id) ON DELETE CASCADE,
    ingredient_id      UUID           REFERENCES ingredients (id) ON DELETE SET NULL,
    catalog_product_id UUID           REFERENCES catalog_products (id) ON DELETE SET NULL,
    supplier_sku       TEXT           NOT NULL DEFAULT '',
    description        TEXT           NOT NULL CHECK (length(btrim(description)) > 0),
    pack_size          NUMERIC(18, 6) NOT NULL CHECK (pack_size > 0),
    pack_unit          TEXT           NOT NULL CHECK (pack_unit IN ('kg', 'g', 'l', 'ml', 'unit')),
    base_qty_per_pack  NUMERIC(18, 6) NOT NULL CHECK (base_qty_per_pack > 0),
    vat_rate_bps       INTEGER        NOT NULL DEFAULT 600 CHECK (vat_rate_bps BETWEEN 0 AND 10000),
    discount_bps       INTEGER        NOT NULL DEFAULT 0 CHECK (discount_bps BETWEEN 0 AND 10000),
    yield_bps_override INTEGER        CHECK (yield_bps_override IS NULL OR yield_bps_override BETWEEN 1 AND 10000),
    storage_state      TEXT           NOT NULL DEFAULT 'other'
                       CHECK (storage_state IN ('fresh', 'frozen', 'chilled', 'dry', 'ambient', 'liquid', 'other')),
    spec_grade         TEXT           NOT NULL DEFAULT '',
    active             BOOLEAN        NOT NULL DEFAULT TRUE,
    created_at         TIMESTAMPTZ    NOT NULL DEFAULT now(),
    updated_at         TIMESTAMPTZ    NOT NULL DEFAULT now()
);

CREATE INDEX supplier_products_restaurant_idx ON supplier_products (restaurant_id, supplier_id);
CREATE INDEX supplier_products_ingredient_idx ON supplier_products (ingredient_id);
CREATE UNIQUE INDEX supplier_products_sku_idx
    ON supplier_products (supplier_id, lower(supplier_sku)) WHERE supplier_sku <> '';

CREATE TABLE purchase_records (
    id                   UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id        UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    supplier_id          UUID        NOT NULL REFERENCES suppliers (id) ON DELETE RESTRICT,
    status               TEXT        NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'ordered', 'received', 'cancelled')),
    invoice_reference    TEXT        NOT NULL DEFAULT '',
    currency             TEXT        NOT NULL DEFAULT 'EUR',
    ordered_at           TIMESTAMPTZ,
    delivered_at         TIMESTAMPTZ,
    subtotal_cents       BIGINT      NOT NULL DEFAULT 0 CHECK (subtotal_cents >= 0),
    discount_cents       BIGINT      NOT NULL DEFAULT 0 CHECK (discount_cents >= 0),
    delivery_fee_cents   BIGINT      NOT NULL DEFAULT 0 CHECK (delivery_fee_cents >= 0),
    vat_cents            BIGINT      NOT NULL DEFAULT 0 CHECK (vat_cents >= 0),
    total_cents          BIGINT      NOT NULL DEFAULT 0 CHECK (total_cents >= 0),
    source_document_hash TEXT        NOT NULL DEFAULT '',
    notes                TEXT        NOT NULL DEFAULT '',
    idempotency_key      TEXT        NOT NULL UNIQUE,
    created_by           UUID        REFERENCES users (id) ON DELETE SET NULL,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX purchase_records_restaurant_idx ON purchase_records (restaurant_id, created_at DESC);
CREATE INDEX purchase_records_supplier_idx ON purchase_records (supplier_id, delivered_at DESC);

CREATE TABLE purchase_items (
    id                  UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    purchase_id         UUID           NOT NULL REFERENCES purchase_records (id) ON DELETE CASCADE,
    supplier_product_id UUID           REFERENCES supplier_products (id) ON DELETE SET NULL,
    ingredient_id       UUID           NOT NULL REFERENCES ingredients (id) ON DELETE RESTRICT,
    description         TEXT           NOT NULL DEFAULT '',
    pack_count          NUMERIC(18, 6) NOT NULL CHECK (pack_count > 0),
    pack_size           NUMERIC(18, 6) NOT NULL CHECK (pack_size > 0),
    pack_unit           TEXT           NOT NULL CHECK (pack_unit IN ('kg', 'g', 'l', 'ml', 'unit')),
    base_quantity       NUMERIC(18, 6) NOT NULL CHECK (base_quantity > 0),
    unit_price_cents    BIGINT         NOT NULL CHECK (unit_price_cents >= 0),
    discount_bps        INTEGER        NOT NULL DEFAULT 0 CHECK (discount_bps BETWEEN 0 AND 10000),
    vat_rate_bps        INTEGER        NOT NULL DEFAULT 600 CHECK (vat_rate_bps BETWEEN 0 AND 10000),
    vat_cents           BIGINT         NOT NULL DEFAULT 0 CHECK (vat_cents >= 0),
    line_total_cents    BIGINT         NOT NULL CHECK (line_total_cents >= 0)
);

CREATE INDEX purchase_items_purchase_idx ON purchase_items (purchase_id);
CREATE INDEX purchase_items_ingredient_idx ON purchase_items (ingredient_id);

CREATE TABLE supplier_price_history (
    id                  UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id       UUID           NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    supplier_id         UUID           NOT NULL REFERENCES suppliers (id) ON DELETE CASCADE,
    supplier_product_id UUID           REFERENCES supplier_products (id) ON DELETE SET NULL,
    ingredient_id       UUID           NOT NULL REFERENCES ingredients (id) ON DELETE CASCADE,
    observed_at         TIMESTAMPTZ    NOT NULL DEFAULT now(),
    price_cents         BIGINT         NOT NULL CHECK (price_cents >= 0),
    currency            TEXT           NOT NULL DEFAULT 'EUR',
    pack_size           NUMERIC(18, 6) NOT NULL CHECK (pack_size > 0),
    pack_unit           TEXT           NOT NULL CHECK (pack_unit IN ('kg', 'g', 'l', 'ml', 'unit')),
    base_qty_per_pack   NUMERIC(18, 6) NOT NULL CHECK (base_qty_per_pack > 0),
    vat_rate_bps        INTEGER        NOT NULL DEFAULT 600 CHECK (vat_rate_bps BETWEEN 0 AND 10000),
    discount_bps        INTEGER        NOT NULL DEFAULT 0 CHECK (discount_bps BETWEEN 0 AND 10000),
    delivery_fee_cents  BIGINT         NOT NULL DEFAULT 0 CHECK (delivery_fee_cents >= 0),
    source_type         TEXT           NOT NULL DEFAULT 'manual',
    source_ref          TEXT           NOT NULL DEFAULT '',
    idempotency_key     TEXT           NOT NULL UNIQUE,
    created_at          TIMESTAMPTZ    NOT NULL DEFAULT now()
);

CREATE INDEX supplier_price_history_lookup_idx ON supplier_price_history (restaurant_id, ingredient_id, observed_at DESC);
CREATE INDEX supplier_price_history_supplier_idx ON supplier_price_history (supplier_id, observed_at DESC);

CREATE TABLE ai_sync_cursors (
    restaurant_id  UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    stream_name    TEXT        NOT NULL CHECK (length(btrim(stream_name)) > 0),
    cursor_value   TEXT        NOT NULL DEFAULT '',
    last_synced_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (restaurant_id, stream_name)
);

CREATE TABLE ai_sync_operations (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id   UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    idempotency_key TEXT        NOT NULL UNIQUE,
    operation_type  TEXT        NOT NULL,
    payload         JSONB       NOT NULL DEFAULT '{}'::jsonb,
    status          TEXT        NOT NULL DEFAULT 'accepted' CHECK (status IN ('accepted', 'applied', 'rejected')),
    result_ref      TEXT        NOT NULL DEFAULT '',
    error_detail    TEXT        NOT NULL DEFAULT '',
    created_by      UUID        REFERENCES users (id) ON DELETE SET NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX ai_sync_operations_restaurant_idx ON ai_sync_operations (restaurant_id, created_at DESC);

-- +goose Down
DROP TABLE ai_sync_operations;
DROP TABLE ai_sync_cursors;
DROP TABLE supplier_price_history;
DROP TABLE purchase_items;
DROP TABLE purchase_records;
DROP TABLE supplier_products;
DROP TABLE suppliers;
DROP TABLE stocktake_items;
DROP TABLE stocktakes;
DROP TABLE stock_movements;
DROP TABLE inventory_positions;
DROP TABLE recipe_items;
DROP TABLE recipe_versions;
DROP TABLE recipes;
DROP TABLE unit_conversions;
DROP TABLE ingredients;
DROP TABLE catalog_products;
