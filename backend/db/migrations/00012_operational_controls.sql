-- +goose Up
ALTER TABLE restaurants
    ADD COLUMN estimated_prep_minutes INTEGER NOT NULL DEFAULT 20
        CHECK (estimated_prep_minutes >= 0);

ALTER TABLE restaurant_opening_periods
    ADD COLUMN service TEXT NOT NULL DEFAULT 'all'
        CHECK (service IN ('all', 'dine_in', 'takeaway', 'reservation'));

ALTER TABLE restaurant_date_overrides
    ADD COLUMN service TEXT NOT NULL DEFAULT 'all'
        CHECK (service IN ('all', 'dine_in', 'takeaway', 'reservation'));

CREATE INDEX restaurant_opening_periods_restaurant_service_idx
    ON restaurant_opening_periods (restaurant_id, service, day_of_week, opens_at);

CREATE INDEX restaurant_date_overrides_restaurant_service_idx
    ON restaurant_date_overrides (restaurant_id, service, override_date);

ALTER TABLE menus
    ADD COLUMN active BOOLEAN NOT NULL DEFAULT TRUE,
    ADD COLUMN available_from DATE,
    ADD COLUMN available_until DATE,
    ADD COLUMN available_days SMALLINT[] NOT NULL DEFAULT '{}';

ALTER TABLE products
    ADD COLUMN available_from DATE,
    ADD COLUMN available_until DATE,
    ADD COLUMN available_days SMALLINT[] NOT NULL DEFAULT '{}',
    ADD COLUMN available_start_time TIME,
    ADD COLUMN available_end_time TIME,
    ADD COLUMN daily_special BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN shared_key UUID;

CREATE INDEX products_shared_key_idx ON products (shared_key) WHERE shared_key IS NOT NULL;

ALTER TABLE kds_tickets
    ADD COLUMN held BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN held_at TIMESTAMPTZ;

ALTER TABLE order_items
    ADD COLUMN held BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN held_at TIMESTAMPTZ,
    ADD COLUMN started_at TIMESTAMPTZ,
    ADD COLUMN ready_at TIMESTAMPTZ;

ALTER TABLE orders DROP CONSTRAINT orders_status_check;
ALTER TABLE orders ADD CONSTRAINT orders_status_check
    CHECK (status IN ('received', 'accepted', 'preparing', 'ready', 'collected', 'rejected', 'cancelled', 'no_show'));

-- +goose Down
ALTER TABLE orders DROP CONSTRAINT orders_status_check;
ALTER TABLE orders ADD CONSTRAINT orders_status_check
    CHECK (status IN ('received', 'accepted', 'preparing', 'ready', 'collected', 'rejected', 'cancelled'));

ALTER TABLE order_items
    DROP COLUMN IF EXISTS ready_at,
    DROP COLUMN IF EXISTS started_at,
    DROP COLUMN IF EXISTS held_at,
    DROP COLUMN IF EXISTS held;

ALTER TABLE kds_tickets
    DROP COLUMN IF EXISTS held_at,
    DROP COLUMN IF EXISTS held;

DROP INDEX IF EXISTS products_shared_key_idx;

ALTER TABLE products
    DROP COLUMN IF EXISTS shared_key,
    DROP COLUMN IF EXISTS daily_special,
    DROP COLUMN IF EXISTS available_end_time,
    DROP COLUMN IF EXISTS available_start_time,
    DROP COLUMN IF EXISTS available_days,
    DROP COLUMN IF EXISTS available_until,
    DROP COLUMN IF EXISTS available_from;

ALTER TABLE menus
    DROP COLUMN IF EXISTS available_days,
    DROP COLUMN IF EXISTS available_until,
    DROP COLUMN IF EXISTS available_from,
    DROP COLUMN IF EXISTS active;

DROP INDEX IF EXISTS restaurant_date_overrides_restaurant_service_idx;
DROP INDEX IF EXISTS restaurant_opening_periods_restaurant_service_idx;

ALTER TABLE restaurant_date_overrides
    DROP COLUMN IF EXISTS service;

ALTER TABLE restaurant_opening_periods
    DROP COLUMN IF EXISTS service;

ALTER TABLE restaurants
    DROP COLUMN IF EXISTS estimated_prep_minutes;
