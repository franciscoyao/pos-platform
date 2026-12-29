package api

import (
	"context"
	"net/http"
	"sort"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

type salesReportSummaryDTO struct {
	GrossSalesCents    int64 `json:"gross_sales_cents"`
	DiscountCents      int64 `json:"discount_cents"`
	NetSalesCents      int64 `json:"net_sales_cents"`
	VatCents           int64 `json:"vat_cents"`
	PaymentsCents      int64 `json:"payments_cents"`
	RefundsCents       int64 `json:"refunds_cents"`
	NetReceivedCents   int64 `json:"net_received_cents"`
	PaidBills          int64 `json:"paid_bills"`
	AverageTicketCents int64 `json:"average_ticket_cents"`
}

type salesReportDayDTO struct {
	Date             string `json:"date"`
	GrossSalesCents  int64  `json:"gross_sales_cents"`
	DiscountCents    int64  `json:"discount_cents"`
	NetSalesCents    int64  `json:"net_sales_cents"`
	VatCents         int64  `json:"vat_cents"`
	PaymentsCents    int64  `json:"payments_cents"`
	RefundsCents     int64  `json:"refunds_cents"`
	NetReceivedCents int64  `json:"net_received_cents"`
	PaidBills        int64  `json:"paid_bills"`
}

type salesReportRestaurantDTO struct {
	RestaurantID       string `json:"restaurant_id"`
	RestaurantName     string `json:"restaurant_name"`
	Timezone           string `json:"timezone"`
	GrossSalesCents    int64  `json:"gross_sales_cents"`
	DiscountCents      int64  `json:"discount_cents"`
	NetSalesCents      int64  `json:"net_sales_cents"`
	VatCents           int64  `json:"vat_cents"`
	PaymentsCents      int64  `json:"payments_cents"`
	RefundsCents       int64  `json:"refunds_cents"`
	NetReceivedCents   int64  `json:"net_received_cents"`
	PaidBills          int64  `json:"paid_bills"`
	AverageTicketCents int64  `json:"average_ticket_cents"`
}

type salesReportPaymentMethodDTO struct {
	Method        string `json:"method"`
	PaymentsCents int64  `json:"payments_cents"`
	RefundsCents  int64  `json:"refunds_cents"`
	NetCents      int64  `json:"net_cents"`
}

type salesReportVatDTO struct {
	RateBps    int32 `json:"rate_bps"`
	GrossCents int64 `json:"gross_cents"`
	NetCents   int64 `json:"net_cents"`
	VatCents   int64 `json:"vat_cents"`
}

type salesReportShiftDTO struct {
	ID                           string     `json:"id"`
	RestaurantID                 string     `json:"restaurant_id"`
	RestaurantName               string     `json:"restaurant_name"`
	Status                       string     `json:"status"`
	OpenedBy                     *string    `json:"opened_by"`
	OpenedByName                 string     `json:"opened_by_name"`
	OpenedAt                     time.Time  `json:"opened_at"`
	ClosedBy                     *string    `json:"closed_by"`
	ClosedByName                 string     `json:"closed_by_name"`
	ClosedAt                     *time.Time `json:"closed_at"`
	OpeningFloatCents            int64      `json:"opening_float_cents"`
	CashSalesCents               int64      `json:"cash_sales_cents"`
	CashRefundsCents             int64      `json:"cash_refunds_cents"`
	PayInCents                   int64      `json:"pay_in_cents"`
	PayOutCents                  int64      `json:"pay_out_cents"`
	ExpectedClosingCents         int64      `json:"expected_closing_cents"`
	RecordedExpectedClosingCents *int64     `json:"recorded_expected_closing_cents"`
	CountedClosingCents          *int64     `json:"counted_closing_cents"`
	DifferenceCents              *int64     `json:"difference_cents"`
	Notes                        string     `json:"notes"`
}

type salesReportDTO struct {
	RestaurantID    *string                       `json:"restaurant_id"`
	RestaurantCount int                           `json:"restaurant_count"`
	From            string                        `json:"from"`
	To              string                        `json:"to"`
	Timezone        string                        `json:"timezone"`
	Currency        string                        `json:"currency"`
	GeneratedAt     time.Time                     `json:"generated_at"`
	Summary         salesReportSummaryDTO         `json:"summary"`
	Daily           []salesReportDayDTO           `json:"daily"`
	ByRestaurant    []salesReportRestaurantDTO    `json:"by_restaurant"`
	ByPaymentMethod []salesReportPaymentMethodDTO `json:"by_payment_method"`
	VatBreakdown    []salesReportVatDTO           `json:"vat_breakdown"`
	Shifts          []salesReportShiftDTO         `json:"shifts"`
}

type reportAccumulator struct {
	GrossSalesCents int64
	DiscountCents   int64
	NetSalesCents   int64
	VatCents        int64
	PaymentsCents   int64
	RefundsCents    int64
	PaidBills       int64
}

func (a *reportAccumulator) add(other reportAccumulator) {
	a.GrossSalesCents += other.GrossSalesCents
	a.DiscountCents += other.DiscountCents
	a.NetSalesCents += other.NetSalesCents
	a.VatCents += other.VatCents
	a.PaymentsCents += other.PaymentsCents
	a.RefundsCents += other.RefundsCents
	a.PaidBills += other.PaidBills
}

func reportAverageTicket(netSales, paidBills int64) int64 {
	if paidBills <= 0 {
		return 0
	}
	return netSales / paidBills
}

func parseReportDate(raw, field string) (time.Time, error) {
	parsed, err := time.ParseInLocation("2006-01-02", strings.TrimSpace(raw), time.UTC)
	if err != nil {
		return time.Time{}, errUnprocessable(field + " must use YYYY-MM-DD")
	}
	return parsed, nil
}

func reportDateRange(fromRaw, toRaw string, loc *time.Location) (time.Time, time.Time, error) {
	now := time.Now().In(loc)
	today := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, time.UTC)
	fromDay := today.AddDate(0, 0, -6)
	toDay := today
	if strings.TrimSpace(fromRaw) != "" {
		parsed, err := parseReportDate(fromRaw, "from")
		if err != nil {
			return time.Time{}, time.Time{}, err
		}
		fromDay = parsed
	}
	if strings.TrimSpace(toRaw) != "" {
		parsed, err := parseReportDate(toRaw, "to")
		if err != nil {
			return time.Time{}, time.Time{}, err
		}
		toDay = parsed
	}
	if toDay.Before(fromDay) {
		return time.Time{}, time.Time{}, errUnprocessable("to must be on or after from")
	}
	if int(toDay.Sub(fromDay).Hours()/24)+1 > 366 {
		return time.Time{}, time.Time{}, errUnprocessable("date range must be 366 days or fewer")
	}
	return fromDay, toDay, nil
}

