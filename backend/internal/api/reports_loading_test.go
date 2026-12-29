package api

import (
	"context"
	"net/http"
	"reflect"
	"sort"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"pos-platform/backend/internal/database/sqlc"
)

type reportItemFixture struct {
	lineTotalCents int64
	vatRateBps     int32
}

type reportBillFixture struct {
	id           uuid.UUID
	restaurantID uuid.UUID
	status       string
	subtotal     int64
	discount     int64
	vat          int64
	total        int64
	paid         int64
	createdAt    time.Time
	updatedAt    time.Time
	closedAt     *time.Time
	items        []reportItemFixture
}

func insertReportBill(t *testing.T, pool *pgxpool.Pool, f reportBillFixture) {
	t.Helper()
	ctx := context.Background()
	if _, err := pool.Exec(ctx, `
		INSERT INTO bills (id, restaurant_id, type, status, subtotal_cents, discount_cents, vat_cents, total_cents, paid_cents, created_at, updated_at, closed_at)
		VALUES ($1, $2, 'dine_in', $3, $4, $5, $6, $7, $8, $9, $10, $11)
	`, f.id, f.restaurantID, f.status, f.subtotal, f.discount, f.vat, f.total, f.paid, f.createdAt, f.updatedAt, f.closedAt); err != nil {
		t.Fatalf("insert report bill: %v", err)
	}
	for i, item := range f.items {
		if _, err := pool.Exec(ctx, `
			INSERT INTO bill_items (bill_id, name_pt, name_en, quantity, unit_price_cents, line_total_cents, vat_rate_bps, vat_cents)
			VALUES ($1, $2, $2, 1, $3, $3, $4, 0)
		`, f.id, "Item "+string(rune('A'+i)), item.lineTotalCents, item.vatRateBps); err != nil {
			t.Fatalf("insert report bill item: %v", err)
		}
	}
}

