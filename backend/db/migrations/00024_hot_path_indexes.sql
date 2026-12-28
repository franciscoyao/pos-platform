-- +goose Up
CREATE INDEX bill_items_order_id_idx
    ON bill_items (order_id, bill_id) WHERE order_id IS NOT NULL;
CREATE INDEX bills_order_history_idx
    ON bills (order_id, created_at DESC, id DESC)
    WHERE status <> 'cancelled' AND order_id IS NOT NULL;
CREATE INDEX bills_session_history_idx
    ON bills (session_id, created_at DESC, id DESC)
    WHERE status <> 'cancelled' AND session_id IS NOT NULL;
CREATE INDEX table_sessions_merged_into_idx
    ON table_sessions (merged_into_session_id, status)
    WHERE merged_into_session_id IS NOT NULL;

-- +goose Down
DROP INDEX table_sessions_merged_into_idx;
DROP INDEX bills_session_history_idx;
DROP INDEX bills_order_history_idx;
DROP INDEX bill_items_order_id_idx;