func reportDateStrings(from, to time.Time) []string {
	dates := make([]string, 0, int(to.Sub(from).Hours()/24)+1)
	for day := from; !day.After(to); day = day.AddDate(0, 0, 1) {
		dates = append(dates, day.Format("2006-01-02"))
	}
	return dates
}

func reportBoundsFor(fromDay, toDay time.Time, loc *time.Location) (time.Time, time.Time) {
	start := time.Date(fromDay.Year(), fromDay.Month(), fromDay.Day(), 0, 0, 0, 0, loc)
	end := time.Date(toDay.Year(), toDay.Month(), toDay.Day(), 0, 0, 0, 0, loc).AddDate(0, 0, 1)
	return start, end
}

func reportTs(t time.Time) pgtype.Timestamptz {
	return pgtype.Timestamptz{Time: t, Valid: true}
}

type restaurantReportRows struct {
	billRows    []sqlc.ReportBillDailyTotalsForRestaurantsRow
	paymentRows []sqlc.ReportPaymentDailyByMethodForRestaurantsRow
	refundRows  []sqlc.ReportRefundDailyByMethodForRestaurantsRow
	itemRows    []sqlc.ReportSettledBillItemsForRestaurantsRow
	shiftRows   []sqlc.ReportShiftsForRestaurantsRow
}

