-- name: ReportBillDailyTotals :many
SELECT
    to_char(COALESCE(b.closed_at, b.updated_at, b.created_at) AT TIME ZONE sqlc.arg(timezone)::text, 'YYYY-MM-DD')::text AS local_date,
    COALESCE(SUM(b.subtotal_cents), 0)::bigint AS gross_sales_cents,
    COALESCE(SUM(b.discount_cents), 0)::bigint AS discount_cents,
    COALESCE(SUM(b.total_cents), 0)::bigint AS net_sales_cents,
    COALESCE(SUM(b.vat_cents), 0)::bigint AS vat_cents,
    COUNT(*)::bigint AS paid_bills
FROM bills b
WHERE b.restaurant_id = sqlc.arg(restaurant_id)
  AND b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= sqlc.arg(range_start)
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < sqlc.arg(range_end)
GROUP BY 1
ORDER BY 1;

-- name: ReportPaymentDailyByMethod :many
SELECT
    to_char(COALESCE(b.closed_at, b.updated_at, b.created_at) AT TIME ZONE sqlc.arg(timezone)::text, 'YYYY-MM-DD')::text AS local_date,
    p.method AS method,
    COALESCE(SUM(p.amount_cents), 0)::bigint AS payments_cents
FROM payments p
JOIN bills b ON b.id = p.bill_id
WHERE p.restaurant_id = sqlc.arg(restaurant_id)
  AND b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= sqlc.arg(range_start)
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < sqlc.arg(range_end)
GROUP BY 1, 2
ORDER BY 1, 2;

-- name: ReportRefundDailyByMethod :many
SELECT
    to_char(rf.created_at AT TIME ZONE sqlc.arg(timezone)::text, 'YYYY-MM-DD')::text AS local_date,
    p.method AS method,
    COALESCE(SUM(rf.amount_cents), 0)::bigint AS refunds_cents
FROM refunds rf
JOIN payments p ON p.id = rf.payment_id
JOIN bills b ON b.id = rf.bill_id
WHERE rf.restaurant_id = sqlc.arg(restaurant_id)
  AND b.status IN ('paid', 'closed')
  AND rf.created_at >= sqlc.arg(range_start)
  AND rf.created_at < sqlc.arg(range_end)
GROUP BY 1, 2
ORDER BY 1, 2;

-- name: ReportSettledBillItems :many
SELECT
    b.id AS bill_id,
    b.total_cents AS bill_total_cents,
    bi.vat_rate_bps AS vat_rate_bps,
    bi.line_total_cents AS line_total_cents
FROM bills b
JOIN bill_items bi ON bi.bill_id = b.id
WHERE b.restaurant_id = sqlc.arg(restaurant_id)
  AND b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= sqlc.arg(range_start)
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < sqlc.arg(range_end)
ORDER BY b.id, bi.id;

-- name: ReportShifts :many
SELECT
    s.id,
    s.restaurant_id,
    s.status,
    s.opened_by,
    s.opened_at,
    s.opening_float_cents,
    s.counted_closing_cents,
    s.expected_closing_cents,
    s.difference_cents,
    s.closed_by,
    s.closed_at,
    s.notes,
    COALESCE(uo.name, '')::text AS opened_by_name,
    COALESCE(uc.name, '')::text AS closed_by_name,
    COALESCE((
        SELECT SUM(p.amount_cents)
        FROM payments p
        JOIN bills b ON b.id = p.bill_id
        WHERE p.shift_id = s.id AND p.method = 'cash' AND b.status IN ('paid', 'closed')
    ), 0)::bigint AS cash_sales_cents,
    COALESCE((
        SELECT SUM(rf.amount_cents)
        FROM refunds rf
        JOIN bills b ON b.id = rf.bill_id
        WHERE rf.shift_id = s.id AND b.status IN ('paid', 'closed')
    ), 0)::bigint AS cash_refunds_cents,
    COALESCE((
        SELECT SUM(CASE WHEN cm.movement_type = 'pay_in' THEN cm.amount_cents ELSE 0 END)
        FROM cash_movements cm
        WHERE cm.shift_id = s.id
    ), 0)::bigint AS pay_in_cents,
    COALESCE((
        SELECT SUM(CASE WHEN cm.movement_type = 'pay_out' THEN cm.amount_cents ELSE 0 END)
        FROM cash_movements cm
        WHERE cm.shift_id = s.id
    ), 0)::bigint AS pay_out_cents
