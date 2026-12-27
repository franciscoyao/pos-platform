package api

import (
	"context"
	"errors"
	"net/http"
	"sort"
	"strconv"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

type reservationTableDTO struct {
	ID       string `json:"id"`
	Label    string `json:"label"`
	ZoneID   string `json:"zone_id"`
	ZoneName string `json:"zone_name"`
	Capacity int    `json:"capacity"`
}

type reservationDTO struct {
	ID                 string                `json:"id"`
	RestaurantID       string                `json:"restaurant_id"`
	RestaurantName     string                `json:"restaurant_name"`
	RestaurantTimezone string                `json:"restaurant_timezone"`
	Reference          string                `json:"reference"`
	CancelToken        string                `json:"cancel_token,omitempty"`
	CustomerName       string                `json:"customer_name"`
	Phone              string                `json:"phone"`
	Email              string                `json:"email"`
	PartySize          int                   `json:"party_size"`
	StartsAt           time.Time             `json:"starts_at"`
	EndsAt             time.Time             `json:"ends_at"`
	LocalDate          string                `json:"local_date"`
	LocalTime          string                `json:"local_time"`
	Status             string                `json:"status"`
	Notes              string                `json:"notes"`
	DurationMinutes    int                   `json:"duration_minutes"`
	BufferMinutes      int                   `json:"buffer_minutes"`
	TableID            *string               `json:"table_id"`
	TableLabel         string                `json:"table_label"`
	TableIDs           []string              `json:"table_ids"`
	Tables             []reservationTableDTO `json:"tables"`
	SessionID          *string               `json:"session_id"`
	SeatedAt           *time.Time            `json:"seated_at"`
	CancelledAt        *time.Time            `json:"cancelled_at"`
	CancellationReason string                `json:"cancellation_reason"`
	CreatedAt          time.Time             `json:"created_at"`
	UpdatedAt          time.Time             `json:"updated_at"`
}

type reservationAvailabilitySlotDTO struct {
	StartsAt  time.Time `json:"starts_at"`
	Label     string    `json:"label"`
	Available bool      `json:"available"`
}

type reservationAvailabilityDTO struct {
	Date            string                           `json:"date"`
	Timezone        string                           `json:"timezone"`
	PartySize       int                              `json:"party_size"`
	DurationMinutes int                              `json:"duration_minutes"`
	Slots           []reservationAvailabilitySlotDTO `json:"slots"`
}

type reservationBlockDTO struct {
	ID           string    `json:"id"`
	RestaurantID string    `json:"restaurant_id"`
	TableID      *string   `json:"table_id"`
	TableLabel   string    `json:"table_label"`
	StartsAt     time.Time `json:"starts_at"`
	EndsAt       time.Time `json:"ends_at"`
	Reason       string    `json:"reason"`
	CreatedAt    time.Time `json:"created_at"`
}

type publicReservationBody struct {
	CustomerName string `json:"customer_name"`
	Phone        string `json:"phone"`
	Email        string `json:"email,omitempty"`
	PartySize    int    `json:"party_size"`
	StartsAt     string `json:"starts_at"`
	Notes        string `json:"notes,omitempty"`
}

type staffReservationBody struct {
	CustomerName string   `json:"customer_name"`
	Phone        string   `json:"phone"`
	Email        string   `json:"email,omitempty"`
	PartySize    int      `json:"party_size"`
	StartsAt     string   `json:"starts_at"`
	Notes        string   `json:"notes,omitempty"`
	TableIDs     []string `json:"table_ids,omitempty"`
	Status       string   `json:"status,omitempty"`
}

type reservationActionBody struct {
	Reason  string `json:"reason,omitempty"`
	TableID string `json:"table_id,omitempty"`
}

// --- Availability helpers ---------------------------------------------------

type reservationBusyWindow struct {
	reservationID uuid.UUID
	tableID       uuid.UUID
	start         time.Time
	end           time.Time
}

type reservationEngine struct {
	tables  []sqlc.DiningTable
	byID    map[uuid.UUID]sqlc.DiningTable
	busy    []reservationBusyWindow
	blocks  []sqlc.ReservationBlock
	exclude uuid.UUID
}

func reservationOccupyEnd(r sqlc.Reservation) time.Time {
	return r.StartsAt.Add(time.Duration(r.DurationMinutes+r.BufferMinutes) * time.Minute)
}

func (s *server) loadReservationEngine(ctx context.Context, q *sqlc.Queries, restaurantID uuid.UUID, rangeStart, rangeEnd time.Time, exclude uuid.UUID) (*reservationEngine, error) {
	tables, err := q.ListTablesByRestaurant(ctx, restaurantID)
	if err != nil {
		return nil, err
	}
	reservations, err := q.ListReservationsOverlapping(ctx, sqlc.ListReservationsOverlappingParams{
		RestaurantID: restaurantID, RangeStart: rangeStart, RangeEnd: rangeEnd,
	})
	if err != nil {
		return nil, err
	}
	assignments, err := q.ListReservationTablesOverlapping(ctx, sqlc.ListReservationTablesOverlappingParams{
		RestaurantID: restaurantID, RangeStart: rangeStart, RangeEnd: rangeEnd,
	})
	if err != nil {
		return nil, err
	}
	tablesByReservation := map[uuid.UUID][]uuid.UUID{}
	for _, a := range assignments {
		tablesByReservation[a.ReservationID] = append(tablesByReservation[a.ReservationID], a.TableID)
	}
	engine := &reservationEngine{
		tables:  tables,
		byID:    make(map[uuid.UUID]sqlc.DiningTable, len(tables)),
		exclude: exclude,
	}
	for _, t := range tables {
		engine.byID[t.ID] = t
	}
	for _, r := range reservations {
		if exclude != uuid.Nil && r.ID == exclude {
			continue
		}
		tableIDs := tablesByReservation[r.ID]
		if r.TableID.Valid {
			primary := uuid.UUID(r.TableID.Bytes)
			found := false
			for _, id := range tableIDs {
				if id == primary {
					found = true
					break
				}
			}
			if !found {
				tableIDs = append(tableIDs, primary)
			}
		}
		end := reservationOccupyEnd(r)
		for _, tableID := range tableIDs {
			engine.busy = append(engine.busy, reservationBusyWindow{
				reservationID: r.ID, tableID: tableID, start: r.StartsAt, end: end,
			})
		}
	}
	blocks, err := q.ListReservationBlocksOverlapping(ctx, sqlc.ListReservationBlocksOverlappingParams{
		RestaurantID: restaurantID, RangeStart: rangeStart, RangeEnd: rangeEnd,
	})
	if err != nil {
		return nil, err
	}
	engine.blocks = blocks
	return engine, nil
}

func (e *reservationEngine) tableBusy(tableID uuid.UUID, start, end time.Time) bool {
	for _, b := range e.busy {
		if b.tableID == tableID && b.start.Before(end) && b.end.After(start) {
			return true
		}
	}
	for _, b := range e.blocks {
		if b.StartsAt.Before(end) && b.EndsAt.After(start) {
			if !b.TableID.Valid || uuid.UUID(b.TableID.Bytes) == tableID {
				return true
			}
		}
	}
	return false
}

func (e *reservationEngine) validateFixed(partySize int, start, end time.Time, tableIDs []uuid.UUID) error {
	if len(tableIDs) == 0 {
		return nil
	}
	seen := map[uuid.UUID]bool{}
	capacity := 0
	for _, id := range tableIDs {
		if seen[id] {
			return errUnprocessable("table_ids must not contain duplicates")
		}
		seen[id] = true
		t, ok := e.byID[id]
		if !ok {
			return errUnprocessable("one or more tables do not belong to this restaurant")
		}
		if t.Disabled {
			return errConflict("Table " + t.Label + " is disabled.")
		}
		if e.tableBusy(id, start, end) {
			return errConflict("Table " + t.Label + " is not available at that time.")
		}
		capacity += int(t.Capacity)
	}
	if capacity < partySize {
		return errConflict("The selected tables cannot seat " + strconv.Itoa(partySize) + " guests.")
	}
	return nil
}

// assign chooses either the fixed tables or a single/multi-table group that can
// seat the party. Within a zone it prefers the smallest total capacity that
// fits, which keeps larger tables free for larger parties.
func (e *reservationEngine) assign(partySize int, start time.Time, duration, buffer time.Duration, fixed []uuid.UUID) ([]uuid.UUID, error) {
	end := start.Add(duration + buffer)
	if len(fixed) > 0 {
		if err := e.validateFixed(partySize, start, end, fixed); err != nil {
			return nil, err
		}
		return fixed, nil
	}
	var free []sqlc.DiningTable
	for _, t := range e.tables {
		if t.Disabled || e.tableBusy(t.ID, start, end) {
			continue
		}
		free = append(free, t)
	}
	// Single table: smallest capacity that fits.
	var single *sqlc.DiningTable
	for i := range free {
		t := &free[i]
		if int(t.Capacity) < partySize {
			continue
		}
		if single == nil || t.Capacity < single.Capacity ||
			(t.Capacity == single.Capacity && t.Label < single.Label) {
			single = t
		}
	}
	if single != nil {
		return []uuid.UUID{single.ID}, nil
	}
	// Multi-table groups are combined within the same zone.
	byZone := map[uuid.UUID][]sqlc.DiningTable{}
	for _, t := range free {
		byZone[t.ZoneID] = append(byZone[t.ZoneID], t)
	}
	type state struct {
		tables []uuid.UUID
		total  int
	}
	maxTotal := partySize + 200
	var best []uuid.UUID
	bestTotal := 0
	for _, group := range byZone {
		dp := map[int]state{0: {}}
		for _, t := range group {
			cap := int(t.Capacity)
			next := make(map[int]state, len(dp)*2)
			for k, st := range dp {
				next[k] = st
			}
			for _, st := range dp {
				newTotal := st.total + cap
				newKey := newTotal
				if newKey > maxTotal {
					newKey = maxTotal
				}
				cand := state{tables: append(append([]uuid.UUID{}, st.tables...), t.ID), total: newTotal}
				existing, ok := next[newKey]
				if !ok || cand.total < existing.total ||
					(cand.total == existing.total && len(cand.tables) < len(existing.tables)) {
					next[newKey] = cand
				}
			}
			dp = next
		}
		for _, st := range dp {
			if st.total < partySize || len(st.tables) == 0 {
				continue
			}
			if best == nil || st.total < bestTotal ||
				(st.total == bestTotal && len(st.tables) < len(best)) {
				best = st.tables
				bestTotal = st.total
			}
		}
	}
	if len(best) == 0 {
		return nil, errConflict("No table is available for that time and party size.")
	}
	return best, nil
}

func findOpeningInterval(loc *time.Location, start time.Time, schedule openingSchedule) (timeInterval, bool) {
	return schedule.findInterval(loc, start)
}

func (s *server) validateReservationTime(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant, start time.Time, duration, buffer int) error {
	loc := restaurantLocation(rest)
	now := time.Now()
	if start.Before(now.Add(-time.Second)) {
		return errUnprocessable("Reservation time must be in the future.")
	}
	local := start.In(loc)
	today := now.In(loc)
	todayStart := time.Date(today.Year(), today.Month(), today.Day(), 0, 0, 0, 0, loc)
	limit := todayStart.AddDate(0, 0, int(rest.ReservationMaxAheadDays)+1)
	if !local.Before(limit) {
		return errUnprocessable("Reservation is beyond the maximum advance booking window.")
	}
	schedule := loadOpeningSchedule(ctx, q, rest.ID, "reservation")
	iv, ok := findOpeningInterval(loc, start, schedule)
	if !ok {
		return errUnprocessable("The restaurant is not open at that time.")
	}
	pauses, err := q.ListServicePauses(ctx, rest.ID)
	if err != nil {
		return errInternal(err)
	}
	if pause, paused := activePauseAt(pauses, "reservation", start); paused {
		msg := "The restaurant is not accepting reservations at that time."
		if reason := pauseReason(pause); reason != "" {
			msg = "The restaurant is not accepting reservations at that time: " + reason
		}
		return errUnprocessable(msg)
	}
	if start.Add(time.Duration(duration+buffer) * time.Minute).After(iv.end) {
		return errUnprocessable("Reservation does not fit within opening hours for this duration and buffer.")
	}
	return nil
}

func (s *server) reservationAvailability(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant, dateStr string, partySize int) (reservationAvailabilityDTO, error) {
	if !rest.ReservationsEnabled {
		return reservationAvailabilityDTO{}, errUnprocessable("Reservations are not enabled for this restaurant.")
	}
	settings := reservationSettingsFor(rest)
	if partySize == 0 {
		partySize = 2
	}
	if partySize < settings.MinPartySize || partySize > settings.MaxPartySize {
		return reservationAvailabilityDTO{}, errUnprocessable("party_size must be between " + strconv.Itoa(settings.MinPartySize) + " and " + strconv.Itoa(settings.MaxPartySize))
	}
	loc := restaurantLocation(rest)
	dateStr = strings.TrimSpace(dateStr)
	if dateStr == "" {
		dateStr = time.Now().In(loc).Format("2006-01-02")
	}
	day, err := time.ParseInLocation("2006-01-02", dateStr, loc)
	if err != nil {
		return reservationAvailabilityDTO{}, errUnprocessable("date must use YYYY-MM-DD")
	}
	now := time.Now()
	today := now.In(loc)
	todayStart := time.Date(today.Year(), today.Month(), today.Day(), 0, 0, 0, 0, loc)
	if day.Before(todayStart) {
		return reservationAvailabilityDTO{}, errUnprocessable("date must not be in the past")
	}
	if !day.Before(todayStart.AddDate(0, 0, settings.MaxAheadDays+1)) {
		return reservationAvailabilityDTO{}, errUnprocessable("date is beyond the maximum advance booking window")
	}
	schedule := loadOpeningSchedule(ctx, q, rest.ID, "reservation")
	pauses, err := q.ListServicePauses(ctx, rest.ID)
	if err != nil {
		return reservationAvailabilityDTO{}, errInternal(err)
	}
	duration := time.Duration(settings.DurationMinutes) * time.Minute
	buffer := time.Duration(settings.BufferMinutes) * time.Minute
	dayEnd := day.AddDate(0, 0, 1)
	engine, err := s.loadReservationEngine(ctx, q, rest.ID, day.Add(-24*time.Hour), dayEnd.Add(24*time.Hour), uuid.Nil)
	if err != nil {
		return reservationAvailabilityDTO{}, err
	}
	out := reservationAvailabilityDTO{
		Date: dateStr, Timezone: rest.Timezone, PartySize: partySize,
		DurationMinutes: settings.DurationMinutes,
		Slots:           []reservationAvailabilitySlotDTO{},
	}
	slotStep := time.Duration(settings.SlotMinutes) * time.Minute
	for _, iv := range schedule.intervalsForDay(loc, day) {
		for start := iv.start; !start.Add(duration + buffer).After(iv.end); start = start.Add(slotStep) {
			if start.Before(now.Add(-time.Second)) {
				continue
			}
			if _, paused := activePauseAt(pauses, "reservation", start); paused {
				continue
			}
			_, assignErr := engine.assign(partySize, start, duration, buffer, nil)
			out.Slots = append(out.Slots, reservationAvailabilitySlotDTO{
				StartsAt:  start.UTC(),
				Label:     start.Format("15:04"),
				Available: assignErr == nil,
			})
		}
	}
	sort.Slice(out.Slots, func(i, j int) bool { return out.Slots[i].StartsAt.Before(out.Slots[j].StartsAt) })
	return out, nil
}

func (s *server) reservationDTOFor(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant, r sqlc.Reservation, includeToken bool) (reservationDTO, error) {
	rows, err := q.ListReservationTables(ctx, r.ID)
	if err != nil {
		return reservationDTO{}, err
	}
	loc := restaurantLocation(rest)
	localStart := r.StartsAt.In(loc)
	out := reservationDTO{
		ID:                 r.ID.String(),
		RestaurantID:       rest.ID.String(),
		RestaurantName:     rest.Name,
		RestaurantTimezone: rest.Timezone,
		Reference:          r.Reference,
		CustomerName:       r.CustomerName,
		Phone:              r.Phone,
		Email:              r.Email,
		PartySize:          int(r.PartySize),
		StartsAt:           r.StartsAt.UTC(),
		EndsAt:             r.StartsAt.Add(time.Duration(r.DurationMinutes) * time.Minute).UTC(),
		LocalDate:          localStart.Format("2006-01-02"),
		LocalTime:          localStart.Format("15:04"),
		Status:             r.Status,
		Notes:              r.Notes,
		DurationMinutes:    int(r.DurationMinutes),
		BufferMinutes:      int(r.BufferMinutes),
		TableID:            optionalUUIDPtr(r.TableID),
		TableIDs:           make([]string, 0, len(rows)),
		Tables:             make([]reservationTableDTO, 0, len(rows)),
		SessionID:          optionalUUIDPtr(r.SessionID),
		SeatedAt:           optionalTime(r.SeatedAt),
		CancelledAt:        optionalTime(r.CancelledAt),
		CancellationReason: r.CancellationReason,
		CreatedAt:          r.CreatedAt.UTC(),
		UpdatedAt:          r.UpdatedAt.UTC(),
	}
	if includeToken {
		out.CancelToken = r.CancelToken.String()
	}
	for _, t := range rows {
		out.TableIDs = append(out.TableIDs, t.TableID.String())
		out.Tables = append(out.Tables, reservationTableDTO{
			ID: t.TableID.String(), Label: t.Label, ZoneID: t.ZoneID.String(), ZoneName: t.ZoneName, Capacity: int(t.Capacity),
		})
		if out.TableLabel == "" && r.TableID.Valid && uuid.UUID(r.TableID.Bytes) == t.TableID {
			out.TableLabel = t.Label
		}
	}
	if out.TableLabel == "" && len(out.Tables) > 0 {
		out.TableLabel = out.Tables[0].Label
	}
	return out, nil
}

type normalizedReservation struct {
	customerName string
	phone        string
	email        string
	notes        string
	partySize    int
	startsAt     time.Time
	tableIDs     []uuid.UUID
	status       string
}

func parseFixedTables(rawIDs []string) ([]uuid.UUID, error) {
	out := make([]uuid.UUID, 0, len(rawIDs))
	for _, raw := range rawIDs {
		raw = strings.TrimSpace(raw)
		if raw == "" {
			continue
		}
		id, err := uuid.Parse(raw)
		if err != nil {
			return nil, errUnprocessable("table_ids must contain valid UUIDs")
		}
		out = append(out, id)
	}
	return out, nil
}

func (s *server) normalizeReservation(rest sqlc.Restaurant, raw staffReservationBody, public bool, defaultStatus string) (normalizedReservation, error) {
	settings := reservationSettingsFor(rest)
	out := normalizedReservation{
		customerName: trimmed(raw.CustomerName),
		phone:        trimmed(raw.Phone),
		email:        strings.ToLower(trimmed(raw.Email)),
		notes:        trimmed(raw.Notes),
		partySize:    raw.PartySize,
		status:       trimmed(raw.Status),
	}
	if out.customerName == "" {
		return normalizedReservation{}, errUnprocessable("customer_name is required")
	}
	if len([]rune(out.customerName)) > 120 {
		return normalizedReservation{}, errUnprocessable("customer_name must be 120 characters or fewer")
	}
	if out.phone == "" {
		return normalizedReservation{}, errUnprocessable("phone is required")
	}
	if len([]rune(out.phone)) > 40 {
		return normalizedReservation{}, errUnprocessable("phone must be 40 characters or fewer")
	}
	if out.email != "" && !strings.Contains(out.email, "@") {
		return normalizedReservation{}, errUnprocessable("email must be a valid email address")
	}
	if len([]rune(out.notes)) > 500 {
		return normalizedReservation{}, errUnprocessable("notes must be 500 characters or fewer")
	}
	if out.partySize == 0 && public {
		return normalizedReservation{}, errUnprocessable("party_size is required")
	}
	if out.partySize < 1 {
		return normalizedReservation{}, errUnprocessable("party_size must be at least 1")
	}
	if public && (out.partySize < settings.MinPartySize || out.partySize > settings.MaxPartySize) {
		return normalizedReservation{}, errUnprocessable("party_size must be between " + strconv.Itoa(settings.MinPartySize) + " and " + strconv.Itoa(settings.MaxPartySize))
	}
	if out.partySize > 500 {
		return normalizedReservation{}, errUnprocessable("party_size must be 500 or fewer")
	}
	start, err := time.Parse(time.RFC3339, strings.TrimSpace(raw.StartsAt))
	if err != nil {
		return normalizedReservation{}, errUnprocessable("starts_at must be an RFC3339 timestamp with timezone")
	}
	out.startsAt = start.UTC()
	if public {
		out.tableIDs = nil
		out.status = defaultStatus
	} else {
		ids, err := parseFixedTables(raw.TableIDs)
		if err != nil {
			return normalizedReservation{}, err
		}
		out.tableIDs = ids
		if out.status == "" {
			out.status = defaultStatus
		}
		if out.status != "pending" && out.status != "confirmed" {
			return normalizedReservation{}, errUnprocessable("status must be pending or confirmed")
		}
	}
	return out, nil
}

func (s *server) createReservationTx(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant, norm normalizedReservation) (sqlc.Reservation, []uuid.UUID, error) {
	settings := reservationSettingsFor(rest)
	duration := settings.DurationMinutes
	buffer := settings.BufferMinutes
	if err := s.validateReservationTime(ctx, q, rest, norm.startsAt, duration, buffer); err != nil {
		return sqlc.Reservation{}, nil, err
	}
	occEnd := norm.startsAt.Add(time.Duration(duration+buffer) * time.Minute)
	engine, err := s.loadReservationEngine(ctx, q, rest.ID, norm.startsAt.Add(-24*time.Hour), occEnd.Add(24*time.Hour), uuid.Nil)
	if err != nil {
		return sqlc.Reservation{}, nil, err
	}
	tableIDs, err := engine.assign(norm.partySize, norm.startsAt, time.Duration(duration)*time.Minute, time.Duration(buffer)*time.Minute, norm.tableIDs)
	if err != nil {
		return sqlc.Reservation{}, nil, err
	}
	ref, err := newReference("RSV-")
	if err != nil {
		return sqlc.Reservation{}, nil, err
	}
	var primary pgtype.UUID
	if len(tableIDs) > 0 {
		primary = pgtype.UUID{Bytes: tableIDs[0], Valid: true}
	}
	row, err := q.CreateReservation(ctx, sqlc.CreateReservationParams{
		RestaurantID: rest.ID, Reference: ref, CustomerName: norm.customerName, Phone: norm.phone,
		Email: norm.email, PartySize: int32(norm.partySize), StartsAt: norm.startsAt, Status: norm.status,
		Notes: norm.notes, TableID: primary, DurationMinutes: int32(duration), BufferMinutes: int32(buffer),
	})
	if err != nil {
		return sqlc.Reservation{}, nil, err
	}
	for _, tableID := range tableIDs {
		if err := q.InsertReservationTable(ctx, sqlc.InsertReservationTableParams{
			ReservationID: row.ID, TableID: tableID,
		}); err != nil {
			return sqlc.Reservation{}, nil, err
		}
	}
	return row, tableIDs, nil
}

func validReservationStatus(status string) bool {
	switch status {
	case "pending", "confirmed", "seated", "completed", "cancelled", "no_show":
		return true
	}
	return false
}

func parseReservationRange(rest sqlc.Restaurant, fromRaw, toRaw string) (time.Time, time.Time, error) {
	loc := restaurantLocation(rest)
	now := time.Now().In(loc)
	fromDay := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, loc)
	toDay := fromDay
	fromRaw = strings.TrimSpace(fromRaw)
	toRaw = strings.TrimSpace(toRaw)
	if fromRaw != "" {
		parsed, err := time.ParseInLocation("2006-01-02", fromRaw, loc)
		if err != nil {
			return time.Time{}, time.Time{}, errUnprocessable("from must use YYYY-MM-DD")
		}
		fromDay = parsed
	}
	if toRaw != "" {
		parsed, err := time.ParseInLocation("2006-01-02", toRaw, loc)
		if err != nil {
			return time.Time{}, time.Time{}, errUnprocessable("to must use YYYY-MM-DD")
		}
		toDay = parsed
	}
	if toDay.Before(fromDay) {
		return time.Time{}, time.Time{}, errUnprocessable("to must be on or after from")
	}
	return fromDay, toDay.AddDate(0, 0, 1), nil
}

