-- +goose Up
CREATE TABLE station_settings (
    restaurant_id UUID NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    station TEXT NOT NULL CHECK (station IN ('kitchen', 'bar', 'cashier')),
    auto_receive BOOLEAN NOT NULL DEFAULT TRUE,
    auto_print BOOLEAN NOT NULL DEFAULT TRUE,
    notification_sound TEXT NOT NULL DEFAULT 'alert'
        CHECK (notification_sound IN ('alert', 'chime', 'none')),
    warning_minutes INTEGER NOT NULL DEFAULT 10 CHECK (warning_minutes BETWEEN 1 AND 240),
    critical_minutes INTEGER NOT NULL DEFAULT 20 CHECK (critical_minutes BETWEEN 5 AND 480),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (restaurant_id, station),
    CHECK (critical_minutes >= warning_minutes)
);

ALTER TABLE products
    ADD COLUMN prep_minutes INTEGER NOT NULL DEFAULT 0
        CHECK (prep_minutes BETWEEN 0 AND 240);

ALTER TABLE order_items
    ADD COLUMN prep_minutes INTEGER NOT NULL DEFAULT 0
        CHECK (prep_minutes BETWEEN 0 AND 240);

-- +goose Down
ALTER TABLE order_items DROP COLUMN IF EXISTS prep_minutes;
ALTER TABLE products DROP COLUMN IF EXISTS prep_minutes;
DROP TABLE IF EXISTS station_settings;