func legacyReportRowsForRestaurants(ctx context.Context, q *sqlc.Queries, restaurants []sqlc.Restaurant, fromDay, toDay time.Time, overrideLoc *time.Location) (map[uuid.UUID]*restaurantReportRows, error) {
	out := make(map[uuid.UUID]*restaurantReportRows, len(restaurants))
	for _, rest := range restaurants {
		boundaryLoc := restaurantLocation(rest)
		groupTZ := rest.Timezone
		if overrideLoc != nil {
			boundaryLoc = overrideLoc
			groupTZ = overrideLoc.String()
		}
		start, end := reportBoundsFor(fromDay, toDay, boundaryLoc)
		data := &restaurantReportRows{}

		billRows, err := q.ReportBillDailyTotals(ctx, sqlc.ReportBillDailyTotalsParams{
			Timezone: groupTZ, RestaurantID: rest.ID, RangeStart: reportTs(start), RangeEnd: reportTs(end),
		})
		if err != nil {
			return nil, err
		}
		for _, row := range billRows {
			data.billRows = append(data.billRows, sqlc.ReportBillDailyTotalsForRestaurantsRow{
				RestaurantID: rest.ID, LocalDate: row.LocalDate, GrossSalesCents: row.GrossSalesCents,
				DiscountCents: row.DiscountCents, NetSalesCents: row.NetSalesCents, VatCents: row.VatCents, PaidBills: row.PaidBills,
			})
		}

		paymentRows, err := q.ReportPaymentDailyByMethod(ctx, sqlc.ReportPaymentDailyByMethodParams{
			Timezone: groupTZ, RestaurantID: rest.ID, RangeStart: reportTs(start), RangeEnd: reportTs(end),
		})
		if err != nil {
			return nil, err
		}
		for _, row := range paymentRows {
			data.paymentRows = append(data.paymentRows, sqlc.ReportPaymentDailyByMethodForRestaurantsRow{
				RestaurantID: rest.ID, LocalDate: row.LocalDate, Method: row.Method, PaymentsCents: row.PaymentsCents,
			})
		}

		refundRows, err := q.ReportRefundDailyByMethod(ctx, sqlc.ReportRefundDailyByMethodParams{
			Timezone: groupTZ, RestaurantID: rest.ID, RangeStart: start, RangeEnd: end,
		})
		if err != nil {
			return nil, err
		}
		for _, row := range refundRows {
			data.refundRows = append(data.refundRows, sqlc.ReportRefundDailyByMethodForRestaurantsRow{
				RestaurantID: rest.ID, LocalDate: row.LocalDate, Method: row.Method, RefundsCents: row.RefundsCents,
			})
		}

		itemRows, err := q.ReportSettledBillItems(ctx, sqlc.ReportSettledBillItemsParams{
			RestaurantID: rest.ID, RangeStart: reportTs(start), RangeEnd: reportTs(end),
		})
		if err != nil {
			return nil, err
		}
		type billRateKey struct {
			billID uuid.UUID
			rate   int32
		}
		billTotals := map[uuid.UUID]int64{}
		rateTotals := map[billRateKey]int64{}
		for _, row := range itemRows {
			billTotals[row.BillID] = row.BillTotalCents
			rateTotals[billRateKey{billID: row.BillID, rate: row.VatRateBps}] += row.LineTotalCents
		}
		keys := make([]billRateKey, 0, len(rateTotals))
		for key := range rateTotals {
			keys = append(keys, key)
		}
		sort.Slice(keys, func(i, j int) bool {
			if keys[i].billID != keys[j].billID {
				return keys[i].billID.String() < keys[j].billID.String()
			}
			return keys[i].rate < keys[j].rate
		})
		for _, key := range keys {
			data.itemRows = append(data.itemRows, sqlc.ReportSettledBillItemsForRestaurantsRow{
				RestaurantID: rest.ID, BillID: key.billID, BillTotalCents: billTotals[key.billID],
				VatRateBps: key.rate, LineTotalCents: rateTotals[key],
			})
		}

		shiftRows, err := q.ReportShifts(ctx, sqlc.ReportShiftsParams{
			RestaurantID: rest.ID, RangeStart: reportTs(start), RangeEnd: end,
		})
		if err != nil {
			return nil, err
		}
		for _, row := range shiftRows {
			data.shiftRows = append(data.shiftRows, sqlc.ReportShiftsForRestaurantsRow{
				ID: row.ID, RestaurantID: rest.ID, Status: row.Status, OpenedBy: row.OpenedBy, OpenedAt: row.OpenedAt,
				OpeningFloatCents: row.OpeningFloatCents, CountedClosingCents: row.CountedClosingCents,
				ExpectedClosingCents: row.ExpectedClosingCents, DifferenceCents: row.DifferenceCents,
				ClosedBy: row.ClosedBy, ClosedAt: row.ClosedAt, Notes: row.Notes,
				OpenedByName: row.OpenedByName, ClosedByName: row.ClosedByName, CashSalesCents: row.CashSalesCents,
				CashRefundsCents: row.CashRefundsCents, PayInCents: row.PayInCents, PayOutCents: row.PayOutCents,
			})
		}
		out[rest.ID] = data
	}
	return out, nil
}

