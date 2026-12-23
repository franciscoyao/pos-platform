-- +goose Up
ALTER TABLE restaurants
    ADD COLUMN logo_url TEXT NOT NULL DEFAULT '',
    ADD COLUMN pickup_lead_minutes INTEGER NOT NULL DEFAULT 15 CHECK (pickup_lead_minutes >= 0),
    ADD COLUMN pickup_slot_minutes INTEGER NOT NULL DEFAULT 15 CHECK (pickup_slot_minutes > 0),
    ADD COLUMN pickup_max_orders_per_slot INTEGER NOT NULL DEFAULT 5 CHECK (pickup_max_orders_per_slot > 0),
    ADD COLUMN pickup_max_ahead_days INTEGER NOT NULL DEFAULT 7 CHECK (pickup_max_ahead_days > 0),
    ADD COLUMN customer_orders_require_approval BOOLEAN NOT NULL DEFAULT TRUE,
    ADD COLUMN qr_orders_require_approval BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE orders
    ADD COLUMN channel TEXT NOT NULL DEFAULT 'staff' CHECK (channel IN ('staff', 'customer_web', 'qr')),
    ADD COLUMN customer_name TEXT NOT NULL DEFAULT '',
    ADD COLUMN customer_phone TEXT NOT NULL DEFAULT '',
    ADD COLUMN pickup_at TIMESTAMPTZ,
    ADD COLUMN public_ref TEXT,
    ADD COLUMN status TEXT NOT NULL DEFAULT 'accepted'
        CHECK (status IN ('received', 'accepted', 'preparing', 'ready', 'collected', 'rejected', 'cancelled')),
    ADD COLUMN rejection_reason TEXT NOT NULL DEFAULT '',
    ADD COLUMN accepted_at TIMESTAMPTZ,
    ADD COLUMN collected_at TIMESTAMPTZ;

UPDATE orders SET accepted_at = created_at WHERE accepted_at IS NULL;

CREATE UNIQUE INDEX orders_public_ref_idx ON orders (public_ref) WHERE public_ref IS NOT NULL;
CREATE INDEX orders_restaurant_status_idx ON orders (restaurant_id, status);
CREATE INDEX orders_restaurant_pickup_idx ON orders (restaurant_id, pickup_at) WHERE pickup_at IS NOT NULL;

-- +goose Down
DROP INDEX orders_restaurant_pickup_idx;
DROP INDEX orders_restaurant_status_idx;
DROP INDEX orders_public_ref_idx;
ALTER TABLE orders
    DROP COLUMN collected_at,
    DROP COLUMN accepted_at,
    DROP COLUMN rejection_reason,
    DROP COLUMN status,
    DROP COLUMN public_ref,
    DROP COLUMN pickup_at,
    DROP COLUMN customer_phone,
    DROP COLUMN customer_name,
    DROP COLUMN channel;
ALTER TABLE restaurants
    DROP COLUMN qr_orders_require_approval,
    DROP COLUMN customer_orders_require_approval,
    DROP COLUMN pickup_max_ahead_days,
    DROP COLUMN pickup_max_orders_per_slot,
    DROP COLUMN pickup_slot_minutes,
    DROP COLUMN pickup_lead_minutes,
    DROP COLUMN logo_url;
