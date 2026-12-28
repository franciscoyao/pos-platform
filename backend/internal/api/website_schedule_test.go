package api

import (
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

func periodRow(day int16, opens, closes string, order int32, service string) sqlc.RestaurantOpeningPeriod {
	o, _ := validateTimeHHMM(opens)
	c, _ := validateTimeHHMM(closes)
	return sqlc.RestaurantOpeningPeriod{
		RestaurantID: uuid.New(),
		DayOfWeek:    day,
		OpensAt:      o,
		ClosesAt:     c,
		SortOrder:    order,
		Service:      service,
	}
}

func overrideRow(date string, closed bool, opens, closes, service string) sqlc.RestaurantDateOverride {
	d, _ := time.Parse("2006-01-02", date)
	row := sqlc.RestaurantDateOverride{
		ID:           uuid.New(),
		OverrideDate: pgtype.Date{Time: d, Valid: true},
		Closed:       closed,
		Service:      service,
	}
	if !closed {
		row.OpensAt, _ = validateTimeHHMM(opens)
		row.ClosesAt, _ = validateTimeHHMM(closes)
	}
	return row
}

func TestScheduleIntervalNormalAndOvernight(t *testing.T) {
	loc := time.FixedZone("Lisbon", 0)
	day := time.Date(2026, 12, 26, 12, 0, 0, 0, loc) // Saturday

	iv, ok := scheduleInterval(loc, day, timeValue(11, 30), timeValue(15, 0))
	if !ok {
		t.Fatal("normal interval should be valid")
	}
	if !iv.start.Equal(time.Date(2026, 12, 26, 11, 30, 0, 0, loc)) || !iv.end.Equal(time.Date(2026, 12, 26, 15, 0, 0, 0, loc)) {
		t.Fatalf("unexpected interval: %v", iv)
	}

	iv, ok = scheduleInterval(loc, day, timeValue(22, 0), timeValue(2, 0))
	if !ok {
		t.Fatal("overnight interval should be valid")
	}
	if !iv.end.Equal(time.Date(2026, 12, 27, 2, 0, 0, 0, loc)) {
		t.Fatalf("overnight interval should end next day, got %v", iv.end)
	}

	if _, ok := scheduleInterval(loc, day, timeValue(10, 0), timeValue(10, 0)); ok {
		t.Fatal("zero-length interval must be rejected")
	}
}

func TestIntervalsForDayUsesWeeklyPeriodsAndServiceSelection(t *testing.T) {
	loc := time.FixedZone("Lisbon", 0)
	saturday := time.Date(2026, 12, 26, 12, 0, 0, 0, loc)
	allPeriods := []sqlc.RestaurantOpeningPeriod{
		periodRow(6, "11:30", "15:00", 0, "all"),
		periodRow(6, "18:00", "22:30", 1, "all"),
	}
	sc := openingSchedule{
		service:        "all",
		periods:        allPeriods,
		overrides:      map[string][]sqlc.RestaurantDateOverride{},
		legacyClosures: map[string]bool{},
	}
	ivs := sc.intervalsForDay(loc, saturday)
	if len(ivs) != 2 {
		t.Fatalf("service 'all' should use the two all-day periods, got %d", len(ivs))
	}
	if ivs[0].start.Hour() != 11 || ivs[0].end.Hour() != 15 || ivs[1].start.Hour() != 18 || ivs[1].end.Hour() != 22 {
		t.Fatalf("unexpected weekly intervals: %+v", ivs)
	}

	// Service-specific rows take precedence over 'all' rows.
	scTakeaway := openingSchedule{
		service: "takeaway",
		periods: append([]sqlc.RestaurantOpeningPeriod{
			periodRow(6, "09:00", "10:00", 0, "takeaway"),
		}, allPeriods...),
		overrides:      map[string][]sqlc.RestaurantDateOverride{},
		legacyClosures: map[string]bool{},
	}
	ivs = scTakeaway.intervalsForDay(loc, saturday)
	if len(ivs) != 1 || ivs[0].start.Hour() != 9 || ivs[0].end.Hour() != 10 {
		t.Fatalf("takeaway service should use its specific period, got %+v", ivs)
	}

	// A service with no specific rows falls back to 'all'.
	scReservation := sc
	scReservation.service = "reservation"
	ivs = scReservation.intervalsForDay(loc, saturday)
	if len(ivs) != 2 {
		t.Fatalf("reservation service should fall back to 'all' periods, got %d", len(ivs))
	}
}

func TestIntervalsForDayDateOverrideAndClosure(t *testing.T) {
	loc := time.FixedZone("Lisbon", 0)
	day := time.Date(2026, 12, 25, 12, 0, 0, 0, loc)
	sc := openingSchedule{
		service: "all",
		periods: []sqlc.RestaurantOpeningPeriod{
			periodRow(5, "11:30", "15:00", 0, "all"),
		},
		overrides: map[string][]sqlc.RestaurantDateOverride{
			"2026-12-25": {overrideRow("2026-12-25", true, "", "", "all")},
		},
		legacyClosures: map[string]bool{},
	}
	if ivs := sc.intervalsForDay(loc, day); len(ivs) != 0 {
		t.Fatalf("closed override should remove all intervals, got %+v", ivs)
	}

	sc.overrides["2026-12-25"] = []sqlc.RestaurantDateOverride{
		overrideRow("2026-12-25", false, "18:00", "23:00", "all"),
	}
	ivs := sc.intervalsForDay(loc, day)
	if len(ivs) != 1 || ivs[0].start.Hour() != 18 || ivs[0].end.Hour() != 23 {
		t.Fatalf("special override should replace weekly hours, got %+v", ivs)
	}

	// Legacy closures apply to all/dine_in schedules but not service-specific ones.
	sc2 := openingSchedule{
		service:        "all",
		periods:        sc.periods,
		overrides:      map[string][]sqlc.RestaurantDateOverride{},
		legacyClosures: map[string]bool{"2026-12-25": true},
	}
	if ivs := sc2.intervalsForDay(loc, day); len(ivs) != 0 {
		t.Fatalf("legacy closure must close an all-service day, got %+v", ivs)
	}
	// Service-specific schedules are not affected by legacy closures.
	scSpecific := sc2
	scSpecific.service = "takeaway"
	if ivs := scSpecific.intervalsForDay(loc, day); len(ivs) != 1 {
		t.Fatalf("takeaway schedule should ignore legacy closure rows, got %+v", ivs)
	}
}

func TestScheduleOpenAtHandlesOvernightAndCloseBoundary(t *testing.T) {
	loc := time.FixedZone("Lisbon", 0)
	sc := openingSchedule{
		service: "all",
		periods: []sqlc.RestaurantOpeningPeriod{
			periodRow(6, "22:00", "02:00", 0, "all"),
		},
		overrides:      map[string][]sqlc.RestaurantDateOverride{},
		legacyClosures: map[string]bool{},
	}
	// Saturday 23:00 and Sunday 01:30 fall inside Saturday's overnight interval.
	if !sc.openAt(loc, time.Date(2026, 12, 26, 23, 0, 0, 0, loc)) {
		t.Fatal("Saturday 23:00 should be open")
	}
	if !sc.openAt(loc, time.Date(2026, 12, 27, 1, 30, 0, 0, loc)) {
		t.Fatal("Sunday 01:30 should be inside Saturday overnight hours")
	}
	if sc.openAt(loc, time.Date(2026, 12, 27, 2, 0, 0, 0, loc)) {
		t.Fatal("Sunday 02:00 is the exclusive closing boundary")
	}
	if sc.openAt(loc, time.Date(2026, 12, 27, 12, 0, 0, 0, loc)) {
		t.Fatal("Sunday noon should be closed")
	}
	// findInterval returns the full interval for reservation fitting checks.
	iv, ok := sc.findInterval(loc, time.Date(2026, 12, 27, 1, 0, 0, 0, loc))
	if !ok || !iv.end.Equal(time.Date(2026, 12, 27, 2, 0, 0, 0, loc)) {
		t.Fatalf("findInterval returned %+v ok=%v", iv, ok)
	}
}

func TestScheduleSlotsForDay(t *testing.T) {
	loc := time.FixedZone("Lisbon", 0)
	day := time.Date(2026, 12, 26, 12, 0, 0, 0, loc)
	sc := openingSchedule{
		service:        "all",
		periods:        []sqlc.RestaurantOpeningPeriod{periodRow(6, "11:30", "13:30", 0, "all")},
		overrides:      map[string][]sqlc.RestaurantDateOverride{},
		legacyClosures: map[string]bool{},
	}
	slots := sc.slotsForDay(loc, day, 30)
	if len(slots) != 4 {
		t.Fatalf("expected 4 half-hour slots, got %d (%+v)", len(slots), slots)
	}
	if slots[0].start.Hour() != 11 || slots[0].start.Minute() != 30 || slots[3].start.Hour() != 13 || slots[3].start.Minute() != 0 {
		t.Fatalf("unexpected slot boundaries: %+v", slots)
	}
	if !slots[3].end.Equal(time.Date(2026, 12, 26, 13, 30, 0, 0, loc)) {
		t.Fatalf("last slot should end at closing time, got %v", slots[3].end)
	}
}

func TestValidateOpeningPeriods(t *testing.T) {
	rows, err := validateOpeningPeriods([]openingPeriodInput{
		{DayOfWeek: 1, OpensAt: "18:00", ClosesAt: "22:00"},
		{DayOfWeek: 1, OpensAt: "11:30", ClosesAt: "15:00"},
		{DayOfWeek: 0, OpensAt: "12:00", ClosesAt: "16:00"},
	}, "dine_in")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if len(rows) != 3 {
		t.Fatalf("expected 3 rows, got %d", len(rows))
	}
	if rows[0].DayOfWeek != 0 || rows[1].DayOfWeek != 1 || rows[2].DayOfWeek != 1 {
		t.Fatalf("rows must be sorted by day: %+v", rows)
	}
	if rows[1].SortOrder != 0 || rows[2].SortOrder != 1 {
		t.Fatalf("sort_order should reset per day: %d, %d", rows[1].SortOrder, rows[2].SortOrder)
	}
	if rows[1].OpensAt.Microseconds >= rows[2].OpensAt.Microseconds {
		t.Fatalf("periods for the same day must be sorted by open time")
	}
	if rows[0].Service != "dine_in" {
		t.Fatalf("service not propagated: %q", rows[0].Service)
	}

	invalid := [][]openingPeriodInput{
		{{DayOfWeek: 7, OpensAt: "11:00", ClosesAt: "12:00"}},
		{{DayOfWeek: -1, OpensAt: "11:00", ClosesAt: "12:00"}},
		{{DayOfWeek: 1, OpensAt: "12:00", ClosesAt: "12:00"}},
		{{DayOfWeek: 1, OpensAt: "25:00", ClosesAt: "26:00"}},
		{{DayOfWeek: 1, OpensAt: "", ClosesAt: "12:00"}},
		{{DayOfWeek: 1, OpensAt: "9:00", ClosesAt: "12:00"}},
		{{DayOfWeek: 1, OpensAt: "23:00", ClosesAt: "01:00"}},
	}
	for i, input := range invalid {
		if _, err := validateOpeningPeriods(input, "all"); err == nil {
			t.Errorf("case %d: expected validation error for %+v", i, input)
		}
	}
}

func TestNormalizeScheduleService(t *testing.T) {
	for raw, want := range map[string]string{"": "all", " ALL ": "all", "dine_in": "dine_in", "takeaway": "takeaway", "reservation": "reservation"} {
		got, err := normalizeScheduleService(raw)
		if err != nil || got != want {
			t.Errorf("normalizeScheduleService(%q) = %q, %v; want %q", raw, got, err, want)
		}
	}
	if _, err := normalizeScheduleService("delivery"); err == nil {
		t.Error("unknown service must be rejected")
	}
}
