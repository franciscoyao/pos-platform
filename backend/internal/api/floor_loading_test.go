package api

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"reflect"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

// legacyFloorData reproduces the original floor implementation: it re-fetches
// the restaurant for every table and looks up each open bill individually.
func legacyFloorData(ctx context.Context, q *sqlc.Queries, s *server, restID uuid.UUID) (floorDTO, error) {
	zones, err := q.ListZonesByRestaurant(ctx, restID)
	if err != nil {
		return floorDTO{}, err
	}
	tables, err := q.ListTablesByRestaurant(ctx, restID)
	if err != nil {
		return floorDTO{}, err
	}
	sessions, err := q.ListActiveSessionsByRestaurant(ctx, restID)
	if err != nil {
		return floorDTO{}, err
	}
	sessionByTable := map[uuid.UUID]sqlc.ListActiveSessionsByRestaurantRow{}
	for _, sess := range sessions {
		sessionByTable[sess.TableID] = sess
	}
	mergedSessions, err := q.ListMergedSessionsByRestaurant(ctx, restID)
	if err != nil {
		return floorDTO{}, err
	}
	mergedByTable := map[uuid.UUID]sqlc.ListMergedSessionsByRestaurantRow{}
	for _, merged := range mergedSessions {
		mergedByTable[merged.TableID] = merged
	}
	tablesByZone := map[uuid.UUID][]floorTableDTO{}
	for _, t := range tables {
		baseURL := s.customerBaseURL
		if r, err := q.GetRestaurant(ctx, t.RestaurantID); err == nil {
			baseURL = s.customerBaseURLFor(r.Name)
		}
		ft := floorTableDTO{tableDTO: s.toTableDTOWithBaseURL(t, baseURL), Status: "free"}
		if t.Disabled {
			ft.Status = "disabled"
		} else if sess, ok := sessionByTable[t.ID]; ok {
			ft.Status = sess.Status
			if sess.Status == "open" {
				ft.Status = "occupied"
			}
			id := sess.ID.String()
			ft.SessionID = &id
			ft.GuestCount = int(sess.GuestCount)
			opened := sess.OpenedAt
			ft.OpenedAt = &opened
			if bill, err := q.GetOpenBillBySession(ctx, pgtype.UUID{Bytes: sess.ID, Valid: true}); err == nil {
				bid := bill.ID.String()
				ft.BillID = &bid
				ft.BillTotalCents = bill.TotalCents
				ft.BillPaidCents = bill.PaidCents
			}
		} else if merged, ok := mergedByTable[t.ID]; ok {
			ft.Status = "merged"
			ft.MergedIntoSessionID = optionalUUIDPtr(merged.MergedIntoSessionID)
			ft.MergedIntoTableLabel = merged.MergedIntoTableLabel
			ft.GuestCount = int(merged.GuestCount)
		}
		tablesByZone[t.ZoneID] = append(tablesByZone[t.ZoneID], ft)
	}
	out := floorDTO{
		RestaurantID: restID.String(),
		GeneratedAt:  time.Now().UTC(),
		Zones:        make([]floorZoneDTO, 0, len(zones)),
	}
	for _, z := range zones {
		list := tablesByZone[z.ID]
		if list == nil {
			list = []floorTableDTO{}
		}
		out.Zones = append(out.Zones, floorZoneDTO{
			ID: z.ID.String(), Name: z.Name, SortOrder: int(z.SortOrder), Tables: list,
		})
	}
	return out, nil
}

func compareFloors(t *testing.T, label string, optimized, legacy floorDTO) {
	t.Helper()
	got, want := optimized, legacy
	got.GeneratedAt = time.Time{}
	want.GeneratedAt = time.Time{}
	if reflect.DeepEqual(got, want) {
		return
	}
	gotJSON, _ := json.MarshalIndent(got, "", "  ")
	wantJSON, _ := json.MarshalIndent(want, "", "  ")
	t.Fatalf("%s: optimized floor differs from legacy\noptimized:\n%s\nlegacy:\n%s", label, gotJSON, wantJSON)
}

func floorQueryCounts(t *testing.T, env *testEnv) (optimized floorDTO, optimizedCount int, legacy floorDTO, legacyCount int) {
	t.Helper()
	ctx := context.Background()
	restID := uuid.MustParse(env.restaurantID)
	s := &server{customerBaseURL: "http://test.local"}
	q := sqlc.New(env.pool)
	rest, err := q.GetRestaurant(ctx, restID)
	if err != nil {
		t.Fatalf("load restaurant: %v", err)
	}
	optCounter := &countingDBTX{db: env.pool}
	optimized, err = s.floorData(ctx, sqlc.New(optCounter), rest)
	if err != nil {
		t.Fatalf("optimized floorData: %v", err)
	}
	legacyCounter := &countingDBTX{db: env.pool}
	legacy, err = legacyFloorData(ctx, sqlc.New(legacyCounter), s, restID)
	if err != nil {
		t.Fatalf("legacy floorData: %v", err)
	}
	return optimized, optCounter.count, legacy, legacyCounter.count
}

