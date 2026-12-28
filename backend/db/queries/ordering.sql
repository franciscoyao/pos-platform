-- name: GetActiveSessionByTable :one
SELECT * FROM table_sessions
WHERE table_id = $1 AND status IN ('open', 'bill_requested');

-- name: GetSession :one
SELECT * FROM table_sessions WHERE id = $1;

-- name: CreateTableSession :one
INSERT INTO table_sessions (restaurant_id, table_id, guest_count, opened_by)
VALUES ($1, $2, $3, $4)
RETURNING *;

-- name: ListActiveSessionsByRestaurant :many
SELECT s.*, t.label AS table_label, t.zone_id, z.name AS zone_name
FROM table_sessions s
JOIN dining_tables t ON t.id = s.table_id
JOIN dining_zones z ON z.id = t.zone_id
WHERE s.restaurant_id = $1 AND s.status IN ('open', 'bill_requested')
ORDER BY z.sort_order, t.label;

-- name: UpdateSessionGuests :one
UPDATE table_sessions
SET guest_count = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: UpdateSessionTable :one
UPDATE table_sessions
SET table_id = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: UpdateSessionStatus :one
UPDATE table_sessions
SET status = $2,
    updated_at = now(),
    closed_at = CASE WHEN $2 = 'closed' THEN now() ELSE closed_at END
WHERE id = $1
RETURNING *;

-- name: MarkSessionMerged :one
UPDATE table_sessions
SET status = 'merged', merged_into_session_id = $2, closed_at = now(), updated_at = now()
WHERE id = $1
RETURNING *;

-- name: ReactivateMergedSession :one
UPDATE table_sessions
SET status = $2, merged_into_session_id = NULL, closed_at = NULL, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: ListMergedSessionsByTarget :many
SELECT s.id, s.table_id, t.label AS table_label, s.guest_count, s.status, s.opened_at,
       (SELECT count(*)::bigint FROM orders o WHERE o.session_id = s.id) AS order_count
FROM table_sessions s
JOIN dining_tables t ON t.id = s.table_id
WHERE s.merged_into_session_id = sqlc.arg(target_session_id) AND s.status = 'merged'
ORDER BY t.label, s.opened_at;

-- name: ListMergedSessionsByRestaurant :many
SELECT s.id, s.table_id, t.label AS table_label, s.guest_count, s.merged_into_session_id,
       mt.label AS merged_into_table_label
FROM table_sessions s
JOIN dining_tables t ON t.id = s.table_id
JOIN table_sessions ms ON ms.id = s.merged_into_session_id AND ms.status IN ('open', 'bill_requested')
JOIN dining_tables mt ON mt.id = ms.table_id
WHERE s.restaurant_id = $1 AND s.status = 'merged'
ORDER BY s.opened_at, s.id;

-- name: ListOrdersBySession :many
SELECT * FROM orders WHERE session_id = $1 ORDER BY round_number, created_at, id;

-- name: ListOrdersBySessionWithMerged :many
SELECT o.* FROM orders o
WHERE o.session_id = ANY (
    ARRAY[sqlc.arg(session_id)::uuid] || ARRAY(
        SELECT s.id FROM table_sessions s
        WHERE s.merged_into_session_id = sqlc.arg(session_id) AND s.status = 'merged'
    )
)
ORDER BY o.created_at, o.id;

-- name: CountOrdersBySession :one
SELECT count(*)::bigint FROM orders WHERE session_id = $1;

-- name: CountOrdersBySessionWithMerged :one
SELECT count(*)::bigint FROM orders o
WHERE o.session_id = ANY (
    ARRAY[sqlc.arg(session_id)::uuid] || ARRAY(
        SELECT s.id FROM table_sessions s
        WHERE s.merged_into_session_id = sqlc.arg(session_id) AND s.status = 'merged'
    )
);

-- name: GetMergedSessionByTable :one
SELECT * FROM table_sessions
WHERE table_id = $1 AND status = 'merged' AND merged_into_session_id IS NOT NULL
ORDER BY opened_at DESC
LIMIT 1;

-- name: GetOrder :one
SELECT * FROM orders WHERE id = $1;

-- name: GetOrderBySubmissionID :one
SELECT * FROM orders WHERE submission_id = $1;

