-- +goose Up
DROP INDEX IF EXISTS menu_versions_menu_idx;
DROP TABLE IF EXISTS menu_versions;

ALTER TABLE menus
    DROP COLUMN IF EXISTS published_version,
    DROP COLUMN IF EXISTS published_at,
    DROP COLUMN IF EXISTS status;

-- +goose Down
ALTER TABLE menus
    ADD COLUMN status TEXT NOT NULL DEFAULT 'published'
        CHECK (status IN ('draft', 'published', 'archived')),
    ADD COLUMN published_at TIMESTAMPTZ,
    ADD COLUMN published_version INTEGER NOT NULL DEFAULT 0;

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
