-- +goose Up
CREATE TABLE menus (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    type          TEXT        NOT NULL CHECK (type IN ('dine_in', 'takeaway')),
    name          TEXT        NOT NULL CHECK (length(btrim(name)) > 0),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (restaurant_id, type)
);

CREATE TABLE menu_categories (
    id          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    menu_id     UUID        NOT NULL REFERENCES menus (id) ON DELETE CASCADE,
    name_pt     TEXT        NOT NULL CHECK (length(btrim(name_pt)) > 0),
    name_en     TEXT        NOT NULL DEFAULT '',
    sort_order  INTEGER     NOT NULL DEFAULT 0,
    archived_at TIMESTAMPTZ,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX menu_categories_menu_id_idx ON menu_categories (menu_id, sort_order);

CREATE TABLE products (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    menu_id         UUID        NOT NULL REFERENCES menus (id) ON DELETE CASCADE,
    category_id     UUID        REFERENCES menu_categories (id) ON DELETE SET NULL,
    name_pt         TEXT        NOT NULL CHECK (length(btrim(name_pt)) > 0),
    name_en         TEXT        NOT NULL DEFAULT '',
    description_pt  TEXT        NOT NULL DEFAULT '',
    description_en  TEXT        NOT NULL DEFAULT '',
    price_cents     BIGINT      NOT NULL CHECK (price_cents >= 0),
    vat_rate_bps    INTEGER     NOT NULL CHECK (vat_rate_bps BETWEEN 0 AND 10000),
    allergens       TEXT[]      NOT NULL DEFAULT '{}',
    dietary         TEXT[]      NOT NULL DEFAULT '{}',
    station         TEXT        NOT NULL CHECK (station IN ('kitchen', 'bar')),
    in_stock        BOOLEAN     NOT NULL DEFAULT TRUE,
    enabled         BOOLEAN     NOT NULL DEFAULT TRUE,
    sort_order      INTEGER     NOT NULL DEFAULT 0,
    archived_at     TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX products_menu_id_idx ON products (menu_id, sort_order);
CREATE INDEX products_category_id_idx ON products (category_id);

CREATE TABLE product_photos (
    product_id   UUID        PRIMARY KEY REFERENCES products (id) ON DELETE CASCADE,
    content_type TEXT        NOT NULL,
    data         BYTEA       NOT NULL,
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE modifier_groups (
    id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id  UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    name_pt        TEXT        NOT NULL CHECK (length(btrim(name_pt)) > 0),
    name_en        TEXT        NOT NULL DEFAULT '',
    required       BOOLEAN     NOT NULL DEFAULT FALSE,
    min_selections INTEGER     NOT NULL DEFAULT 0 CHECK (min_selections >= 0),
    max_selections INTEGER     NOT NULL DEFAULT 1 CHECK (max_selections >= 1),
    sort_order     INTEGER     NOT NULL DEFAULT 0,
    archived_at    TIMESTAMPTZ,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (min_selections <= max_selections)
);

CREATE INDEX modifier_groups_restaurant_id_idx ON modifier_groups (restaurant_id, sort_order);

CREATE TABLE modifier_options (
    id                       UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id                 UUID        NOT NULL REFERENCES modifier_groups (id) ON DELETE CASCADE,
    name_pt                  TEXT        NOT NULL CHECK (length(btrim(name_pt)) > 0),
    name_en                  TEXT        NOT NULL DEFAULT '',
    price_adjustment_cents   BIGINT      NOT NULL DEFAULT 0,
    sort_order               INTEGER     NOT NULL DEFAULT 0,
    archived_at              TIMESTAMPTZ,
    created_at               TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX modifier_options_group_id_idx ON modifier_options (group_id, sort_order);

CREATE TABLE product_modifier_groups (
    product_id UUID    NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    group_id   UUID    NOT NULL REFERENCES modifier_groups (id) ON DELETE CASCADE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (product_id, group_id)
);

CREATE TABLE dining_zones (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    name          TEXT        NOT NULL CHECK (length(btrim(name)) > 0),
    sort_order    INTEGER     NOT NULL DEFAULT 0,
    archived_at   TIMESTAMPTZ,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX dining_zones_restaurant_id_idx ON dining_zones (restaurant_id, sort_order);

CREATE TABLE dining_tables (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    zone_id       UUID        NOT NULL REFERENCES dining_zones (id) ON DELETE CASCADE,
    label         TEXT        NOT NULL CHECK (length(btrim(label)) > 0),
    capacity      INTEGER     NOT NULL CHECK (capacity > 0),
    position_x    INTEGER     NOT NULL DEFAULT 0,
    position_y    INTEGER     NOT NULL DEFAULT 0,
    width         INTEGER     NOT NULL DEFAULT 140 CHECK (width > 0),
    height        INTEGER     NOT NULL DEFAULT 90 CHECK (height > 0),
    disabled      BOOLEAN     NOT NULL DEFAULT FALSE,
    qr_token      UUID        NOT NULL UNIQUE DEFAULT gen_random_uuid(),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX dining_tables_restaurant_id_idx ON dining_tables (restaurant_id);
CREATE INDEX dining_tables_zone_id_idx ON dining_tables (zone_id);

-- +goose Down
DROP TABLE dining_tables;
DROP TABLE dining_zones;
DROP TABLE product_modifier_groups;
DROP TABLE modifier_options;
DROP TABLE modifier_groups;
DROP TABLE product_photos;
DROP TABLE products;
DROP TABLE menu_categories;
DROP TABLE menus;
