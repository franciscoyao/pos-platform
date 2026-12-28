-- +goose Up
ALTER TABLE printers
    DROP CONSTRAINT IF EXISTS printers_ip_address_check,
    ADD COLUMN connection_type TEXT NOT NULL DEFAULT 'lan'
        CHECK (connection_type IN ('lan', 'wifi', 'bluetooth', 'usb')),
    ADD COLUMN device_address TEXT NOT NULL DEFAULT '',
    ADD COLUMN device_name TEXT NOT NULL DEFAULT '';

ALTER TABLE printers
    ADD CONSTRAINT printers_connection_target_check CHECK (
        (connection_type IN ('lan', 'wifi') AND length(btrim(ip_address)) > 0)
        OR (connection_type = 'bluetooth' AND length(btrim(device_address)) > 0)
        OR (connection_type = 'usb' AND length(btrim(device_name)) > 0)
    );

-- +goose Down
ALTER TABLE printers
    DROP CONSTRAINT IF EXISTS printers_connection_target_check,
    DROP COLUMN IF EXISTS device_name,
    DROP COLUMN IF EXISTS device_address,
    DROP COLUMN IF EXISTS connection_type;

UPDATE printers SET ip_address = '127.0.0.1' WHERE length(btrim(ip_address)) = 0;

ALTER TABLE printers
    ADD CONSTRAINT printers_ip_address_check CHECK (length(btrim(ip_address)) > 0);