func loadRestaurantReportRows(ctx context.Context, q *sqlc.Queries, restaurants []sqlc.Restaurant, fromDay, toDay time.Time, overrideLoc *time.Location) (map[uuid.UUID]*restaurantReportRows, error) {
	out := make(map[uuid.UUID]*restaurantReportRows, len(restaurants))
	if len(restaurants) == 0 {
		return out, nil
	}
	ids := make([]uuid.UUID, 0, len(restaurants))
	starts := make([]time.Time, 0, len(restaurants))
	ends := make([]time.Time, 0, len(restaurants))
	timezones := make([]string, 0, len(restaurants))
	for _, rest := range restaurants {
		boundaryLoc := restaurantLocation(rest)
		groupTZ := rest.Timezone
		if overrideLoc != nil {
			boundaryLoc = overrideLoc
			groupTZ = overrideLoc.String()
		}
		start, end := reportBoundsFor(fromDay, toDay, boundaryLoc)
		ids = append(ids, rest.ID)
		starts = append(starts, start)
		ends = append(ends, end)
		timezones = append(timezones, groupTZ)
		out[rest.ID] = &restaurantReportRows{}
	}
	billRows, err := q.ReportBillDailyTotalsForRestaurants(ctx, sqlc.ReportBillDailyTotalsForRestaurantsParams{
		RestaurantIds: ids, RangeStarts: starts, RangeEnds: ends, Timezones: timezones,
	})
	if err != nil {
		return nil, err
	}
	for _, row := range billRows {
		if data := out[row.RestaurantID]; data != nil {
			data.billRows = append(data.billRows, row)
		}
	}
	paymentRows, err := q.ReportPaymentDailyByMethodForRestaurants(ctx, sqlc.ReportPaymentDailyByMethodForRestaurantsParams{
		RestaurantIds: ids, RangeStarts: starts, RangeEnds: ends, Timezones: timezones,
	})
	if err != nil {
		return nil, err
	}
	for _, row := range paymentRows {
		if data := out[row.RestaurantID]; data != nil {
			data.paymentRows = append(data.paymentRows, row)
		}
	}
	refundRows, err := q.ReportRefundDailyByMethodForRestaurants(ctx, sqlc.ReportRefundDailyByMethodForRestaurantsParams{
		RestaurantIds: ids, RangeStarts: starts, RangeEnds: ends, Timezones: timezones,
	})
	if err != nil {
		return nil, err
	}
	for _, row := range refundRows {
		if data := out[row.RestaurantID]; data != nil {
			data.refundRows = append(data.refundRows, row)
		}
	}
	itemRows, err := q.ReportSettledBillItemsForRestaurants(ctx, sqlc.ReportSettledBillItemsForRestaurantsParams{
		RestaurantIds: ids, RangeStarts: starts, RangeEnds: ends,
	})
	if err != nil {
		return nil, err
	}
	for _, row := range itemRows {
		if data := out[row.RestaurantID]; data != nil {
			data.itemRows = append(data.itemRows, row)
		}
	}
	shiftRows, err := q.ReportShiftsForRestaurants(ctx, sqlc.ReportShiftsForRestaurantsParams{
		RestaurantIds: ids, RangeStarts: starts, RangeEnds: ends,
	})
	if err != nil {
		return nil, err
	}
	for _, row := range shiftRows {
		if data := out[row.RestaurantID]; data != nil {
			data.shiftRows = append(data.shiftRows, row)
		}
	}
	return out, nil
}

func (s *server) reportRestaurants(ctx context.Context, user *authContext, restaurantID string) ([]sqlc.Restaurant, error) {
	if strings.TrimSpace(restaurantID) != "" {
		id, err := parseUUID(restaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, id, adminRole...)
		if err != nil {
			return nil, err
		}
		return []sqlc.Restaurant{*rest}, nil
	}
	all, err := s.q.ListRestaurantsByOrganization(ctx, user.OrganizationID)
	if err != nil {
		return nil, err
	}
	allowed := map[uuid.UUID]bool{}
	if !user.IsOwner {
		memberships, err := s.q.ListMembershipsByUser(ctx, user.UserID)
		if err != nil {
			return nil, err
		}
		for _, m := range memberships {
			if m.Role == "owner" || m.Role == "manager" {
				allowed[m.RestaurantID] = true
			}
		}
	}
	out := make([]sqlc.Restaurant, 0, len(all))
	for _, r := range all {
		if r.ArchivedAt.Valid {
			continue
		}
		if user.IsOwner || allowed[r.ID] {
			out = append(out, r)
		}
	}
	return out, nil
}

