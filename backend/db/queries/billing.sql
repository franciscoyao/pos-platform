-- name: CreateBill :one
INSERT INTO bills (restaurant_id, session_id, order_id, type)
VALUES ($1, $2, $3, $4)
RETURNING *;

-- name: GetBill :one
SELECT * FROM bills WHERE id = $1;

-- name: GetBillForUpdate :one
SELECT * FROM bills WHERE id = $1 FOR UPDATE;

-- name: GetOpenBillBySession :one
SELECT * FROM bills WHERE session_id = $1 AND status = 'open';

-- name: ListOpenBillsByRestaurantSessions :many
SELECT b.* FROM bills b
JOIN table_sessions s ON s.id = b.session_id
WHERE s.restaurant_id = $1 AND s.status IN ('open', 'bill_requested') AND b.status = 'open';

-- name: GetOpenBillByOrder :one
SELECT * FROM bills WHERE order_id = $1 AND status = 'open';

-- name: GetBillByOrder :one
SELECT * FROM bills WHERE order_id = $1 AND status <> 'cancelled' ORDER BY created_at DESC LIMIT 1;

-- name: GetBillBySession :one
SELECT * FROM bills WHERE session_id = $1 AND status <> 'cancelled' ORDER BY created_at DESC LIMIT 1;

-- name: GetBillByOrderItem :one
SELECT b.* FROM bills b
JOIN bill_items bi ON bi.bill_id = b.id
WHERE bi.order_item_id = $1
ORDER BY b.created_at DESC, b.id DESC
LIMIT 1;

-- name: GetBillContainingOrder :one
SELECT b.* FROM bills b
JOIN bill_items bi ON bi.bill_id = b.id
WHERE bi.order_id = $1 AND b.status <> 'cancelled'
ORDER BY b.created_at DESC, b.id DESC
LIMIT 1;

-- name: ListBillsByRestaurant :many
SELECT b.*, dt.label AS table_label, odt.label AS order_table_label, o.pickup_number AS pickup_number
FROM bills b
LEFT JOIN table_sessions ts ON ts.id = b.session_id
LEFT JOIN dining_tables dt ON dt.id = ts.table_id
LEFT JOIN orders o ON o.id = b.order_id
LEFT JOIN dining_tables odt ON odt.id = o.table_id
WHERE b.restaurant_id = $1
ORDER BY b.created_at DESC, b.id DESC;

-- name: ListOpenBillsByRestaurant :many
SELECT b.*, dt.label AS table_label, odt.label AS order_table_label, o.pickup_number AS pickup_number
FROM bills b
LEFT JOIN table_sessions ts ON ts.id = b.session_id
LEFT JOIN dining_tables dt ON dt.id = ts.table_id
LEFT JOIN orders o ON o.id = b.order_id
LEFT JOIN dining_tables odt ON odt.id = o.table_id
WHERE b.restaurant_id = $1 AND b.status IN ('open', 'paid')
ORDER BY b.created_at, b.id;

-- name: UpdateBillTotals :one
UPDATE bills
SET subtotal_cents = $2, discount_cents = $3, vat_cents = $4, total_cents = $5, paid_cents = $6, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: UpdateBillStatus :one
UPDATE bills
SET status = $2,
    updated_at = now(),
    closed_at = CASE WHEN $2 IN ('closed', 'paid') THEN COALESCE(closed_at, now()) ELSE closed_at END
WHERE id = $1
RETURNING *;

-- name: CreateBillItem :one
INSERT INTO bill_items (
    bill_id, order_id, order_item_id, product_id, name_pt, name_en, quantity,
    unit_price_cents, line_total_cents, vat_rate_bps, vat_cents, station, course, modifiers_text
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)
RETURNING *;

-- name: ListBillItemsByBill :many
SELECT * FROM bill_items WHERE bill_id = $1 ORDER BY created_at, id;

-- name: GetBillItem :one
SELECT * FROM bill_items WHERE id = $1;

-- name: DeleteBillItemsByBill :exec
DELETE FROM bill_items WHERE bill_id = $1;

-- name: DeleteBillItemByOrderItem :exec
DELETE FROM bill_items WHERE order_item_id = $1;

-- name: CreateBillDiscount :one
INSERT INTO bill_discounts (bill_id, amount_cents, reason, created_by)
VALUES ($1, $2, $3, $4)
RETURNING *;

-- name: ListBillDiscountsByBill :many
SELECT d.*, u.name AS created_by_name
FROM bill_discounts d
LEFT JOIN users u ON u.id = d.created_by
WHERE d.bill_id = $1
ORDER BY d.created_at, d.id;