func (e *testEnv) openSession(tableID string, guests int) sessionDetailDTO {
	e.t.Helper()
	raw := e.request(http.MethodPost, "/api/v1/tables/"+tableID+"/session", map[string]any{"guest_count": guests}, true, http.StatusCreated)
	return decodeJSONBody[sessionDetailDTO](e.t, raw)
}

func (e *testEnv) submitDineInOrder(sessionID, productID string, quantity int) orderDTO {
	e.t.Helper()
	base := "/api/v1/restaurants/" + e.restaurantID
	raw := e.request(http.MethodPost, base+"/orders", map[string]any{
		"session_id":    sessionID,
		"type":          "dine_in",
		"submission_id": uuid.NewString(),
		"notes":         "",
		"items": []map[string]any{
			{"product_id": productID, "quantity": quantity, "course": "main", "notes": "", "modifier_option_ids": []string{}},
		},
	}, true, http.StatusCreated)
	return decodeJSONBody[orderDTO](e.t, raw)
}

func (e *testEnv) sessionBill(sessionID string) billDetailDTO {
	e.t.Helper()
	raw := e.request(http.MethodGet, "/api/v1/sessions/"+sessionID, nil, true, http.StatusOK)
	detail := decodeJSONBody[sessionDetailDTO](e.t, raw)
	if detail.Bill == nil {
		e.t.Fatalf("session %s has no bill", sessionID)
	}
	return *detail.Bill
}

func floorTableMap(floor floorDTO) map[string]floorTableDTO {
	out := map[string]floorTableDTO{}
	for _, z := range floor.Zones {
		for _, tbl := range z.Tables {
			out[tbl.Label] = tbl
		}
	}
	return out
}

