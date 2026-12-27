-- +goose Up
ALTER TABLE station_settings
    ADD COLUMN auto_accept BOOLEAN NOT NULL DEFAULT FALSE;

-- +goose Down
ALTER TABLE station_settings DROP COLUMN IF EXISTS auto_accept;
