-- +goose Up
-- Additive index for settled-bill scans shared by the sales report and the
-- analytics endpoint. The expression matches the report/analytics predicate
-- exactly, so range scans over paid/closed bills stay index-only friendly.
CREATE INDEX bills_settled_range_idx
    ON bills (restaurant_id, COALESCE(closed_at, updated_at, created_at))
    WHERE status IN ('paid', 'closed');

-- +goose Down
DROP INDEX bills_settled_range_idx;
