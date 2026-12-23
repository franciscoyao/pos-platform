package api

import (
	"errors"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

func parseOptionalDate(raw string, field string) (pgtype.Date, error) {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return pgtype.Date{}, nil
	}
	t, err := time.Parse("2006-01-02", raw)
	if err != nil {
		return pgtype.Date{}, errors.New(field + " must use YYYY-MM-DD")
	}
	return pgtype.Date{Time: t, Valid: true}, nil
}

func formatOptionalDate(d pgtype.Date) *string {
	if !d.Valid {
		return nil
	}
	s := d.Time.Format("2006-01-02")
	return &s
}

func parseOptionalTimeOfDay(raw string, field string) (pgtype.Time, error) {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return pgtype.Time{}, nil
	}
	t, err := validateTimeHHMM(raw)
	if err != nil {
		return pgtype.Time{}, errors.New(field + ": " + err.Error())
	}
	return t, nil
}

func formatOptionalTimeOfDay(t pgtype.Time) string {
	if !t.Valid {
		return ""
	}
	return formatTimeHHMM(t)
}

func normalizeAvailableDays(days []int) ([]int16, error) {
	out := make([]int16, 0, len(days))
	seen := map[int]bool{}
	for _, day := range days {
		if day < 0 || day > 6 {
			return nil, errors.New("available_days values must be between 0 (Sunday) and 6 (Saturday)")
		}
		if seen[day] {
			continue
		}
		seen[day] = true
		out = append(out, int16(day))
	}
	return out, nil
}

func daysToInts(days []int16) []int {
	out := make([]int, 0, len(days))
	for _, d := range days {
		out = append(out, int(d))
	}
	return out
}

func dayAllowed(days []int16, weekday int) bool {
	if len(days) == 0 {
		return true
	}
	for _, d := range days {
		if int(d) == weekday {
			return true
		}
	}
	return false
}

func dateWithinRange(from, until pgtype.Date, localDate string) bool {
	if from.Valid && localDate < from.Time.Format("2006-01-02") {
		return false
	}
	if until.Valid && localDate > until.Time.Format("2006-01-02") {
		return false
	}
	return true
}

func minutesInDay(t pgtype.Time) int {
	if !t.Valid {
		return 0
	}
	return int(t.Microseconds / 60_000_000)
}

func timeWindowAllows(start, end pgtype.Time, localMinutes int) bool {
	if !start.Valid && !end.Valid {
		return true
	}
	if start.Valid && end.Valid {
		s, e := minutesInDay(start), minutesInDay(end)
		if s <= e {
			return localMinutes >= s && localMinutes < e
		}
		return localMinutes >= s || localMinutes < e
	}
	if start.Valid {
		return localMinutes >= minutesInDay(start)
	}
	return localMinutes < minutesInDay(end)
}

func productAvailableNow(p sqlc.Product, now time.Time, loc *time.Location) bool {
	local := now.In(loc)
	localDate := local.Format("2006-01-02")
	if !dateWithinRange(p.AvailableFrom, p.AvailableUntil, localDate) {
		return false
	}
	if !dayAllowed(p.AvailableDays, int(local.Weekday())) {
		return false
	}
	return timeWindowAllows(p.AvailableStartTime, p.AvailableEndTime, local.Hour()*60+local.Minute())
}

func menuAvailableNow(m sqlc.Menu, now time.Time, loc *time.Location) bool {
	if m.Status != "published" || !m.Active {
		return false
	}
	local := now.In(loc)
	if !dateWithinRange(m.AvailableFrom, m.AvailableUntil, local.Format("2006-01-02")) {
		return false
	}
	return dayAllowed(m.AvailableDays, int(local.Weekday()))
}

func sharedKeyString(k pgtype.UUID) *string {
	if !k.Valid {
		return nil
	}
	id := uuid.UUID(k.Bytes).String()
	return &id
}
