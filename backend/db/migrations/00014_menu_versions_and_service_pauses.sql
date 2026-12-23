-- +goose Up
ALTER TABLE menus
    ADD COLUMN status TEXT NOT NULL DEFAULT 'published'
        CHECK (status IN ('draft', 'published', 'archived')),
    ADD COLUMN published_at TIMESTAMPTZ,
    ADD COLUMN published_version INTEGER NOT NULL DEFAULT 0;

UPDATE menus
SET status = 'published',
    published_at = updated_at,
    published_version = 1;

CREATE TABLE menu_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    menu_id UUID NOT NULL REFERENCES menus (id) ON DELETE CASCADE,
    version INTEGER NOT NULL CHECK (version > 0),
    note TEXT NOT NULL DEFAULT '',
    snapshot JSONB NOT NULL,
    created_by UUID REFERENCES users (id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (menu_id, version)
);

CREATE INDEX menu_versions_menu_idx ON menu_versions (menu_id, version DESC);

CREATE TABLE restaurant_service_pauses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    service TEXT NOT NULL CHECK (service IN ('all', 'dine_in', 'takeaway', 'reservation')),
    reason_pt TEXT NOT NULL DEFAULT '',
    reason_en TEXT NOT NULL DEFAULT '',
    starts_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    ends_at TIMESTAMPTZ NOT NULL,
    ended_at TIMESTAMPTZ,
    created_by UUID REFERENCES users (id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (ends_at > starts_at)
);

CREATE INDEX restaurant_service_pauses_restaurant_idx
    ON restaurant_service_pauses (restaurant_id, service, starts_at, ends_at);

-- +goose Down
DROP INDEX IF EXISTS restaurant_service_pauses_restaurant_idx;
DROP TABLE IF EXISTS restaurant_service_pauses;

DROP INDEX IF EXISTS menu_versions_menu_idx;
DROP TABLE IF EXISTS menu_versions;

ALTER TABLE menus
    DROP COLUMN IF EXISTS published_version,
    DROP COLUMN IF EXISTS published_at,
    DROP COLUMN IF EXISTS status;
