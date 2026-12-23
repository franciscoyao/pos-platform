-- +goose Up
CREATE TABLE cash_shifts (
    id                     UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id          UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    status                 TEXT        NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    opened_by              UUID        REFERENCES users (id) ON DELETE SET NULL,
    opened_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    opening_float_cents    BIGINT      NOT NULL DEFAULT 0 CHECK (opening_float_cents >= 0),
    counted_closing_cents  BIGINT      CHECK (counted_closing_cents >= 0),
    expected_closing_cents BIGINT,
    difference_cents       BIGINT,
    closed_by              UUID        REFERENCES users (id) ON DELETE SET NULL,
    closed_at              TIMESTAMPTZ,
    notes                  TEXT        NOT NULL DEFAULT ''
);

CREATE UNIQUE INDEX cash_shifts_open_idx ON cash_shifts (restaurant_id) WHERE status = 'open';

CREATE TABLE bills (
    id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id  UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    session_id     UUID        REFERENCES table_sessions (id) ON DELETE SET NULL,
    order_id       UUID        REFERENCES orders (id) ON DELETE SET NULL,
    type           TEXT        NOT NULL CHECK (type IN ('dine_in', 'takeaway')),
    status         TEXT        NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'paid', 'closed', 'cancelled')),
    subtotal_cents BIGINT      NOT NULL DEFAULT 0,
    discount_cents BIGINT      NOT NULL DEFAULT 0,
    vat_cents      BIGINT      NOT NULL DEFAULT 0,
    total_cents    BIGINT      NOT NULL DEFAULT 0,
    paid_cents     BIGINT      NOT NULL DEFAULT 0,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    closed_at      TIMESTAMPTZ
);

CREATE UNIQUE INDEX bills_open_session_idx ON bills (session_id) WHERE status = 'open' AND session_id IS NOT NULL;
CREATE UNIQUE INDEX bills_open_order_idx ON bills (order_id) WHERE status = 'open' AND order_id IS NOT NULL;
CREATE INDEX bills_restaurant_status_idx ON bills (restaurant_id, status);

CREATE TABLE bill_items (
    id                   UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    bill_id              UUID        NOT NULL REFERENCES bills (id) ON DELETE CASCADE,
    order_id             UUID,
    order_item_id        UUID        REFERENCES order_items (id) ON DELETE SET NULL,
    product_id           UUID,
    name_pt              TEXT        NOT NULL,
    name_en              TEXT        NOT NULL DEFAULT '',
    quantity             INTEGER     NOT NULL CHECK (quantity > 0),
    unit_price_cents     BIGINT      NOT NULL,
    line_total_cents     BIGINT      NOT NULL,
    vat_rate_bps         INTEGER     NOT NULL,
    vat_cents            BIGINT      NOT NULL DEFAULT 0,
    station              TEXT        NOT NULL DEFAULT 'kitchen',
    course               TEXT        NOT NULL DEFAULT '',
    modifiers_text       TEXT        NOT NULL DEFAULT '',
    created_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX bill_items_bill_id_idx ON bill_items (bill_id);
CREATE INDEX bill_items_order_item_id_idx ON bill_items (order_item_id);

CREATE TABLE bill_discounts (
    id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    bill_id      UUID        NOT NULL REFERENCES bills (id) ON DELETE CASCADE,
    amount_cents BIGINT      NOT NULL CHECK (amount_cents > 0),
    reason       TEXT        NOT NULL CHECK (length(btrim(reason)) > 0),
    created_by   UUID        REFERENCES users (id) ON DELETE SET NULL,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE payments (
    id               UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    bill_id          UUID        NOT NULL REFERENCES bills (id) ON DELETE CASCADE,
    restaurant_id    UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    shift_id         UUID        REFERENCES cash_shifts (id) ON DELETE SET NULL,
    method           TEXT        NOT NULL CHECK (method IN ('cash', 'card', 'mb_way')),
    amount_cents     BIGINT      NOT NULL CHECK (amount_cents > 0),
    tendered_cents   BIGINT,
    change_cents     BIGINT      NOT NULL DEFAULT 0 CHECK (change_cents >= 0),
    reference        TEXT        NOT NULL DEFAULT '',
    idempotency_key  TEXT        NOT NULL UNIQUE,
    refunded_cents   BIGINT      NOT NULL DEFAULT 0 CHECK (refunded_cents >= 0),
    created_by       UUID        REFERENCES users (id) ON DELETE SET NULL,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX payments_bill_id_idx ON payments (bill_id);
CREATE INDEX payments_restaurant_id_idx ON payments (restaurant_id, created_at);
CREATE INDEX payments_shift_id_idx ON payments (shift_id);

CREATE TABLE payment_allocations (
    payment_id   UUID   NOT NULL REFERENCES payments (id) ON DELETE CASCADE,
    bill_item_id UUID   NOT NULL REFERENCES bill_items (id) ON DELETE CASCADE,
    amount_cents BIGINT NOT NULL CHECK (amount_cents > 0),
    PRIMARY KEY (payment_id, bill_item_id)
);

CREATE TABLE refunds (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    payment_id      UUID        NOT NULL REFERENCES payments (id) ON DELETE RESTRICT,
    bill_id         UUID        NOT NULL REFERENCES bills (id) ON DELETE RESTRICT,
    restaurant_id   UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    shift_id        UUID        REFERENCES cash_shifts (id) ON DELETE SET NULL,
    amount_cents    BIGINT      NOT NULL CHECK (amount_cents > 0),
    reason          TEXT        NOT NULL CHECK (length(btrim(reason)) > 0),
    authorized_by   TEXT        NOT NULL CHECK (length(btrim(authorized_by)) > 0),
    idempotency_key TEXT        NOT NULL UNIQUE,
    created_by      UUID        REFERENCES users (id) ON DELETE SET NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX refunds_payment_id_idx ON refunds (payment_id);

CREATE TABLE cash_movements (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    shift_id      UUID        NOT NULL REFERENCES cash_shifts (id) ON DELETE CASCADE,
    movement_type TEXT        NOT NULL CHECK (movement_type IN ('pay_in', 'pay_out')),
    amount_cents  BIGINT      NOT NULL CHECK (amount_cents > 0),
    reason        TEXT        NOT NULL DEFAULT '',
    created_by    UUID        REFERENCES users (id) ON DELETE SET NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX cash_movements_shift_id_idx ON cash_movements (shift_id);

-- +goose Down
DROP TABLE cash_movements;
DROP TABLE refunds;
DROP TABLE payment_allocations;
DROP TABLE payments;
DROP TABLE bill_discounts;
DROP TABLE bill_items;
DROP TABLE bills;
DROP TABLE cash_shifts;
