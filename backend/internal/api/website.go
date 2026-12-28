package api

import (
	"context"
	"errors"
	"net/http"
	"sort"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

func restaurantMediaURL(restaurantID, kind string, exists bool, size string) string {
	if !exists {
		return ""
	}
	return "/api/v1/public/restaurants/" + restaurantID + "/" + kind + "?size=" + size
}

func toOpeningPeriodDTO(p sqlc.RestaurantOpeningPeriod) openingPeriodDTO {
	return openingPeriodDTO{
		ID:        p.ID.String(),
		DayOfWeek: int(p.DayOfWeek),
		OpensAt:   formatTimeHHMM(p.OpensAt),
		ClosesAt:  formatTimeHHMM(p.ClosesAt),
		SortOrder: int(p.SortOrder),
		Service:   p.Service,
	}
}

func toDateOverrideDTO(o sqlc.RestaurantDateOverride) dateOverrideDTO {
	date := ""
	if o.OverrideDate.Valid {
		date = o.OverrideDate.Time.Format("2006-01-02")
	}
	opens, closes := "", ""
	if !o.Closed {
		opens = formatTimeHHMM(o.OpensAt)
		closes = formatTimeHHMM(o.ClosesAt)
	}
	return dateOverrideDTO{
		ID: o.ID.String(), Date: date, Closed: o.Closed, OpensAt: opens, ClosesAt: closes,
		Reason: o.Reason, SortOrder: int(o.SortOrder), Service: o.Service,
	}
}

// replacePeriodsFromLegacyRows keeps the multi-period schedule in sync when
// hours arrive through the legacy lunch/dinner endpoints or first-run setup.
func replacePeriodsFromLegacyRows(ctx context.Context, q *sqlc.Queries, restaurantID uuid.UUID, hours []sqlc.InsertOpeningHourParams) error {
	if err := q.DeleteOpeningPeriods(ctx, restaurantID); err != nil {
		return err
	}
	rows := make([]sqlc.InsertOpeningHourParams, 0, len(hours))
	for _, h := range hours {
		if !h.Closed {
			rows = append(rows, h)
		}
	}
	sort.SliceStable(rows, func(i, j int) bool {
		if rows[i].DayOfWeek != rows[j].DayOfWeek {
			return rows[i].DayOfWeek < rows[j].DayOfWeek
		}
		if rows[i].Service != rows[j].Service {
			return rows[i].Service == "lunch"
		}
		return rows[i].OpensAt.Microseconds < rows[j].OpensAt.Microseconds
	})
	counts := map[int16]int32{}
	for _, h := range rows {
		order := counts[h.DayOfWeek]
		counts[h.DayOfWeek] = order + 1
		if _, err := q.InsertOpeningPeriod(ctx, sqlc.InsertOpeningPeriodParams{
			RestaurantID: restaurantID, DayOfWeek: h.DayOfWeek, OpensAt: h.OpensAt, ClosesAt: h.ClosesAt, SortOrder: order, Service: "all",
		}); err != nil {
			return err
		}
	}
	return nil
}

type timePeriodInput struct {
	OpensAt  string `json:"opens_at"`
	ClosesAt string `json:"closes_at"`
}

type openingPeriodInput struct {
	DayOfWeek int    `json:"day_of_week"`
	OpensAt   string `json:"opens_at"`
	ClosesAt  string `json:"closes_at"`
}

func validateTimePeriod(opensRaw, closesRaw string) (pgtype.Time, pgtype.Time, error) {
	if strings.TrimSpace(opensRaw) == "" || strings.TrimSpace(closesRaw) == "" {
		return pgtype.Time{}, pgtype.Time{}, errors.New("opens_at and closes_at are required")
	}
	opens, err := validateTimeHHMM(opensRaw)
	if err != nil {
		return pgtype.Time{}, pgtype.Time{}, errors.New("opens_at: " + err.Error())
	}
	closes, err := validateTimeHHMM(closesRaw)
	if err != nil {
		return pgtype.Time{}, pgtype.Time{}, errors.New("closes_at: " + err.Error())
	}
	if opens.Microseconds >= closes.Microseconds {
		return pgtype.Time{}, pgtype.Time{}, errors.New("closes_at must be after opens_at")
	}
	return opens, closes, nil
}

func normalizeScheduleService(raw string) (string, error) {
	service := strings.ToLower(trimmed(raw))
	if service == "" {
		service = "all"
	}
	switch service {
	case "all", "dine_in", "takeaway", "reservation":
		return service, nil
	default:
		return "", errors.New("service must be 'all', 'dine_in', 'takeaway' or 'reservation'")
	}
}

func validateOpeningPeriods(periods []openingPeriodInput, service string) ([]sqlc.InsertOpeningPeriodParams, error) {
	if len(periods) > 200 {
		return nil, errors.New("too many opening periods")
	}
	type parsed struct {
		day    int16
		opens  pgtype.Time
		closes pgtype.Time
	}
	rows := make([]parsed, 0, len(periods))
	for _, p := range periods {
		if p.DayOfWeek < 0 || p.DayOfWeek > 6 {
			return nil, errors.New("day_of_week must be between 0 (Sunday) and 6 (Saturday)")
		}
		opens, closes, err := validateTimePeriod(p.OpensAt, p.ClosesAt)
		if err != nil {
			return nil, err
		}
		rows = append(rows, parsed{day: int16(p.DayOfWeek), opens: opens, closes: closes})
	}
	sort.SliceStable(rows, func(i, j int) bool {
		if rows[i].day != rows[j].day {
			return rows[i].day < rows[j].day
		}
		if rows[i].opens.Microseconds != rows[j].opens.Microseconds {
			return rows[i].opens.Microseconds < rows[j].opens.Microseconds
		}
		return rows[i].closes.Microseconds < rows[j].closes.Microseconds
	})
	out := make([]sqlc.InsertOpeningPeriodParams, 0, len(rows))
	counts := map[int16]int32{}
	for _, r := range rows {
		order := counts[r.day]
		counts[r.day] = order + 1
		out = append(out, sqlc.InsertOpeningPeriodParams{
			DayOfWeek: r.day, OpensAt: r.opens, ClosesAt: r.closes, SortOrder: order, Service: service,
		})
	}
	return out, nil
}

func validateOverridePeriods(periods []timePeriodInput) ([]sqlc.InsertDateOverrideParams, error) {
	if len(periods) > 20 {
		return nil, errors.New("too many periods for a single date")
	}
	type parsed struct {
		opens  pgtype.Time
		closes pgtype.Time
	}
	rows := make([]parsed, 0, len(periods))
	for _, p := range periods {
		opens, closes, err := validateTimePeriod(p.OpensAt, p.ClosesAt)
		if err != nil {
			return nil, err
		}
		rows = append(rows, parsed{opens: opens, closes: closes})
	}
	sort.SliceStable(rows, func(i, j int) bool { return rows[i].opens.Microseconds < rows[j].opens.Microseconds })
	out := make([]sqlc.InsertDateOverrideParams, 0, len(rows))
	for i, r := range rows {
		out = append(out, sqlc.InsertDateOverrideParams{
			Closed: false, OpensAt: r.opens, ClosesAt: r.closes, SortOrder: int32(i),
		})
	}
	return out, nil
}

// writeOpeningPeriods replaces the schedule and mirrors the first two periods
// of each day into the legacy lunch/dinner table for older consumers.
func writeOpeningPeriods(ctx context.Context, q *sqlc.Queries, restaurantID uuid.UUID, service string, periods []sqlc.InsertOpeningPeriodParams) error {
	if err := q.DeleteOpeningPeriodsForService(ctx, sqlc.DeleteOpeningPeriodsForServiceParams{RestaurantID: restaurantID, Service: service}); err != nil {
		return err
	}
	for _, p := range periods {
		p.RestaurantID = restaurantID
		p.Service = service
		if _, err := q.InsertOpeningPeriod(ctx, p); err != nil {
			return err
		}
	}
	// The legacy lunch/dinner table mirrors the main and dine-in schedules.
	if service != "all" && service != "dine_in" {
		return nil
	}
	if err := q.DeleteOpeningHours(ctx, restaurantID); err != nil {
		return err
	}
	byDay := map[int16][]sqlc.InsertOpeningPeriodParams{}
	for _, p := range periods {
		byDay[p.DayOfWeek] = append(byDay[p.DayOfWeek], p)
	}
	for day := int16(0); day <= 6; day++ {
		dayPeriods := byDay[day]
		sort.SliceStable(dayPeriods, func(i, j int) bool { return dayPeriods[i].OpensAt.Microseconds < dayPeriods[j].OpensAt.Microseconds })
		if len(dayPeriods) == 0 {
			if err := q.InsertOpeningHour(ctx, sqlc.InsertOpeningHourParams{
				RestaurantID: restaurantID, DayOfWeek: day, Service: "lunch",
				OpensAt: dayPeriodsTime("09:00"), ClosesAt: dayPeriodsTime("17:00"), Closed: true,
			}); err != nil {
				return err
			}
			continue
		}
		services := []string{"lunch", "dinner"}
		for i := 0; i < len(dayPeriods) && i < 2; i++ {
			if err := q.InsertOpeningHour(ctx, sqlc.InsertOpeningHourParams{
				RestaurantID: restaurantID, DayOfWeek: day, Service: services[i],
				OpensAt: dayPeriods[i].OpensAt, ClosesAt: dayPeriods[i].ClosesAt, Closed: false,
			}); err != nil {
				return err
			}
		}
	}
	return nil
}

func dayPeriodsTime(raw string) pgtype.Time {
	t, _ := validateTimeHHMM(raw)
	return t
}

// --- Opening schedule -------------------------------------------------------

type openingSchedule struct {
	service        string
	periods        []sqlc.RestaurantOpeningPeriod
	overrides      map[string][]sqlc.RestaurantDateOverride
	legacyClosures map[string]bool
}

// selectServiceRows applies service-specific rows when present and otherwise
// falls back to rows valid for every service ("all").
func selectServiceRows[T any](rows []T, service string, rowService func(T) string) []T {
	if service == "" || service == "all" || len(rows) == 0 {
		return rows
	}
	specific := make([]T, 0, len(rows))
	fallback := make([]T, 0, len(rows))
	for _, row := range rows {
		svc := rowService(row)
		if svc == service {
			specific = append(specific, row)
		}
		if svc == "all" {
			fallback = append(fallback, row)
		}
	}
	if len(specific) > 0 {
		return specific
	}
	return fallback
}

func buildOpeningSchedule(restID uuid.UUID, service string, periods []sqlc.RestaurantOpeningPeriod, hours []sqlc.RestaurantOpeningHour, overrides []sqlc.RestaurantDateOverride, closures []sqlc.RestaurantClosure) openingSchedule {
	sc := openingSchedule{
		service:        service,
		overrides:      map[string][]sqlc.RestaurantDateOverride{},
		legacyClosures: map[string]bool{},
	}
	if len(periods) > 0 {
		sc.periods = periods
	} else if service == "all" || service == "dine_in" {
		for _, h := range hours {
			if h.Closed {
				continue
			}
			order := int32(0)
			if h.Service == "dinner" {
				order = 1
			}
			sc.periods = append(sc.periods, sqlc.RestaurantOpeningPeriod{
				RestaurantID: restID, DayOfWeek: h.DayOfWeek, OpensAt: h.OpensAt, ClosesAt: h.ClosesAt, SortOrder: order, Service: "all",
			})
		}
		sort.SliceStable(sc.periods, func(i, j int) bool {
			if sc.periods[i].DayOfWeek != sc.periods[j].DayOfWeek {
				return sc.periods[i].DayOfWeek < sc.periods[j].DayOfWeek
			}
			if sc.periods[i].OpensAt.Microseconds != sc.periods[j].OpensAt.Microseconds {
				return sc.periods[i].OpensAt.Microseconds < sc.periods[j].OpensAt.Microseconds
			}
			return sc.periods[i].SortOrder < sc.periods[j].SortOrder
		})
	}
	for _, o := range overrides {
		if !o.OverrideDate.Valid {
			continue
		}
		key := o.OverrideDate.Time.Format("2006-01-02")
		sc.overrides[key] = append(sc.overrides[key], o)
	}
	for _, c := range closures {
		if c.ClosureDate.Valid {
			sc.legacyClosures[c.ClosureDate.Time.Format("2006-01-02")] = true
		}
	}
	return sc
}

func loadOpeningSchedule(ctx context.Context, q *sqlc.Queries, restID uuid.UUID, service string) openingSchedule {
	periods, _ := q.ListOpeningPeriods(ctx, restID)
	var hours []sqlc.RestaurantOpeningHour
	if len(periods) == 0 && (service == "all" || service == "dine_in") {
		hours, _ = q.ListOpeningHours(ctx, restID)
	}
	overrides, _ := q.ListDateOverrides(ctx, restID)
	closures, _ := q.ListClosureDates(ctx, restID)
	return buildOpeningSchedule(restID, service, periods, hours, overrides, closures)
}

func scheduleInterval(loc *time.Location, day time.Time, opens, closes pgtype.Time) (timeInterval, bool) {
	openMin := minutesOfDay(opens)
	closeMin := minutesOfDay(closes)
	if openMin == closeMin {
		return timeInterval{}, false
	}
	dayStart := time.Date(day.Year(), day.Month(), day.Day(), 0, 0, 0, 0, loc)
	start := dayStart.Add(time.Duration(openMin) * time.Minute)
	end := dayStart.Add(time.Duration(closeMin) * time.Minute)
	if closeMin < openMin {
		end = end.AddDate(0, 0, 1)
	}
	return timeInterval{start: start, end: end}, true
}

func (sc openingSchedule) intervalsForDay(loc *time.Location, day time.Time) []timeInterval {
	dateKey := day.Format("2006-01-02")
	if allOverrides, ok := sc.overrides[dateKey]; ok && len(allOverrides) > 0 {
		overrides := selectServiceRows(allOverrides, sc.service, func(o sqlc.RestaurantDateOverride) string { return o.Service })
		if len(overrides) > 0 {
			for _, o := range overrides {
				if o.Closed {
					return nil
				}
			}
			out := make([]timeInterval, 0, len(overrides))
			for _, o := range overrides {
				if iv, ok := scheduleInterval(loc, day, o.OpensAt, o.ClosesAt); ok {
					out = append(out, iv)
				}
			}
			sort.Slice(out, func(i, j int) bool { return out[i].start.Before(out[j].start) })
			return out
		}
	}
	if (sc.service == "" || sc.service == "all" || sc.service == "dine_in") && sc.legacyClosures[dateKey] {
		return nil
	}
	weekday := int(day.Weekday())
	var dayPeriods []sqlc.RestaurantOpeningPeriod
	for _, p := range sc.periods {
		if int(p.DayOfWeek) == weekday {
			dayPeriods = append(dayPeriods, p)
		}
	}
	dayPeriods = selectServiceRows(dayPeriods, sc.service, func(p sqlc.RestaurantOpeningPeriod) string { return p.Service })
	out := make([]timeInterval, 0)
	for _, p := range dayPeriods {
		if iv, ok := scheduleInterval(loc, day, p.OpensAt, p.ClosesAt); ok {
			out = append(out, iv)
		}
	}
	sort.Slice(out, func(i, j int) bool { return out[i].start.Before(out[j].start) })
	return out
}

func (sc openingSchedule) openAt(loc *time.Location, at time.Time) bool {
	local := at.In(loc)
	for offset := 0; offset <= 1; offset++ {
		day := local.AddDate(0, 0, -offset)
		for _, iv := range sc.intervalsForDay(loc, day) {
			if !at.Before(iv.start) && at.Before(iv.end) {
				return true
			}
		}
	}
	return false
}

func (sc openingSchedule) slotsForDay(loc *time.Location, day time.Time, slotMinutes int) []timeInterval {
	intervals := sc.intervalsForDay(loc, day)
	out := make([]timeInterval, 0)
	for _, iv := range intervals {
		for start := iv.start; !start.Add(time.Duration(slotMinutes) * time.Minute).After(iv.end); start = start.Add(time.Duration(slotMinutes) * time.Minute) {
			out = append(out, timeInterval{start: start, end: start.Add(time.Duration(slotMinutes) * time.Minute)})
		}
	}
	sort.Slice(out, func(i, j int) bool { return out[i].start.Before(out[j].start) })
	return out
}

func (sc openingSchedule) findInterval(loc *time.Location, start time.Time) (timeInterval, bool) {
	local := start.In(loc)
	for offset := 0; offset <= 1; offset++ {
		day := local.AddDate(0, 0, -offset)
		for _, iv := range sc.intervalsForDay(loc, day) {
			if !start.Before(iv.start) && start.Before(iv.end) {
				return iv, true
			}
		}
	}
	return timeInterval{}, false
}

// --- Website content endpoints ---------------------------------------------

func (s *server) registerWebsiteContent(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "setOpeningPeriods",
		Method:      http.MethodPut,
		Path:        "/api/v1/restaurants/{restaurantId}/opening-periods",
		Summary:     "Replace the weekly opening periods of a restaurant",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Service string               `json:"service,omitempty"`
			Periods []openingPeriodInput `json:"periods"`
		}
	}) (*struct{ Body []openingPeriodDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, id, adminRole...)
		if err != nil {
			return nil, err
		}
		if rest.ArchivedAt.Valid {
			return nil, errConflict("Archived restaurants cannot be edited.")
		}
		service, err := normalizeScheduleService(input.Body.Service)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		periods, err := validateOpeningPeriods(input.Body.Periods, service)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			return writeOpeningPeriods(ctx, q, id, service, periods)
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		rows, err := s.q.ListOpeningPeriods(ctx, id)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]openingPeriodDTO, 0, len(rows))
		for _, p := range rows {
			out = append(out, toOpeningPeriodDTO(p))
		}
		return &struct{ Body []openingPeriodDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setDateOverride",
		Method:      http.MethodPut,
		Path:        "/api/v1/restaurants/{restaurantId}/date-overrides",
		Summary:     "Set a holiday closure or special opening periods for a date",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Date    string            `json:"date"`
			Closed  bool              `json:"closed"`
			Reason  string            `json:"reason"`
			Service string            `json:"service,omitempty"`
			Periods []timePeriodInput `json:"periods"`
		}
	}) (*struct{ Body []dateOverrideDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, id, adminRole...)
		if err != nil {
			return nil, err
		}
		if rest.ArchivedAt.Valid {
			return nil, errConflict("Archived restaurants cannot be edited.")
		}
		date, err := time.Parse("2006-01-02", strings.TrimSpace(input.Body.Date))
		if err != nil {
			return nil, errUnprocessable("date must use YYYY-MM-DD")
		}
		service, err := normalizeScheduleService(input.Body.Service)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		reason := trimmed(input.Body.Reason)
		if len([]rune(reason)) > 200 {
			return nil, errUnprocessable("reason must be 200 characters or fewer")
		}
		var overrides []sqlc.InsertDateOverrideParams
		if input.Body.Closed {
			overrides = []sqlc.InsertDateOverrideParams{{Closed: true, Reason: reason, SortOrder: 0, Service: service}}
		} else {
			if len(input.Body.Periods) == 0 {
				return nil, errUnprocessable("periods are required when the date is not closed")
			}
			overrides, err = validateOverridePeriods(input.Body.Periods)
			if err != nil {
				return nil, errUnprocessable(err.Error())
			}
			for i := range overrides {
				overrides[i].Service = service
			}
		}
		dateValue := pgtype.Date{Time: date, Valid: true}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := q.DeleteDateOverridesForDateAndService(ctx, sqlc.DeleteDateOverridesForDateAndServiceParams{RestaurantID: id, OverrideDate: dateValue, Service: service}); err != nil {
				return err
			}
			for _, o := range overrides {
				o.RestaurantID = id
				o.OverrideDate = dateValue
				if _, err := q.InsertDateOverride(ctx, o); err != nil {
					return err
				}
			}
			if service != "all" {
				return nil
			}
			if input.Body.Closed {
				_, err = q.UpsertClosureDate(ctx, sqlc.UpsertClosureDateParams{RestaurantID: id, ClosureDate: dateValue, Reason: reason})
				return err
			}
			return q.DeleteClosureDateByDate(ctx, sqlc.DeleteClosureDateByDateParams{RestaurantID: id, ClosureDate: dateValue})
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		rows, err := s.q.ListDateOverrides(ctx, id)
		if err != nil {
			return nil, errInternal(err)
		}
		dateKey := date.Format("2006-01-02")
		out := make([]dateOverrideDTO, 0)
		for _, row := range rows {
			if row.OverrideDate.Valid && row.OverrideDate.Time.Format("2006-01-02") == dateKey && row.Service == service {
				out = append(out, toDateOverrideDTO(row))
			}
		}
		return &struct{ Body []dateOverrideDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "deleteDateOverride",
		Method:      http.MethodDelete,
		Path:        "/api/v1/restaurants/{restaurantId}/date-overrides/{date}",
		Summary:     "Remove special hours or a closure for a date",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Date         string `path:"date"`
		Service      string `query:"service"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, id, adminRole...); err != nil {
			return nil, err
		}
		date, err := time.Parse("2006-01-02", strings.TrimSpace(input.Date))
		if err != nil {
			return nil, errUnprocessable("date must use YYYY-MM-DD")
		}
		service, err := normalizeScheduleService(input.Service)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		dateValue := pgtype.Date{Time: date, Valid: true}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := q.DeleteDateOverridesForDateAndService(ctx, sqlc.DeleteDateOverridesForDateAndServiceParams{RestaurantID: id, OverrideDate: dateValue, Service: service}); err != nil {
				return err
			}
			if service != "all" {
				return nil
			}
			return q.DeleteClosureDateByDate(ctx, sqlc.DeleteClosureDateByDateParams{RestaurantID: id, ClosureDate: dateValue})
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{}{}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getWebsitePreview",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/website-preview",
		Summary:     "Preview the customer website content for a restaurant before publishing",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body websitePreviewDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, id, adminRole...); err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, id)
		if err != nil {
			return nil, mapDBError(err, "restaurant not found")
		}
		public, err := s.publicRestaurantDetail(ctx, s.q, rest)
		if err != nil {
			return nil, errInternal(err)
		}
		menus := make([]publicMenuDTO, 0, 2)
		for _, menuType := range []string{"dine_in", "takeaway"} {
			menu, err := s.publicMenu(ctx, s.q, rest, menuType)
			if err != nil {
				return nil, errInternal(err)
			}
			menus = append(menus, menu)
		}
		return &struct{ Body websitePreviewDTO }{Body: websitePreviewDTO{Restaurant: public, Menus: menus}}, nil
	})
}

type websitePreviewDTO struct {
	Restaurant publicRestaurantDTO `json:"restaurant"`
	Menus      []publicMenuDTO     `json:"menus"`
}
