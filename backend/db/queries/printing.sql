-- name: CreatePrinter :one
INSERT INTO printers (
    restaurant_id, name, connection_type, ip_address, port,
    device_address, device_name, station, paper_width_mm, enabled
)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
RETURNING *;

-- name: GetPrinter :one
SELECT * FROM printers WHERE id = $1;

-- name: ListPrintersByRestaurant :many
SELECT * FROM printers
WHERE restaurant_id = $1
ORDER BY station, name, id;

-- name: UpdatePrinter :one
UPDATE printers
SET name = $2,
    connection_type = $3,
    ip_address = $4,
    port = $5,
    device_address = $6,
    device_name = $7,
    station = $8,
    paper_width_mm = $9,
    enabled = $10,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: SetPrinterEnabled :one
UPDATE printers
SET enabled = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeletePrinter :exec
DELETE FROM printers WHERE id = $1;

-- name: ListEnabledPrintersForStation :many
SELECT * FROM printers
WHERE restaurant_id = $1 AND station = $2 AND enabled = TRUE
ORDER BY created_at, id;

-- name: CreatePrintJob :one
INSERT INTO print_jobs (
    restaurant_id, printer_id, station, job_type, reference_id, reference_label,
    content_text, payload, idempotency_key, created_by
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
RETURNING *;

-- name: GetPrintJob :one
SELECT * FROM print_jobs WHERE id = $1;

-- name: GetPrintJobByIdempotencyKey :one
SELECT * FROM print_jobs WHERE idempotency_key = $1;

-- name: ListPrintJobsByRestaurant :many
SELECT * FROM print_jobs
WHERE restaurant_id = $1
ORDER BY created_at DESC, id DESC
LIMIT 200;

-- name: ExpireStalePrintJobs :exec
UPDATE print_jobs
SET status = 'needs_review',
    last_error = 'Print worker did not confirm the result in time',
    lease_expires_at = NULL,
    updated_at = now()
WHERE status = 'processing' AND lease_expires_at IS NOT NULL AND lease_expires_at < now();

-- name: ClaimNextPrintJob :one
UPDATE print_jobs pj
SET status = 'processing',
    attempts = attempts + 1,
    lease_expires_at = now() + interval '60 seconds',
    updated_at = now()
WHERE pj.id = (
    SELECT j.id
    FROM print_jobs j
    JOIN printers p ON p.id = j.printer_id
    WHERE j.restaurant_id = sqlc.arg(restaurant_id)
      AND j.status = 'pending'
      AND p.enabled = TRUE
      AND (sqlc.narg(printer_id)::uuid IS NULL OR j.printer_id = sqlc.narg(printer_id)::uuid)
      AND (sqlc.narg(station)::text IS NULL OR j.station = sqlc.narg(station)::text)
    ORDER BY j.created_at, j.id
    FOR UPDATE OF j SKIP LOCKED
    LIMIT 1
)
RETURNING pj.*;

-- name: CompletePrintJob :one
UPDATE print_jobs
SET status = $2,
    last_error = $3,
    printed_at = CASE WHEN $2 = 'printed' THEN now() ELSE printed_at END,
    lease_expires_at = NULL,
    updated_at = now()
WHERE id = $1 AND status = 'processing'
RETURNING *;

-- name: RetryPrintJob :one
UPDATE print_jobs
SET status = 'pending', last_error = '', lease_expires_at = NULL, updated_at = now()
WHERE id = $1 AND status IN ('failed', 'needs_review')
RETURNING *;

-- name: ListStationSettings :many
SELECT * FROM station_settings
WHERE restaurant_id = $1
ORDER BY station;

-- name: GetStationSetting :one
SELECT * FROM station_settings
WHERE restaurant_id = $1 AND station = $2;

-- name: UpsertStationSetting :one
INSERT INTO station_settings (
    restaurant_id, station, auto_receive, auto_accept, auto_print, notification_sound,
    warning_minutes, critical_minutes, updated_at
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, now())
ON CONFLICT (restaurant_id, station) DO UPDATE
SET auto_receive = EXCLUDED.auto_receive,
    auto_accept = EXCLUDED.auto_accept,
    auto_print = EXCLUDED.auto_print,
    notification_sound = EXCLUDED.notification_sound,
    warning_minutes = EXCLUDED.warning_minutes,
    critical_minutes = EXCLUDED.critical_minutes,
    updated_at = now()
RETURNING *;

-- name: ResolvePrintJob :one
UPDATE print_jobs
SET status = $2,
    last_error = $3,
    printed_at = CASE WHEN $2 = 'printed' THEN COALESCE(printed_at, now()) ELSE printed_at END,
    lease_expires_at = NULL,
    updated_at = now()
WHERE id = $1 AND status IN ('failed', 'needs_review')
RETURNING *;

-- name: ListEnabledPrintersForStations :many
SELECT * FROM printers
WHERE restaurant_id = $1 AND station = ANY(sqlc.arg(stations)::text[]) AND enabled = TRUE
ORDER BY station, created_at, id;

-- name: CreatePrintJobIdempotent :one
WITH inserted AS (
    INSERT INTO print_jobs (
        restaurant_id, printer_id, station, job_type, reference_id, reference_label,
        content_text, payload, idempotency_key, created_by
    ) VALUES (
        sqlc.arg(restaurant_id), sqlc.arg(printer_id), sqlc.arg(station), sqlc.arg(job_type),
        sqlc.arg(reference_id), sqlc.arg(reference_label), sqlc.arg(content_text), sqlc.arg(payload),
        sqlc.arg(idempotency_key), sqlc.arg(created_by)
    )
    ON CONFLICT (idempotency_key) DO NOTHING
    RETURNING *
)
SELECT * FROM inserted
UNION ALL
SELECT * FROM print_jobs
WHERE idempotency_key = sqlc.arg(idempotency_key)
  AND NOT EXISTS (SELECT 1 FROM inserted);