-- name: CreatePayment :one
INSERT INTO payments (
    bill_id, restaurant_id, shift_id, method, amount_cents, tendered_cents,
    change_cents, reference, idempotency_key, created_by
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
RETURNING *;

-- name: GetPayment :one
SELECT * FROM payments WHERE id = $1;

-- name: GetPaymentByIdempotencyKey :one
SELECT * FROM payments WHERE idempotency_key = $1;

-- name: ListPaymentsByBill :many
SELECT p.*, u.name AS created_by_name
FROM payments p
LEFT JOIN users u ON u.id = p.created_by
WHERE p.bill_id = $1
ORDER BY p.created_at, p.id;

-- name: ListPaymentsByRestaurant :many
SELECT p.*, u.name AS created_by_name, b.session_id, dt.label AS table_label
FROM payments p
LEFT JOIN users u ON u.id = p.created_by
JOIN bills b ON b.id = p.bill_id
LEFT JOIN table_sessions ts ON ts.id = b.session_id
LEFT JOIN dining_tables dt ON dt.id = ts.table_id
WHERE p.restaurant_id = $1
ORDER BY p.created_at DESC, p.id DESC;

-- name: AddPaymentRefunded :one
UPDATE payments
SET refunded_cents = refunded_cents + $2
WHERE id = $1
RETURNING *;

-- name: InsertPaymentAllocation :exec
INSERT INTO payment_allocations (payment_id, bill_item_id, amount_cents)
VALUES ($1, $2, $3);

-- name: SumAllocationsForBillItem :one
SELECT COALESCE(SUM(amount_cents), 0)::bigint AS allocated FROM payment_allocations WHERE bill_item_id = $1;

-- name: ListAllocationsByPayment :many
SELECT * FROM payment_allocations WHERE payment_id = $1;

-- name: ListBillAllocations :many
SELECT pa.payment_id, pa.bill_item_id, pa.amount_cents, bi.name_pt
FROM payment_allocations pa
JOIN bill_items bi ON bi.id = pa.bill_item_id
WHERE bi.bill_id = $1
ORDER BY bi.created_at, bi.id;

-- name: CreateRefund :one
INSERT INTO refunds (
    payment_id, bill_id, restaurant_id, shift_id, amount_cents, reason,
    authorized_by, idempotency_key, created_by
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
RETURNING *;

-- name: GetRefundByIdempotencyKey :one
SELECT * FROM refunds WHERE idempotency_key = $1;

-- name: ListRefundsByBill :many
SELECT r.*, u.name AS created_by_name
FROM refunds r
LEFT JOIN users u ON u.id = r.created_by
WHERE r.bill_id = $1
ORDER BY r.created_at, r.id;

-- name: ListRefundsByRestaurant :many
SELECT r.*, u.name AS created_by_name
FROM refunds r
LEFT JOIN users u ON u.id = r.created_by
WHERE r.restaurant_id = $1
ORDER BY r.created_at DESC, r.id DESC;

-- name: CreateShift :one
INSERT INTO cash_shifts (restaurant_id, opened_by, opening_float_cents)
VALUES ($1, $2, $3)
RETURNING *;

-- name: GetShift :one
SELECT * FROM cash_shifts WHERE id = $1;

-- name: GetOpenShift :one
SELECT * FROM cash_shifts WHERE restaurant_id = $1 AND status = 'open';

-- name: CloseShift :one
UPDATE cash_shifts
SET status = 'closed',
    counted_closing_cents = $2,
    expected_closing_cents = $3,
    difference_cents = $4,
    closed_by = $5,
    closed_at = now(),
    notes = $6
WHERE id = $1 AND status = 'open'
RETURNING *;

-- name: ListShiftsByRestaurant :many
SELECT s.*, uo.name AS opened_by_name, uc.name AS closed_by_name
FROM cash_shifts s
LEFT JOIN users uo ON uo.id = s.opened_by
LEFT JOIN users uc ON uc.id = s.closed_by
WHERE s.restaurant_id = $1
ORDER BY s.opened_at DESC, s.id DESC;

-- name: SumCashPaymentsForShift :one
SELECT COALESCE(SUM(amount_cents), 0)::bigint AS total FROM payments WHERE shift_id = $1 AND method = 'cash';

-- name: SumCashRefundsForShift :one
SELECT COALESCE(SUM(amount_cents), 0)::bigint AS total FROM refunds WHERE shift_id = $1;

-- name: SumCashMovements :one
SELECT
    COALESCE(SUM(CASE WHEN movement_type = 'pay_in' THEN amount_cents ELSE 0 END), 0)::bigint AS pay_in,
    COALESCE(SUM(CASE WHEN movement_type = 'pay_out' THEN amount_cents ELSE 0 END), 0)::bigint AS pay_out
FROM cash_movements
WHERE shift_id = $1;

-- name: SumCashPaymentsForRestaurantShifts :many
SELECT shift_id, COALESCE(SUM(amount_cents), 0)::bigint AS total
FROM payments
WHERE restaurant_id = $1 AND shift_id IS NOT NULL AND method = 'cash'
GROUP BY shift_id;

-- name: SumCashRefundsForRestaurantShifts :many
SELECT r.shift_id, COALESCE(SUM(r.amount_cents), 0)::bigint AS total
FROM refunds r
JOIN cash_shifts s ON s.id = r.shift_id
WHERE s.restaurant_id = $1
GROUP BY r.shift_id;

-- name: SumCashMovementsForRestaurantShifts :many
SELECT cm.shift_id,
       COALESCE(SUM(CASE WHEN cm.movement_type = 'pay_in' THEN cm.amount_cents ELSE 0 END), 0)::bigint AS pay_in,
       COALESCE(SUM(CASE WHEN cm.movement_type = 'pay_out' THEN cm.amount_cents ELSE 0 END), 0)::bigint AS pay_out
FROM cash_movements cm
JOIN cash_shifts s ON s.id = cm.shift_id
WHERE s.restaurant_id = $1
GROUP BY cm.shift_id;

-- name: CreateCashMovement :one
INSERT INTO cash_movements (shift_id, movement_type, amount_cents, reason, created_by)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;

-- name: ListCashMovementsByShift :many
SELECT * FROM cash_movements WHERE shift_id = $1 ORDER BY created_at, id;

-- name: ListPaymentsForShift :many
SELECT * FROM payments WHERE shift_id = $1 ORDER BY created_at, id;

-- name: ListOpenBillIDsBySessions :many
SELECT session_id, id AS bill_id, total_cents, paid_cents
FROM bills
WHERE session_id = ANY(sqlc.arg(session_ids)::uuid[]) AND status = 'open';

-- name: ListLatestBillsBySessions :many
SELECT DISTINCT ON (session_id) session_id, id AS bill_id, total_cents, paid_cents
FROM bills
WHERE session_id = ANY(sqlc.arg(session_ids)::uuid[]) AND status <> 'cancelled'
ORDER BY session_id, created_at DESC, id DESC;

-- name: ListLatestBillsByOrders :many
SELECT DISTINCT ON (order_id) order_id, id AS bill_id, total_cents, paid_cents
FROM bills
WHERE order_id = ANY(sqlc.arg(order_ids)::uuid[]) AND status <> 'cancelled'
ORDER BY order_id, created_at DESC, id DESC;

-- name: ListMergedSessionTargets :many
SELECT id, merged_into_session_id
FROM table_sessions
WHERE id = ANY(sqlc.arg(session_ids)::uuid[])
  AND merged_into_session_id IS NOT NULL;

-- name: ListOrderBillsContainingOrders :many
SELECT DISTINCT ON (bi.order_id) bi.order_id, b.id AS bill_id, b.total_cents, b.paid_cents
FROM bills b
JOIN bill_items bi ON bi.bill_id = b.id
WHERE bi.order_id = ANY(sqlc.arg(order_ids)::uuid[])
  AND b.status <> 'cancelled'
ORDER BY bi.order_id, b.created_at DESC, b.id DESC;

-- name: InsertBillItemsBatch :exec
INSERT INTO bill_items (
    bill_id, order_id, order_item_id, product_id, name_pt, name_en, quantity,
    unit_price_cents, line_total_cents, vat_rate_bps, vat_cents, station, course, modifiers_text
)
SELECT
    x.bill_id, x.order_id, x.order_item_id, x.product_id, x.name_pt, x.name_en, x.quantity,
    x.unit_price_cents, x.line_total_cents, x.vat_rate_bps, x.vat_cents, x.station, x.course,
    x.modifiers_text
FROM jsonb_to_recordset(sqlc.arg(items)::jsonb) AS x(
    bill_id uuid, order_id uuid, order_item_id uuid, product_id uuid, name_pt text, name_en text,
    quantity integer, unit_price_cents bigint, line_total_cents bigint, vat_rate_bps integer,
    vat_cents bigint, station text, course text, modifiers_text text
);

-- name: GetBillContext :one
SELECT
    COALESCE(st.label, ot.label, '')::text AS table_label,
    COALESCE(s.guest_count, 0)::integer AS guest_count,
    o.pickup_number AS pickup_number
FROM bills b
LEFT JOIN table_sessions s ON s.id = b.session_id
LEFT JOIN dining_tables st ON st.id = s.table_id
LEFT JOIN orders o ON o.id = b.order_id
LEFT JOIN dining_tables ot ON ot.id = o.table_id
WHERE b.id = $1;
