-- +goose Up
ALTER TABLE restaurants
    ADD COLUMN address            TEXT        NOT NULL DEFAULT '',
    ADD COLUMN phone              TEXT        NOT NULL DEFAULT '',
    ADD COLUMN email              TEXT        NOT NULL DEFAULT '',
    ADD COLUMN currency           TEXT        NOT NULL DEFAULT 'EUR',
    ADD COLUMN timezone           TEXT        NOT NULL DEFAULT 'Europe/Lisbon',
    ADD COLUMN takeaway_enabled   BOOLEAN     NOT NULL DEFAULT FALSE,
    ADD COLUMN reservations_enabled BOOLEAN   NOT NULL DEFAULT FALSE,
    ADD COLUMN qr_ordering_enabled BOOLEAN    NOT NULL DEFAULT FALSE,
    ADD COLUMN archived_at        TIMESTAMPTZ;

CREATE TABLE restaurant_opening_hours (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    day_of_week   SMALLINT    NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),
    service       TEXT        NOT NULL CHECK (service IN ('lunch', 'dinner')),
    opens_at      TIME        NOT NULL,
    closes_at     TIME        NOT NULL,
    closed        BOOLEAN     NOT NULL DEFAULT FALSE,
    UNIQUE (restaurant_id, day_of_week, service)
);

CREATE TABLE restaurant_closures (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    closure_date  DATE        NOT NULL,
    reason        TEXT        NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (restaurant_id, closure_date)
);

CREATE TABLE users (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID        NOT NULL REFERENCES organizations (id) ON DELETE CASCADE,
    name            TEXT        NOT NULL CHECK (length(btrim(name)) > 0),
    email           TEXT        NOT NULL CHECK (length(btrim(email)) > 0),
    pin_hash        TEXT        NOT NULL,
    is_owner        BOOLEAN     NOT NULL DEFAULT FALSE,
    active          BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX users_email_lower_idx ON users (lower(email));
CREATE INDEX users_organization_id_idx ON users (organization_id);

CREATE TABLE sessions (
    token_hash TEXT        PRIMARY KEY,
    user_id    UUID        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    expires_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX sessions_user_id_idx ON sessions (user_id);

CREATE TABLE restaurant_memberships (
    user_id       UUID        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    role          TEXT        NOT NULL CHECK (role IN ('owner', 'manager', 'waiter', 'cashier', 'kitchen', 'bar')),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, restaurant_id)
);

CREATE INDEX restaurant_memberships_restaurant_id_idx ON restaurant_memberships (restaurant_id);

CREATE TABLE reservations (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    customer_name TEXT        NOT NULL,
    phone         TEXT        NOT NULL DEFAULT '',
    party_size    INTEGER     NOT NULL CHECK (party_size > 0),
    starts_at     TIMESTAMPTZ NOT NULL,
    status        TEXT        NOT NULL DEFAULT 'confirmed' CHECK (status IN ('confirmed', 'cancelled', 'seated', 'completed')),
    notes         TEXT        NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX reservations_restaurant_starts_idx ON reservations (restaurant_id, starts_at);

-- +goose Down
DROP TABLE reservations;
DROP TABLE restaurant_memberships;
DROP TABLE sessions;
DROP TABLE users;
DROP TABLE restaurant_closures;
DROP TABLE restaurant_opening_hours;
ALTER TABLE restaurants
    DROP COLUMN archived_at,
    DROP COLUMN qr_ordering_enabled,
    DROP COLUMN reservations_enabled,
    DROP COLUMN takeaway_enabled,
    DROP COLUMN timezone,
    DROP COLUMN currency,
    DROP COLUMN email,
    DROP COLUMN phone,
    DROP COLUMN address;
