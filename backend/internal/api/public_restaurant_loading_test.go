package api

import (
	"context"
	"encoding/json"
	"net/http"
	"reflect"
	"testing"
	"time"

	"github.com/google/uuid"

	"pos-platform/backend/internal/database/sqlc"
)

// legacyLoadPublicRestaurantData mirrors the original per-restaurant loading
// using the single-restaurant sqlc queries, so tests can compare both the
// returned DTOs and the number of SQL statements.
func legacyLoadPublicRestaurantData(ctx context.Context, q *sqlc.Queries, id uuid.UUID) (*publicRestaurantData, error) {
	data := &publicRestaurantData{}
	kinds, err := q.ListRestaurantMediaKinds(ctx, id)
	if err != nil {
		return nil, err
	}
	for _, k := range kinds {
		data.mediaKinds = append(data.mediaKinds, sqlc.ListRestaurantMediaKindsForRestaurantsRow{
			RestaurantID: id, Kind: k.Kind, Width: k.Width, Height: k.Height, UpdatedAt: k.UpdatedAt,
		})
	}
	hours, err := q.ListOpeningHours(ctx, id)
	if err != nil {
		return nil, err
	}
	data.hours = hours
	closures, err := q.ListClosureDates(ctx, id)
	if err != nil {
		return nil, err
	}
	data.closures = closures
	periods, err := q.ListOpeningPeriods(ctx, id)
	if err != nil {
		return nil, err
	}
	data.periods = periods
	overrides, err := q.ListDateOverrides(ctx, id)
	if err != nil {
		return nil, err
	}
	data.overrides = overrides
	loadOpeningSchedule(ctx, q, id, "dine_in")
	loadOpeningSchedule(ctx, q, id, "takeaway")
	pauses, err := q.ListServicePauses(ctx, id)
	if err != nil {
		return nil, err
	}
	data.pauses = pauses
	return data, nil
}