func (s *server) registerReports(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "getSalesReport",
		Method:      http.MethodGet,
		Path:        "/api/v1/reports/sales",
		Summary:     "Management sales report with daily, restaurant, payment, VAT and shift breakdowns",
		Tags:        []string{"reports"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `query:"restaurantId"`
		From         string `query:"from"`
		To           string `query:"to"`
		Timezone     string `query:"timezone"`
	}) (*struct{ Body salesReportDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restaurants, err := s.reportRestaurants(ctx, user, input.RestaurantID)
		if err != nil {
			return nil, err
		}
		restIDPtr := (*string)(nil)
		if strings.TrimSpace(input.RestaurantID) != "" && len(restaurants) == 1 {
			id := restaurants[0].ID.String()
			restIDPtr = &id
		}

		var overrideLoc *time.Location
		overrideName := ""
		if tzRaw := strings.TrimSpace(input.Timezone); tzRaw != "" {
			loc, err := time.LoadLocation(tzRaw)
			if err != nil {
				return nil, errUnprocessable("timezone must be a valid IANA timezone")
			}
			overrideLoc = loc
			overrideName = loc.String()
		}

		primaryLoc := time.UTC
		timezoneLabel := "UTC"
		if len(restaurants) > 0 {
			primaryLoc = restaurantLocation(restaurants[0])
			timezoneLabel = restaurants[0].Timezone
			if len(restaurants) > 1 {
				timezoneLabel = "multi"
			}
		}
		if overrideLoc != nil {
			primaryLoc = overrideLoc
			timezoneLabel = overrideName
		}
		fromDay, toDay, err := reportDateRange(input.From, input.To, primaryLoc)
		if err != nil {
			return nil, err
		}
		fromStr, toStr := fromDay.Format("2006-01-02"), toDay.Format("2006-01-02")

		currency := "EUR"
		if len(restaurants) > 0 {
			currency = restaurants[0].Currency
			for _, r := range restaurants[1:] {
				if r.Currency != currency {
					return nil, errUnprocessable("all selected restaurants must use the same currency for a consolidated report")
				}
			}
		}

		daily := map[string]*salesReportDayDTO{}
		dailyOrder := reportDateStrings(fromDay, toDay)
		for _, d := range dailyOrder {
			daily[d] = &salesReportDayDTO{Date: d}
		}
		ensureDay := func(date string) *salesReportDayDTO {
			if day, ok := daily[date]; ok {
				return day
			}
			day := &salesReportDayDTO{Date: date}
			daily[date] = day
			dailyOrder = append(dailyOrder, date)
			return day
		}

		methods := []string{"cash", "card", "mb_way"}
		methodRows := map[string]*salesReportPaymentMethodDTO{}
		for _, m := range methods {
			methodRows[m] = &salesReportPaymentMethodDTO{Method: m}
		}
		ensureMethod := func(method string) *salesReportPaymentMethodDTO {
			if row, ok := methodRows[method]; ok {
				return row
			}
			row := &salesReportPaymentMethodDTO{Method: method}
			methodRows[method] = row
			methods = append(methods, method)
			return row
		}

		byRestaurant := make([]salesReportRestaurantDTO, 0, len(restaurants))
		byRestaurantIndex := map[uuid.UUID]int{}
		for _, rest := range restaurants {
			byRestaurantIndex[rest.ID] = len(byRestaurant)
			byRestaurant = append(byRestaurant, salesReportRestaurantDTO{
				RestaurantID:   rest.ID.String(),
				RestaurantName: rest.Name,
				Timezone:       rest.Timezone,
			})
		}

		var totals reportAccumulator
		vatTotals := map[int32]*salesReportVatDTO{}
		shifts := make([]salesReportShiftDTO, 0)

		reportRows, err := loadRestaurantReportRows(ctx, s.q, restaurants, fromDay, toDay, overrideLoc)
		if err != nil {
			return nil, errInternal(err)
		}

		for _, rest := range restaurants {
			rows := reportRows[rest.ID]
			if rows == nil {
				rows = &restaurantReportRows{}
			}

			var acc reportAccumulator
			for _, row := range rows.billRows {
				acc.GrossSalesCents += row.GrossSalesCents
				acc.DiscountCents += row.DiscountCents
				acc.NetSalesCents += row.NetSalesCents
				acc.VatCents += row.VatCents
				acc.PaidBills += row.PaidBills
				day := ensureDay(row.LocalDate)
				day.GrossSalesCents += row.GrossSalesCents
				day.DiscountCents += row.DiscountCents
				day.NetSalesCents += row.NetSalesCents
				day.VatCents += row.VatCents
				day.PaidBills += row.PaidBills
			}

			for _, row := range rows.paymentRows {
				acc.PaymentsCents += row.PaymentsCents
				day := ensureDay(row.LocalDate)
				day.PaymentsCents += row.PaymentsCents
				method := ensureMethod(row.Method)
				method.PaymentsCents += row.PaymentsCents
			}

			for _, row := range rows.refundRows {
				acc.RefundsCents += row.RefundsCents
				day := ensureDay(row.LocalDate)
				day.RefundsCents += row.RefundsCents
				method := ensureMethod(row.Method)
				method.RefundsCents += row.RefundsCents
			}

			type billVatGroup struct {
				total   int64
				entries []billItemLike
			}
			byBill := map[uuid.UUID]*billVatGroup{}
			for _, row := range rows.itemRows {
				group := byBill[row.BillID]
				if group == nil {
					group = &billVatGroup{total: row.BillTotalCents}
					byBill[row.BillID] = group
				}
				group.entries = append(group.entries, billItemLike{rate: row.VatRateBps, line: row.LineTotalCents})
			}
			for _, group := range byBill {
				for _, line := range computeVatBreakdownFrom(group.entries, group.total) {
					entry := vatTotals[line.RateBps]
					if entry == nil {
						entry = &salesReportVatDTO{RateBps: line.RateBps}
						vatTotals[line.RateBps] = entry
					}
					entry.GrossCents += line.GrossCents
					entry.VatCents += line.VatCents
				}
			}

			for _, row := range rows.shiftRows {
				expected := row.OpeningFloatCents + row.CashSalesCents - row.CashRefundsCents + row.PayInCents - row.PayOutCents
				shifts = append(shifts, salesReportShiftDTO{
					ID: row.ID.String(), RestaurantID: rest.ID.String(), RestaurantName: rest.Name,
					Status: row.Status, OpenedBy: optionalUUIDPtr(row.OpenedBy), OpenedByName: row.OpenedByName,
					OpenedAt: row.OpenedAt.UTC(), ClosedBy: optionalUUIDPtr(row.ClosedBy), ClosedByName: row.ClosedByName,
					ClosedAt: optionalTime(row.ClosedAt), OpeningFloatCents: row.OpeningFloatCents,
					CashSalesCents: row.CashSalesCents, CashRefundsCents: row.CashRefundsCents,
					PayInCents: row.PayInCents, PayOutCents: row.PayOutCents,
					ExpectedClosingCents: expected, RecordedExpectedClosingCents: row.ExpectedClosingCents,
					CountedClosingCents: row.CountedClosingCents, DifferenceCents: row.DifferenceCents,
					Notes: row.Notes,
				})
			}

			idx := byRestaurantIndex[rest.ID]
			byRestaurant[idx].GrossSalesCents = acc.GrossSalesCents
			byRestaurant[idx].DiscountCents = acc.DiscountCents
			byRestaurant[idx].NetSalesCents = acc.NetSalesCents
			byRestaurant[idx].VatCents = acc.VatCents
			byRestaurant[idx].PaymentsCents = acc.PaymentsCents
			byRestaurant[idx].RefundsCents = acc.RefundsCents
			byRestaurant[idx].NetReceivedCents = acc.PaymentsCents - acc.RefundsCents
			byRestaurant[idx].PaidBills = acc.PaidBills
			byRestaurant[idx].AverageTicketCents = reportAverageTicket(acc.NetSalesCents, acc.PaidBills)
			totals.add(acc)
		}

		sort.Strings(dailyOrder)
		dailyRows := make([]salesReportDayDTO, 0, len(dailyOrder))
		for _, date := range dailyOrder {
			row := daily[date]
			row.NetReceivedCents = row.PaymentsCents - row.RefundsCents
			dailyRows = append(dailyRows, *row)
		}

		paymentRows := make([]salesReportPaymentMethodDTO, 0, len(methods))
		for _, m := range methods {
			row := methodRows[m]
			row.NetCents = row.PaymentsCents - row.RefundsCents
			paymentRows = append(paymentRows, *row)
		}

		vatRates := make([]int32, 0, len(vatTotals))
		for rate := range vatTotals {
			vatRates = append(vatRates, rate)
		}
		sort.Slice(vatRates, func(i, j int) bool { return vatRates[i] < vatRates[j] })
		vatRows := make([]salesReportVatDTO, 0, len(vatRates))
		for _, rate := range vatRates {
			row := vatTotals[rate]
			row.NetCents = row.GrossCents - row.VatCents
			vatRows = append(vatRows, *row)
		}

		sort.Slice(shifts, func(i, j int) bool {
			if !shifts[i].OpenedAt.Equal(shifts[j].OpenedAt) {
				return shifts[i].OpenedAt.Before(shifts[j].OpenedAt)
			}
			return shifts[i].ID < shifts[j].ID
		})

		summary := salesReportSummaryDTO{
			GrossSalesCents:    totals.GrossSalesCents,
			DiscountCents:      totals.DiscountCents,
			NetSalesCents:      totals.NetSalesCents,
			VatCents:           totals.VatCents,
			PaymentsCents:      totals.PaymentsCents,
			RefundsCents:       totals.RefundsCents,
			NetReceivedCents:   totals.PaymentsCents - totals.RefundsCents,
			PaidBills:          totals.PaidBills,
			AverageTicketCents: reportAverageTicket(totals.NetSalesCents, totals.PaidBills),
		}

		return &struct{ Body salesReportDTO }{Body: salesReportDTO{
			RestaurantID: restIDPtr, RestaurantCount: len(restaurants),
			From: fromStr, To: toStr, Timezone: timezoneLabel, Currency: currency,
			GeneratedAt: time.Now().UTC(), Summary: summary, Daily: dailyRows, ByRestaurant: byRestaurant,
			ByPaymentMethod: paymentRows, VatBreakdown: vatRows, Shifts: shifts,
		}}, nil
	})
}

