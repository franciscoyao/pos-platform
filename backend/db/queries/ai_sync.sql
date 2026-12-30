-- name: UpsertSyncCursor :one
INSERT INTO ai_sync_cursors (restaurant_id, stream_name, cursor_value, last_synced_at, updated_at)
VALUES ($1, $2, $3, now(), now())
ON CONFLICT (restaurant_id, stream_name) DO UPDATE
SET cursor_value = EXCLUDED.cursor_value,
    last_synced_at = now(),
    updated_at = now()
RETURNING *;

-- name: ListSyncCursors :many
SELECT * FROM ai_sync_cursors
WHERE restaurant_id = $1
ORDER BY stream_name;

-- name: GetSyncOperationByIdempotencyKey :one
SELECT * FROM ai_sync_operations
WHERE idempotency_key = $1;

-- name: CreateSyncOperation :one
INSERT INTO ai_sync_operations (
    restaurant_id, idempotency_key, operation_type, payload, status, result_ref, error_detail, created_by
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8
)
RETURNING *;

-- name: ListSyncOperations :many
SELECT * FROM ai_sync_operations
WHERE restaurant_id = $1
ORDER BY created_at DESC
LIMIT $2;