func (s *server) emitReservationEvent(ctx context.Context, q *sqlc.Queries, events *[]pendingEvent, restID uuid.UUID, eventType string, r sqlc.Reservation, extra map[string]any) error {
	payload := map[string]any{
		"reservation_id": r.ID.String(),
		"restaurant_id":  r.RestaurantID.String(),
		"reference":      r.Reference,
		"status":         r.Status,
		"customer_name":  r.CustomerName,
		"party_size":     r.PartySize,
		"starts_at":      r.StartsAt.UTC().Format(time.RFC3339),
		"session_id":     optionalUUIDPtr(r.SessionID),
		"table_label":    "",
	}
	if labels, err := q.ListReservationTables(ctx, r.ID); err == nil && len(labels) > 0 {
		parts := make([]string, 0, len(labels))
		for _, t := range labels {
			parts = append(parts, t.Label)
		}
		payload["table_label"] = strings.Join(parts, ", ")
	}
	for k, v := range extra {
		payload[k] = v
	}
	return s.emitEvent(ctx, q, events, restID, eventType, pgtype.UUID{}, r.SessionID, payload)
}

func (s *server) registerPublicReservations(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "getReservationAvailability",
		Method:      http.MethodGet,
		Path:        "/api/v1/public/restaurants/{restaurantId}/reservation-availability",
		Summary:     "Available table reservation slots for a date and party size",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Date         string `query:"date"`
		PartySize    int    `query:"party_size"`
	}) (*struct{ Body reservationAvailabilityDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, restID)
		if err != nil || rest.ArchivedAt.Valid || !rest.WebsitePublished {
			return nil, errNotFound("restaurant not found")
		}
		out, err := s.reservationAvailability(ctx, s.q, rest, input.Date, input.PartySize)
		if err != nil {
			return nil, err
		}
		return &struct{ Body reservationAvailabilityDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createPublicReservation",
		Method:        http.MethodPost,
		Path:          "/api/v1/public/restaurants/{restaurantId}/reservations",
		Summary:       "Book a table (pending or confirmed according to restaurant settings)",
		Tags:          []string{"public"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         publicReservationBody
	}) (*struct{ Body reservationDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, restID)
		if err != nil || rest.ArchivedAt.Valid || !rest.WebsitePublished {
			return nil, errNotFound("restaurant not found")
		}
		if !rest.ReservationsEnabled {
			return nil, errUnprocessable("Reservations are not enabled for this restaurant.")
		}
		status := "confirmed"
		if rest.ReservationsRequireApproval {
			status = "pending"
		}
		norm, err := s.normalizeReservation(rest, staffReservationBody{
			CustomerName: input.Body.CustomerName, Phone: input.Body.Phone, Email: input.Body.Email,
			PartySize: input.Body.PartySize, StartsAt: input.Body.StartsAt, Notes: input.Body.Notes,
		}, true, status)
		if err != nil {
			return nil, err
		}
		var created sqlc.Reservation
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "reservations:"+rest.ID.String()); err != nil {
				return err
			}
			var err error
			created, _, err = s.createReservationTx(ctx, q, rest, norm)
			if err != nil {
				return err
			}
			return s.emitReservationEvent(ctx, q, &events, rest.ID, "reservation.created", created, map[string]any{"approval_required": rest.ReservationsRequireApproval})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.reservationDTOFor(ctx, s.q, rest, created, true)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body reservationDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getPublicReservation",
		Method:      http.MethodGet,
		Path:        "/api/v1/public/reservations/{token}",
		Summary:     "View and cancel capability for a customer reservation",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		Token string `path:"token"`
	}) (*struct{ Body reservationDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		token, err := uuid.Parse(strings.TrimSpace(input.Token))
		if err != nil {
			return nil, errNotFound("reservation not found")
		}
		res, err := s.q.GetReservationByCancelToken(ctx, token)
		if err != nil {
			return nil, errNotFound("reservation not found")
		}
		rest, err := s.q.GetRestaurant(ctx, res.RestaurantID)
		if err != nil || rest.ArchivedAt.Valid {
			return nil, errNotFound("reservation not found")
		}
		dto, err := s.reservationDTOFor(ctx, s.q, rest, res, true)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body reservationDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "cancelPublicReservation",
		Method:      http.MethodPost,
		Path:        "/api/v1/public/reservations/{token}/cancel",
		Summary:     "Cancel a reservation using its customer token",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		Token string `path:"token"`
	}) (*struct{ Body reservationDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		token, err := uuid.Parse(strings.TrimSpace(input.Token))
		if err != nil {
			return nil, errNotFound("reservation not found")
		}
		res, err := s.q.GetReservationByCancelToken(ctx, token)
		if err != nil {
			return nil, errNotFound("reservation not found")
		}
		rest, err := s.q.GetRestaurant(ctx, res.RestaurantID)
		if err != nil || rest.ArchivedAt.Valid {
			return nil, errNotFound("reservation not found")
		}
		var updated sqlc.Reservation
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM reservations WHERE id = $1 FOR UPDATE", res.ID); err != nil {
				return err
			}
			current, err := q.GetReservation(ctx, res.ID)
			if err != nil {
				return err
			}
			switch current.Status {
			case "cancelled":
				updated = current
				return nil
			case "seated", "completed", "no_show":
				return errConflict("This reservation can no longer be cancelled. Please contact the restaurant.")
			}
			updated, err = q.CancelReservation(ctx, sqlc.CancelReservationParams{ID: current.ID, CancellationReason: "Cancelled by customer"})
			if err != nil {
				return err
			}
			return s.emitReservationEvent(ctx, q, &events, rest.ID, "reservation.cancelled", updated, map[string]any{"by": "customer"})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.reservationDTOFor(ctx, s.q, rest, updated, true)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body reservationDTO }{Body: dto}, nil
	})
}