func TestIntegrationFloorMatchesLegacy(t *testing.T) {
	env := newIntegrationEnv(t)

	env.request(http.MethodPost, "/api/v1/restaurants/"+env.restaurantID+"/zones", map[string]any{"name": "Esplanada"}, true, http.StatusCreated)
	table3ID := env.createTable(env.zoneID, "3", 4, 390, 10)
	table4ID := env.createTable(env.zoneID, "4", 2, 580, 10)
	table5ID := env.createTable(env.zoneID, "5", 2, 770, 10)
	env.createTable(env.zoneID, "6", 4, 960, 10)

	// Table 1: occupied with a partially paid bill.
	s1 := env.openSession(env.table1ID, 2)
	env.submitDineInOrder(s1.ID, env.picanhaID, 1)
	bill1 := env.sessionBill(s1.ID)
	env.request(http.MethodPost, "/api/v1/bills/"+bill1.ID+"/payments", map[string]any{
		"idempotency_key": uuid.NewString(),
		"method":          "card",
		"amount_cents":    1000,
		"tendered_cents":  nil,
		"reference":       "CARD-FLOOR",
		"allocations":     []any{},
	}, true, http.StatusOK)

	// Table 2 and table 4 have separate orders; table 4 is then merged into table 2.
	s2 := env.openSession(env.table2ID, 3)
	env.submitDineInOrder(s2.ID, env.aguaID, 2)
	s4 := env.openSession(table4ID, 1)
	env.submitDineInOrder(s4.ID, env.aguaID, 1)
	env.request(http.MethodPost, "/api/v1/sessions/"+s2.ID+"/merge", map[string]any{"source_session_id": s4.ID}, true, http.StatusOK)

	// Table 3: bill requested.
	s3 := env.openSession(table3ID, 4)
	env.submitDineInOrder(s3.ID, env.picanhaID, 1)
	env.request(http.MethodPost, "/api/v1/sessions/"+s3.ID+"/request-bill", map[string]any{}, true, http.StatusOK)

	// Table 5: disabled. Table 6: free.
	env.request(http.MethodPut, "/api/v1/tables/"+table5ID+"/disabled", map[string]any{"disabled": true}, true, http.StatusOK)

	opt, optCount, legacy, legacyCount := floorQueryCounts(t, env)
	compareFloors(t, "floor with occupied, merged, bill_requested, disabled, free tables", opt, legacy)

	// 6 tables, 3 active sessions (tables 1, 2, 3).
	// Legacy: 4 base queries + 6 per-table restaurant queries + 3 per-session bill queries = 13.
	if legacyCount != 13 {
		t.Fatalf("legacy query count = %d, want 13", legacyCount)
	}
	// Optimized: 4 base queries + 1 batched open-bills query = 5.
	if optCount != 5 {
		t.Fatalf("optimized query count = %d, want 5", optCount)
	}

	tables := floorTableMap(opt)
	if len(opt.Zones) != 2 || len(opt.Zones[1].Tables) != 0 || opt.Zones[1].Tables == nil {
		t.Fatalf("empty zone should be present with a non-nil empty table list: %+v", opt.Zones)
	}
	t1 := tables["1"]
	if t1.Status != "occupied" || t1.GuestCount != 2 || t1.BillTotalCents != 2500 || t1.BillPaidCents != 1000 {
		t.Fatalf("table 1 state mismatch: %+v", t1)
	}
	if t1.PositionX != 10 || t1.PositionY != 10 || t1.QrPayload == "" || t1.QrToken == "" {
		t.Fatalf("table 1 geometry/QR mismatch: %+v", t1)
	}
	t2 := tables["2"]
	if t2.Status != "occupied" || t2.BillTotalCents != 450 {
		t.Fatalf("table 2 merged bill mismatch: %+v", t2)
	}
	t4 := tables["4"]
	if t4.Status != "merged" || t4.MergedIntoTableLabel != "2" || t4.MergedIntoSessionID == nil || t2.SessionID == nil || *t4.MergedIntoSessionID != *t2.SessionID {
		t.Fatalf("table 4 merged state mismatch: %+v", t4)
	}
	t3 := tables["3"]
	if t3.Status != "bill_requested" || t3.BillTotalCents != 2500 || t3.BillID == nil {
		t.Fatalf("table 3 bill_requested state mismatch: %+v", t3)
	}
	if tables["5"].Status != "disabled" || tables["6"].Status != "free" {
		t.Fatalf("disabled/free table states mismatch: table5=%+v table6=%+v", tables["5"], tables["6"])
	}

	// Separate table 4 back out by its items: bills split again and floor reflects it.
	env.request(http.MethodPost, "/api/v1/sessions/"+s2.ID+"/separate", map[string]any{"source_session_id": s4.ID}, true, http.StatusOK)
	optAfter, optAfterCount, legacyAfter, legacyAfterCount := floorQueryCounts(t, env)
	compareFloors(t, "floor after separating split bill", optAfter, legacyAfter)
	// 4 active sessions now; legacy = 4 + 6 + 4 = 14, optimized = 5.
	if legacyAfterCount != 14 || optAfterCount != 5 {
		t.Fatalf("post-separate query counts: legacy=%d optimized=%d, want 14/5", legacyAfterCount, optAfterCount)
	}
	afterTables := floorTableMap(optAfter)
	if afterTables["2"].Status != "occupied" || afterTables["2"].BillTotalCents != 300 {
		t.Fatalf("table 2 bill after split mismatch: %+v", afterTables["2"])
	}
	if afterTables["4"].Status != "occupied" || afterTables["4"].BillTotalCents != 150 || afterTables["4"].MergedIntoSessionID != nil {
		t.Fatalf("table 4 bill after split mismatch: %+v", afterTables["4"])
	}
}

func TestIntegrationFloorEmptyRestaurant(t *testing.T) {
	env := newIntegrationEnv(t)
	ctx := context.Background()
	var otherRestaurantID uuid.UUID
	if err := env.pool.QueryRow(ctx, `INSERT INTO restaurants (organization_id, name) SELECT organization_id, 'Empty Bistro' FROM restaurants WHERE id = $1 RETURNING id`, uuid.MustParse(env.restaurantID)).Scan(&otherRestaurantID); err != nil {
		t.Fatalf("create empty restaurant fixture: %v", err)
	}
	s := &server{customerBaseURL: "http://test.local"}
	q := sqlc.New(env.pool)
	rest, err := q.GetRestaurant(ctx, otherRestaurantID)
	if err != nil {
		t.Fatalf("load empty restaurant: %v", err)
	}
	optCounter := &countingDBTX{db: env.pool}
	opt, err := s.floorData(ctx, sqlc.New(optCounter), rest)
	if err != nil {
		t.Fatalf("optimized floorData: %v", err)
	}
	legacyCounter := &countingDBTX{db: env.pool}
	legacy, err := legacyFloorData(ctx, sqlc.New(legacyCounter), s, otherRestaurantID)
	if err != nil {
		t.Fatalf("legacy floorData: %v", err)
	}
	compareFloors(t, "empty floor", opt, legacy)
	if opt.Zones == nil || len(opt.Zones) != 0 {
		t.Fatalf("empty floor must return a non-nil empty zones list: %+v", opt.Zones)
	}
	if optCounter.count != 4 || legacyCounter.count != 4 {
		t.Fatalf("empty floor query counts: optimized=%d legacy=%d, want 4/4", optCounter.count, legacyCounter.count)
	}
}

