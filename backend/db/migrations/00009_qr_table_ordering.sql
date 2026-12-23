-- +goose Up
CREATE INDEX order_events_session_id_idx
    ON order_events (session_id, id)
    WHERE session_id IS NOT NULL;

-- +goose Down
DROP INDEX order_events_session_id_idx;