const analyticsTopProductLimit = 10

type analyticsProductDTO struct {
	Name     string `json:"name"`
	NameEn   string `json:"name_en"`
	Quantity int64  `json:"quantity"`
	NetCents int64  `json:"net_cents"`
}

type analyticsHourDTO struct {
	Hour     int   `json:"hour"`
	NetCents int64 `json:"net_cents"`
	Bills    int64 `json:"bills"`
}

type analyticsWeekdayDTO struct {
	Weekday  int   `json:"weekday"`
	NetCents int64 `json:"net_cents"`
	Bills    int64 `json:"bills"`
}

type analyticsChannelDTO struct {
	Type               string `json:"type"`
	Bills              int64  `json:"bills"`
	NetCents           int64  `json:"net_cents"`
	AverageTicketCents int64  `json:"average_ticket_cents"`
}

type analyticsDTO struct {
	RestaurantID    *string               `json:"restaurant_id"`
	RestaurantCount int                   `json:"restaurant_count"`
	From            string                `json:"from"`
	To              string                `json:"to"`
	Timezone        string                `json:"timezone"`
	Currency        string                `json:"currency"`
	GeneratedAt     time.Time             `json:"generated_at"`
	TopProducts     []analyticsProductDTO `json:"top_products"`
	Hourly          []analyticsHourDTO    `json:"hourly"`
	Weekday         []analyticsWeekdayDTO `json:"weekday"`
	Channels        []analyticsChannelDTO `json:"channels"`
}