func (s *server) registerReservations(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listReservations",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/reservations",
		Summary:     "List, search and filter reservations in a local date range",
		Tags:        []string{"reservations"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		From         string `query:"from"`
		To           string `query:"to"`
		Status       string `query:"status"`
		Search       string `query:"search"`
	}) (*struct{ Body []reservationDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID)
		if err != nil {
			return nil, err
		}
		rangeStart, rangeEnd, err := parseReservationRange(*rest, input.From, input.To)
		if err != nil {
			return nil, err
		}
		status := trimmed(input.Status)
		if status != "" && !validReservationStatus(status) {
			return nil, errUnprocessable("status must be one of pending, confirmed, seated, completed, cancelled, no_show")
		}
		var statusPtr *string
		if status != "" {
			statusPtr = &status
		}
		var searchPtr *string
		if search := trimmed(input.Search); search != "" {
			searchPtr = &search
		}
		rows, err := s.q.ListReservationsForRestaurant(ctx, sqlc.ListReservationsForRestaurantParams{
			RestaurantID: restID, RangeStart: rangeStart, RangeEnd: rangeEnd, Status: statusPtr, Search: searchPtr,
		})
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]reservationDTO, 0, len(rows))
		for _, row := range rows {
			dto, err := s.reservationDTOFor(ctx, s.q, *rest, row, false)
			if err != nil {
				return nil, errInternal(err)
			}
			out = append(out, dto)
		}
		return &struct{ Body []reservationDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createReservation",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/reservations",
		Summary:       "Create a manual phone/walk-in reservation",
		Tags:          []string{"reservations"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         staffReservationBody
	}) (*struct{ Body reservationDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID, adminRole...)
		if err != nil {
			return nil, err
		}
		if rest.ArchivedAt.Valid {
			return nil, errConflict("Archived restaurants cannot take reservations.")
		}
		norm, err := s.normalizeReservation(*rest, input.Body, false, "confirmed")
		if err != nil {
			return nil, err
		}
		var created sqlc.Reservation
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "reservations:"+rest.ID.String()); err != nil {
				return err
			}
			var err error
			created, _, err = s.createReservationTx(ctx, q, *rest, norm)
			if err != nil {
				return err
			}
			return s.emitReservationEvent(ctx, q, &events, rest.ID, "reservation.created", created, map[string]any{"by": "staff"})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.reservationDTOFor(ctx, s.q, *rest, created, false)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body reservationDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getReservation",
		Method:      http.MethodGet,
		Path:        "/api/v1/reservations/{reservationId}",
		Summary:     "Get a reservation",
		Tags:        []string{"reservations"},
	}, func(ctx context.Context, input *struct {
		ReservationID string `path:"reservationId"`
	}) (*struct{ Body reservationDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.ReservationID, "reservationId")
		if err != nil {
			return nil, err
		}
		res, err := s.q.GetReservation(ctx, id)
		if err != nil {
			return nil, mapDBError(err, "reservation not found")
		}
		rest, err := s.authorizeRestaurant(ctx, user, res.RestaurantID)
		if err != nil {
			return nil, err
		}
		dto, err := s.reservationDTOFor(ctx, s.q, *rest, res, false)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body reservationDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateReservation",
		Method:      http.MethodPut,
		Path:        "/api/v1/reservations/{reservationId}",
		Summary:     "Edit reservation details, party size, time or table assignment",
		Tags:        []string{"reservations"},
	}, func(ctx context.Context, input *struct {
		ReservationID string `path:"reservationId"`
		Body          staffReservationBody
	}) (*struct{ Body reservationDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.ReservationID, "reservationId")
		if err != nil {
			return nil, err
		}
		res, err := s.q.GetReservation(ctx, id)
		if err != nil {
			return nil, mapDBError(err, "reservation not found")
		}
		rest, err := s.authorizeRestaurant(ctx, user, res.RestaurantID, adminRole...)
		if err != nil {
			return nil, err
		}
		if res.Status != "pending" && res.Status != "confirmed" {
			return nil, errConflict("Only pending or confirmed reservations can be edited.")
		}
		norm, err := s.normalizeReservation(*rest, input.Body, false, res.Status)
		if err != nil {
			return nil, err
		}
		var updated sqlc.Reservation
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "reservations:"+rest.ID.String()); err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, "SELECT id FROM reservations WHERE id = $1 FOR UPDATE", res.ID); err != nil {
				return err
			}
			current, err := q.GetReservation(ctx, res.ID)
			if err != nil {
				return err
			}
			if current.Status != "pending" && current.Status != "confirmed" {
				return errConflict("Only pending or confirmed reservations can be edited.")
			}
			settings := reservationSettingsFor(*rest)
			if err := s.validateReservationTime(ctx, q, *rest, norm.startsAt, settings.DurationMinutes, settings.BufferMinutes); err != nil {
				return err
			}
			occEnd := norm.startsAt.Add(time.Duration(settings.DurationMinutes+settings.BufferMinutes) * time.Minute)
			engine, err := s.loadReservationEngine(ctx, q, rest.ID, norm.startsAt.Add(-24*time.Hour), occEnd.Add(24*time.Hour), res.ID)
			if err != nil {
				return err
			}
			tableIDs, err := engine.assign(norm.partySize, norm.startsAt, time.Duration(settings.DurationMinutes)*time.Minute, time.Duration(settings.BufferMinutes)*time.Minute, norm.tableIDs)
			if err != nil {
				return err
			}
			var primary pgtype.UUID
			if len(tableIDs) > 0 {
				primary = pgtype.UUID{Bytes: tableIDs[0], Valid: true}
			}
			updated, err = q.UpdateReservation(ctx, sqlc.UpdateReservationParams{
				ID: current.ID, CustomerName: norm.customerName, Phone: norm.phone, Email: norm.email,
				PartySize: int32(norm.partySize), StartsAt: norm.startsAt, Notes: norm.notes,
				TableID: primary, DurationMinutes: int32(settings.DurationMinutes), BufferMinutes: int32(settings.BufferMinutes),
			})
			if err != nil {
				return err
			}
			if err := q.DeleteReservationTables(ctx, current.ID); err != nil {
				return err
			}
			for _, tableID := range tableIDs {
				if err := q.InsertReservationTable(ctx, sqlc.InsertReservationTableParams{ReservationID: current.ID, TableID: tableID}); err != nil {
					return err
				}
			}
			return s.emitReservationEvent(ctx, q, &events, rest.ID, "reservation.updated", updated, map[string]any{"by": "staff"})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.reservationDTOFor(ctx, s.q, *rest, updated, false)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body reservationDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "confirmReservation",
		Method:      http.MethodPost,
		Path:        "/api/v1/reservations/{reservationId}/confirm",
		Summary:     "Confirm a pending reservation",
		Tags:        []string{"reservations"},
	}, func(ctx context.Context, input *struct {
		ReservationID string `path:"reservationId"`
	}) (*struct{ Body reservationDTO }, error) {
		return s.changeReservationStatus(ctx, input.ReservationID, adminRole, "confirmed", "reservation.confirmed")
	})

	huma.Register(h, huma.Operation{
		OperationID: "cancelReservation",
		Method:      http.MethodPost,
		Path:        "/api/v1/reservations/{reservationId}/cancel",
		Summary:     "Cancel a reservation",
		Tags:        []string{"reservations"},
	}, func(ctx context.Context, input *struct {
		ReservationID string `path:"reservationId"`
		Body          reservationActionBody
	}) (*struct{ Body reservationDTO }, error) {
		return s.cancelStaffReservation(ctx, input.ReservationID, input.Body.Reason)
	})

	huma.Register(h, huma.Operation{
		OperationID: "noShowReservation",
		Method:      http.MethodPost,
		Path:        "/api/v1/reservations/{reservationId}/no-show",
		Summary:     "Mark a reservation as no-show",
		Tags:        []string{"reservations"},
	}, func(ctx context.Context, input *struct {
		ReservationID string `path:"reservationId"`
	}) (*struct{ Body reservationDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.ReservationID, "reservationId")
		if err != nil {
			return nil, err
		}
		res, err := s.q.GetReservation(ctx, id)
		if err != nil {
			return nil, mapDBError(err, "reservation not found")
		}
		rest, err := s.authorizeRestaurant(ctx, user, res.RestaurantID)
		if err != nil {
			return nil, err
		}
		var updated sqlc.Reservation
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM reservations WHERE id = $1 FOR UPDATE", res.ID); err != nil {
				return err
			}
			current, err := q.GetReservation(ctx, res.ID)
			if err != nil {
				return err
			}
			switch current.Status {
			case "no_show":
				updated = current
				return nil
			case "pending", "confirmed":
				updated, err = q.NoShowReservation(ctx, current.ID)
				if err != nil {
					return err
				}
				return s.emitReservationEvent(ctx, q, &events, rest.ID, "reservation.no_show", updated, nil)
			default:
				return errConflict("This reservation cannot be marked as a no-show from status " + current.Status + ".")
			}
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.reservationDTOFor(ctx, s.q, *rest, updated, false)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body reservationDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "completeReservation",
		Method:      http.MethodPost,
		Path:        "/api/v1/reservations/{reservationId}/complete",
		Summary:     "Mark a seated reservation as completed",
		Tags:        []string{"reservations"},
	}, func(ctx context.Context, input *struct {
		ReservationID string `path:"reservationId"`
	}) (*struct{ Body reservationDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.ReservationID, "reservationId")
		if err != nil {
			return nil, err
		}
		res, err := s.q.GetReservation(ctx, id)
		if err != nil {
			return nil, mapDBError(err, "reservation not found")
		}
		rest, err := s.authorizeRestaurant(ctx, user, res.RestaurantID)
		if err != nil {
			return nil, err
		}
		var updated sqlc.Reservation
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM reservations WHERE id = $1 FOR UPDATE", res.ID); err != nil {
				return err
			}
			current, err := q.GetReservation(ctx, res.ID)
			if err != nil {
				return err
			}
			if current.Status == "completed" {
				updated = current
				return nil
			}
			if current.Status != "seated" {
				return errConflict("Only a seated reservation can be completed.")
			}
			updated, err = q.CompleteReservation(ctx, current.ID)
			if err != nil {
				return err
			}
			return s.emitReservationEvent(ctx, q, &events, rest.ID, "reservation.completed", updated, nil)
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.reservationDTOFor(ctx, s.q, *rest, updated, false)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body reservationDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "seatReservation",
		Method:        http.MethodPost,
		Path:          "/api/v1/reservations/{reservationId}/seat",
		Summary:       "Seat a reservation and open its table session",
		Tags:          []string{"reservations"},
		DefaultStatus: http.StatusOK,
	}, func(ctx context.Context, input *struct {
		ReservationID string `path:"reservationId"`
		Body          reservationActionBody
	}) (*struct{ Body reservationDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.ReservationID, "reservationId")
		if err != nil {
			return nil, err
		}
		res, err := s.q.GetReservation(ctx, id)
		if err != nil {
			return nil, mapDBError(err, "reservation not found")
		}
		rest, err := s.authorizeRestaurant(ctx, user, res.RestaurantID)
		if err != nil {
			return nil, err
		}
		var updated sqlc.Reservation
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "reservations:"+rest.ID.String()); err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, "SELECT id FROM reservations WHERE id = $1 FOR UPDATE", res.ID); err != nil {
				return err
			}
			current, err := q.GetReservation(ctx, res.ID)
			if err != nil {
				return err
			}
			if current.Status == "seated" && current.SessionID.Valid {
				updated = current
				return nil
			}
			if current.Status != "confirmed" {
				return errConflict("Reservation must be confirmed before seating (current status: " + current.Status + ").")
			}
			var tableID uuid.UUID
			if rawTable := strings.TrimSpace(input.Body.TableID); rawTable != "" {
				tableID, err = uuid.Parse(rawTable)
				if err != nil {
					return errUnprocessable("table_id must be a valid UUID")
				}
			} else if current.TableID.Valid {
				tableID = uuid.UUID(current.TableID.Bytes)
			} else if assigned, err := q.ListReservationTables(ctx, current.ID); err == nil && len(assigned) > 0 {
				tableID = assigned[0].TableID
			}
			if tableID == uuid.Nil {
				return errUnprocessable("No table is assigned to this reservation.")
			}
			table, err := q.GetDiningTable(ctx, tableID)
			if err != nil {
				return mapDBError(err, "table not found")
			}
			if table.RestaurantID != rest.ID {
				return errUnprocessable("The table does not belong to this restaurant.")
			}
			if table.Disabled {
				return errConflict("Table " + table.Label + " is disabled.")
			}
			if _, err := tx.Exec(ctx, "SELECT id FROM dining_tables WHERE id = $1 FOR UPDATE", tableID); err != nil {
				return err
			}
			if existing, err := q.GetActiveSessionByTable(ctx, tableID); err == nil {
				return errConflict("Table " + table.Label + " already has an open session (" + existing.ID.String() + ").")
			} else if !errors.Is(err, pgx.ErrNoRows) {
				return err
			}
			if _, err := q.GetMergedSessionByTable(ctx, tableID); err == nil {
				return errConflict("Table " + table.Label + " is merged into another table. Separate the tables before seating a new party.")
			} else if !errors.Is(err, pgx.ErrNoRows) {
				return err
			}
			sess, err := q.CreateTableSession(ctx, sqlc.CreateTableSessionParams{
				RestaurantID: rest.ID, TableID: tableID, GuestCount: current.PartySize,
				OpenedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
			})
			if err != nil {
				return err
			}
			updated, err = q.SeatReservation(ctx, sqlc.SeatReservationParams{
				ID: current.ID, SessionID: pgtype.UUID{Bytes: sess.ID, Valid: true}, TableID: pgtype.UUID{Bytes: tableID, Valid: true},
			})
			if err != nil {
				return err
			}
			if err := s.emitEvent(ctx, q, &events, rest.ID, "session.opened", pgtype.UUID{}, pgtype.UUID{Bytes: sess.ID, Valid: true}, map[string]any{
				"session_id": sess.ID.String(), "table_id": tableID.String(), "table_label": table.Label,
				"guest_count": sess.GuestCount, "reservation_id": current.ID.String(), "reference": current.Reference,
			}); err != nil {
				return err
			}
			return s.emitReservationEvent(ctx, q, &events, rest.ID, "reservation.seated", updated, map[string]any{
				"session_id": sess.ID.String(), "table_label": table.Label,
			})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.reservationDTOFor(ctx, s.q, *rest, updated, false)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body reservationDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listReservationBlocks",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/reservation-blocks",
		Summary:     "List table/restaurant block periods",
		Tags:        []string{"reservations"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		From         string `query:"from"`
		To           string `query:"to"`
	}) (*struct{ Body []reservationBlockDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID)
		if err != nil {
			return nil, err
		}
		rangeStart, rangeEnd, err := parseReservationRange(*rest, input.From, input.To)
		if err != nil {
			return nil, err
		}
		rows, err := s.q.ListReservationBlocksForRestaurant(ctx, sqlc.ListReservationBlocksForRestaurantParams{
			RestaurantID: restID, RangeStart: rangeStart, RangeEnd: rangeEnd,
		})
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]reservationBlockDTO, 0, len(rows))
		for _, b := range rows {
			label := ""
			if b.TableLabel != nil {
				label = *b.TableLabel
			}
			out = append(out, reservationBlockDTO{
				ID: b.ID.String(), RestaurantID: b.RestaurantID.String(), TableID: optionalUUIDPtr(b.TableID),
				TableLabel: label, StartsAt: b.StartsAt.UTC(), EndsAt: b.EndsAt.UTC(), Reason: b.Reason, CreatedAt: b.CreatedAt.UTC(),
			})
		}
		return &struct{ Body []reservationBlockDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createReservationBlock",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/reservation-blocks",
		Summary:       "Block tables or the whole restaurant for reservations",
		Tags:          []string{"reservations"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			TableID  string `json:"table_id,omitempty"`
			StartsAt string `json:"starts_at"`
			EndsAt   string `json:"ends_at"`
			Reason   string `json:"reason,omitempty"`
		}
	}) (*struct{ Body reservationBlockDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID, adminRole...)
		if err != nil {
			return nil, err
		}
		start, err := time.Parse(time.RFC3339, strings.TrimSpace(input.Body.StartsAt))
		if err != nil {
			return nil, errUnprocessable("starts_at must be an RFC3339 timestamp with timezone")
		}
		end, err := time.Parse(time.RFC3339, strings.TrimSpace(input.Body.EndsAt))
		if err != nil {
			return nil, errUnprocessable("ends_at must be an RFC3339 timestamp with timezone")
		}
		start, end = start.UTC(), end.UTC()
		if !end.After(start) {
			return nil, errUnprocessable("ends_at must be after starts_at")
		}
		if !end.After(time.Now()) {
			return nil, errUnprocessable("Block end must be in the future.")
		}
		if end.Sub(start) > 31*24*time.Hour {
			return nil, errUnprocessable("A block cannot be longer than 31 days.")
		}
		reason := trimmed(input.Body.Reason)
		if len([]rune(reason)) > 200 {
			return nil, errUnprocessable("reason must be 200 characters or fewer")
		}
		var tableID pgtype.UUID
		if raw := strings.TrimSpace(input.Body.TableID); raw != "" {
			id, err := uuid.Parse(raw)
			if err != nil {
				return nil, errUnprocessable("table_id must be a valid UUID")
			}
			table, err := s.q.GetDiningTable(ctx, id)
			if err != nil || table.RestaurantID != restID {
				return nil, errUnprocessable("table_id does not belong to this restaurant")
			}
			tableID = pgtype.UUID{Bytes: id, Valid: true}
		}
		var block sqlc.ReservationBlock
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "reservations:"+rest.ID.String()); err != nil {
				return err
			}
			var err error
			block, err = q.CreateReservationBlock(ctx, sqlc.CreateReservationBlockParams{
				RestaurantID: restID, TableID: tableID, StartsAt: start, EndsAt: end, Reason: reason,
				CreatedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
			})
			if err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, restID, "reservation.blocked", pgtype.UUID{}, pgtype.UUID{}, map[string]any{
				"block_id": block.ID.String(), "restaurant_id": restID.String(), "table_id": optionalUUIDPtr(block.TableID),
				"starts_at": block.StartsAt.UTC().Format(time.RFC3339), "ends_at": block.EndsAt.UTC().Format(time.RFC3339), "reason": block.Reason,
			})
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto := reservationBlockDTO{
			ID: block.ID.String(), RestaurantID: restID.String(), TableID: optionalUUIDPtr(block.TableID),
			StartsAt: block.StartsAt.UTC(), EndsAt: block.EndsAt.UTC(), Reason: block.Reason, CreatedAt: block.CreatedAt.UTC(),
		}
		if block.TableID.Valid {
			if t, err := s.q.GetDiningTable(ctx, uuid.UUID(block.TableID.Bytes)); err == nil {
				dto.TableLabel = t.Label
			}
		}
		return &struct{ Body reservationBlockDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "deleteReservationBlock",
		Method:        http.MethodDelete,
		Path:          "/api/v1/reservation-blocks/{blockId}",
		Summary:       "Remove a table/restaurant block period",
		Tags:          []string{"reservations"},
		DefaultStatus: http.StatusNoContent,
	}, func(ctx context.Context, input *struct {
		BlockID string `path:"blockId"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.BlockID, "blockId")
		if err != nil {
			return nil, err
		}
		// Blocks are restaurant-scoped; find the restaurant through the row.
		var blockRest sqlc.ReservationBlock
		err = s.pool.QueryRow(ctx, "SELECT id, restaurant_id, table_id, starts_at, ends_at, reason, created_by, created_at FROM reservation_blocks WHERE id = $1", id).Scan(
			&blockRest.ID, &blockRest.RestaurantID, &blockRest.TableID, &blockRest.StartsAt, &blockRest.EndsAt, &blockRest.Reason, &blockRest.CreatedBy, &blockRest.CreatedAt)
		if err != nil {
			return nil, mapDBError(err, "block not found")
		}
		restID := blockRest.RestaurantID
		if _, err := s.authorizeRestaurant(ctx, user, restID, adminRole...); err != nil {
			return nil, err
		}
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "reservations:"+restID.String()); err != nil {
				return err
			}
			if err := q.DeleteReservationBlock(ctx, sqlc.DeleteReservationBlockParams{ID: id, RestaurantID: restID}); err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, restID, "reservation.unblocked", pgtype.UUID{}, pgtype.UUID{}, map[string]any{"block_id": id.String()})
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		return &struct{}{}, nil
	})
}

func (s *server) changeReservationStatus(ctx context.Context, rawID string, roles []string, targetStatus, eventType string) (*struct{ Body reservationDTO }, error) {
	user, err := s.requireAuth(ctx)
	if err != nil {
		return nil, err
	}
	id, err := parseUUID(rawID, "reservationId")
	if err != nil {
		return nil, err
	}
	res, err := s.q.GetReservation(ctx, id)
	if err != nil {
		return nil, mapDBError(err, "reservation not found")
	}
	rest, err := s.authorizeRestaurant(ctx, user, res.RestaurantID, roles...)
	if err != nil {
		return nil, err
	}
	var updated sqlc.Reservation
	var events []pendingEvent
	txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
		if _, err := tx.Exec(ctx, "SELECT id FROM reservations WHERE id = $1 FOR UPDATE", res.ID); err != nil {
			return err
		}
		current, err := q.GetReservation(ctx, res.ID)
		if err != nil {
			return err
		}
		if current.Status == targetStatus {
			updated = current
			return nil
		}
		if targetStatus == "confirmed" && current.Status != "pending" {
			return errConflict("Only pending reservations can be confirmed.")
		}
		updated, err = q.UpdateReservationStatus(ctx, sqlc.UpdateReservationStatusParams{ID: current.ID, Status: targetStatus})
		if err != nil {
			return err
		}
		return s.emitReservationEvent(ctx, q, &events, rest.ID, eventType, updated, map[string]any{"by": "staff"})
	})
	if txErr != nil {
		var he huma.StatusError
		if errors.As(txErr, &he) {
			return nil, txErr
		}
		return nil, mapDBError(txErr, "")
	}
	s.publishEvents(events)
	dto, err := s.reservationDTOFor(ctx, s.q, *rest, updated, false)
	if err != nil {
		return nil, errInternal(err)
	}
	return &struct{ Body reservationDTO }{Body: dto}, nil
}

func (s *server) cancelStaffReservation(ctx context.Context, rawID, reason string) (*struct{ Body reservationDTO }, error) {
	user, err := s.requireAuth(ctx)
	if err != nil {
		return nil, err
	}
	id, err := parseUUID(rawID, "reservationId")
	if err != nil {
		return nil, err
	}
	res, err := s.q.GetReservation(ctx, id)
	if err != nil {
		return nil, mapDBError(err, "reservation not found")
	}
	rest, err := s.authorizeRestaurant(ctx, user, res.RestaurantID, adminRole...)
	if err != nil {
		return nil, err
	}
	reason = trimmed(reason)
	if len([]rune(reason)) > 300 {
		return nil, errUnprocessable("reason must be 300 characters or fewer")
	}
	var updated sqlc.Reservation
	var events []pendingEvent
	txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
		if _, err := tx.Exec(ctx, "SELECT id FROM reservations WHERE id = $1 FOR UPDATE", res.ID); err != nil {
			return err
		}
		current, err := q.GetReservation(ctx, res.ID)
		if err != nil {
			return err
		}
		switch current.Status {
		case "cancelled":
			updated = current
			return nil
		case "pending", "confirmed":
			updated, err = q.CancelReservation(ctx, sqlc.CancelReservationParams{ID: current.ID, CancellationReason: reason})
			if err != nil {
				return err
			}
			return s.emitReservationEvent(ctx, q, &events, rest.ID, "reservation.cancelled", updated, map[string]any{"by": "staff"})
		default:
			return errConflict("This reservation cannot be cancelled from status " + current.Status + ".")
		}
	})
	if txErr != nil {
		var he huma.StatusError
		if errors.As(txErr, &he) {
			return nil, txErr
		}
		return nil, mapDBError(txErr, "")
	}
	s.publishEvents(events)
	dto, err := s.reservationDTOFor(ctx, s.q, *rest, updated, false)
	if err != nil {
		return nil, errInternal(err)
	}
	return &struct{ Body reservationDTO }{Body: dto}, nil
}