-- name: CreateOrder :one
INSERT INTO orders (
    restaurant_id, session_id, table_id, type, round_number, submission_id,
    created_by, pickup_number, notes
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
RETURNING *;

-- name: NextPickupNumber :one
SELECT (COALESCE(MAX(pickup_number), 0) + 1)::int AS next_number
FROM orders
WHERE restaurant_id = $1 AND type = 'takeaway' AND pickup_number IS NOT NULL;

-- name: CreateOrderItem :one
INSERT INTO order_items (
    order_id, product_id, product_name_pt, product_name_en, unit_price_cents,
    vat_rate_bps, quantity, course, station, allergens, dietary, notes, line_total_cents,
    prep_minutes
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)
RETURNING *;

-- name: CreateOrderItemModifier :one
INSERT INTO order_item_modifiers (
    order_item_id, modifier_option_id, group_name_pt, group_name_en,
    option_name_pt, option_name_en, price_adjustment_cents
) VALUES ($1, $2, $3, $4, $5, $6, $7)
RETURNING *;

-- name: ListOrderItemsByOrder :many
SELECT * FROM order_items WHERE order_id = $1 ORDER BY created_at, id;

-- name: ListOrderItemsBySession :many
SELECT oi.*, o.round_number
FROM order_items oi
JOIN orders o ON o.id = oi.order_id
WHERE o.session_id = $1
ORDER BY o.round_number, oi.created_at, oi.id;

-- name: ListOrderItemsByStation :many
SELECT oi.*
FROM order_items oi
JOIN orders o ON o.id = oi.order_id
JOIN kds_tickets t ON t.order_id = o.id
WHERE t.restaurant_id = $1 AND t.station = $2 AND oi.station = $2
ORDER BY o.created_at, oi.created_at, oi.id;

-- name: ListOrderItemModifiersByOrder :many
SELECT om.*
FROM order_item_modifiers om
JOIN order_items oi ON oi.id = om.order_item_id
WHERE oi.order_id = $1
ORDER BY om.id;

-- name: ListOrderItemModifiersBySession :many
SELECT om.*
FROM order_item_modifiers om
JOIN order_items oi ON oi.id = om.order_item_id
JOIN orders o ON o.id = oi.order_id
WHERE o.session_id = $1
ORDER BY om.id;

-- name: ListOrderItemModifiersByStation :many
SELECT om.*
FROM order_item_modifiers om
JOIN order_items oi ON oi.id = om.order_item_id
JOIN orders o ON o.id = oi.order_id
JOIN kds_tickets t ON t.order_id = o.id
WHERE t.restaurant_id = $1 AND t.station = $2
ORDER BY om.id;

-- name: GetOrderItem :one
SELECT * FROM order_items WHERE id = $1;

-- name: SetOrderItemStatus :one
UPDATE order_items
SET status = $2,
    started_at = CASE WHEN $2 = 'preparing' THEN COALESCE(started_at, now()) ELSE started_at END,
    ready_at = CASE WHEN $2 = 'ready' THEN COALESCE(ready_at, now()) ELSE ready_at END,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: SetOrderItemHeld :one
UPDATE order_items
SET held = $2,
    held_at = CASE WHEN $2 THEN now() ELSE NULL END,
    updated_at = now()
WHERE id = $1 AND status <> 'cancelled'
RETURNING *;

-- name: CancelOrderItem :one
UPDATE order_items
SET status = 'cancelled', updated_at = now()
WHERE id = $1 AND status <> 'cancelled'
RETURNING *;

-- name: SetTicketItemsStatus :exec
UPDATE order_items
SET status = $2,
    started_at = CASE WHEN $2 = 'preparing' THEN COALESCE(started_at, now()) ELSE started_at END,
    updated_at = now()
WHERE order_id = $1 AND station = $3 AND status NOT IN ('ready', 'cancelled') AND held = FALSE;

-- name: SetTicketItemsReady :exec
UPDATE order_items
SET status = 'ready',
    ready_at = COALESCE(ready_at, now()),
    updated_at = now()
WHERE order_id = $1 AND station = $2 AND status <> 'cancelled' AND held = FALSE;

-- name: SetTicketItemsHeld :exec
UPDATE order_items
SET held = $3,
    held_at = CASE WHEN $3 THEN now() ELSE NULL END,
    updated_at = now()
WHERE order_id = $1 AND station = $2 AND status <> 'cancelled';

-- name: CountTicketItemsHeld :one
SELECT count(*)::bigint FROM order_items
WHERE order_id = $1 AND station = $2 AND status <> 'cancelled' AND held = TRUE;

-- name: CountTicketItemsNotReady :one
SELECT count(*)::bigint FROM order_items
WHERE order_id = $1 AND station = $2 AND status NOT IN ('ready', 'cancelled');

-- name: CountTicketItemsActive :one
SELECT count(*)::bigint FROM order_items
WHERE order_id = $1 AND station = $2 AND status <> 'cancelled';

-- name: GetProductForUpdate :one
SELECT * FROM products WHERE id = $1 FOR UPDATE;

-- name: CreateKdsTicket :one
INSERT INTO kds_tickets (restaurant_id, order_id, station)
VALUES ($1, $2, $3)
RETURNING *;

-- name: GetTicket :one
SELECT * FROM kds_tickets WHERE id = $1;

-- name: GetTicketByOrderStation :one
SELECT * FROM kds_tickets
WHERE order_id = $1 AND station = $2;

-- name: ListTicketsByRestaurant :many
SELECT t.id, t.restaurant_id, t.order_id, t.station, t.status,
       t.acknowledged_at, t.started_at, t.ready_at, t.completed_at,
       t.created_at, t.updated_at, t.held, t.held_at,
       o.round_number, o.type AS order_type, o.pickup_number, o.notes AS order_notes,
       o.created_at AS order_created_at, o.session_id, o.table_id,
       dt.label AS table_label, ts.guest_count
FROM kds_tickets t
JOIN orders o ON o.id = t.order_id
LEFT JOIN dining_tables dt ON dt.id = o.table_id
LEFT JOIN table_sessions ts ON ts.id = o.session_id
WHERE t.restaurant_id = $1 AND t.station = $2 AND t.status <> 'cancelled'
ORDER BY t.created_at, t.id;

-- name: SetTicketStatus :one
UPDATE kds_tickets
SET status = $2,
    acknowledged_at = CASE WHEN $2 = 'acknowledged' THEN COALESCE(acknowledged_at, now()) ELSE acknowledged_at END,
    started_at = CASE WHEN $2 = 'preparing' THEN COALESCE(started_at, now()) ELSE started_at END,
    ready_at = CASE WHEN $2 = 'ready' THEN now() ELSE ready_at END,
    completed_at = CASE WHEN $2 = 'completed' THEN now() ELSE completed_at END,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: RecallTicket :one
UPDATE kds_tickets
SET status = 'ready', completed_at = NULL, updated_at = now()
WHERE id = $1 AND status = 'completed'
RETURNING *;

-- name: SetTicketHeld :one
UPDATE kds_tickets
SET held = $2,
    held_at = CASE WHEN $2 THEN now() ELSE NULL END,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: CancelTicket :one
UPDATE kds_tickets
SET status = 'cancelled', updated_at = now()
WHERE id = $1
RETURNING *;

-- name: InsertOrderEvent :one
WITH event_lock AS (
    SELECT pg_advisory_xact_lock(hashtext('events:' || $1::uuid::text))
)
INSERT INTO order_events (restaurant_id, type, order_id, session_id, payload)
SELECT $1, $2, $3, $4, $5 FROM event_lock
RETURNING *;

-- name: ListEventsAfter :many
SELECT * FROM order_events
WHERE restaurant_id = $1 AND id > $2
ORDER BY id
LIMIT 500;

-- name: ListSessionEventsAfter :many
SELECT * FROM order_events
WHERE session_id = sqlc.arg(session_id)::uuid
  AND id > sqlc.arg(after)
ORDER BY id
LIMIT 500;

-- name: GetLatestEventID :one
SELECT COALESCE(MAX(id), 0)::bigint AS latest_id FROM order_events WHERE restaurant_id = $1;


-- name: GetOrderByPublicRef :one
SELECT * FROM orders WHERE public_ref = $1;

-- name: CreateCustomerOrder :one
INSERT INTO orders (
    restaurant_id, session_id, table_id, type, round_number, submission_id,
    created_by, pickup_number, notes, channel, customer_name, customer_phone,
    customer_email, customer_nif, pickup_at, public_ref, status, accepted_at
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17,
    CASE WHEN $17 = 'accepted' THEN now() ELSE NULL END)
RETURNING *;

-- name: SetOrderStatus :one
UPDATE orders
SET status = $2,
    accepted_at = CASE WHEN $2 = 'accepted' THEN COALESCE(accepted_at, now()) ELSE accepted_at END,
    collected_at = CASE WHEN $2 = 'collected' THEN COALESCE(collected_at, now()) ELSE collected_at END,
    rejection_reason = CASE WHEN $2 = 'rejected' THEN $3 ELSE rejection_reason END,
    updated_at = now()
WHERE id = $1
RETURNING *;

-- name: ListCustomerOrdersByRestaurant :many
SELECT o.*, b.id AS bill_id, b.total_cents AS bill_total_cents, b.paid_cents AS bill_paid_cents,
       COALESCE((SELECT SUM(oi.line_total_cents) FROM order_items oi
                 WHERE oi.order_id = o.id AND oi.status <> 'cancelled'), 0)::bigint AS total_cents
FROM orders o
LEFT JOIN bills b ON b.order_id = o.id AND o.type = 'takeaway'
WHERE o.restaurant_id = $1 AND o.channel <> 'staff'
  AND (sqlc.narg(status)::text IS NULL OR o.status = sqlc.narg(status)::text)
ORDER BY o.created_at DESC
LIMIT 200;

-- name: ListTicketsByOrder :many
SELECT * FROM kds_tickets WHERE order_id = $1 ORDER BY station;

-- name: CountActiveTakeawayOrdersInWindow :one
SELECT count(*)::bigint FROM orders
WHERE restaurant_id = $1
  AND type = 'takeaway'
  AND pickup_at IS NOT NULL
  AND pickup_at >= $2 AND pickup_at < $3
  AND status NOT IN ('rejected', 'cancelled');

-- name: ListCustomerOrdersActivePickup :many
SELECT * FROM orders
WHERE restaurant_id = $1
  AND type = 'takeaway'
  AND pickup_at IS NOT NULL
  AND pickup_at >= now()
  AND status NOT IN ('rejected', 'cancelled', 'collected');

-- name: ListOrderItemsByOrders :many
SELECT * FROM order_items
WHERE order_id = ANY(sqlc.arg(order_ids)::uuid[])
ORDER BY order_id, created_at, id;

-- name: ListOrderItemModifiersByOrders :many
SELECT om.*, oi.order_id
FROM order_item_modifiers om
JOIN order_items oi ON oi.id = om.order_item_id
WHERE oi.order_id = ANY(sqlc.arg(order_ids)::uuid[])
ORDER BY oi.order_id, om.id;


-- name: ListOpenBillsByOrders :many
SELECT order_id, id AS bill_id, total_cents, paid_cents
FROM bills
WHERE order_id = ANY(sqlc.arg(order_ids)::uuid[]) AND status = 'open';

-- name: InsertOrderItemsBatch :many
INSERT INTO order_items (
    id, order_id, product_id, product_name_pt, product_name_en, unit_price_cents,
    vat_rate_bps, quantity, course, station, allergens, dietary, notes, line_total_cents,
    prep_minutes
)
SELECT
    x.id, x.order_id, x.product_id, x.product_name_pt, x.product_name_en, x.unit_price_cents,
    x.vat_rate_bps, x.quantity, x.course, x.station, x.allergens, x.dietary, x.notes,
    x.line_total_cents, x.prep_minutes
FROM jsonb_to_recordset(sqlc.arg(payload)::jsonb) AS x(
    id uuid, order_id uuid, product_id uuid, product_name_pt text, product_name_en text,
    unit_price_cents bigint, vat_rate_bps integer, quantity integer, course text, station text,
    allergens text[], dietary text[], notes text, line_total_cents bigint, prep_minutes integer
)
RETURNING *;

-- name: InsertOrderItemModifiersBatch :many
INSERT INTO order_item_modifiers (
    id, order_item_id, modifier_option_id, group_name_pt, group_name_en,
    option_name_pt, option_name_en, price_adjustment_cents
)
SELECT
    x.id, x.order_item_id, x.modifier_option_id, x.group_name_pt, x.group_name_en,
    x.option_name_pt, x.option_name_en, x.price_adjustment_cents
FROM jsonb_to_recordset(sqlc.arg(payload)::jsonb) AS x(
    id uuid, order_item_id uuid, modifier_option_id uuid, group_name_pt text, group_name_en text,
    option_name_pt text, option_name_en text, price_adjustment_cents bigint
)
RETURNING *;