type restaurantAnalyticsRows struct {
	productRows []sqlc.ReportTopProductsForRestaurantsRow
	hourRows    []sqlc.ReportHourlyForRestaurantsRow
	weekdayRows []sqlc.ReportWeekdayForRestaurantsRow
	channelRows []sqlc.ReportChannelForRestaurantsRow
}

func loadRestaurantAnalyticsRows(ctx context.Context, q *sqlc.Queries, restaurants []sqlc.Restaurant, fromDay, toDay time.Time, overrideLoc *time.Location) (map[uuid.UUID]*restaurantAnalyticsRows, error) {
	out := make(map[uuid.UUID]*restaurantAnalyticsRows, len(restaurants))
	if len(restaurants) == 0 {
		return out, nil
	}
	ids := make([]uuid.UUID, 0, len(restaurants))
	starts := make([]time.Time, 0, len(restaurants))
	ends := make([]time.Time, 0, len(restaurants))
	timezones := make([]string, 0, len(restaurants))
	for _, rest := range restaurants {
		boundaryLoc := restaurantLocation(rest)
		groupTZ := rest.Timezone
		if overrideLoc != nil {
			boundaryLoc = overrideLoc
			groupTZ = overrideLoc.String()
		}
		start, end := reportBoundsFor(fromDay, toDay, boundaryLoc)
		ids = append(ids, rest.ID)
		starts = append(starts, start)
		ends = append(ends, end)
		timezones = append(timezones, groupTZ)
		out[rest.ID] = &restaurantAnalyticsRows{}
	}
	productRows, err := q.ReportTopProductsForRestaurants(ctx, sqlc.ReportTopProductsForRestaurantsParams{
		RestaurantIds: ids, RangeStarts: starts, RangeEnds: ends,
	})
	if err != nil {
		return nil, err
	}
	for _, row := range productRows {
		if data := out[row.RestaurantID]; data != nil {
			data.productRows = append(data.productRows, row)
		}
	}
	hourRows, err := q.ReportHourlyForRestaurants(ctx, sqlc.ReportHourlyForRestaurantsParams{
		RestaurantIds: ids, RangeStarts: starts, RangeEnds: ends, Timezones: timezones,
	})
	if err != nil {
		return nil, err
	}
	for _, row := range hourRows {
		if data := out[row.RestaurantID]; data != nil {
			data.hourRows = append(data.hourRows, row)
		}
	}
	weekdayRows, err := q.ReportWeekdayForRestaurants(ctx, sqlc.ReportWeekdayForRestaurantsParams{
		RestaurantIds: ids, RangeStarts: starts, RangeEnds: ends, Timezones: timezones,
	})
	if err != nil {
		return nil, err
	}
	for _, row := range weekdayRows {
		if data := out[row.RestaurantID]; data != nil {
			data.weekdayRows = append(data.weekdayRows, row)
		}
	}
	channelRows, err := q.ReportChannelForRestaurants(ctx, sqlc.ReportChannelForRestaurantsParams{
		RestaurantIds: ids, RangeStarts: starts, RangeEnds: ends,
	})
	if err != nil {
		return nil, err
	}
	for _, row := range channelRows {
		if data := out[row.RestaurantID]; data != nil {
			data.channelRows = append(data.channelRows, row)
		}
	}
	return out, nil
}

