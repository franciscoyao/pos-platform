-- +goose Up
CREATE TABLE printers (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    name          TEXT        NOT NULL CHECK (length(btrim(name)) > 0),
    ip_address    TEXT        NOT NULL CHECK (length(btrim(ip_address)) > 0),
    port          INTEGER     NOT NULL DEFAULT 9100 CHECK (port > 0 AND port <= 65535),
    station       TEXT        NOT NULL CHECK (station IN ('kitchen', 'bar', 'cashier')),
    paper_width_mm INTEGER    NOT NULL DEFAULT 80 CHECK (paper_width_mm IN (58, 80)),
    enabled       BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX printers_restaurant_id_idx ON printers (restaurant_id);

CREATE TABLE print_jobs (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id   UUID        NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    printer_id      UUID        REFERENCES printers (id) ON DELETE SET NULL,
    station         TEXT        NOT NULL,
    job_type        TEXT        NOT NULL CHECK (job_type IN ('kitchen_ticket', 'bar_ticket', 'receipt', 'takeaway_ticket', 'test')),
    reference_id    UUID,
    reference_label TEXT        NOT NULL DEFAULT '',
    content_text    TEXT        NOT NULL,
    payload         BYTEA       NOT NULL,
    status          TEXT        NOT NULL DEFAULT 'pending'
                    CHECK (status IN ('pending', 'processing', 'printed', 'failed', 'needs_review')),
    attempts        INTEGER     NOT NULL DEFAULT 0,
    last_error      TEXT        NOT NULL DEFAULT '',
    lease_expires_at TIMESTAMPTZ,
    printed_at      TIMESTAMPTZ,
    idempotency_key TEXT        NOT NULL UNIQUE,
    created_by      UUID        REFERENCES users (id) ON DELETE SET NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX print_jobs_restaurant_status_idx ON print_jobs (restaurant_id, status, created_at);

-- +goose Down
DROP TABLE print_jobs;
DROP TABLE printers;
