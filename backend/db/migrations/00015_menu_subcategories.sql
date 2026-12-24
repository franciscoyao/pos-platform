-- +goose Up
ALTER TABLE menu_categories
    ADD COLUMN parent_id UUID REFERENCES menu_categories (id) ON DELETE SET NULL;

CREATE INDEX menu_categories_parent_idx
    ON menu_categories (menu_id, parent_id, sort_order);

-- +goose Down
DROP INDEX IF EXISTS menu_categories_parent_idx;

ALTER TABLE menu_categories
    DROP COLUMN IF EXISTS parent_id;