func TestPublicRestaurantBatchLoadingMatchesLegacyAndReducesQueries(t *testing.T) {
	env := newIntegrationEnv(t)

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

	ctx := context.Background()
	firstID := uuid.MustParse(env.restaurantID)
	secondID := uuid.MustParse(second.ID)

	// Service-specific periods on the second restaurant while the first keeps
	// the generated "all" periods; overrides differ per service and date.
	if _, err := env.pool.Exec(ctx, `DELETE FROM restaurant_opening_periods WHERE restaurant_id = $1`, secondID); err != nil {
		t.Fatalf("clear second opening periods: %v", err)
	}
	if _, err := env.pool.Exec(ctx, `
		INSERT INTO restaurant_opening_periods (restaurant_id, day_of_week, opens_at, closes_at, sort_order, service) VALUES
			($1, 1, '08:00', '11:00', 0, 'takeaway'),
			($1, 1, '12:00', '14:30', 1, 'dine_in'),
			($1, 1, '18:00', '22:00', 0, 'dine_in'),
			($1, 3, '18:30', '23:30', 0, 'all');
	`, secondID); err != nil {
		t.Fatalf("seed second opening periods: %v", err)
	}

	dayOne := time.Now().UTC().AddDate(0, 0, 10).Format("2006-01-02")
	dayTwo := time.Now().UTC().AddDate(0, 0, 11).Format("2006-01-02")
	if _, err := env.pool.Exec(ctx, `
		INSERT INTO restaurant_date_overrides (restaurant_id, override_date, closed, opens_at, closes_at, reason, sort_order, service) VALUES
			($1, $2, TRUE, NULL, NULL, 'Holiday', 0, 'all'),
			($1, $2, FALSE, '18:00', '21:00', 'Special', 1, 'dine_in'),
			($1, $3, FALSE, '10:00', '15:00', 'Weekend', 0, 'takeaway'),
			($4, $2, FALSE, '12:00', '15:00', 'Lunch', 0, 'dine_in'),
			($4, $3, TRUE, NULL, NULL, 'Closed', 0, 'all')
	`, firstID, dayOne, dayTwo, secondID); err != nil {
		t.Fatalf("seed date overrides: %v", err)
	}

	if _, err := env.pool.Exec(ctx, `
		INSERT INTO restaurant_media (restaurant_id, kind, content_type, data, width, height) VALUES
			($1, 'logo', 'image/png', $3, 32, 32),
			($1, 'cover', 'image/png', $3, 640, 360),
			($2, 'logo', 'image/png', $3, 48, 48)
	`, firstID, secondID, []byte{1, 2, 3}); err != nil {
		t.Fatalf("seed restaurant media: %v", err)
	}

	now := time.Now().UTC()
	if _, err := env.pool.Exec(ctx, `
		INSERT INTO restaurant_service_pauses (restaurant_id, service, reason_pt, reason_en, starts_at, ends_at) VALUES
			($1, 'reservation', 'Manutenção', 'Maintenance', $3, $4),
			($2, 'takeaway', 'Sem cozinha', 'Kitchen closed', $3, $4),
			($2, 'dine_in', 'Terminado', 'Ended', $5, $6)
	`, firstID, secondID, now.Add(-time.Hour), now.Add(time.Hour), now.Add(-2*time.Hour), now.Add(-time.Hour)); err != nil {
		t.Fatalf("seed service pauses: %v", err)
	}

	listRaw := env.request(http.MethodGet, "/api/v1/public/restaurants", nil, false, http.StatusOK)
	list := decodeJSONBody[[]publicRestaurantDTO](t, listRaw)
	if len(list) != 2 {
		t.Fatalf("expected 2 public restaurants, got %d", len(list))
	}
	byID := make(map[string]publicRestaurantDTO, len(list))
	for _, item := range list {
		byID[item.ID] = item
	}
	for _, id := range []string{env.restaurantID, second.ID} {
		detailRaw := env.request(http.MethodGet, "/api/v1/public/restaurants/"+id, nil, false, http.StatusOK)
		detail := decodeJSONBody[publicRestaurantDTO](t, detailRaw)
		listed, ok := byID[id]
		if !ok {
			t.Fatalf("public list missing restaurant %s", id)
		}
		if !reflect.DeepEqual(listed, detail) {
			a, _ := json.MarshalIndent(listed, "", "  ")
			b, _ := json.MarshalIndent(detail, "", "  ")
			t.Fatalf("list and detail differ for %s:\nlist=%s\ndetail=%s", id, a, b)
		}
	}

	countDB := &countingDBTX{db: env.pool}
	q := sqlc.New(countDB)

	restaurants, err := q.ListPublicRestaurants(ctx)
	if err != nil {
		t.Fatalf("list public restaurants: %v", err)
	}
	ids := make([]uuid.UUID, 0, len(restaurants))
	for _, r := range restaurants {
		ids = append(ids, r.ID)
	}
	start := countDB.count
	batched, err := loadPublicRestaurantData(ctx, q, ids)
	if err != nil {
		t.Fatalf("load batched public restaurant data: %v", err)
	}
	batchedCount := countDB.count - start
	if batchedCount != 6 {
		t.Fatalf("expected 6 batched related queries, got %d", batchedCount)
	}
	if countDB.count != 7 {
		t.Fatalf("expected 7 total SQL statements for the public restaurant list, got %d", countDB.count)
	}

	for _, r := range restaurants {
		data := batched[r.ID]
		if data == nil {
			t.Fatalf("missing batched data for %s", r.ID)
		}
		got := (&server{}).publicRestaurantDetailFromData(r, data)

		start = countDB.count
		legacyData, err := legacyLoadPublicRestaurantData(ctx, q, r.ID)
		if err != nil {
			t.Fatalf("load legacy public restaurant data: %v", err)
		}
		legacyCount := countDB.count - start
		if legacyCount != 12 {
			t.Fatalf("expected 12 legacy per-restaurant queries, got %d", legacyCount)
		}
		want := (&server{}).publicRestaurantDetailFromData(r, legacyData)
		if !reflect.DeepEqual(got, want) {
			a, _ := json.MarshalIndent(got, "", "  ")
			b, _ := json.MarshalIndent(want, "", "  ")
			t.Fatalf("batched DTO differs from legacy for %s:\nbatched=%s\nlegacy=%s", r.ID, a, b)
		}
	}

	if rest, err := q.GetRestaurant(ctx, firstID); err != nil {
		t.Fatalf("get restaurant: %v", err)
	} else {
		start = countDB.count
		if _, err := (&server{}).publicRestaurantDetail(ctx, q, rest); err != nil {
			t.Fatalf("single public restaurant detail: %v", err)
		}
		if got := countDB.count - start; got != 6 {
			t.Fatalf("expected 6 related queries for single detail, got %d", got)
		}
	}
}