func rawRequest(client *http.Client, method, url, token string, body any) (int, []byte, error) {
	var reader io.Reader
	if body != nil {
		payload, err := json.Marshal(body)
		if err != nil {
			return 0, nil, err
		}
		reader = bytes.NewReader(payload)
	}
	req, err := http.NewRequest(method, url, reader)
	if err != nil {
		return 0, nil, err
	}
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	req.Header.Set("Authorization", "Bearer "+token)
	resp, err := client.Do(req)
	if err != nil {
		return 0, nil, err
	}
	defer resp.Body.Close()
	raw, err := io.ReadAll(resp.Body)
	return resp.StatusCode, raw, err
}

func TestIntegrationFloorConcurrentChanges(t *testing.T) {
	env := newIntegrationEnv(t)
	table3ID := env.createTable(env.zoneID, "3", 4, 390, 10)
	floorURL := env.baseURL + "/api/v1/restaurants/" + env.restaurantID + "/floor"
	moveURL := env.baseURL + "/api/v1/tables/" + env.table1ID + "/position"
	openURL := env.baseURL + "/api/v1/tables/" + env.table2ID + "/session"

	errCh := make(chan error, 64)
	var wg sync.WaitGroup
	// Readers poll the floor while the layout and a table session change.
	for r := 0; r < 4; r++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			client := &http.Client{Timeout: 30 * time.Second}
			for i := 0; i < 12; i++ {
				status, raw, err := rawRequest(client, http.MethodGet, floorURL, env.token, nil)
				if err != nil {
					errCh <- err
					return
				}
				if status != http.StatusOK {
					errCh <- fmt.Errorf("floor status %d", status)
					return
				}
				var floor floorDTO
				if err := json.Unmarshal(raw, &floor); err != nil {
					errCh <- err
					return
				}
				seen := map[string]int{}
				for _, z := range floor.Zones {
					for _, tbl := range z.Tables {
						seen[tbl.ID]++
						switch tbl.Status {
						case "free", "occupied", "disabled", "merged", "bill_requested":
						default:
							errCh <- fmt.Errorf("unexpected table status %q", tbl.Status)
							return
						}
						if tbl.Status == "merged" && (tbl.MergedIntoSessionID == nil || tbl.MergedIntoTableLabel == "") {
							errCh <- fmt.Errorf("merged table missing target details: %+v", tbl)
							return
						}
						if tbl.BillID != nil && tbl.Status != "occupied" && tbl.Status != "bill_requested" {
							errCh <- fmt.Errorf("bill attached to table with status %q", tbl.Status)
							return
						}
					}
				}
				for _, id := range []string{env.table1ID, env.table2ID, table3ID} {
					if seen[id] != 1 {
						errCh <- fmt.Errorf("table %s appeared %d times", id, seen[id])
						return
					}
				}
			}
		}()
	}
	// Writer moves a table and opens/requests a bill on another table concurrently.
	wg.Add(1)
	go func() {
		defer wg.Done()
		client := &http.Client{Timeout: 30 * time.Second}
		for i := 0; i < 10; i++ {
			x := 10
			if i%2 == 1 {
				x = 20
			}
			status, _, err := rawRequest(client, http.MethodPut, moveURL, env.token, map[string]any{"position_x": x, "position_y": 10})
			if err != nil || status != http.StatusOK {
				errCh <- fmt.Errorf("move table failed: status=%d err=%v", status, err)
				return
			}
		}
		status, raw, err := rawRequest(client, http.MethodPost, openURL, env.token, map[string]any{"guest_count": 2})
		if err != nil || status != http.StatusCreated {
			errCh <- fmt.Errorf("open session failed: status=%d err=%v body=%s", status, err, clip(raw, 200))
			return
		}
		var session sessionDetailDTO
		if err := json.Unmarshal(raw, &session); err != nil {
			errCh <- err
			return
		}
		status, _, err = rawRequest(client, http.MethodPost, env.baseURL+"/api/v1/sessions/"+session.ID+"/request-bill", env.token, map[string]any{})
		if err != nil || status != http.StatusOK {
			errCh <- fmt.Errorf("request bill failed: status=%d err=%v", status, err)
		}
	}()
	wg.Wait()
	close(errCh)
	for err := range errCh {
		t.Fatalf("concurrent floor access failed: %v", err)
	}

	raw := env.request(http.MethodGet, "/api/v1/restaurants/"+env.restaurantID+"/floor", nil, true, http.StatusOK)
	final := decodeJSONBody[floorDTO](t, raw)
	tables := floorTableMap(final)
	if tables["1"].PositionX != 20 {
		t.Fatalf("expected final table 1 position 20, got %d", tables["1"].PositionX)
	}
	if tables["2"].Status != "bill_requested" || tables["2"].BillID == nil {
		t.Fatalf("expected table 2 bill_requested with bill, got %+v", tables["2"])
	}
}