func (s *server) registerAnalytics(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "getSalesAnalytics",
		Method:      http.MethodGet,
		Path:        "/api/v1/reports/analytics",
		Summary:     "Settled-sales analytics: top products, hourly and weekday profiles, and channel mix",
		Tags:        []string{"reports"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `query:"restaurantId"`
		From         string `query:"from"`
		To           string `query:"to"`
		Timezone     string `query:"timezone"`
	}) (*struct{ Body analyticsDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restaurants, err := s.reportRestaurants(ctx, user, input.RestaurantID)
		if err != nil {
			return nil, err
		}
		restIDPtr := (*string)(nil)
		if strings.TrimSpace(input.RestaurantID) != "" && len(restaurants) == 1 {
			id := restaurants[0].ID.String()
			restIDPtr = &id
		}

		var overrideLoc *time.Location
		overrideName := ""
		if tzRaw := strings.TrimSpace(input.Timezone); tzRaw != "" {
			loc, err := time.LoadLocation(tzRaw)
			if err != nil {
				return nil, errUnprocessable("timezone must be a valid IANA timezone")
			}
			overrideLoc = loc
			overrideName = loc.String()
		}

		primaryLoc := time.UTC
		timezoneLabel := "UTC"
		if len(restaurants) > 0 {
			primaryLoc = restaurantLocation(restaurants[0])
			timezoneLabel = restaurants[0].Timezone
			if len(restaurants) > 1 {
				timezoneLabel = "multi"
			}
		}
		if overrideLoc != nil {
			primaryLoc = overrideLoc
			timezoneLabel = overrideName
		}
		fromDay, toDay, err := reportDateRange(input.From, input.To, primaryLoc)
		if err != nil {
			return nil, err
		}

		currency := "EUR"
		if len(restaurants) > 0 {
			currency = restaurants[0].Currency
			for _, r := range restaurants[1:] {
				if r.Currency != currency {
					return nil, errUnprocessable("all selected restaurants must use the same currency for a consolidated report")
				}
			}
		}

		rowsByRestaurant, err := loadRestaurantAnalyticsRows(ctx, s.q, restaurants, fromDay, toDay, overrideLoc)
		if err != nil {
			return nil, errInternal(err)
		}

		hourly := make([]analyticsHourDTO, 24)
		for i := range hourly {
			hourly[i].Hour = i
		}
		weekday := make([]analyticsWeekdayDTO, 7)
		for i := range weekday {
			weekday[i].Weekday = i
		}
		type productTotals struct {
			namePt   string
			nameEn   string
			quantity int64
			netCents int64
		}
		products := map[string]*productTotals{}
		productOrder := make([]string, 0)
		channels := map[string]*analyticsChannelDTO{}
		channelOrder := make([]string, 0, 2)
		ensureChannel := func(typ string) *analyticsChannelDTO {
			if entry, ok := channels[typ]; ok {
				return entry
			}
			entry := &analyticsChannelDTO{Type: typ}
			channels[typ] = entry
			channelOrder = append(channelOrder, typ)
			return entry
		}
		ensureChannel("dine_in")
		ensureChannel("takeaway")

		for _, rest := range restaurants {
			rows := rowsByRestaurant[rest.ID]
			if rows == nil {
				continue
			}
			for _, row := range rows.productRows {
				key := row.ProductID
				if key == "" {
					key = "name:" + strings.ToLower(strings.TrimSpace(row.NamePt))
				} else {
					key = "id:" + key
				}
				entry := products[key]
				if entry == nil {
					entry = &productTotals{namePt: row.NamePt, nameEn: row.NameEn}
					products[key] = entry
					productOrder = append(productOrder, key)
				}
				entry.quantity += row.Quantity
				entry.netCents += row.NetCents
				if entry.namePt == "" {
					entry.namePt = row.NamePt
				}
				if entry.nameEn == "" {
					entry.nameEn = row.NameEn
				}
			}
			for _, row := range rows.hourRows {
				if row.HourOfDay >= 0 && row.HourOfDay < 24 {
					hourly[row.HourOfDay].NetCents += row.NetCents
					hourly[row.HourOfDay].Bills += row.Bills
				}
			}
			for _, row := range rows.weekdayRows {
				if row.Weekday >= 0 && row.Weekday < 7 {
					weekday[row.Weekday].NetCents += row.NetCents
					weekday[row.Weekday].Bills += row.Bills
				}
			}
			for _, row := range rows.channelRows {
				entry := ensureChannel(row.BillType)
				entry.Bills += row.Bills
				entry.NetCents += row.NetCents
			}
		}

		productList := make([]analyticsProductDTO, 0, len(productOrder))
		for _, key := range productOrder {
			entry := products[key]
			productList = append(productList, analyticsProductDTO{
				Name: entry.namePt, NameEn: entry.nameEn,
				Quantity: entry.quantity, NetCents: entry.netCents,
			})
		}
		sort.Slice(productList, func(i, j int) bool {
			if productList[i].Quantity != productList[j].Quantity {
				return productList[i].Quantity > productList[j].Quantity
			}
			if productList[i].NetCents != productList[j].NetCents {
				return productList[i].NetCents > productList[j].NetCents
			}
			return productList[i].Name < productList[j].Name
		})
		if len(productList) > analyticsTopProductLimit {
			productList = productList[:analyticsTopProductLimit]
		}

		channelList := make([]analyticsChannelDTO, 0, len(channelOrder))
		for _, typ := range channelOrder {
			entry := channels[typ]
			entry.AverageTicketCents = reportAverageTicket(entry.NetCents, entry.Bills)
			channelList = append(channelList, *entry)
		}

		return &struct{ Body analyticsDTO }{Body: analyticsDTO{
			RestaurantID: restIDPtr, RestaurantCount: len(restaurants),
			From: fromDay.Format("2006-01-02"), To: toDay.Format("2006-01-02"),
			Timezone: timezoneLabel, Currency: currency, GeneratedAt: time.Now().UTC(),
			TopProducts: productList, Hourly: hourly, Weekday: weekday, Channels: channelList,
		}}, nil
	})
}
