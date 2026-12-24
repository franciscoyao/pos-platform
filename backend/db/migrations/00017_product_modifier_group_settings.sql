-- +goose Up
ALTER TABLE product_modifier_groups
    ADD COLUMN required BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN min_selections INTEGER NOT NULL DEFAULT 0 CHECK (min_selections >= 0),
    ADD COLUMN max_selections INTEGER NOT NULL DEFAULT 1 CHECK (max_selections >= 1),
    ADD CONSTRAINT product_modifier_groups_selection_check CHECK (min_selections <= max_selections);

UPDATE product_modifier_groups pmg
SET required = g.required,
    min_selections = g.min_selections,
    max_selections = g.max_selections
FROM modifier_groups g
WHERE g.id = pmg.group_id;

-- +goose Down
ALTER TABLE product_modifier_groups
    DROP CONSTRAINT IF EXISTS product_modifier_groups_selection_check,
    DROP COLUMN IF EXISTS max_selections,
    DROP COLUMN IF EXISTS min_selections,
    DROP COLUMN IF EXISTS required;