FROM cash_shifts s
LEFT JOIN users uo ON uo.id = s.opened_by
LEFT JOIN users uc ON uc.id = s.closed_by
WHERE s.restaurant_id = sqlc.arg(restaurant_id)
  AND s.opened_at < sqlc.arg(range_end)
  AND COALESCE(s.closed_at, now()) >= sqlc.arg(range_start)
ORDER BY s.opened_at, s.id;


-- name: ReportBillDailyTotalsForRestaurants :many
SELECT
    b.restaurant_id,
    to_char(COALESCE(b.closed_at, b.updated_at, b.created_at) AT TIME ZONE rt.timezone, 'YYYY-MM-DD')::text AS local_date,
    COALESCE(SUM(b.subtotal_cents), 0)::bigint AS gross_sales_cents,
    COALESCE(SUM(b.discount_cents), 0)::bigint AS discount_cents,
    COALESCE(SUM(b.total_cents), 0)::bigint AS net_sales_cents,
    COALESCE(SUM(b.vat_cents), 0)::bigint AS vat_cents,
    COUNT(*)::bigint AS paid_bills
FROM bills b
JOIN unnest(sqlc.arg(restaurant_ids)::uuid[]) WITH ORDINALITY AS rr(restaurant_id, ord) ON b.restaurant_id = rr.restaurant_id
JOIN unnest(sqlc.arg(range_starts)::timestamptz[]) WITH ORDINALITY AS rs(range_start, ord) ON rs.ord = rr.ord
JOIN unnest(sqlc.arg(range_ends)::timestamptz[]) WITH ORDINALITY AS re(range_end, ord) ON re.ord = rr.ord
JOIN unnest(sqlc.arg(timezones)::text[]) WITH ORDINALITY AS rt(timezone, ord) ON rt.ord = rr.ord
WHERE b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= rs.range_start
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < re.range_end
GROUP BY b.restaurant_id, rt.timezone, 2
ORDER BY b.restaurant_id, 2;

-- name: ReportPaymentDailyByMethodForRestaurants :many
SELECT
    p.restaurant_id,
    to_char(COALESCE(b.closed_at, b.updated_at, b.created_at) AT TIME ZONE rt.timezone, 'YYYY-MM-DD')::text AS local_date,
    p.method AS method,
    COALESCE(SUM(p.amount_cents), 0)::bigint AS payments_cents
FROM payments p
JOIN bills b ON b.id = p.bill_id
JOIN unnest(sqlc.arg(restaurant_ids)::uuid[]) WITH ORDINALITY AS rr(restaurant_id, ord) ON p.restaurant_id = rr.restaurant_id
JOIN unnest(sqlc.arg(range_starts)::timestamptz[]) WITH ORDINALITY AS rs(range_start, ord) ON rs.ord = rr.ord
JOIN unnest(sqlc.arg(range_ends)::timestamptz[]) WITH ORDINALITY AS re(range_end, ord) ON re.ord = rr.ord
JOIN unnest(sqlc.arg(timezones)::text[]) WITH ORDINALITY AS rt(timezone, ord) ON rt.ord = rr.ord
WHERE b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= rs.range_start
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < re.range_end
GROUP BY p.restaurant_id, rt.timezone, 2, 3
ORDER BY p.restaurant_id, 2, 3;

-- name: ReportRefundDailyByMethodForRestaurants :many
SELECT
    rf.restaurant_id,
    to_char(rf.created_at AT TIME ZONE rt.timezone, 'YYYY-MM-DD')::text AS local_date,
    p.method AS method,
    COALESCE(SUM(rf.amount_cents), 0)::bigint AS refunds_cents
FROM refunds rf
JOIN payments p ON p.id = rf.payment_id
JOIN bills b ON b.id = rf.bill_id
JOIN unnest(sqlc.arg(restaurant_ids)::uuid[]) WITH ORDINALITY AS rr(restaurant_id, ord) ON rf.restaurant_id = rr.restaurant_id
JOIN unnest(sqlc.arg(range_starts)::timestamptz[]) WITH ORDINALITY AS rs(range_start, ord) ON rs.ord = rr.ord
JOIN unnest(sqlc.arg(range_ends)::timestamptz[]) WITH ORDINALITY AS re(range_end, ord) ON re.ord = rr.ord
JOIN unnest(sqlc.arg(timezones)::text[]) WITH ORDINALITY AS rt(timezone, ord) ON rt.ord = rr.ord
WHERE b.status IN ('paid', 'closed')
  AND rf.created_at >= rs.range_start
  AND rf.created_at < re.range_end