func TestRestaurantReportBatchMatchesLegacyAndReducesQueries(t *testing.T) {
	env := newIntegrationEnv(t)
	ctx := context.Background()

	hours := make([]map[string]any, 0, 14)
	for day := 0; day <= 6; day++ {
		hours = append(hours,
			map[string]any{"day_of_week": day, "service": "lunch", "opens_at": "09:00", "closes_at": "12:00", "closed": false},
			map[string]any{"day_of_week": day, "service": "dinner", "opens_at": "17:00", "closes_at": "23:00", "closed": false},
		)
	}
	secondRaw := env.request(http.MethodPost, "/api/v1/restaurants", map[string]any{
		"name":                 "Second Bistro",
		"address":              "Second Street 2",
		"phone":                "+1 555 0100",
		"email":                "second@example.test",
		"currency":             "EUR",
		"timezone":             "America/New_York",
		"takeaway_enabled":     true,
		"reservations_enabled": true,
		"qr_ordering_enabled":  false,
		"opening_hours":        hours,
	}, true, http.StatusCreated)
	second := decodeJSONBody[restaurantDetailDTO](t, secondRaw)

	r1 := uuid.MustParse(env.restaurantID)
	r2 := uuid.MustParse(second.ID)
	nyLoc, err := time.LoadLocation("America/New_York")
	if err != nil {
		t.Fatalf("load New York location: %v", err)
	}
	now := time.Now().UTC()
	fromDay := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, time.UTC).AddDate(0, 0, -2)
	toDay := fromDay.AddDate(0, 0, 2)

	var ownerID uuid.UUID
	if err := env.pool.QueryRow(ctx, `SELECT id FROM users LIMIT 1`).Scan(&ownerID); err != nil {
		t.Fatalf("load owner user: %v", err)
	}

	closedAt := func(v time.Time) *time.Time { return &v }
	billA := uuid.New()
	billB := uuid.New()
	billBoundaryStart := uuid.New()
	billBoundaryEnd := uuid.New()
	billOpen := uuid.New()
	billE := uuid.New()
	billG := uuid.New()
	billOutside := uuid.New()

	insertReportBill(t, env.pool, reportBillFixture{
		id: billA, restaurantID: r1, status: "paid", subtotal: 10000, discount: 500, vat: 1800, total: 9500, paid: 9500,
		createdAt: fromDay.Add(7 * time.Hour), updatedAt: fromDay.Add(23*time.Hour + 30*time.Minute),
		closedAt: closedAt(fromDay.Add(23*time.Hour + 30*time.Minute)),
		items:    []reportItemFixture{{6000, 2300}, {4000, 1300}},
	})
	insertReportBill(t, env.pool, reportBillFixture{
		id: billB, restaurantID: r1, status: "closed", subtotal: 3000, vat: 500, total: 3000, paid: 3000,
		createdAt: fromDay.Add(24*time.Hour + 11*time.Hour), updatedAt: fromDay.Add(24*time.Hour + 12*time.Hour),
		items: []reportItemFixture{{3000, 1300}},
	})
	insertReportBill(t, env.pool, reportBillFixture{
		id: billBoundaryStart, restaurantID: r1, status: "paid", subtotal: 1500, total: 1500, paid: 1500,
		createdAt: fromDay, updatedAt: fromDay, closedAt: closedAt(fromDay),
		items: []reportItemFixture{{1500, 2300}},
	})
	insertReportBill(t, env.pool, reportBillFixture{
		id: billBoundaryEnd, restaurantID: r1, status: "paid", subtotal: 9999, total: 9999, paid: 9999,
		createdAt: toDay.Add(24 * time.Hour), updatedAt: toDay.Add(24 * time.Hour), closedAt: closedAt(toDay.Add(24 * time.Hour)),
		items: []reportItemFixture{{9999, 2300}},
	})
	insertReportBill(t, env.pool, reportBillFixture{
		id: billOpen, restaurantID: r1, status: "open", subtotal: 8888, total: 8888,
		createdAt: fromDay.Add(9 * time.Hour), updatedAt: fromDay.Add(9 * time.Hour),
		items: []reportItemFixture{{8888, 2300}},
	})
	eClosedNY := time.Date(toDay.Year(), toDay.Month(), toDay.Day(), 23, 30, 0, 0, nyLoc)
	insertReportBill(t, env.pool, reportBillFixture{
		id: billE, restaurantID: r2, status: "paid", subtotal: 20000, discount: 1000, vat: 3500, total: 19000, paid: 19000,
		createdAt: eClosedNY.Add(-5 * time.Hour), updatedAt: eClosedNY, closedAt: closedAt(eClosedNY),
		items: []reportItemFixture{{12000, 2300}, {7000, 1300}},
	})
	gClosedNY := time.Date(fromDay.Year(), fromDay.Month(), fromDay.Day(), 23, 30, 0, 0, nyLoc)
	insertReportBill(t, env.pool, reportBillFixture{
		id: billG, restaurantID: r2, status: "paid", subtotal: 5000, vat: 900, total: 5000, paid: 5000,
		createdAt: gClosedNY.Add(-2 * time.Hour), updatedAt: gClosedNY, closedAt: closedAt(gClosedNY),
		items: []reportItemFixture{{5000, 1300}},
	})
	outsideNY := time.Date(fromDay.Year(), fromDay.Month(), fromDay.Day(), 0, 0, 0, 0, nyLoc).Add(-time.Hour)
	insertReportBill(t, env.pool, reportBillFixture{
		id: billOutside, restaurantID: r2, status: "paid", subtotal: 7000, vat: 1000, total: 7000, paid: 7000,
		createdAt: outsideNY.Add(-time.Hour), updatedAt: outsideNY, closedAt: closedAt(outsideNY),
		items: []reportItemFixture{{7000, 2300}},
	})

	shift1 := uuid.New()
	if _, err := env.pool.Exec(ctx, `
		INSERT INTO cash_shifts (id, restaurant_id, status, opened_by, opened_at, opening_float_cents, closed_by, closed_at, expected_closing_cents, counted_closing_cents, difference_cents, notes)
		VALUES ($1, $2, 'closed', $3, $4, 5000, $3, $5, 16000, 16000, 0, 'Day shift')
	`, shift1, r1, ownerID, fromDay.Add(7*time.Hour), fromDay.Add(25*time.Hour)); err != nil {
		t.Fatalf("insert shift 1: %v", err)
	}
	shift2 := uuid.New()
	nyShiftOpen := time.Date(toDay.Year(), toDay.Month(), toDay.Day(), 8, 0, 0, 0, nyLoc)
	nyShiftClose := time.Date(toDay.Year(), toDay.Month(), toDay.Day()+1, 2, 0, 0, 0, nyLoc)
	if _, err := env.pool.Exec(ctx, `
		INSERT INTO cash_shifts (id, restaurant_id, status, opened_by, opened_at, opening_float_cents, closed_by, closed_at)
		VALUES ($1, $2, 'closed', $3, $4, 10000, $3, $5)
	`, shift2, r2, ownerID, nyShiftOpen, nyShiftClose); err != nil {
		t.Fatalf("insert shift 2: %v", err)
	}
	for _, m := range []struct {
		shift uuid.UUID
		kind  string
		cents int64
	}{
		{shift1, "pay_in", 2000}, {shift1, "pay_out", 500},
		{shift2, "pay_in", 1500}, {shift2, "pay_out", 250},
	} {
		if _, err := env.pool.Exec(ctx, `
			INSERT INTO cash_movements (shift_id, movement_type, amount_cents, reason)
			VALUES ($1, $2, $3, 'test')
		`, m.shift, m.kind, m.cents); err != nil {
			t.Fatalf("insert cash movement: %v", err)
		}
	}

	paymentA := uuid.New()
	paymentB := uuid.New()
	paymentH := uuid.New()
	paymentECash := uuid.New()
	paymentECard := uuid.New()
	paymentG := uuid.New()
	for _, p := range []struct {
		id      uuid.UUID
		bill    uuid.UUID
		rest    uuid.UUID
		shift   *uuid.UUID
		method  string
		cents   int64
		created time.Time
	}{
		{paymentA, billA, r1, &shift1, "cash", 9500, fromDay.Add(23*time.Hour + 30*time.Minute)},
		{paymentB, billB, r1, nil, "card", 3000, fromDay.Add(24*time.Hour + 12*time.Hour)},
		{paymentH, billBoundaryStart, r1, nil, "mb_way", 1500, fromDay},
		{paymentECash, billE, r2, &shift2, "cash", 4000, eClosedNY},
		{paymentECard, billE, r2, &shift2, "card", 15000, eClosedNY},
		{paymentG, billG, r2, nil, "mb_way", 5000, gClosedNY},
	} {
		if _, err := env.pool.Exec(ctx, `
			INSERT INTO payments (id, bill_id, restaurant_id, shift_id, method, amount_cents, idempotency_key, created_at)
			VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
		`, p.id, p.bill, p.rest, p.shift, p.method, p.cents, uuid.NewString(), p.created); err != nil {
			t.Fatalf("insert payment: %v", err)
		}
	}
	for _, rf := range []struct {
		payment uuid.UUID
		bill    uuid.UUID
		rest    uuid.UUID
		shift   uuid.UUID
		cents   int64
		created time.Time
	}{
		{paymentA, billA, r1, shift1, 1000, fromDay.Add(8 * time.Hour)},
		{paymentECard, billE, r2, shift2, 1500, time.Date(toDay.Year(), toDay.Month(), toDay.Day(), 23, 55, 0, 0, nyLoc)},
	} {
		if _, err := env.pool.Exec(ctx, `
			INSERT INTO refunds (payment_id, bill_id, restaurant_id, shift_id, amount_cents, reason, authorized_by, idempotency_key, created_at)
			VALUES ($1, $2, $3, $4, $5, 'test refund', 'manager', $6, $7)
		`, rf.payment, rf.bill, rf.rest, rf.shift, rf.cents, uuid.NewString(), rf.created); err != nil {
			t.Fatalf("insert refund: %v", err)
		}
	}

	q := sqlc.New(env.pool)
	var orgID uuid.UUID
	if err := env.pool.QueryRow(ctx, `SELECT organization_id FROM restaurants WHERE id = $1`, r1).Scan(&orgID); err != nil {
		t.Fatalf("load organization id: %v", err)
	}
	restaurants, err := q.ListRestaurantsByOrganization(ctx, orgID)
	if err != nil {
		t.Fatalf("list restaurants: %v", err)
	}
	if len(restaurants) != 2 {
		t.Fatalf("expected 2 restaurants, got %d", len(restaurants))
	}

	tokyoLoc, err := time.LoadLocation("Asia/Tokyo")
	if err != nil {
		t.Fatalf("load Tokyo location: %v", err)
	}
	for _, tc := range []struct {
		name     string
		override *time.Location
	}{
		{name: "per-restaurant-timezone"},
		{name: "override-timezone", override: tokyoLoc},
	} {
		t.Run(tc.name, func(t *testing.T) {
			legacyCounter := &countingDBTX{db: env.pool}
			legacy, err := legacyReportRowsForRestaurants(ctx, sqlc.New(legacyCounter), restaurants, fromDay, toDay, tc.override)
			if err != nil {
				t.Fatalf("legacy report rows: %v", err)
			}
			optimizedCounter := &countingDBTX{db: env.pool}
			optimized, err := loadRestaurantReportRows(ctx, sqlc.New(optimizedCounter), restaurants, fromDay, toDay, tc.override)
			if err != nil {
				t.Fatalf("batched report rows: %v", err)
			}
			if legacyCounter.count != 10 {
				t.Fatalf("legacy query count = %d, want 10", legacyCounter.count)
			}
			if optimizedCounter.count != 5 {
				t.Fatalf("batched query count = %d, want 5", optimizedCounter.count)
			}
			if !reflect.DeepEqual(optimized, legacy) {
				t.Fatalf("batched report rows differ from legacy:\nbatched=%+v\nlegacy=%+v", optimized, legacy)
			}
		})
	}

	reportRaw := env.request(http.MethodGet, "/api/v1/reports/sales?from="+fromDay.Format("2006-01-02")+"&to="+toDay.Format("2006-01-02"), nil, true, http.StatusOK)
	report := decodeJSONBody[salesReportDTO](t, reportRaw)
	if report.RestaurantCount != 2 || report.Timezone != "multi" || report.Currency != "EUR" {
		t.Fatalf("unexpected report header: count=%d timezone=%q currency=%q", report.RestaurantCount, report.Timezone, report.Currency)
	}
	wantSummary := salesReportSummaryDTO{
		GrossSalesCents: 39500, DiscountCents: 1500, NetSalesCents: 38000, VatCents: 6700,
		PaymentsCents: 38000, RefundsCents: 2500, NetReceivedCents: 35500, PaidBills: 5, AverageTicketCents: 7600,
	}
	if report.Summary != wantSummary {
		t.Fatalf("unexpected report summary: got %+v want %+v", report.Summary, wantSummary)
	}
	byRest := map[string]salesReportRestaurantDTO{}
	for _, row := range report.ByRestaurant {
		byRest[row.RestaurantID] = row
	}
	if row := byRest[r1.String()]; row.NetSalesCents != 14000 || row.PaymentsCents != 14000 || row.RefundsCents != 1000 || row.PaidBills != 3 || row.AverageTicketCents != 14000/3 {
		t.Fatalf("unexpected first restaurant report row: %+v", row)
	}
	if row := byRest[r2.String()]; row.NetSalesCents != 24000 || row.PaymentsCents != 24000 || row.RefundsCents != 1500 || row.PaidBills != 2 || row.AverageTicketCents != 12000 {
		t.Fatalf("unexpected second restaurant report row: %+v", row)
	}
	methods := map[string]salesReportPaymentMethodDTO{}
	for _, row := range report.ByPaymentMethod {
		methods[row.Method] = row
	}
	wantMethods := map[string]salesReportPaymentMethodDTO{
		"cash":   {Method: "cash", PaymentsCents: 13500, RefundsCents: 1000, NetCents: 12500},
		"card":   {Method: "card", PaymentsCents: 18000, RefundsCents: 1500, NetCents: 16500},
		"mb_way": {Method: "mb_way", PaymentsCents: 6500, RefundsCents: 0, NetCents: 6500},
	}
	if !reflect.DeepEqual(methods, wantMethods) {
		t.Fatalf("unexpected payment method rows: got %+v want %+v", methods, wantMethods)
	}
	var vatGross int64
	for _, row := range report.VatBreakdown {
		if row.NetCents+row.VatCents != row.GrossCents {
			t.Fatalf("VAT line inconsistent: %+v", row)
		}
		vatGross += row.GrossCents
	}
	if vatGross != 38000 {
		t.Fatalf("VAT gross total = %d, want 38000", vatGross)
	}
	if len(report.Shifts) != 2 {
		t.Fatalf("expected 2 shifts, got %d", len(report.Shifts))
	}
	shiftsByID := map[string]salesReportShiftDTO{}
	for _, sh := range report.Shifts {
		shiftsByID[sh.ID] = sh
	}
	if sh := shiftsByID[shift1.String()]; sh.CashSalesCents != 9500 || sh.CashRefundsCents != 1000 || sh.PayInCents != 2000 || sh.PayOutCents != 500 || sh.ExpectedClosingCents != 5000+9500-1000+2000-500 {
		t.Fatalf("unexpected first shift row: %+v", sh)
	}
	if sh := shiftsByID[shift2.String()]; sh.CashSalesCents != 4000 || sh.CashRefundsCents != 1500 || sh.PayInCents != 1500 || sh.PayOutCents != 250 || sh.ExpectedClosingCents != 10000+4000-1500+1500-250 {
		t.Fatalf("unexpected second shift row: %+v", sh)
	}

	analyticsRaw := env.request(http.MethodGet, "/api/v1/reports/analytics?from="+fromDay.Format("2006-01-02")+"&to="+toDay.Format("2006-01-02"), nil, true, http.StatusOK)
	analytics := decodeJSONBody[analyticsDTO](t, analyticsRaw)
	if analytics.RestaurantCount != 2 || analytics.Timezone != "multi" || analytics.Currency != "EUR" {
		t.Fatalf("unexpected analytics header: count=%d timezone=%q currency=%q", analytics.RestaurantCount, analytics.Timezone, analytics.Currency)
	}
	wantProducts := []analyticsProductDTO{
		{Name: "Item A", NameEn: "Item A", Quantity: 5, NetCents: 27500},
		{Name: "Item B", NameEn: "Item B", Quantity: 2, NetCents: 11000},
	}
	if !reflect.DeepEqual(analytics.TopProducts, wantProducts) {
		t.Fatalf("unexpected top products: got %+v want %+v", analytics.TopProducts, wantProducts)
	}
	if len(analytics.Hourly) != 24 || len(analytics.Weekday) != 7 {
		t.Fatalf("unexpected analytics bucket sizes: hourly=%d weekday=%d", len(analytics.Hourly), len(analytics.Weekday))
	}
	var hourlyNet, weekdayNet, weekdayBills int64
	for _, row := range analytics.Hourly {
		hourlyNet += row.NetCents
	}
	for _, row := range analytics.Weekday {
		weekdayNet += row.NetCents
		weekdayBills += row.Bills
	}
	if hourlyNet != 38000 || weekdayNet != 38000 || weekdayBills != 5 {
		t.Fatalf("unexpected analytics totals: hourlyNet=%d weekdayNet=%d weekdayBills=%d", hourlyNet, weekdayNet, weekdayBills)
	}
	if row := analytics.Hourly[0]; row.NetCents != 1500 || row.Bills != 1 {
		t.Fatalf("unexpected hour 0 row: %+v", row)
	}
	if row := analytics.Hourly[12]; row.NetCents != 3000 || row.Bills != 1 {
		t.Fatalf("unexpected hour 12 row: %+v", row)
	}
	if row := analytics.Hourly[23]; row.NetCents != 33500 || row.Bills != 3 {
		t.Fatalf("unexpected hour 23 row: %+v", row)
	}
	wantChannels := []analyticsChannelDTO{
		{Type: "dine_in", Bills: 5, NetCents: 38000, AverageTicketCents: 7600},
		{Type: "takeaway", Bills: 0, NetCents: 0, AverageTicketCents: 0},
	}
	if !reflect.DeepEqual(analytics.Channels, wantChannels) {
		t.Fatalf("unexpected channels: got %+v want %+v", analytics.Channels, wantChannels)
	}
}
