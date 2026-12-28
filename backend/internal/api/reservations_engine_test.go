package api

import (
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

func testTable(zone uuid.UUID, label string, capacity int32) sqlc.DiningTable {
	return sqlc.DiningTable{
		ID:       uuid.New(),
		ZoneID:   zone,
		Label:    label,
		Capacity: capacity,
		QrToken:  uuid.New(),
	}
}

func testEngine(tables ...sqlc.DiningTable) *reservationEngine {
	e := &reservationEngine{
		tables: tables,
		byID:   map[uuid.UUID]sqlc.DiningTable{},
	}
	for _, tbl := range tables {
		e.byID[tbl.ID] = tbl
	}
	return e
}

func TestReservationAssignPrefersSmallestFittingTable(t *testing.T) {
	zone := uuid.New()
	small := testTable(zone, "1", 2)
	medium := testTable(zone, "2", 4)
	large := testTable(zone, "3", 8)
	e := testEngine(large, medium, small)
	start := time.Date(2027, 1, 10, 19, 0, 0, 0, time.UTC)

	got, err := e.assign(2, start, 90*time.Minute, 15*time.Minute, nil)
	if err != nil {
		t.Fatalf("assign party of 2: %v", err)
	}
	if len(got) != 1 || got[0] != small.ID {
		t.Fatalf("party of 2 should get smallest fitting table %s, got %v", small.Label, got)
	}

	got, err = e.assign(5, start, 90*time.Minute, 15*time.Minute, nil)
	if err != nil {
		t.Fatalf("assign party of 5: %v", err)
	}
	if len(got) != 1 || got[0] != large.ID {
		t.Fatalf("party of 5 should get table 3, got %v", got)
	}
}

func TestReservationAssignCombinesTablesInSameZone(t *testing.T) {
	zoneA := uuid.New()
	zoneB := uuid.New()
	a1 := testTable(zoneA, "A1", 2)
	a2 := testTable(zoneA, "A2", 2)
	a3 := testTable(zoneA, "A3", 2)
	b1 := testTable(zoneB, "B1", 2)
	b2 := testTable(zoneB, "B2", 2)
	e := testEngine(a1, a2, a3, b1, b2)
	start := time.Date(2027, 1, 10, 19, 0, 0, 0, time.UTC)

	got, err := e.assign(5, start, 90*time.Minute, 15*time.Minute, nil)
	if err != nil {
		t.Fatalf("assign party of 5: %v", err)
	}
	if len(got) != 3 {
		t.Fatalf("party of 5 should require 3 two-seat tables, got %d", len(got))
	}
	seenZone := map[uuid.UUID]bool{}
	for _, id := range got {
		seenZone[e.byID[id].ZoneID] = true
	}
	if len(seenZone) != 1 {
		t.Fatalf("combined tables must stay within one zone: %v", got)
	}
}

func TestReservationAssignRejectsWhenNoCapacity(t *testing.T) {
	zone := uuid.New()
	e := testEngine(testTable(zone, "1", 2), testTable(zone, "2", 2))
	start := time.Date(2027, 1, 10, 19, 0, 0, 0, time.UTC)
	if _, err := e.assign(10, start, 90*time.Minute, 15*time.Minute, nil); err == nil {
		t.Fatal("expected conflict when party exceeds total capacity")
	}
}

func TestReservationAssignRespectsDisabledTables(t *testing.T) {
	zone := uuid.New()
	disabled := testTable(zone, "1", 8)
	disabled.Disabled = true
	open := testTable(zone, "2", 2)
	e := testEngine(disabled, open)
	start := time.Date(2027, 1, 10, 19, 0, 0, 0, time.UTC)

	got, err := e.assign(4, start, 90*time.Minute, 15*time.Minute, nil)
	if err == nil {
		t.Fatalf("party of 4 must not use disabled table 1, got %v", got)
	}
	got, err = e.assign(2, start, 90*time.Minute, 15*time.Minute, nil)
	if err != nil || len(got) != 1 || got[0] != open.ID {
		t.Fatalf("party of 2 should use enabled table 2, got %v err %v", got, err)
	}
}

func TestReservationAssignBusyWindowIncludesBufferAndIsHalfOpen(t *testing.T) {
	zone := uuid.New()
	tbl := testTable(zone, "1", 4)
	e := testEngine(tbl)
	firstStart := time.Date(2027, 1, 10, 19, 0, 0, 0, time.UTC)
	// Occupy 19:00 + 90m duration + 15m buffer = ends 20:45.
	e.busy = append(e.busy, reservationBusyWindow{
		reservationID: uuid.New(),
		tableID:       tbl.ID,
		start:         firstStart,
		end:           firstStart.Add(105 * time.Minute),
	})

	duration, buffer := 90*time.Minute, 15*time.Minute
	if _, err := e.assign(2, firstStart.Add(90*time.Minute), duration, buffer, nil); err == nil {
		t.Fatal("20:30 start overlaps the 15 minute buffer and must be rejected")
	}
	if _, err := e.assign(2, firstStart.Add(75*time.Minute), duration, buffer, nil); err == nil {
		t.Fatal("20:15 start overlaps the reservation and must be rejected")
	}
	// Back-to-back at 20:45 is allowed because intervals are half-open.
	got, err := e.assign(2, firstStart.Add(105*time.Minute), duration, buffer, nil)
	if err != nil || len(got) != 1 || got[0] != tbl.ID {
		t.Fatalf("20:45 start should be allowed, got %v err %v", got, err)
	}
}

func TestReservationAssignRespectsBlocks(t *testing.T) {
	zone := uuid.New()
	tbl := testTable(zone, "1", 4)
	e := testEngine(tbl)
	start := time.Date(2027, 1, 10, 19, 0, 0, 0, time.UTC)
	e.blocks = append(e.blocks, sqlc.ReservationBlock{
		ID:           uuid.New(),
		RestaurantID: uuid.New(),
		TableID:      pgtype.UUID{Bytes: tbl.ID, Valid: true},
		StartsAt:     start,
		EndsAt:       start.Add(2 * time.Hour),
		Reason:       "maintenance",
	})
	if _, err := e.assign(2, start, 90*time.Minute, 15*time.Minute, nil); err == nil {
		t.Fatal("blocked table must not be assignable")
	}
	// A restaurant-wide block (table_id NULL) blocks every table.
	e2 := testEngine(tbl)
	e2.blocks = append(e2.blocks, sqlc.ReservationBlock{
		ID:           uuid.New(),
		RestaurantID: uuid.New(),
		StartsAt:     start,
		EndsAt:       start.Add(2 * time.Hour),
	})
	if _, err := e2.assign(2, start, 90*time.Minute, 15*time.Minute, nil); err == nil {
		t.Fatal("restaurant-wide block must block every table")
	}
}

func TestReservationAssignFixedTables(t *testing.T) {
	zone := uuid.New()
	t1 := testTable(zone, "1", 2)
	t2 := testTable(zone, "2", 2)
	t3 := testTable(zone, "3", 4)
	disabled := testTable(zone, "4", 4)
	disabled.Disabled = true
	e := testEngine(t1, t2, t3, disabled)
	start := time.Date(2027, 1, 10, 19, 0, 0, 0, time.UTC)
	duration, buffer := 90*time.Minute, 15*time.Minute

	got, err := e.assign(4, start, duration, buffer, []uuid.UUID{t1.ID, t2.ID})
	if err != nil {
		t.Fatalf("fixed tables with enough combined capacity should succeed: %v", err)
	}
	if len(got) != 2 || got[0] != t1.ID || got[1] != t2.ID {
		t.Fatalf("fixed assignment should preserve requested order, got %v", got)
	}
	if _, err := e.assign(5, start, duration, buffer, []uuid.UUID{t1.ID, t2.ID}); err == nil {
		t.Fatal("fixed tables with insufficient capacity must be rejected")
	}
	if _, err := e.assign(2, start, duration, buffer, []uuid.UUID{disabled.ID}); err == nil {
		t.Fatal("disabled fixed table must be rejected")
	}
	if _, err := e.assign(2, start, duration, buffer, []uuid.UUID{t1.ID, t1.ID}); err == nil {
		t.Fatal("duplicate fixed table ids must be rejected")
	}
	if _, err := e.assign(2, start, duration, buffer, []uuid.UUID{uuid.New()}); err == nil {
		t.Fatal("unknown table id must be rejected")
	}

	// Fixed tables must also respect existing busy windows.
	e.busy = append(e.busy, reservationBusyWindow{
		reservationID: uuid.New(), tableID: t3.ID,
		start: start.Add(-30 * time.Minute), end: start.Add(30 * time.Minute),
	})
	if _, err := e.assign(2, start, duration, buffer, []uuid.UUID{t3.ID}); err == nil {
		t.Fatal("busy fixed table must be rejected")
	}
}

func TestReservationOccupyEnd(t *testing.T) {
	start := time.Date(2027, 1, 10, 19, 0, 0, 0, time.UTC)
	r := sqlc.Reservation{StartsAt: start, DurationMinutes: 90, BufferMinutes: 15}
	if got := reservationOccupyEnd(r); !got.Equal(start.Add(105 * time.Minute)) {
		t.Fatalf("reservationOccupyEnd = %v, want %v", got, start.Add(105*time.Minute))
	}
}
