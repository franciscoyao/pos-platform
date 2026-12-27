-- +goose Up
ALTER TABLE orders
    ADD COLUMN merged_from_session_id UUID REFERENCES table_sessions (id) ON DELETE SET NULL;

CREATE INDEX orders_merged_from_session_id_idx ON orders (merged_from_session_id);

-- +goose Down
DROP INDEX IF EXISTS orders_merged_from_session_id_idx;
ALTER TABLE orders DROP COLUMN IF EXISTS merged_from_session_id;