GROUP BY rf.restaurant_id, rt.timezone, 2, 3
ORDER BY rf.restaurant_id, 2, 3;

-- name: ReportSettledBillItemsForRestaurants :many
SELECT
    b.restaurant_id,
    b.id AS bill_id,
    b.total_cents AS bill_total_cents,
    bi.vat_rate_bps AS vat_rate_bps,
    SUM(bi.line_total_cents)::bigint AS line_total_cents
FROM bills b
JOIN bill_items bi ON bi.bill_id = b.id
JOIN unnest(sqlc.arg(restaurant_ids)::uuid[]) WITH ORDINALITY AS rr(restaurant_id, ord) ON b.restaurant_id = rr.restaurant_id
JOIN unnest(sqlc.arg(range_starts)::timestamptz[]) WITH ORDINALITY AS rs(range_start, ord) ON rs.ord = rr.ord
JOIN unnest(sqlc.arg(range_ends)::timestamptz[]) WITH ORDINALITY AS re(range_end, ord) ON re.ord = rr.ord
WHERE b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= rs.range_start
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < re.range_end
GROUP BY b.restaurant_id, b.id, b.total_cents, bi.vat_rate_bps
ORDER BY b.restaurant_id, b.id, bi.vat_rate_bps;

-- name: ReportShiftsForRestaurants :many
SELECT
    s.id,
    s.restaurant_id,
    s.status,
    s.opened_by,
    s.opened_at,
    s.opening_float_cents,
    s.counted_closing_cents,
    s.expected_closing_cents,
    s.difference_cents,
    s.closed_by,
    s.closed_at,
    s.notes,
    COALESCE(uo.name, '')::text AS opened_by_name,
    COALESCE(uc.name, '')::text AS closed_by_name,
    COALESCE((
        SELECT SUM(p.amount_cents)
        FROM payments p
        JOIN bills b ON b.id = p.bill_id
        WHERE p.shift_id = s.id AND p.method = 'cash' AND b.status IN ('paid', 'closed')
    ), 0)::bigint AS cash_sales_cents,
    COALESCE((
        SELECT SUM(rf.amount_cents)
        FROM refunds rf
        JOIN bills b ON b.id = rf.bill_id
        WHERE rf.shift_id = s.id AND b.status IN ('paid', 'closed')
    ), 0)::bigint AS cash_refunds_cents,
    COALESCE((
        SELECT SUM(CASE WHEN cm.movement_type = 'pay_in' THEN cm.amount_cents ELSE 0 END)
        FROM cash_movements cm
        WHERE cm.shift_id = s.id
    ), 0)::bigint AS pay_in_cents,
    COALESCE((
        SELECT SUM(CASE WHEN cm.movement_type = 'pay_out' THEN cm.amount_cents ELSE 0 END)
        FROM cash_movements cm
        WHERE cm.shift_id = s.id
    ), 0)::bigint AS pay_out_cents
FROM cash_shifts s
LEFT JOIN users uo ON uo.id = s.opened_by
LEFT JOIN users uc ON uc.id = s.closed_by
JOIN unnest(sqlc.arg(restaurant_ids)::uuid[]) WITH ORDINALITY AS rr(restaurant_id, ord) ON s.restaurant_id = rr.restaurant_id
JOIN unnest(sqlc.arg(range_starts)::timestamptz[]) WITH ORDINALITY AS rs(range_start, ord) ON rs.ord = rr.ord
JOIN unnest(sqlc.arg(range_ends)::timestamptz[]) WITH ORDINALITY AS re(range_end, ord) ON re.ord = rr.ord
WHERE s.opened_at < re.range_end
  AND COALESCE(s.closed_at, now()) >= rs.range_start
ORDER BY s.restaurant_id, s.opened_at, s.id;

-- name: ReportTopProductsForRestaurants :many
SELECT
    b.restaurant_id,
    COALESCE(bi.product_id::text, '')::text AS product_id,
    bi.name_pt AS name_pt,
    bi.name_en AS name_en,
    SUM(bi.quantity)::bigint AS quantity,
    SUM(bi.line_total_cents)::bigint AS net_cents
