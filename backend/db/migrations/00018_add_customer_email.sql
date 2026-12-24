-- +goose Up
ALTER TABLE orders ADD COLUMN customer_email TEXT NOT NULL DEFAULT '';

-- +goose Down
ALTER TABLE orders DROP COLUMN customer_email;
