-- +goose Up
CREATE TABLE table_sessions (
    id                     UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id          UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    table_id               UUID        NOT NULL REFERENCES dining_tables (id) ON DELETE RESTRICT,
    status                 TEXT        NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'bill_requested', 'closed', 'merged')),
    guest_count            INTEGER     NOT NULL DEFAULT 1 CHECK (guest_count > 0),
    opened_by              UUID        REFERENCES users (id) ON DELETE SET NULL,
    opened_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    closed_at              TIMESTAMPTZ,
    merged_into_session_id UUID        REFERENCES table_sessions (id) ON DELETE SET NULL,
    updated_at             TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX table_sessions_active_table_idx
    ON table_sessions (table_id) WHERE status IN ('open', 'bill_requested');
CREATE INDEX table_sessions_restaurant_id_idx ON table_sessions (restaurant_id, status);

CREATE TABLE orders (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    session_id    UUID        REFERENCES table_sessions (id) ON DELETE SET NULL,
    table_id      UUID        REFERENCES dining_tables (id) ON DELETE SET NULL,
    type          TEXT        NOT NULL CHECK (type IN ('dine_in', 'takeaway')),
    round_number  INTEGER     NOT NULL DEFAULT 1 CHECK (round_number > 0),
    submission_id UUID        NOT NULL UNIQUE,
    created_by    UUID        REFERENCES users (id) ON DELETE SET NULL,
    pickup_number INTEGER,
    notes         TEXT        NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX orders_restaurant_id_idx ON orders (restaurant_id, created_at);
CREATE INDEX orders_session_id_idx ON orders (session_id);

CREATE TABLE order_items (
    id               UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id         UUID        NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
    product_id       UUID        REFERENCES products (id) ON DELETE SET NULL,
    product_name_pt  TEXT        NOT NULL,
    product_name_en  TEXT        NOT NULL DEFAULT '',
    unit_price_cents BIGINT      NOT NULL CHECK (unit_price_cents >= 0),
    vat_rate_bps     INTEGER     NOT NULL CHECK (vat_rate_bps BETWEEN 0 AND 10000),
    quantity         INTEGER     NOT NULL CHECK (quantity > 0),
    course           TEXT        NOT NULL CHECK (course IN ('starter', 'main', 'dessert', 'drink')),
    station          TEXT        NOT NULL CHECK (station IN ('kitchen', 'bar')),
    allergens        TEXT[]      NOT NULL DEFAULT '{}',
    dietary          TEXT[]      NOT NULL DEFAULT '{}',
    notes            TEXT        NOT NULL DEFAULT '',
    status           TEXT        NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'preparing', 'ready', 'cancelled')),
    line_total_cents BIGINT      NOT NULL CHECK (line_total_cents >= 0),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX order_items_order_id_idx ON order_items (order_id);
CREATE INDEX order_items_product_id_idx ON order_items (product_id);

CREATE TABLE order_item_modifiers (
    id                     UUID    PRIMARY KEY DEFAULT gen_random_uuid(),
    order_item_id          UUID    NOT NULL REFERENCES order_items (id) ON DELETE CASCADE,
    modifier_option_id     UUID    REFERENCES modifier_options (id) ON DELETE SET NULL,
    group_name_pt          TEXT    NOT NULL DEFAULT '',
    group_name_en          TEXT    NOT NULL DEFAULT '',
    option_name_pt         TEXT    NOT NULL,
    option_name_en         TEXT    NOT NULL DEFAULT '',
    price_adjustment_cents BIGINT  NOT NULL DEFAULT 0
);

CREATE INDEX order_item_modifiers_item_id_idx ON order_item_modifiers (order_item_id);

CREATE TABLE kds_tickets (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id   UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    order_id        UUID        NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
    station         TEXT        NOT NULL CHECK (station IN ('kitchen', 'bar')),
    status          TEXT        NOT NULL DEFAULT 'incoming'
                    CHECK (status IN ('incoming', 'acknowledged', 'preparing', 'ready', 'completed', 'cancelled')),
    acknowledged_at TIMESTAMPTZ,
    started_at      TIMESTAMPTZ,
    ready_at        TIMESTAMPTZ,
    completed_at    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (order_id, station)
);

CREATE INDEX kds_tickets_restaurant_idx ON kds_tickets (restaurant_id, station, status);

CREATE TABLE order_events (
    id            BIGSERIAL   PRIMARY KEY,
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    type          TEXT        NOT NULL,
    order_id      UUID,
    session_id    UUID,
    payload       JSONB       NOT NULL DEFAULT '{}'::jsonb,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX order_events_restaurant_id_idx ON order_events (restaurant_id, id);

-- +goose Down
DROP TABLE order_events;
DROP TABLE kds_tickets;
DROP TABLE order_item_modifiers;
DROP TABLE order_items;
DROP TABLE orders;
DROP TABLE table_sessions;