FROM bills b
JOIN bill_items bi ON bi.bill_id = b.id
JOIN unnest(sqlc.arg(restaurant_ids)::uuid[]) WITH ORDINALITY AS rr(restaurant_id, ord) ON b.restaurant_id = rr.restaurant_id
JOIN unnest(sqlc.arg(range_starts)::timestamptz[]) WITH ORDINALITY AS rs(range_start, ord) ON rs.ord = rr.ord
JOIN unnest(sqlc.arg(range_ends)::timestamptz[]) WITH ORDINALITY AS re(range_end, ord) ON re.ord = rr.ord
WHERE b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= rs.range_start
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < re.range_end
GROUP BY b.restaurant_id, COALESCE(bi.product_id::text, ''), bi.name_pt, bi.name_en
ORDER BY b.restaurant_id, SUM(bi.quantity) DESC, SUM(bi.line_total_cents) DESC, bi.name_pt;

-- name: ReportHourlyForRestaurants :many
SELECT
    b.restaurant_id,
    EXTRACT(HOUR FROM COALESCE(b.closed_at, b.updated_at, b.created_at) AT TIME ZONE rt.timezone)::int AS hour_of_day,
    COALESCE(SUM(b.total_cents), 0)::bigint AS net_cents,
    COUNT(*)::bigint AS bills
FROM bills b
JOIN unnest(sqlc.arg(restaurant_ids)::uuid[]) WITH ORDINALITY AS rr(restaurant_id, ord) ON b.restaurant_id = rr.restaurant_id
JOIN unnest(sqlc.arg(range_starts)::timestamptz[]) WITH ORDINALITY AS rs(range_start, ord) ON rs.ord = rr.ord
JOIN unnest(sqlc.arg(range_ends)::timestamptz[]) WITH ORDINALITY AS re(range_end, ord) ON re.ord = rr.ord
JOIN unnest(sqlc.arg(timezones)::text[]) WITH ORDINALITY AS rt(timezone, ord) ON rt.ord = rr.ord
WHERE b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= rs.range_start
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < re.range_end
GROUP BY b.restaurant_id, rt.timezone, 2
ORDER BY b.restaurant_id, 2;

-- name: ReportWeekdayForRestaurants :many
SELECT
    b.restaurant_id,
    EXTRACT(DOW FROM COALESCE(b.closed_at, b.updated_at, b.created_at) AT TIME ZONE rt.timezone)::int AS weekday,
    COALESCE(SUM(b.total_cents), 0)::bigint AS net_cents,
    COUNT(*)::bigint AS bills
FROM bills b
JOIN unnest(sqlc.arg(restaurant_ids)::uuid[]) WITH ORDINALITY AS rr(restaurant_id, ord) ON b.restaurant_id = rr.restaurant_id
JOIN unnest(sqlc.arg(range_starts)::timestamptz[]) WITH ORDINALITY AS rs(range_start, ord) ON rs.ord = rr.ord
JOIN unnest(sqlc.arg(range_ends)::timestamptz[]) WITH ORDINALITY AS re(range_end, ord) ON re.ord = rr.ord
JOIN unnest(sqlc.arg(timezones)::text[]) WITH ORDINALITY AS rt(timezone, ord) ON rt.ord = rr.ord
WHERE b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= rs.range_start
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < re.range_end
GROUP BY b.restaurant_id, rt.timezone, 2
ORDER BY b.restaurant_id, 2;

-- name: ReportChannelForRestaurants :many
SELECT
    b.restaurant_id,
    b.type AS bill_type,
    COUNT(*)::bigint AS bills,
    COALESCE(SUM(b.total_cents), 0)::bigint AS net_cents
FROM bills b
JOIN unnest(sqlc.arg(restaurant_ids)::uuid[]) WITH ORDINALITY AS rr(restaurant_id, ord) ON b.restaurant_id = rr.restaurant_id
JOIN unnest(sqlc.arg(range_starts)::timestamptz[]) WITH ORDINALITY AS rs(range_start, ord) ON rs.ord = rr.ord
JOIN unnest(sqlc.arg(range_ends)::timestamptz[]) WITH ORDINALITY AS re(range_end, ord) ON re.ord = rr.ord
WHERE b.status IN ('paid', 'closed')
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) >= rs.range_start
  AND COALESCE(b.closed_at, b.updated_at, b.created_at) < re.range_end
GROUP BY b.restaurant_id, b.type
ORDER BY b.restaurant_id, b.type;
