package api

import (
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

func dateValue(y int, m time.Month, d int) pgtype.Date {
	return pgtype.Date{Time: time.Date(y, m, d, 0, 0, 0, 0, time.UTC), Valid: true}
}

func timeValue(h, m int) pgtype.Time {
	return pgtype.Time{Microseconds: int64(h)*3600*1_000_000 + int64(m)*60*1_000_000, Valid: true}
}

func TestNormalizeAvailableDays(t *testing.T) {
	got, err := normalizeAvailableDays([]int{5, 1, 5, 0})
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	want := []int16{5, 1, 0}
	if len(got) != len(want) {
		t.Fatalf("normalizeAvailableDays = %v, want %v", got, want)
	}
	for i := range want {
		if got[i] != want[i] {
			t.Fatalf("normalizeAvailableDays = %v, want %v", got, want)
		}
	}
	if _, err := normalizeAvailableDays([]int{7}); err == nil {
		t.Fatal("expected error for day 7")
	}
	if _, err := normalizeAvailableDays([]int{-1}); err == nil {
		t.Fatal("expected error for day -1")
	}
}

func TestDateRangeAndDayAllowed(t *testing.T) {
	if !dayAllowed(nil, 3) {
		t.Fatal("empty available_days should allow every weekday")
	}
	if !dayAllowed([]int16{2, 4}, 4) || dayAllowed([]int16{2, 4}, 3) {
		t.Fatal("dayAllowed membership mismatch")
	}
	from := dateValue(2026, 12, 1)
	until := dateValue(2026, 12, 31)
	if !dateWithinRange(from, until, "2026-12-15") {
		t.Fatal("date inside range should be allowed")
	}
	if !dateWithinRange(from, until, "2026-12-01") || !dateWithinRange(from, until, "2026-12-31") {
		t.Fatal("range boundaries are inclusive")
	}
	if dateWithinRange(from, until, "2026-11-30") || dateWithinRange(from, until, "2027-01-01") {
		t.Fatal("dates outside range must be rejected")
	}
	if !dateWithinRange(pgtype.Date{}, pgtype.Date{}, "2020-01-01") {
		t.Fatal("open-ended range must allow any date")
	}
}

func TestTimeWindowAllows(t *testing.T) {
	cases := []struct {
		name        string
		start, end  pgtype.Time
		minutes     int
		wantAllowed bool
	}{
		{"no window", pgtype.Time{}, pgtype.Time{}, 600, true},
		{"inside", timeValue(11, 30), timeValue(15, 0), 12 * 60, true},
		{"at opening", timeValue(11, 30), timeValue(15, 0), 11*60 + 30, true},
		{"at closing (exclusive)", timeValue(11, 30), timeValue(15, 0), 15 * 60, false},
		{"overnight before midnight", timeValue(22, 0), timeValue(2, 0), 23 * 60, true},
		{"overnight after midnight", timeValue(22, 0), timeValue(2, 0), 60, true},
		{"overnight outside", timeValue(22, 0), timeValue(2, 0), 12 * 60, false},
		{"start only", timeValue(9, 0), pgtype.Time{}, 8 * 60, false},
		{"start only inside", timeValue(9, 0), pgtype.Time{}, 9 * 60, true},
		{"end only", pgtype.Time{}, timeValue(17, 0), 16 * 60, true},
		{"end only outside", pgtype.Time{}, timeValue(17, 0), 17 * 60, false},
	}
	for _, tc := range cases {
		if got := timeWindowAllows(tc.start, tc.end, tc.minutes); got != tc.wantAllowed {
			t.Errorf("%s: timeWindowAllows = %v, want %v", tc.name, got, tc.wantAllowed)
		}
	}
}

func TestProductAvailableNow(t *testing.T) {
	loc := time.FixedZone("Lisbon", 0)
	now := time.Date(2026, 12, 26, 13, 15, 0, 0, loc) // Saturday
	base := sqlc.Product{InStock: true, Enabled: true}

	if !productAvailableNow(base, now, loc) {
		t.Fatal("product without restrictions should be available")
	}

	weekday := base
	weekday.AvailableDays = []int16{1, 2, 3, 4, 5}
	if productAvailableNow(weekday, now, loc) {
		t.Fatal("Saturday must be rejected when only Mon-Fri are allowed")
	}
	weekday.AvailableDays = []int16{6}
	if !productAvailableNow(weekday, now, loc) {
		t.Fatal("Saturday should be allowed")
	}

	beforeWindow := base
	beforeWindow.AvailableStartTime = timeValue(18, 0)
	beforeWindow.AvailableEndTime = timeValue(23, 0)
	if productAvailableNow(beforeWindow, now, loc) {
		t.Fatal("product should not be available before its time window")
	}
	afterWindow := base
	afterWindow.AvailableStartTime = timeValue(12, 0)
	afterWindow.AvailableEndTime = timeValue(13, 0)
	if productAvailableNow(afterWindow, now, loc) {
		t.Fatal("product should not be available at closing minute")
	}
	inWindow := base
	inWindow.AvailableStartTime = timeValue(12, 30)
	inWindow.AvailableEndTime = timeValue(15, 0)
	if !productAvailableNow(inWindow, now, loc) {
		t.Fatal("product should be available inside its time window")
	}

	expired := base
	expired.AvailableUntil = dateValue(2026, 12, 25)
	if productAvailableNow(expired, now, loc) {
		t.Fatal("product past available_until must be unavailable")
	}
	future := base
	future.AvailableFrom = dateValue(2026, 12, 27)
	if productAvailableNow(future, now, loc) {
		t.Fatal("product before available_from must be unavailable")
	}

	// Availability must be evaluated in the restaurant timezone, not UTC.
	tokyo := time.FixedZone("Tokyo", 9*3600)
	nowUTC := time.Date(2026, 12, 26, 23, 30, 0, 0, time.UTC) // Sunday 08:30 in Tokyo
	sundayOnly := base
	sundayOnly.AvailableDays = []int16{0}
	if !productAvailableNow(sundayOnly, nowUTC, tokyo) {
		t.Fatal("weekday should be computed in the restaurant timezone")
	}
	if productAvailableNow(sundayOnly, nowUTC, loc) {
		t.Fatal("Saturday UTC must not match a Sunday-only product in UTC zone")
	}
}

func TestMenuAvailableNow(t *testing.T) {
	loc := time.FixedZone("Lisbon", 0)
	now := time.Date(2026, 12, 26, 13, 0, 0, 0, loc) // Saturday
	menu := sqlc.Menu{Active: true}
	if !menuAvailableNow(menu, now, loc) {
		t.Fatal("active unrestricted menu should be available")
	}
	menu.Active = false
	if menuAvailableNow(menu, now, loc) {
		t.Fatal("inactive menu must not be available")
	}
	menu.Active = true
	menu.AvailableDays = []int16{1}
	if menuAvailableNow(menu, now, loc) {
		t.Fatal("menu restricted to Monday must not be available on Saturday")
	}
	menu.AvailableDays = nil
	menu.AvailableFrom = dateValue(2026, 12, 27)
	if menuAvailableNow(menu, now, loc) {
		t.Fatal("menu starting tomorrow must not be available today")
	}
	menu.AvailableFrom = dateValue(2026, 12, 1)
	menu.AvailableUntil = dateValue(2026, 12, 31)
	menu.AvailableDays = []int16{6}
	if !menuAvailableNow(menu, now, loc) {
		t.Fatal("menu within date range and weekday should be available")
	}
}
