-- +goose Up
ALTER TABLE orders ADD COLUMN customer_nif TEXT NOT NULL DEFAULT '';

-- +goose Down
ALTER TABLE orders DROP COLUMN customer_nif;
