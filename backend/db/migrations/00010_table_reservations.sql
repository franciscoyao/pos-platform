-- +goose Up
ALTER TABLE restaurants
    ADD COLUMN reservation_duration_minutes INTEGER NOT NULL DEFAULT 90 CHECK (reservation_duration_minutes BETWEEN 15 AND 600),
    ADD COLUMN reservation_buffer_minutes INTEGER NOT NULL DEFAULT 15 CHECK (reservation_buffer_minutes BETWEEN 0 AND 180),
    ADD COLUMN reservation_slot_minutes INTEGER NOT NULL DEFAULT 30 CHECK (reservation_slot_minutes BETWEEN 5 AND 180),
    ADD COLUMN reservation_max_ahead_days INTEGER NOT NULL DEFAULT 30 CHECK (reservation_max_ahead_days BETWEEN 1 AND 365),
    ADD COLUMN reservation_min_party_size INTEGER NOT NULL DEFAULT 1 CHECK (reservation_min_party_size > 0),
    ADD COLUMN reservation_max_party_size INTEGER NOT NULL DEFAULT 20 CHECK (reservation_max_party_size > 0),
    ADD COLUMN reservations_require_approval BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE reservations
    DROP CONSTRAINT reservations_status_check;
ALTER TABLE reservations
    ADD CONSTRAINT reservations_status_check
        CHECK (status IN ('pending', 'confirmed', 'seated', 'completed', 'cancelled', 'no_show'));

ALTER TABLE reservations
    ADD COLUMN reference TEXT,
    ADD COLUMN cancel_token UUID NOT NULL DEFAULT gen_random_uuid(),
    ADD COLUMN email TEXT NOT NULL DEFAULT '',
    ADD COLUMN table_id UUID REFERENCES dining_tables (id) ON DELETE SET NULL,
    ADD COLUMN session_id UUID REFERENCES table_sessions (id) ON DELETE SET NULL,
    ADD COLUMN duration_minutes INTEGER NOT NULL DEFAULT 90 CHECK (duration_minutes > 0),
    ADD COLUMN buffer_minutes INTEGER NOT NULL DEFAULT 15 CHECK (buffer_minutes >= 0),
    ADD COLUMN seated_at TIMESTAMPTZ,
    ADD COLUMN cancelled_at TIMESTAMPTZ,
    ADD COLUMN cancellation_reason TEXT NOT NULL DEFAULT '',
    ADD COLUMN updated_at TIMESTAMPTZ NOT NULL DEFAULT now();

UPDATE reservations
SET reference = 'RSV-' || upper(substr(replace(id::text, '-', ''), 1, 10))
WHERE reference IS NULL;

ALTER TABLE reservations
    ALTER COLUMN reference SET NOT NULL;

CREATE UNIQUE INDEX reservations_restaurant_reference_idx ON reservations (restaurant_id, reference);
CREATE UNIQUE INDEX reservations_cancel_token_idx ON reservations (cancel_token);
CREATE INDEX reservations_restaurant_status_starts_idx ON reservations (restaurant_id, status, starts_at);

CREATE TABLE reservation_tables (
    reservation_id UUID NOT NULL REFERENCES reservations (id) ON DELETE CASCADE,
    table_id       UUID NOT NULL REFERENCES dining_tables (id) ON DELETE CASCADE,
    PRIMARY KEY (reservation_id, table_id)
);

CREATE INDEX reservation_tables_table_id_idx ON reservation_tables (table_id);

CREATE TABLE reservation_blocks (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    table_id      UUID        REFERENCES dining_tables (id) ON DELETE CASCADE,
    starts_at     TIMESTAMPTZ NOT NULL,
    ends_at       TIMESTAMPTZ NOT NULL,
    reason        TEXT        NOT NULL DEFAULT '',
    created_by    UUID        REFERENCES users (id) ON DELETE SET NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (ends_at > starts_at)
);

CREATE INDEX reservation_blocks_restaurant_range_idx ON reservation_blocks (restaurant_id, starts_at, ends_at);

-- +goose Down
DROP TABLE reservation_blocks;
DROP INDEX reservation_tables_table_id_idx;
DROP TABLE reservation_tables;
DROP INDEX reservations_restaurant_status_starts_idx;
DROP INDEX reservations_cancel_token_idx;
DROP INDEX reservations_restaurant_reference_idx;
ALTER TABLE reservations
    DROP COLUMN updated_at,
    DROP COLUMN cancellation_reason,
    DROP COLUMN cancelled_at,
    DROP COLUMN seated_at,
    DROP COLUMN buffer_minutes,
    DROP COLUMN duration_minutes,
    DROP COLUMN session_id,
    DROP COLUMN table_id,
    DROP COLUMN email,
    DROP COLUMN cancel_token,
    DROP COLUMN reference;
ALTER TABLE reservations
    DROP CONSTRAINT reservations_status_check;
ALTER TABLE reservations
    ADD CONSTRAINT reservations_status_check
        CHECK (status IN ('confirmed', 'cancelled', 'seated', 'completed'));
ALTER TABLE restaurants
    DROP COLUMN reservations_require_approval,
    DROP COLUMN reservation_max_party_size,
    DROP COLUMN reservation_min_party_size,
    DROP COLUMN reservation_max_ahead_days,
    DROP COLUMN reservation_slot_minutes,
    DROP COLUMN reservation_buffer_minutes,
    DROP COLUMN reservation_duration_minutes;
