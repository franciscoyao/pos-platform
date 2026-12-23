-- +goose Up
ALTER TABLE restaurants
    ADD COLUMN description_pt TEXT NOT NULL DEFAULT '',
    ADD COLUMN description_en TEXT NOT NULL DEFAULT '',
    ADD COLUMN about_pt TEXT NOT NULL DEFAULT '',
    ADD COLUMN about_en TEXT NOT NULL DEFAULT '',
    ADD COLUMN website_url TEXT NOT NULL DEFAULT '',
    ADD COLUMN map_url TEXT NOT NULL DEFAULT '',
    ADD COLUMN hours_pending BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN hours_note_pt TEXT NOT NULL DEFAULT '',
    ADD COLUMN hours_note_en TEXT NOT NULL DEFAULT '',
    ADD COLUMN website_published BOOLEAN NOT NULL DEFAULT TRUE;

CREATE TABLE restaurant_opening_periods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    day_of_week SMALLINT NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),
    opens_at TIME NOT NULL,
    closes_at TIME NOT NULL,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (opens_at <> closes_at)
);

CREATE INDEX restaurant_opening_periods_restaurant_day_idx
    ON restaurant_opening_periods (restaurant_id, day_of_week, sort_order, opens_at);

INSERT INTO restaurant_opening_periods (restaurant_id, day_of_week, opens_at, closes_at, sort_order)
SELECT restaurant_id,
       day_of_week,
       opens_at,
       closes_at,
       CASE service WHEN 'lunch' THEN 0 ELSE 1 END
FROM restaurant_opening_hours
WHERE closed = FALSE
ORDER BY restaurant_id, day_of_week, service;

CREATE TABLE restaurant_date_overrides (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    override_date DATE NOT NULL,
    closed BOOLEAN NOT NULL DEFAULT FALSE,
    opens_at TIME,
    closes_at TIME,
    reason TEXT NOT NULL DEFAULT '',
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (closed OR (opens_at IS NOT NULL AND closes_at IS NOT NULL AND opens_at <> closes_at))
);

CREATE INDEX restaurant_date_overrides_restaurant_date_idx
    ON restaurant_date_overrides (restaurant_id, override_date, sort_order);

INSERT INTO restaurant_date_overrides (restaurant_id, override_date, closed, reason, sort_order)
SELECT restaurant_id, closure_date, TRUE, reason, 0
FROM restaurant_closures;

CREATE TABLE restaurant_media (
    restaurant_id UUID NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    kind TEXT NOT NULL CHECK (kind IN ('logo', 'cover')),
    content_type TEXT NOT NULL,
    data BYTEA NOT NULL,
    thumb_content_type TEXT NOT NULL DEFAULT '',
    thumb_data BYTEA,
    width INTEGER NOT NULL DEFAULT 0,
    height INTEGER NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (restaurant_id, kind)
);

ALTER TABLE product_photos
    ADD COLUMN thumb_content_type TEXT NOT NULL DEFAULT '',
    ADD COLUMN thumb_data BYTEA,
    ADD COLUMN width INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN height INTEGER NOT NULL DEFAULT 0;

-- +goose Down
ALTER TABLE product_photos
    DROP COLUMN IF EXISTS height,
    DROP COLUMN IF EXISTS width,
    DROP COLUMN IF EXISTS thumb_data,
    DROP COLUMN IF EXISTS thumb_content_type;

DROP TABLE IF EXISTS restaurant_media;
DROP TABLE IF EXISTS restaurant_date_overrides;
DROP TABLE IF EXISTS restaurant_opening_periods;

ALTER TABLE restaurants
    DROP COLUMN IF EXISTS website_published,
    DROP COLUMN IF EXISTS hours_note_en,
    DROP COLUMN IF EXISTS hours_note_pt,
    DROP COLUMN IF EXISTS hours_pending,
    DROP COLUMN IF EXISTS map_url,
    DROP COLUMN IF EXISTS website_url,
    DROP COLUMN IF EXISTS about_en,
    DROP COLUMN IF EXISTS about_pt,
    DROP COLUMN IF EXISTS description_en,
    DROP COLUMN IF EXISTS description_pt;
