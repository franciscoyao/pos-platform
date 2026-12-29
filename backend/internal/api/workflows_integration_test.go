package api

import (
	"bytes"
	"context"
	"encoding/base64"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"net/url"
	"os"
	"reflect"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"pos-platform/backend/internal/database"
)

// Integration tests in this file run only when POS_TEST_DATABASE_URL points at
// an ephemeral localhost PostgreSQL database whose name ends in "_test".
// They reset the public schema and apply all migrations, so they must never be
// aimed at a production or shared database.

func integrationPool(t *testing.T) *pgxpool.Pool {
	t.Helper()
	dsn := strings.TrimSpace(os.Getenv("POS_TEST_DATABASE_URL"))
	if dsn == "" {
		t.Skip("POS_TEST_DATABASE_URL not set; run scripts/test-integration.sh to execute integration tests")
	}
	parsed, err := url.Parse(dsn)
	if err != nil {
		t.Fatalf("POS_TEST_DATABASE_URL is not a valid PostgreSQL URL: %v", err)
	}
	switch parsed.Hostname() {
	case "localhost", "127.0.0.1", "::1":
	default:
		t.Fatalf("refusing to run integration tests against non-local host %q", parsed.Hostname())
	}
	if !strings.HasSuffix(strings.TrimPrefix(parsed.Path, "/"), "_test") {
		t.Fatalf("refusing to run integration tests against database %q: name must end in _test", strings.TrimPrefix(parsed.Path, "/"))
	}
	ctx, cancel := context.WithTimeout(context.Background(), 60*time.Second)
	defer cancel()
	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		t.Fatalf("connect test database: %v", err)
	}
	if err := pool.Ping(ctx); err != nil {
		pool.Close()
		t.Fatalf("ping test database: %v", err)
	}
	if _, err := pool.Exec(ctx, "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"); err != nil {
		pool.Close()
		t.Fatalf("reset test schema: %v", err)
	}
	logger := slog.New(slog.NewTextHandler(io.Discard, nil))
	if err := database.Migrate(ctx, pool, logger); err != nil {
		pool.Close()
		t.Fatalf("migrate test database: %v", err)
	}
	t.Cleanup(pool.Close)
	return pool
}

func newIntegrationEnv(t *testing.T) *testEnv {
	t.Helper()
	pool := integrationPool(t)
	logger := slog.New(slog.NewTextHandler(io.Discard, nil))
	handler := NewRouter(Deps{
		DB:              pool,
		Pool:            pool,
		Logger:          logger,
		CustomerBaseURL: "http://test.local",
	})
	srv := httptest.NewServer(handler)
	t.Cleanup(srv.Close)
	env := &testEnv{t: t, pool: pool, baseURL: srv.URL, client: srv.Client()}

	statusRaw := env.request(http.MethodGet, "/api/v1/setup/status", nil, false, http.StatusOK)
	status := decodeJSONBody[struct {
		NeedsSetup bool `json:"needs_setup"`
	}](t, statusRaw)
	if !status.NeedsSetup {
		t.Fatal("fresh test database should require setup")
	}

	hours := make([]map[string]any, 0, 14)
	for day := 0; day <= 6; day++ {
		hours = append(hours,
			map[string]any{"day_of_week": day, "service": "lunch", "opens_at": "11:30", "closes_at": "15:00", "closed": false},
			map[string]any{"day_of_week": day, "service": "dinner", "opens_at": "18:00", "closes_at": "22:30", "closed": false},
		)
	}
	setupRaw := env.request(http.MethodPost, "/api/v1/setup", map[string]any{
		"organization_name": "Test Organization",
		"owner_name":        "Test Owner",
		"owner_email":       "owner@example.test",
		"owner_pin":         "24681357",
		"restaurant": map[string]any{
			"name":                 "Test Bistro",
			"address":              "Test Street 1",
			"phone":                "+351 210 000 000",
			"email":                "bistro@example.test",
			"currency":             "EUR",
			"timezone":             "UTC",
			"takeaway_enabled":     true,
			"reservations_enabled": true,
			"qr_ordering_enabled":  false,
			"opening_hours":        hours,
		},
	}, false, http.StatusCreated)
	setup := decodeJSONBody[loginResponse](t, setupRaw)
	if setup.Token == "" {
		t.Fatal("setup did not return a session token")
	}
	if len(setup.User.Memberships) != 1 {
		t.Fatalf("expected 1 owner membership, got %d", len(setup.User.Memberships))
	}
	env.token = setup.Token
	env.restaurantID = setup.User.Memberships[0].RestaurantID

	env.zoneID = env.createZone("Sala")
	env.table1ID = env.createTable(env.zoneID, "1", 2, 10, 10)
	env.table2ID = env.createTable(env.zoneID, "2", 4, 200, 10)
	env.kitchenPrinterID = env.createPrinter("Kitchen Printer", "127.0.0.1", 9100, "kitchen", 80)

	menuRaw := env.request(http.MethodPost, "/api/v1/restaurants/"+env.restaurantID+"/menus", map[string]any{
		"type": "dine_in",
		"name": "Dine-In",
	}, true, http.StatusCreated)
	dineMenu := decodeJSONBody[menuDetailDTO](t, menuRaw)
	if dineMenu.Type != "dine_in" || !dineMenu.Active {
		t.Fatalf("unexpected dine-in menu state: type=%q active=%v", dineMenu.Type, dineMenu.Active)
	}
	env.dineMenuID = dineMenu.ID
	env.dineCategoryID = env.createCategory(env.dineMenuID, "Pratos", "Dishes")
	env.picanhaID = env.createProduct(env.dineMenuID, env.dineCategoryID, "Picanha", 2500, 2300, "kitchen", true, true, 20)
	env.aguaID = env.createProduct(env.dineMenuID, env.dineCategoryID, "Água", 150, 1300, "bar", true, true, 1)
	env.soldOutID = env.createProduct(env.dineMenuID, env.dineCategoryID, "Vinho", 500, 2300, "bar", false, true, 0)
	env.disabledID = env.createProduct(env.dineMenuID, env.dineCategoryID, "Sopa", 400, 1300, "kitchen", true, false, 0)
	return env
}

type testEnv struct {
	t                *testing.T
	pool             *pgxpool.Pool
	baseURL          string
	client           *http.Client
	token            string
	restaurantID     string
	zoneID           string
	table1ID         string
	table2ID         string
	kitchenPrinterID string
	dineMenuID       string
	dineCategoryID   string
	picanhaID        string
	aguaID           string
	soldOutID        string
	disabledID       string
}

func safePath(path string) string {
	if strings.Contains(path, "/api/v1/public/reservations/") {
		return "/api/v1/public/reservations/<redacted>"
	}
	return path
}

func clip(raw []byte, limit int) string {
	s := strings.TrimSpace(string(raw))
	if len(s) <= limit {
		return s
	}
	return s[:limit] + "..."
}

func (e *testEnv) request(method, path string, body any, auth bool, wantStatus int) []byte {
	e.t.Helper()
	var reader io.Reader
	if body != nil {
		var payload []byte
		switch v := body.(type) {
		case string:
			payload = []byte(v)
		default:
			var err error
			payload, err = json.Marshal(body)
			if err != nil {
				e.t.Fatalf("marshal %s %s body: %v", method, safePath(path), err)
			}
		}
		reader = bytes.NewReader(payload)
	}
	req, err := http.NewRequest(method, e.baseURL+path, reader)
	if err != nil {
		e.t.Fatalf("build request %s %s: %v", method, safePath(path), err)
	}
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	if auth {
		req.Header.Set("Authorization", "Bearer "+e.token)
	}
	resp, err := e.client.Do(req)
	if err != nil {
		e.t.Fatalf("%s %s: request failed: %v", method, safePath(path), err)
	}
	defer resp.Body.Close()
	raw, err := io.ReadAll(resp.Body)
	if err != nil {
		e.t.Fatalf("%s %s: read response: %v", method, safePath(path), err)
	}
	if resp.StatusCode != wantStatus {
		e.t.Fatalf("%s %s: status %d, want %d; body: %s", method, safePath(path), resp.StatusCode, wantStatus, clip(raw, 500))
	}
	return raw
}

func decodeJSONBody[T any](t *testing.T, raw []byte) T {
	t.Helper()
	var out T
	if err := json.Unmarshal(raw, &out); err != nil {
		t.Fatalf("decode JSON response: %v; body: %s", err, clip(raw, 300))
	}
	return out
}

func (e *testEnv) createZone(name string) string {
	e.t.Helper()
	raw := e.request(http.MethodPost, "/api/v1/restaurants/"+e.restaurantID+"/zones", map[string]any{"name": name}, true, http.StatusCreated)
	return decodeJSONBody[zoneDTO](e.t, raw).ID
}

func (e *testEnv) createTable(zoneID, label string, capacity, x, y int) string {
	e.t.Helper()
	raw := e.request(http.MethodPost, "/api/v1/zones/"+zoneID+"/tables", map[string]any{
		"label": label, "capacity": capacity, "position_x": x, "position_y": y, "width": 140, "height": 90,
	}, true, http.StatusCreated)
	dto := decodeJSONBody[tableDTO](e.t, raw)
	if dto.Label != label {
		e.t.Fatalf("created table label = %q, want %q", dto.Label, label)
	}
	return dto.ID
}

func (e *testEnv) createPrinter(name, ip string, port int, station string, width int) string {
	e.t.Helper()
	raw := e.request(http.MethodPost, "/api/v1/restaurants/"+e.restaurantID+"/printers", map[string]any{
		"name": name, "connection_type": "lan", "ip_address": ip, "port": port,
		"device_address": "", "device_name": "", "station": station, "paper_width_mm": width, "enabled": true,
	}, true, http.StatusCreated)
	dto := decodeJSONBody[printerDTO](e.t, raw)
	return dto.ID
}

func (e *testEnv) createCategory(menuID, namePt, nameEn string) string {
	e.t.Helper()
	raw := e.request(http.MethodPost, "/api/v1/menus/"+menuID+"/categories", map[string]any{
		"name_pt": namePt, "name_en": nameEn,
	}, true, http.StatusCreated)
	return decodeJSONBody[categoryDTO](e.t, raw).ID
}

func (e *testEnv) createProduct(menuID, categoryID, name string, price int64, vat int, station string, inStock, enabled bool, prep int) string {
	e.t.Helper()
	raw := e.request(http.MethodPost, "/api/v1/menus/"+menuID+"/products", map[string]any{
		"category_id":    categoryID,
		"name_pt":        name,
		"name_en":        name,
		"description_pt": "",
		"description_en": "",
		"price_cents":    price,
		"vat_rate_bps":   vat,
		"allergens":      []string{},
		"dietary":        []string{},
		"station":        station,
		"prep_minutes":   prep,
		"in_stock":       inStock,
		"enabled":        enabled,
	}, true, http.StatusCreated)
	dto := decodeJSONBody[productDTO](e.t, raw)
	if dto.NamePt != name || dto.PriceCents != price || dto.VatRateBps != int32(vat) {
		e.t.Fatalf("created product mismatch: name=%q price=%d vat=%d", dto.NamePt, dto.PriceCents, dto.VatRateBps)
	}
	return dto.ID
}

func (e *testEnv) createTakeawayMenu() (menuID, bitoqueID string) {
	e.t.Helper()
	raw := e.request(http.MethodPost, "/api/v1/restaurants/"+e.restaurantID+"/menus", map[string]any{
		"type": "takeaway", "name": "Takeaway",
	}, true, http.StatusCreated)
	menu := decodeJSONBody[menuDetailDTO](e.t, raw)
	catID := e.createCategory(menu.ID, "Pratos", "Dishes")
	bitoque := e.createProduct(menu.ID, catID, "Bitoque", 2500, 2300, "kitchen", true, true, 20)
	return menu.ID, bitoque
}

type floorTableView struct {
	ID             string  `json:"id"`
	Label          string  `json:"label"`
	Capacity       int     `json:"capacity"`
	Status         string  `json:"status"`
	SessionID      *string `json:"session_id"`
	GuestCount     int     `json:"guest_count"`
	BillID         *string `json:"bill_id"`
	BillTotalCents int64   `json:"bill_total_cents"`
	BillPaidCents  int64   `json:"bill_paid_cents"`
}

type floorZoneView struct {
	ID     string           `json:"id"`
	Name   string           `json:"name"`
	Tables []floorTableView `json:"tables"`
}

type floorView struct {
	RestaurantID string          `json:"restaurant_id"`
	Zones        []floorZoneView `json:"zones"`
}

func floorTableByID(t *testing.T, floor floorView, id string) floorTableView {
	t.Helper()
	for _, zone := range floor.Zones {
		for _, tbl := range zone.Tables {
			if tbl.ID == id {
				return tbl
			}
		}
	}
	t.Fatalf("table %s not found in floor", id)
	return floorTableView{}
}

type claimedJobView struct {
	ID            string  `json:"id"`
	PrinterID     *string `json:"printer_id"`
	Station       string  `json:"station"`
	JobType       string  `json:"job_type"`
	ReferenceID   *string `json:"reference_id"`
	ContentText   string  `json:"content_text"`
	Status        string  `json:"status"`
	Attempts      int     `json:"attempts"`
	PayloadBase64 string  `json:"payload_base64"`
	PrinterIP     string  `json:"printer_ip"`
	PrinterPort   int     `json:"printer_port"`
	PaperWidthMm  int     `json:"paper_width_mm"`
	PrinterName   string  `json:"printer_name"`
}

type claimResponseView struct {
	Job *claimedJobView `json:"job"`
}

func sameStringPtr(p *string, want string) bool {
	return p != nil && *p == want
}

func TestIntegrationDineInOrderBillingKDSPrinting(t *testing.T) {
	env := newIntegrationEnv(t)
	base := "/api/v1/restaurants/" + env.restaurantID

	// --- Menu loading -------------------------------------------------------
	restaurantsRaw := env.request(http.MethodGet, "/api/v1/public/restaurants", nil, false, http.StatusOK)
	restaurants := decodeJSONBody[[]publicRestaurantDTO](t, restaurantsRaw)
	foundRestaurant := false
	for _, r := range restaurants {
		if r.ID == env.restaurantID && r.Name == "Test Bistro" {
			foundRestaurant = true
		}
	}
	if !foundRestaurant {
		t.Fatal("public restaurant list does not include the test restaurant")
	}

	restaurantRaw := env.request(http.MethodGet, "/api/v1/public/restaurants/"+env.restaurantID, nil, false, http.StatusOK)
	if rest := decodeJSONBody[publicRestaurantDTO](t, restaurantRaw); rest.ID != env.restaurantID || rest.Name != "Test Bistro" {
		t.Fatalf("unexpected public restaurant: id=%q name=%q", rest.ID, rest.Name)
	}

	noMenuRaw := env.request(http.MethodGet, "/api/v1/public/restaurants/"+env.restaurantID+"/menu?type=takeaway", nil, false, http.StatusOK)
	noMenu := decodeJSONBody[publicMenuDTO](t, noMenuRaw)
	if noMenu.Active || noMenu.MenuAvailable || len(noMenu.Products) != 0 || len(noMenu.Categories) != 0 {
		t.Fatalf("missing takeaway menu should be empty/inactive: active=%v available=%v products=%d", noMenu.Active, noMenu.MenuAvailable, len(noMenu.Products))
	}

	menuRaw := env.request(http.MethodGet, "/api/v1/public/restaurants/"+env.restaurantID+"/menu?type=dine_in", nil, false, http.StatusOK)
	menu := decodeJSONBody[publicMenuDTO](t, menuRaw)
	if !menu.Active || !menu.MenuAvailable || menu.Type != "dine_in" || menu.Name != "Dine-In" {
		t.Fatalf("unexpected public menu header: active=%v available=%v type=%q name=%q", menu.Active, menu.MenuAvailable, menu.Type, menu.Name)
	}
	if len(menu.Categories) != 1 || len(menu.Products) != 3 {
		t.Fatalf("public menu should expose 1 category and 3 enabled products, got %d categories and %d products", len(menu.Categories), len(menu.Products))
	}
	seen := map[string]publicProductDTO{}
	for _, p := range menu.Products {
		seen[p.ID] = p
	}
	if _, ok := seen[env.disabledID]; ok {
		t.Fatal("disabled product must not be exposed on the public menu")
	}
	picanha, okP := seen[env.picanhaID]
	agua, okA := seen[env.aguaID]
	soldOut, okS := seen[env.soldOutID]
	if !okP || !okA || !okS {
		t.Fatalf("public menu products missing: picanha=%v agua=%v soldout=%v", okP, okA, okS)
	}
	if !picanha.Available || !picanha.InStock || picanha.PriceCents != 2500 || picanha.VatRateBps != 2300 {
		t.Fatalf("unexpected picanha public data: available=%v in_stock=%v price=%d vat=%d", picanha.Available, picanha.InStock, picanha.PriceCents, picanha.VatRateBps)
	}
	if !agua.Available || agua.PriceCents != 150 {
		t.Fatalf("unexpected agua public data: available=%v price=%d", agua.Available, agua.PriceCents)
	}
	if soldOut.InStock || soldOut.Available {
		t.Fatalf("sold-out product must stay listed but unavailable: in_stock=%v available=%v", soldOut.InStock, soldOut.Available)
	}
	env.request(http.MethodGet, "/api/v1/public/restaurants/"+env.restaurantID+"/menu?type=invalid", nil, false, http.StatusUnprocessableEntity)

	// --- Floor status before opening ----------------------------------------
	floor := decodeJSONBody[floorView](t, env.request(http.MethodGet, base+"/floor", nil, true, http.StatusOK))
	if floor.RestaurantID != env.restaurantID || len(floor.Zones) != 1 || len(floor.Zones[0].Tables) != 2 {
		t.Fatalf("unexpected initial floor shape: restaurant=%q zones=%d", floor.RestaurantID, len(floor.Zones))
	}
	for _, tbl := range floor.Zones[0].Tables {
		if tbl.Status != "free" || tbl.SessionID != nil {
			t.Fatalf("table %s should start free, got status=%q session=%v", tbl.Label, tbl.Status, tbl.SessionID != nil)
		}
	}

	// --- Open table session -------------------------------------------------
	sessionRaw := env.request(http.MethodPost, "/api/v1/tables/"+env.table1ID+"/session", map[string]any{"guest_count": 2}, true, http.StatusCreated)
	session := decodeJSONBody[sessionDetailDTO](t, sessionRaw)
	if session.Status != "open" || session.TableID != env.table1ID || session.TableLabel != "1" || session.GuestCount != 2 {
		t.Fatalf("unexpected opened session: status=%q table=%q guests=%d", session.Status, session.TableLabel, session.GuestCount)
	}
	if len(session.Orders) != 0 || session.Bill != nil {
		t.Fatalf("new session should have no orders or bill: orders=%d bill=%v", len(session.Orders), session.Bill != nil)
	}
	sessionID := session.ID
	env.request(http.MethodPost, "/api/v1/tables/"+env.table1ID+"/session", map[string]any{"guest_count": 2}, true, http.StatusConflict)

	floor = decodeJSONBody[floorView](t, env.request(http.MethodGet, base+"/floor", nil, true, http.StatusOK))
	t1 := floorTableByID(t, floor, env.table1ID)
	t2 := floorTableByID(t, floor, env.table2ID)
	if t1.Status != "occupied" || !sameStringPtr(t1.SessionID, sessionID) || t1.GuestCount != 2 {
		t.Fatalf("table 1 should be occupied by the new session: status=%q guests=%d", t1.Status, t1.GuestCount)
	}
	if t2.Status != "free" {
		t.Fatalf("table 2 should remain free, got %q", t2.Status)
	}

	// --- Round 1 order submission and idempotent replay ---------------------
	round1Submission := uuid.NewString()
	round1Body := map[string]any{
		"session_id":    sessionID,
		"type":          "dine_in",
		"submission_id": round1Submission,
		"notes":         "Sem cebola",
		"items": []map[string]any{
			{"product_id": env.picanhaID, "quantity": 2, "course": "main", "notes": "mal passado", "modifier_option_ids": []string{}},
			{"product_id": env.aguaID, "quantity": 1, "course": "drink", "notes": "", "modifier_option_ids": []string{}},
		},
	}
	order1Raw := env.request(http.MethodPost, base+"/orders", round1Body, true, http.StatusCreated)
	order1 := decodeJSONBody[orderDTO](t, order1Raw)
	if order1.RoundNumber != 1 || order1.Type != "dine_in" || order1.SubmissionID != round1Submission || order1.Notes != "Sem cebola" {
		t.Fatalf("unexpected order 1 header: round=%d type=%q notes=%q", order1.RoundNumber, order1.Type, order1.Notes)
	}
	if !sameStringPtr(order1.SessionID, sessionID) || order1.BillID == nil || len(order1.Items) != 2 {
		t.Fatalf("unexpected order 1 links: session=%v bill=%v items=%d", order1.SessionID != nil, order1.BillID != nil, len(order1.Items))
	}
	billID := *order1.BillID
	for _, item := range order1.Items {
		if item.ProductID == nil {
			t.Fatal("order item missing product id")
		}
		switch *item.ProductID {
		case env.picanhaID:
			if item.Quantity != 2 || item.UnitPriceCents != 2500 || item.LineTotalCents != 5000 || item.Station != "kitchen" || item.Notes != "mal passado" {
				t.Fatalf("unexpected picanha order item: qty=%d unit=%d line=%d station=%q", item.Quantity, item.UnitPriceCents, item.LineTotalCents, item.Station)
			}
		case env.aguaID:
			if item.Quantity != 1 || item.UnitPriceCents != 150 || item.LineTotalCents != 150 || item.Station != "bar" {
				t.Fatalf("unexpected agua order item: qty=%d unit=%d line=%d station=%q", item.Quantity, item.UnitPriceCents, item.LineTotalCents, item.Station)
			}
		default:
			t.Fatal("unexpected product in order 1")
		}
	}

	replayRaw := env.request(http.MethodPost, base+"/orders", round1Body, true, http.StatusCreated)
	replay := decodeJSONBody[orderDTO](t, replayRaw)
	if replay.ID != order1.ID || !sameStringPtr(replay.BillID, billID) || len(replay.Items) != 2 {
		t.Fatalf("idempotent order replay changed result: sameID=%v sameBill=%v items=%d", replay.ID == order1.ID, sameStringPtr(replay.BillID, billID), len(replay.Items))
	}

	session = decodeJSONBody[sessionDetailDTO](t, env.request(http.MethodGet, "/api/v1/sessions/"+sessionID, nil, true, http.StatusOK))
	if len(session.Orders) != 1 || session.Bill == nil || session.Bill.ID != billID {
		t.Fatalf("session should contain exactly 1 order and its bill: orders=%d", len(session.Orders))
	}
	if session.Bill.SubtotalCents != 5150 || session.Bill.VatCents != 952 || session.Bill.TotalCents != 5150 || session.Bill.PaidCents != 0 {
		t.Fatalf("unexpected round 1 bill totals: subtotal=%d vat=%d total=%d paid=%d", session.Bill.SubtotalCents, session.Bill.VatCents, session.Bill.TotalCents, session.Bill.PaidCents)
	}
	if len(session.Bill.Items) != 2 {
		t.Fatalf("round 1 bill should have 2 items, got %d", len(session.Bill.Items))
	}
	for _, item := range session.Bill.Items {
		switch item.NamePt {
		case "Picanha":
			if item.LineTotalCents != 5000 || item.VatCents != 935 {
				t.Fatalf("picanha bill item wrong: line=%d vat=%d", item.LineTotalCents, item.VatCents)
			}
		case "Água":
			if item.LineTotalCents != 150 || item.VatCents != 17 {
				t.Fatalf("agua bill item wrong: line=%d vat=%d", item.LineTotalCents, item.VatCents)
			}
		default:
			t.Fatalf("unexpected bill item %q", item.NamePt)
		}
	}

	floor = decodeJSONBody[floorView](t, env.request(http.MethodGet, base+"/floor", nil, true, http.StatusOK))
	t1 = floorTableByID(t, floor, env.table1ID)
	if t1.Status != "occupied" || !sameStringPtr(t1.BillID, billID) || t1.BillTotalCents != 5150 || t1.BillPaidCents != 0 {
		t.Fatalf("floor should reflect open bill: status=%q total=%d paid=%d", t1.Status, t1.BillTotalCents, t1.BillPaidCents)
	}

	// --- KDS snapshots ------------------------------------------------------
	kdsKitchen := decodeJSONBody[kdsSnapshotDTO](t, env.request(http.MethodGet, base+"/kds?station=kitchen", nil, true, http.StatusOK))
	if kdsKitchen.Station != "kitchen" || len(kdsKitchen.Tickets) != 1 {
		t.Fatalf("kitchen KDS should show 1 ticket, got station=%q tickets=%d", kdsKitchen.Station, len(kdsKitchen.Tickets))
	}
	kitchenTicket := kdsKitchen.Tickets[0]
	if kitchenTicket.Station != "kitchen" || kitchenTicket.Status != "incoming" || kitchenTicket.Held || kitchenTicket.RoundNumber != 1 || kitchenTicket.OrderID != order1.ID || kitchenTicket.TableLabel != "1" || kitchenTicket.GuestCount != 2 || kitchenTicket.OrderNotes != "Sem cebola" {
		t.Fatalf("unexpected kitchen ticket: station=%q status=%q round=%d table=%q", kitchenTicket.Station, kitchenTicket.Status, kitchenTicket.RoundNumber, kitchenTicket.TableLabel)
	}
	if len(kitchenTicket.Items) != 1 || kitchenTicket.Items[0].NamePt != "Picanha" || kitchenTicket.Items[0].Quantity != 2 || kitchenTicket.Items[0].Notes != "mal passado" {
		t.Fatalf("kitchen ticket should contain only the kitchen item, got %d items", len(kitchenTicket.Items))
	}

	kdsBar := decodeJSONBody[kdsSnapshotDTO](t, env.request(http.MethodGet, base+"/kds?station=bar", nil, true, http.StatusOK))
	if kdsBar.Station != "bar" || len(kdsBar.Tickets) != 1 {
		t.Fatalf("bar KDS should show 1 ticket, got tickets=%d", len(kdsBar.Tickets))
	}
	barTicket := kdsBar.Tickets[0]
	if barTicket.Station != "bar" || len(barTicket.Items) != 1 || barTicket.Items[0].NamePt != "Água" || barTicket.Items[0].Quantity != 1 {
		t.Fatalf("bar ticket should contain only the bar item, got items=%d", len(barTicket.Items))
	}

	// --- Round 2 adds to the same bill --------------------------------------
	round2Submission := uuid.NewString()
	round2Body := map[string]any{
		"session_id":    sessionID,
		"type":          "dine_in",
		"submission_id": round2Submission,
		"notes":         "",
		"items": []map[string]any{
			{"product_id": env.aguaID, "quantity": 1, "course": "drink", "notes": "", "modifier_option_ids": []string{}},
		},
	}
	order2 := decodeJSONBody[orderDTO](t, env.request(http.MethodPost, base+"/orders", round2Body, true, http.StatusCreated))
	if order2.RoundNumber != 2 || !sameStringPtr(order2.BillID, billID) || !sameStringPtr(order2.SessionID, sessionID) {
		t.Fatalf("round 2 should share the bill: round=%d sameBill=%v", order2.RoundNumber, sameStringPtr(order2.BillID, billID))
	}

	session = decodeJSONBody[sessionDetailDTO](t, env.request(http.MethodGet, "/api/v1/sessions/"+sessionID, nil, true, http.StatusOK))
	if len(session.Orders) != 2 || session.Bill == nil {
		t.Fatalf("session should contain 2 rounds: orders=%d", len(session.Orders))
	}
	bill := *session.Bill
	if bill.SubtotalCents != 5300 || bill.VatCents != 970 || bill.TotalCents != 5300 || len(bill.Items) != 3 {
		t.Fatalf("unexpected round 2 bill totals: subtotal=%d vat=%d total=%d items=%d", bill.SubtotalCents, bill.VatCents, bill.TotalCents, len(bill.Items))
	}

	// --- KDS ticket lifecycle and hold/release ------------------------------
	kdsKitchen = decodeJSONBody[kdsSnapshotDTO](t, env.request(http.MethodGet, base+"/kds?station=kitchen", nil, true, http.StatusOK))
	if len(kdsKitchen.Tickets) != 1 {
		t.Fatalf("round 2 had no kitchen items, kitchen KDS tickets should stay 1, got %d", len(kdsKitchen.Tickets))
	}
	kdsBar = decodeJSONBody[kdsSnapshotDTO](t, env.request(http.MethodGet, base+"/kds?station=bar", nil, true, http.StatusOK))
	if len(kdsBar.Tickets) != 2 {
		t.Fatalf("bar KDS should now have 2 tickets, got %d", len(kdsBar.Tickets))
	}

	ticketPath := "/api/v1/kds/tickets/" + kitchenTicket.ID + "/"
	ack := decodeJSONBody[kdsTicketDTO](t, env.request(http.MethodPost, ticketPath+"acknowledge", nil, true, http.StatusOK))
	if ack.Status != "acknowledged" || ack.AcknowledgedAt == nil || len(ack.Items) != 1 {
		t.Fatalf("acknowledge failed: status=%q ackAt=%v items=%d", ack.Status, ack.AcknowledgedAt != nil, len(ack.Items))
	}
	started := decodeJSONBody[kdsTicketDTO](t, env.request(http.MethodPost, ticketPath+"start", nil, true, http.StatusOK))
	if started.Status != "preparing" || started.StartedAt == nil || len(started.Items) != 1 || started.Items[0].Status != "preparing" {
		t.Fatalf("start failed: status=%q items=%d itemStatus=%q", started.Status, len(started.Items), started.Items[0].Status)
	}
	ready := decodeJSONBody[kdsTicketDTO](t, env.request(http.MethodPost, ticketPath+"ready", nil, true, http.StatusOK))
	if ready.Status != "ready" || ready.ReadyAt == nil || len(ready.Items) != 1 || ready.Items[0].Status != "ready" {
		t.Fatalf("ready failed: status=%q items=%d itemStatus=%q", ready.Status, len(ready.Items), ready.Items[0].Status)
	}
	completed := decodeJSONBody[kdsTicketDTO](t, env.request(http.MethodPost, ticketPath+"complete", nil, true, http.StatusOK))
	if completed.Status != "completed" || completed.CompletedAt == nil || len(completed.Items) != 1 {
		t.Fatalf("complete failed: status=%q completedAt=%v", completed.Status, completed.CompletedAt != nil)
	}
	completedAgain := decodeJSONBody[kdsTicketDTO](t, env.request(http.MethodPost, ticketPath+"complete", nil, true, http.StatusOK))
	if completedAgain.Status != "completed" {
		t.Fatalf("complete should be idempotent, got status=%q", completedAgain.Status)
	}

	barTicketPath := "/api/v1/kds/tickets/" + barTicket.ID + "/"
	held := decodeJSONBody[kdsTicketDTO](t, env.request(http.MethodPost, barTicketPath+"hold", nil, true, http.StatusOK))
	if !held.Held || held.HeldAt == nil {
		t.Fatalf("hold failed: held=%v", held.Held)
	}
	env.request(http.MethodPost, barTicketPath+"acknowledge", nil, true, http.StatusConflict)
	released := decodeJSONBody[kdsTicketDTO](t, env.request(http.MethodPost, barTicketPath+"release", nil, true, http.StatusOK))
	if released.Held || released.HeldAt != nil {
		t.Fatalf("release failed: held=%v", released.Held)
	}

	// --- Printing: claim, complete, reprint and recovery --------------------
	jobsRaw := env.request(http.MethodGet, base+"/print-jobs", nil, true, http.StatusOK)
	jobs := decodeJSONBody[[]printJobDTO](t, jobsRaw)
	if len(jobs) != 1 {
		t.Fatalf("expected 1 print job from round 1 kitchen ticket, got %d", len(jobs))
	}
	job := jobs[0]
	if job.Station != "kitchen" || job.JobType != "kitchen_ticket" || job.Status != "pending" || job.Attempts != 0 {
		t.Fatalf("unexpected print job: station=%q type=%q status=%q attempts=%d", job.Station, job.JobType, job.Status, job.Attempts)
	}
	if !sameStringPtr(job.ReferenceID, order1.ID) {
		t.Fatal("print job should reference the order that created it")
	}
	if job.ReferenceLabel != "Cozinha - Mesa 1 - Rodada 1" || job.ContentText != job.ReferenceLabel {
		t.Fatalf("print job label mismatch: %q", job.ReferenceLabel)
	}

	claimRaw := env.request(http.MethodPost, base+"/print-jobs/claim", map[string]any{
		"printer_id": env.kitchenPrinterID, "station": "kitchen",
	}, true, http.StatusOK)
	claim := decodeJSONBody[claimResponseView](t, claimRaw)
	if claim.Job == nil {
		t.Fatal("claim should return the pending job")
	}
	if claim.Job.ID != job.ID || claim.Job.Status != "processing" || claim.Job.Attempts != 1 {
		t.Fatalf("unexpected claimed job: sameID=%v status=%q attempts=%d", claim.Job.ID == job.ID, claim.Job.Status, claim.Job.Attempts)
	}
	if !sameStringPtr(claim.Job.PrinterID, env.kitchenPrinterID) || claim.Job.PrinterIP != "127.0.0.1" || claim.Job.PrinterPort != 9100 || claim.Job.PaperWidthMm != 80 || claim.Job.PrinterName != "Kitchen Printer" {
		t.Fatalf("claimed job printer details wrong: ip=%q port=%d width=%d", claim.Job.PrinterIP, claim.Job.PrinterPort, claim.Job.PaperWidthMm)
	}
	payload, err := base64.StdEncoding.DecodeString(claim.Job.PayloadBase64)
	if err != nil || len(payload) == 0 {
		t.Fatalf("claimed job payload is not valid base64: %v", err)
	}
	escposPrefix := []byte{0x1b, 0x40, 0x1b, 0x74, 0x13}
	if !bytes.HasPrefix(payload, escposPrefix) {
		t.Fatalf("claimed job payload missing ESC/POS init/CP858 prefix: %x", payload[:minInt(len(payload), len(escposPrefix))])
	}
	if !bytes.Contains(payload, []byte("Picanha")) || !bytes.Contains(payload, []byte("mal passado")) {
		t.Fatal("claimed job payload missing item or note")
	}

	emptyClaim := decodeJSONBody[claimResponseView](t, env.request(http.MethodPost, base+"/print-jobs/claim", map[string]any{
		"printer_id": env.kitchenPrinterID, "station": "kitchen",
	}, true, http.StatusOK))
	if emptyClaim.Job != nil {
		t.Fatal("second claim should return no job while first is processing")
	}

	printed := decodeJSONBody[printJobDTO](t, env.request(http.MethodPost, "/api/v1/print-jobs/"+job.ID+"/complete", map[string]any{
		"status": "printed", "error": "",
	}, true, http.StatusOK))
	if printed.Status != "printed" || printed.LastError != "" || printed.PrintedAt == nil || printed.Attempts != 1 || printed.LeaseExpiresAt != nil {
		t.Fatalf("complete printed job wrong: status=%q attempts=%d printedAt=%v lease=%v", printed.Status, printed.Attempts, printed.PrintedAt != nil, printed.LeaseExpiresAt != nil)
	}

	reprintRaw := env.request(http.MethodPost, ticketPath+"reprint", map[string]any{"idempotency_key": "reprint-1"}, true, http.StatusCreated)
	reprints := decodeJSONBody[[]printJobDTO](t, reprintRaw)
	if len(reprints) != 1 {
		t.Fatalf("reprint should create 1 job, got %d", len(reprints))
	}
	reprint := reprints[0]
	if reprint.ID == job.ID || reprint.JobType != "kitchen_ticket" || reprint.Station != "kitchen" || reprint.Status != "pending" {
		t.Fatalf("unexpected reprint job: newID=%v type=%q station=%q status=%q", reprint.ID != job.ID, reprint.JobType, reprint.Station, reprint.Status)
	}
	if !sameStringPtr(reprint.ReferenceID, kitchenTicket.ID) || !strings.Contains(reprint.ReferenceLabel, "Reimpressão") || reprint.CreatedBy == nil {
		t.Fatalf("reprint job metadata wrong: label=%q createdBy=%v", reprint.ReferenceLabel, reprint.CreatedBy != nil)
	}
	reprintAgainRaw := env.request(http.MethodPost, ticketPath+"reprint", map[string]any{"idempotency_key": "reprint-1"}, true, http.StatusCreated)
	reprintAgain := decodeJSONBody[[]printJobDTO](t, reprintAgainRaw)
	if len(reprintAgain) != 1 || reprintAgain[0].ID != reprint.ID {
		t.Fatalf("reprint idempotency failed: jobs=%d sameID=%v", len(reprintAgain), len(reprintAgain) == 1 && reprintAgain[0].ID == reprint.ID)
	}

	reClaim := decodeJSONBody[claimResponseView](t, env.request(http.MethodPost, base+"/print-jobs/claim", map[string]any{
		"printer_id": env.kitchenPrinterID, "station": "kitchen",
	}, true, http.StatusOK))
	if reClaim.Job == nil || reClaim.Job.ID != reprint.ID || reClaim.Job.Attempts != 1 {
		t.Fatal("reprint job should be claimable as its first attempt")
	}
	needsReview := decodeJSONBody[printJobDTO](t, env.request(http.MethodPost, "/api/v1/print-jobs/"+reprint.ID+"/complete", map[string]any{
		"status": "needs_review", "error": "Printer timeout",
	}, true, http.StatusOK))
	if needsReview.Status != "needs_review" || needsReview.LastError != "Printer timeout" || needsReview.PrintedAt != nil {
		t.Fatalf("needs_review job wrong: status=%q error=%q printedAt=%v", needsReview.Status, needsReview.LastError, needsReview.PrintedAt != nil)
	}
	if again := decodeJSONBody[claimResponseView](t, env.request(http.MethodPost, base+"/print-jobs/claim", map[string]any{
		"printer_id": env.kitchenPrinterID, "station": "kitchen",
	}, true, http.StatusOK)); again.Job != nil {
		t.Fatal("needs_review job must not be claimable before retry")
	}
	retried := decodeJSONBody[printJobDTO](t, env.request(http.MethodPost, "/api/v1/print-jobs/"+reprint.ID+"/retry", nil, true, http.StatusOK))
	if retried.Status != "pending" || retried.LastError != "" {
		t.Fatalf("retry should re-queue job: status=%q error=%q", retried.Status, retried.LastError)
	}
	retryClaim := decodeJSONBody[claimResponseView](t, env.request(http.MethodPost, base+"/print-jobs/claim", map[string]any{
		"printer_id": env.kitchenPrinterID, "station": "kitchen",
	}, true, http.StatusOK))
	if retryClaim.Job == nil || retryClaim.Job.ID != reprint.ID || retryClaim.Job.Attempts != 2 {
		t.Fatal("retried job should be claimable as its second attempt")
	}
	failed := decodeJSONBody[printJobDTO](t, env.request(http.MethodPost, "/api/v1/print-jobs/"+reprint.ID+"/complete", map[string]any{
		"status": "failed", "error": "Paper out",
	}, true, http.StatusOK))
	if failed.Status != "failed" || failed.LastError != "Paper out" || failed.PrintedAt != nil {
		t.Fatalf("failed job wrong: status=%q error=%q", failed.Status, failed.LastError)
	}
	resolved := decodeJSONBody[printJobDTO](t, env.request(http.MethodPost, "/api/v1/print-jobs/"+reprint.ID+"/resolve", map[string]any{
		"status": "printed", "note": "",
	}, true, http.StatusOK))
	if resolved.Status != "printed" || resolved.LastError != "" || resolved.PrintedAt == nil {
		t.Fatalf("resolved job wrong: status=%q error=%q printedAt=%v", resolved.Status, resolved.LastError, resolved.PrintedAt != nil)
	}
	env.request(http.MethodPost, "/api/v1/print-jobs/"+reprint.ID+"/resolve", map[string]any{
		"status": "printed", "note": "",
	}, true, http.StatusConflict)

	jobs = decodeJSONBody[[]printJobDTO](t, env.request(http.MethodGet, base+"/print-jobs", nil, true, http.StatusOK))
	if len(jobs) != 2 {
		t.Fatalf("expected 2 print jobs after reprint, got %d", len(jobs))
	}

	// --- Discount and VAT recalculation -------------------------------------
	discountRaw := env.request(http.MethodPost, "/api/v1/bills/"+billID+"/discounts", map[string]any{
		"amount_cents": 300, "reason": "Cortesia",
	}, true, http.StatusCreated)
	bill = decodeJSONBody[billDetailDTO](t, discountRaw)
	if bill.SubtotalCents != 5300 || bill.DiscountCents != 300 || bill.TotalCents != 5000 || bill.VatCents != 915 || bill.RemainingCents != 5000 {
		t.Fatalf("unexpected discounted bill: subtotal=%d discount=%d total=%d vat=%d remaining=%d", bill.SubtotalCents, bill.DiscountCents, bill.TotalCents, bill.VatCents, bill.RemainingCents)
	}
	if len(bill.Discounts) != 1 || bill.Discounts[0].AmountCents != 300 || bill.Discounts[0].Reason != "Cortesia" || bill.Discounts[0].CreatedBy == nil {
		t.Fatalf("unexpected discounts payload: count=%d", len(bill.Discounts))
	}
	env.request(http.MethodPost, "/api/v1/bills/"+billID+"/discounts", map[string]any{
		"amount_cents": 999999, "reason": "Too much",
	}, true, http.StatusUnprocessableEntity)
	bill = decodeJSONBody[billDetailDTO](t, env.request(http.MethodGet, "/api/v1/bills/"+billID, nil, true, http.StatusOK))
	if bill.TotalCents != 5000 || bill.DiscountCents != 300 || len(bill.Discounts) != 1 {
		t.Fatalf("rejected discount must not change bill: total=%d discount=%d discounts=%d", bill.TotalCents, bill.DiscountCents, len(bill.Discounts))
	}

	// --- Payments: shift requirement, cash idempotency, split allocations ---
	cashBody := map[string]any{
		"idempotency_key": "pay-cash-1",
		"method":          "cash",
		"amount_cents":    2000,
		"tendered_cents":  5000,
		"reference":       "",
		"allocations":     []map[string]any{},
	}
	env.request(http.MethodPost, "/api/v1/bills/"+billID+"/payments", cashBody, true, http.StatusConflict)
	bill = decodeJSONBody[billDetailDTO](t, env.request(http.MethodGet, "/api/v1/bills/"+billID, nil, true, http.StatusOK))
	if bill.PaidCents != 0 || len(bill.Payments) != 0 {
		t.Fatalf("cash payment without a shift must not change the bill: paid=%d payments=%d", bill.PaidCents, len(bill.Payments))
	}

	shiftRaw := env.request(http.MethodPost, base+"/shifts", map[string]any{"opening_float_cents": 10000}, true, http.StatusCreated)
	shift := decodeJSONBody[shiftDetailDTO](t, shiftRaw)
	if shift.Status != "open" || shift.OpeningFloatCents != 10000 || shift.Summary.OpeningFloatCents != 10000 || shift.Summary.ExpectedClosingCents != 10000 {
		t.Fatalf("unexpected opened shift: status=%q float=%d expected=%d", shift.Status, shift.OpeningFloatCents, shift.Summary.ExpectedClosingCents)
	}
	shiftID := shift.ID

	cashRaw := env.request(http.MethodPost, "/api/v1/bills/"+billID+"/payments", cashBody, true, http.StatusOK)
	bill = decodeJSONBody[billDetailDTO](t, cashRaw)
	if bill.Status != "open" || bill.PaidCents != 2000 || bill.RemainingCents != 3000 || len(bill.Payments) != 1 {
		t.Fatalf("unexpected bill after cash payment: status=%q paid=%d remaining=%d payments=%d", bill.Status, bill.PaidCents, bill.RemainingCents, len(bill.Payments))
	}
	cashPayment := bill.Payments[0]
	if cashPayment.Method != "cash" || cashPayment.AmountCents != 2000 || cashPayment.TenderedCents == nil || *cashPayment.TenderedCents != 5000 || cashPayment.ChangeCents != 3000 || cashPayment.RefundableCents != 2000 || !sameStringPtr(cashPayment.ShiftID, shiftID) {
		t.Fatalf("unexpected cash payment details: method=%q amount=%d change=%d shift=%v", cashPayment.Method, cashPayment.AmountCents, cashPayment.ChangeCents, sameStringPtr(cashPayment.ShiftID, shiftID))
	}

	cashReplay := decodeJSONBody[billDetailDTO](t, env.request(http.MethodPost, "/api/v1/bills/"+billID+"/payments", cashBody, true, http.StatusOK))
	if cashReplay.PaidCents != 2000 || len(cashReplay.Payments) != 1 || cashReplay.Payments[0].ID != cashPayment.ID {
		t.Fatalf("cash payment replay must not duplicate: paid=%d payments=%d", cashReplay.PaidCents, len(cashReplay.Payments))
	}

	shiftCurrent := decodeJSONBody[struct {
		Shift *shiftDetailDTO `json:"shift"`
	}](t, env.request(http.MethodGet, base+"/shifts/current", nil, true, http.StatusOK))
	if shiftCurrent.Shift == nil || shiftCurrent.Shift.ID != shiftID {
		t.Fatal("current shift should be the opened shift")
	}
	if shiftCurrent.Shift.Summary.CashSalesCents != 2000 || shiftCurrent.Shift.Summary.ExpectedClosingCents != 12000 || len(shiftCurrent.Shift.Payments) != 1 {
		t.Fatalf("unexpected shift summary: cashSales=%d expected=%d payments=%d", shiftCurrent.Shift.Summary.CashSalesCents, shiftCurrent.Shift.Summary.ExpectedClosingCents, len(shiftCurrent.Shift.Payments))
	}

	var aguaItemIDs, picanhaItemID string
	for _, item := range bill.Items {
		switch item.NamePt {
		case "Água":
			if aguaItemIDs == "" {
				aguaItemIDs = item.ID
			} else {
				aguaItemIDs += "," + item.ID
			}
		case "Picanha":
			picanhaItemID = item.ID
		}
	}
	aguaIDs := strings.Split(aguaItemIDs, ",")
	if len(aguaIDs) != 2 || aguaIDs[0] == "" || picanhaItemID == "" {
		t.Fatalf("expected 2 agua items and 1 picanha item in bill, got agua=%d picanha=%v", len(aguaIDs), picanhaItemID != "")
	}
	cardBody := map[string]any{
		"idempotency_key": "pay-card-1",
		"method":          "card",
		"amount_cents":    3000,
		"tendered_cents":  nil,
		"reference":       "CARD-001",
		"allocations": []map[string]any{
			{"bill_item_id": aguaIDs[0], "amount_cents": 150},
			{"bill_item_id": aguaIDs[1], "amount_cents": 150},
			{"bill_item_id": picanhaItemID, "amount_cents": 2700},
		},
	}
	bill = decodeJSONBody[billDetailDTO](t, env.request(http.MethodPost, "/api/v1/bills/"+billID+"/payments", cardBody, true, http.StatusOK))
	if bill.Status != "paid" || bill.PaidCents != 5000 || bill.RemainingCents != 0 || len(bill.Payments) != 2 {
		t.Fatalf("unexpected paid bill: status=%q paid=%d remaining=%d payments=%d", bill.Status, bill.PaidCents, bill.RemainingCents, len(bill.Payments))
	}
	var cardPayment *paymentDTO
	for i := range bill.Payments {
		if bill.Payments[i].Method == "card" {
			cardPayment = &bill.Payments[i]
		}
	}
	if cardPayment == nil || cardPayment.AmountCents != 3000 || cardPayment.TenderedCents != nil || cardPayment.ChangeCents != 0 || cardPayment.Reference != "CARD-001" || cardPayment.ShiftID != nil || len(cardPayment.Allocations) != 3 {
		t.Fatalf("unexpected card payment: found=%v allocations=%v", cardPayment != nil, cardPayment != nil && len(cardPayment.Allocations) == 3)
	}
	var allocated int64
	for _, alloc := range cardPayment.Allocations {
		allocated += alloc.AmountCents
	}
	if allocated != 3000 {
		t.Fatalf("card allocations sum to %d, want 3000", allocated)
	}
	for _, item := range bill.Items {
		switch item.NamePt {
		case "Água":
			if item.AllocatedCents != 150 {
				t.Fatalf("agua item allocated=%d, want 150", item.AllocatedCents)
			}
		case "Picanha":
			if item.AllocatedCents != 2700 {
				t.Fatalf("picanha item allocated=%d, want 2700", item.AllocatedCents)
			}
		}
	}

	session = decodeJSONBody[sessionDetailDTO](t, env.request(http.MethodGet, "/api/v1/sessions/"+sessionID, nil, true, http.StatusOK))
	if session.Status != "closed" || session.ClosedAt == nil {
		t.Fatalf("paying the bill should close the session: status=%q closedAt=%v", session.Status, session.ClosedAt != nil)
	}
	bill = decodeJSONBody[billDetailDTO](t, env.request(http.MethodGet, "/api/v1/bills/"+billID, nil, true, http.StatusOK))
	if bill.Status != "paid" || bill.PaidCents != 5000 || bill.RemainingCents != 0 {
		t.Fatalf("persisted bill after full payment wrong: status=%q paid=%d remaining=%d", bill.Status, bill.PaidCents, bill.RemainingCents)
	}
	floor = decodeJSONBody[floorView](t, env.request(http.MethodGet, base+"/floor", nil, true, http.StatusOK))
	t1 = floorTableByID(t, floor, env.table1ID)
	if t1.Status != "free" || t1.SessionID != nil {
		t.Fatalf("closed session should release the table: status=%q", t1.Status)
	}

	// Paid bills reject further payments and discounts.
	env.request(http.MethodPost, "/api/v1/bills/"+billID+"/payments", map[string]any{
		"idempotency_key": "pay-card-2", "method": "card", "amount_cents": 1,
		"tendered_cents": nil, "reference": "", "allocations": []map[string]any{},
	}, true, http.StatusConflict)
	env.request(http.MethodPost, "/api/v1/bills/"+billID+"/discounts", map[string]any{
		"amount_cents": 100, "reason": "Late",
	}, true, http.StatusConflict)

	// --- Receipt ------------------------------------------------------------
	receipt := decodeJSONBody[receiptDTO](t, env.request(http.MethodGet, "/api/v1/bills/"+billID+"/receipt", nil, true, http.StatusOK))
	if receipt.BillID != billID || receipt.RestaurantName != "Test Bistro" || receipt.OrderType != "dine_in" || receipt.TableLabel != "1" {
		t.Fatalf("unexpected receipt header: restaurant=%q type=%q table=%q", receipt.RestaurantName, receipt.OrderType, receipt.TableLabel)
	}
	if !receipt.NonFiscal || receipt.FiscalStatus != "pending_provider" || receipt.Disclaimer == "" || receipt.IssuedAt.IsZero() {
		t.Fatal("receipt must carry non-fiscal disclaimer metadata")
	}
	if receipt.SubtotalCents != 5300 || receipt.DiscountCents != 300 || receipt.TotalCents != 5000 || receipt.PaidCents != 5000 || receipt.VatCents != 915 || len(receipt.Items) != 3 || len(receipt.Payments) != 2 {
		t.Fatalf("unexpected receipt totals: subtotal=%d discount=%d total=%d paid=%d vat=%d items=%d payments=%d", receipt.SubtotalCents, receipt.DiscountCents, receipt.TotalCents, receipt.PaidCents, receipt.VatCents, len(receipt.Items), len(receipt.Payments))
	}
	if len(receipt.VatBreakdown) != 2 {
		t.Fatalf("receipt should have 2 VAT rate lines, got %d", len(receipt.VatBreakdown))
	}
	line13, line23 := receipt.VatBreakdown[0], receipt.VatBreakdown[1]
	if line13.RateBps != 1300 || line13.GrossCents != 283 || line13.VatCents != 33 || line13.NetCents != 250 {
		t.Fatalf("unexpected 13%% VAT line: gross=%d vat=%d net=%d", line13.GrossCents, line13.VatCents, line13.NetCents)
	}
	if line23.RateBps != 2300 || line23.GrossCents != 4717 || line23.VatCents != 882 || line23.NetCents != 3835 {
		t.Fatalf("unexpected 23%% VAT line: gross=%d vat=%d net=%d", line23.GrossCents, line23.VatCents, line23.NetCents)
	}
}

func TestIntegrationShiftListSummaryEquivalence(t *testing.T) {
	env := newIntegrationEnv(t)
	base := "/api/v1/restaurants/" + env.restaurantID

	session := decodeJSONBody[sessionDetailDTO](t, env.request(http.MethodPost, "/api/v1/tables/"+env.table1ID+"/session", map[string]any{"guest_count": 1}, true, http.StatusCreated))
	order := decodeJSONBody[orderDTO](t, env.request(http.MethodPost, base+"/orders", map[string]any{
		"session_id":    session.ID,
		"type":          "dine_in",
		"submission_id": uuid.NewString(),
		"notes":         "",
		"items": []map[string]any{
			{"product_id": env.picanhaID, "quantity": 1, "course": "main", "notes": "", "modifier_option_ids": []string{}},
		},
	}, true, http.StatusCreated))
	if order.BillID == nil {
		t.Fatal("order did not create a bill")
	}
	billID := *order.BillID

	shift := decodeJSONBody[shiftDetailDTO](t, env.request(http.MethodPost, base+"/shifts", map[string]any{"opening_float_cents": 10000}, true, http.StatusCreated))
	bill := decodeJSONBody[billDetailDTO](t, env.request(http.MethodPost, "/api/v1/bills/"+billID+"/payments", map[string]any{
		"idempotency_key": "shift-list-cash-payment",
		"method":          "cash",
		"amount_cents":    2500,
		"tendered_cents":  3000,
		"reference":       "",
		"allocations":     []map[string]any{},
	}, true, http.StatusOK))
	if bill.Status != "paid" || len(bill.Payments) != 1 {
		t.Fatalf("cash payment should fully pay the bill: status=%q payments=%d", bill.Status, len(bill.Payments))
	}
	paymentID := bill.Payments[0].ID

	env.request(http.MethodPost, "/api/v1/shifts/"+shift.ID+"/movements", map[string]any{
		"movement_type": "pay_in", "amount_cents": 1000, "reason": "Troco extra",
	}, true, http.StatusCreated)
	env.request(http.MethodPost, "/api/v1/shifts/"+shift.ID+"/movements", map[string]any{
		"movement_type": "pay_out", "amount_cents": 300, "reason": "Compra de gelo",
	}, true, http.StatusCreated)
	env.request(http.MethodPost, "/api/v1/bills/"+billID+"/refunds", map[string]any{
		"idempotency_key": "shift-list-cash-refund",
		"payment_id":      paymentID,
		"amount_cents":    500,
		"reason":          "Pedido incorrecto",
		"authorized_by":   "Test Owner",
	}, true, http.StatusCreated)

	closed := decodeJSONBody[shiftDetailDTO](t, env.request(http.MethodPost, "/api/v1/shifts/"+shift.ID+"/close", map[string]any{
		"counted_closing_cents": 12700,
		"notes":                 "Fecho teste",
	}, true, http.StatusOK))
	if closed.Status != "closed" || closed.ClosedByName != "Test Owner" || closed.OpenedByName != "Test Owner" {
		t.Fatalf("closed shift names/status wrong: status=%q opened=%q closed=%q", closed.Status, closed.OpenedByName, closed.ClosedByName)
	}
	if closed.Summary.CashSalesCents != 2500 || closed.Summary.CashRefundsCents != 500 || closed.Summary.PayInCents != 1000 || closed.Summary.PayOutCents != 300 || closed.Summary.ExpectedClosingCents != 12700 || closed.Summary.CountedClosingCents == nil || *closed.Summary.CountedClosingCents != 12700 || closed.Summary.DifferenceCents == nil || *closed.Summary.DifferenceCents != 0 {
		t.Fatalf("closed shift summary wrong: %+v", closed.Summary)
	}

	open := decodeJSONBody[shiftDetailDTO](t, env.request(http.MethodPost, base+"/shifts", map[string]any{"opening_float_cents": 5000}, true, http.StatusCreated))
	listed := decodeJSONBody[[]shiftDTO](t, env.request(http.MethodGet, base+"/shifts", nil, true, http.StatusOK))
	if len(listed) != 2 {
		t.Fatalf("shift list should return 2 shifts, got %d", len(listed))
	}
	if listed[0].ID != open.ID || listed[1].ID != closed.ID {
		t.Fatalf("shift list should be newest first: got first=%q second=%q", listed[0].ID, listed[1].ID)
	}
	if listed[0].Status != "open" || listed[0].OpenedByName != "Test Owner" || listed[0].ClosedByName != "" || listed[0].ClosedAt != nil {
		t.Fatalf("open shift list entry wrong: status=%q opened=%q closed=%q closedAt=%v", listed[0].Status, listed[0].OpenedByName, listed[0].ClosedByName, listed[0].ClosedAt != nil)
	}
	if listed[0].Summary.OpeningFloatCents != 5000 || listed[0].Summary.CashSalesCents != 0 || listed[0].Summary.CashRefundsCents != 0 || listed[0].Summary.PayInCents != 0 || listed[0].Summary.PayOutCents != 0 || listed[0].Summary.ExpectedClosingCents != 5000 || listed[0].Summary.CountedClosingCents != nil || listed[0].Summary.DifferenceCents != nil {
		t.Fatalf("open shift summary wrong: %+v", listed[0].Summary)
	}
	if listed[1].Status != "closed" || listed[1].OpenedByName != "Test Owner" || listed[1].ClosedByName != "Test Owner" || listed[1].ClosedAt == nil || listed[1].Notes != "Fecho teste" {
		t.Fatalf("closed shift list entry wrong: status=%q opened=%q closed=%q closedAt=%v", listed[1].Status, listed[1].OpenedByName, listed[1].ClosedByName, listed[1].ClosedAt != nil)
	}
	if listed[1].Summary.CashSalesCents != 2500 || listed[1].Summary.CashRefundsCents != 500 || listed[1].Summary.PayInCents != 1000 || listed[1].Summary.PayOutCents != 300 || listed[1].Summary.ExpectedClosingCents != 12700 || listed[1].Summary.CountedClosingCents == nil || *listed[1].Summary.CountedClosingCents != 12700 || listed[1].Summary.DifferenceCents == nil || *listed[1].Summary.DifferenceCents != 0 {
		t.Fatalf("closed shift list summary wrong: %+v", listed[1].Summary)
	}

	for _, entry := range listed {
		detail := decodeJSONBody[shiftDetailDTO](t, env.request(http.MethodGet, "/api/v1/shifts/"+entry.ID, nil, true, http.StatusOK))
		if !reflect.DeepEqual(entry.Summary, detail.Summary) {
			t.Fatalf("shift %s list summary differs from detail: list=%+v detail=%+v", entry.ID, entry.Summary, detail.Summary)
		}
		if entry.Status != detail.Status || entry.OpenedByName != detail.OpenedByName || entry.ClosedByName != detail.ClosedByName || entry.OpeningFloatCents != detail.OpeningFloatCents || entry.Notes != detail.Notes || !reflect.DeepEqual(entry.ClosedAt, detail.ClosedAt) || !reflect.DeepEqual(entry.ExpectedClosingCents, detail.ExpectedClosingCents) || !reflect.DeepEqual(entry.CountedClosingCents, detail.CountedClosingCents) || !reflect.DeepEqual(entry.DifferenceCents, detail.DifferenceCents) {
			t.Fatalf("shift %s list fields differ from detail", entry.ID)
		}
	}
}

func TestIntegrationTakeawayPublicOrderAndOfflineRetry(t *testing.T) {
	env := newIntegrationEnv(t)
	base := "/api/v1/restaurants/" + env.restaurantID
	_, bitoqueID := env.createTakeawayMenu()

	now := time.Now().UTC().AddDate(0, 0, 2)
	pickup := time.Date(now.Year(), now.Month(), now.Day(), 19, 0, 0, 0, time.UTC)
	pickupRaw := pickup.Format(time.RFC3339)

	makeBody := func(submissionID string) map[string]any {
		return map[string]any{
			"submission_id":  submissionID,
			"customer_name":  "Ana Test",
			"customer_phone": "+351 912 345 676",
			"customer_email": "ana@example.test",
			"customer_nif":   "123456789",
			"pickup_at":      pickupRaw,
			"notes":          "Sem talheres",
			"items": []map[string]any{
				{"product_id": bitoqueID, "quantity": 1, "course": "main", "notes": "sem molho", "modifier_option_ids": []string{}},
			},
		}
	}

	// --- Public submission, idempotent offline retry, pickup numbering ------
	submission1 := uuid.NewString()
	orderRaw := env.request(http.MethodPost, "/api/v1/public/restaurants/"+env.restaurantID+"/takeaway-orders", makeBody(submission1), false, http.StatusCreated)
	order := decodeJSONBody[publicOrderDTO](t, orderRaw)
	if !strings.HasPrefix(order.Reference, "TK-") || order.Status != "received" || order.Type != "takeaway" || order.CustomerName != "Ana Test" {
		t.Fatalf("unexpected public takeaway order header: status=%q type=%q customer=%q", order.Status, order.Type, order.CustomerName)
	}
	if order.PickupNumber == nil || *order.PickupNumber < 1 || order.PickupAt == nil || !order.PickupAt.Equal(pickup) {
		t.Fatalf("unexpected pickup data: number=%v pickupAt=%v", order.PickupNumber != nil, order.PickupAt != nil)
	}
	if order.Currency != "EUR" || order.SubtotalCents != 2500 || order.TotalCents != 2500 || len(order.Items) != 1 {
		t.Fatalf("unexpected public order totals: currency=%q subtotal=%d total=%d items=%d", order.Currency, order.SubtotalCents, order.TotalCents, len(order.Items))
	}
	if order.Items[0].NamePt != "Bitoque" || order.Items[0].Quantity != 1 || order.Items[0].UnitPriceCents != 2500 || order.Items[0].LineTotalCents != 2500 || order.Items[0].Notes != "sem molho" {
		t.Fatalf("unexpected public order item: name=%q qty=%d line=%d", order.Items[0].NamePt, order.Items[0].Quantity, order.Items[0].LineTotalCents)
	}
	reference1 := order.Reference
	pickupNumber1 := *order.PickupNumber

	replayRaw := env.request(http.MethodPost, "/api/v1/public/restaurants/"+env.restaurantID+"/takeaway-orders", makeBody(submission1), false, http.StatusCreated)
	replay := decodeJSONBody[publicOrderDTO](t, replayRaw)
	if replay.Reference != reference1 || replay.PickupNumber == nil || *replay.PickupNumber != pickupNumber1 || replay.TotalCents != 2500 {
		t.Fatalf("offline retry changed order: sameRef=%v samePickup=%v", replay.Reference == reference1, replay.PickupNumber != nil && *replay.PickupNumber == pickupNumber1)
	}

	submission2 := uuid.NewString()
	order2Raw := env.request(http.MethodPost, "/api/v1/public/restaurants/"+env.restaurantID+"/takeaway-orders", makeBody(submission2), false, http.StatusCreated)
	order2 := decodeJSONBody[publicOrderDTO](t, order2Raw)
	if order2.Reference == reference1 || order2.PickupNumber == nil || *order2.PickupNumber <= pickupNumber1 {
		t.Fatal("a new submission must get a new reference and a higher pickup number")
	}
	reference2 := order2.Reference

	tracked := decodeJSONBody[publicOrderDTO](t, env.request(http.MethodGet, "/api/v1/public/orders/"+reference1, nil, false, http.StatusOK))
	if tracked.Reference != reference1 || tracked.Status != "received" || tracked.TotalCents != 2500 {
		t.Fatalf("public order tracking mismatch: status=%q total=%d", tracked.Status, tracked.TotalCents)
	}

	// --- KDS pending customer orders before acceptance ----------------------
	kdsBefore := decodeJSONBody[kdsSnapshotDTO](t, env.request(http.MethodGet, base+"/kds?station=kitchen", nil, true, http.StatusOK))
	if len(kdsBefore.Tickets) != 0 || len(kdsBefore.PendingOrders) != 2 {
		t.Fatalf("before acceptance kitchen KDS should have 0 tickets and 2 pending orders, got tickets=%d pending=%d", len(kdsBefore.Tickets), len(kdsBefore.PendingOrders))
	}

	// --- Staff list sees both orders; accept first --------------------------
	staffOrders := decodeJSONBody[[]customerOrderDTO](t, env.request(http.MethodGet, base+"/customer-orders?status=received", nil, true, http.StatusOK))
	if len(staffOrders) != 2 {
		t.Fatalf("staff should see 2 received customer orders, got %d", len(staffOrders))
	}
	var staffOrder1 customerOrderDTO
	for _, co := range staffOrders {
		if co.Reference == reference1 {
			staffOrder1 = co
		}
	}
	if staffOrder1.ID == "" || staffOrder1.PickupNumber == nil || *staffOrder1.PickupNumber != pickupNumber1 || staffOrder1.TotalCents != 2500 || staffOrder1.BillID != nil || len(staffOrder1.Items) != 1 {
		t.Fatalf("staff order for %s missing expected fields", reference1)
	}

	acceptRaw := env.request(http.MethodPost, "/api/v1/customer-orders/"+staffOrder1.ID+"/accept", nil, true, http.StatusOK)
	accepted := decodeJSONBody[customerOrderDTO](t, acceptRaw)
	if accepted.Status != "accepted" || accepted.AcceptedAt == nil || accepted.BillID == nil || accepted.BillTotalCents != 2500 || accepted.BillPaidCents != 0 || accepted.TotalCents != 2500 {
		t.Fatalf("unexpected accepted order: status=%q bill=%v total=%d", accepted.Status, accepted.BillID != nil, accepted.BillTotalCents)
	}
	billID := *accepted.BillID

	acceptAgain := decodeJSONBody[customerOrderDTO](t, env.request(http.MethodPost, "/api/v1/customer-orders/"+staffOrder1.ID+"/accept", nil, true, http.StatusOK))
	if acceptAgain.Status != "accepted" || !sameStringPtr(acceptAgain.BillID, billID) || acceptAgain.BillTotalCents != 2500 {
		t.Fatalf("accept must be idempotent: status=%q sameBill=%v", acceptAgain.Status, sameStringPtr(acceptAgain.BillID, billID))
	}

	bill := decodeJSONBody[billDetailDTO](t, env.request(http.MethodGet, "/api/v1/bills/"+billID, nil, true, http.StatusOK))
	if bill.Type != "takeaway" || bill.Status != "open" || bill.SubtotalCents != 2500 || bill.VatCents != 467 || bill.TotalCents != 2500 || bill.PaidCents != 0 || len(bill.Items) != 1 || len(bill.Payments) != 0 {
		t.Fatalf("unexpected takeaway bill after accept: type=%q status=%q subtotal=%d vat=%d total=%d paid=%d items=%d", bill.Type, bill.Status, bill.SubtotalCents, bill.VatCents, bill.TotalCents, bill.PaidCents, len(bill.Items))
	}
	if bill.Items[0].NamePt != "Bitoque" || bill.Items[0].VatCents != 467 || bill.PickupNumber == nil || *bill.PickupNumber != pickupNumber1 {
		t.Fatal("takeaway bill item or pickup number mismatch")
	}
	openBills := decodeJSONBody[[]billSummaryDTO](t, env.request(http.MethodGet, base+"/bills?status=open", nil, true, http.StatusOK))
	var listedBill *billSummaryDTO
	for i := range openBills {
		if openBills[i].ID == billID {
			listedBill = &openBills[i]
			break
		}
	}
	if listedBill == nil || listedBill.Type != "takeaway" || listedBill.PickupNumber == nil || *listedBill.PickupNumber != pickupNumber1 {
		t.Fatalf("open bill list should expose takeaway pickup number %d, got %+v", pickupNumber1, listedBill)
	}

	kdsAfter := decodeJSONBody[kdsSnapshotDTO](t, env.request(http.MethodGet, base+"/kds?station=kitchen", nil, true, http.StatusOK))
	if len(kdsAfter.Tickets) != 1 || len(kdsAfter.PendingOrders) != 1 {
		t.Fatalf("after accepting first order kitchen KDS should have 1 ticket and 1 pending order, got tickets=%d pending=%d", len(kdsAfter.Tickets), len(kdsAfter.PendingOrders))
	}
	ticket := kdsAfter.Tickets[0]
	if ticket.OrderType != "takeaway" || ticket.PickupNumber == nil || *ticket.PickupNumber != pickupNumber1 || ticket.Station != "kitchen" || ticket.Status != "incoming" || len(ticket.Items) != 1 || ticket.Items[0].NamePt != "Bitoque" || ticket.Items[0].Notes != "sem molho" {
		t.Fatalf("takeaway KDS ticket mismatch: type=%q status=%q items=%d", ticket.OrderType, ticket.Status, len(ticket.Items))
	}
	if len(kdsAfter.PendingOrders) == 1 && kdsAfter.PendingOrders[0].Reference != reference2 {
		t.Fatal("remaining KDS pending order should be the second submission")
	}

	jobs := decodeJSONBody[[]printJobDTO](t, env.request(http.MethodGet, base+"/print-jobs", nil, true, http.StatusOK))
	if len(jobs) != 1 {
		t.Fatalf("accepting a takeaway order should create exactly 1 kitchen print job, got %d", len(jobs))
	}
	job := jobs[0]
	if job.Station != "kitchen" || job.JobType != "kitchen_ticket" || job.Status != "pending" {
		t.Fatalf("unexpected takeaway print job: station=%q type=%q status=%q", job.Station, job.JobType, job.Status)
	}
	if job.ReferenceLabel != "Cozinha - Takeaway #1 - Rodada 1" || job.ContentText != job.ReferenceLabel {
		t.Fatalf("takeaway print job label mismatch: label=%q", job.ReferenceLabel)
	}

	trackedAfter := decodeJSONBody[publicOrderDTO](t, env.request(http.MethodGet, "/api/v1/public/orders/"+reference1, nil, false, http.StatusOK))
	if trackedAfter.Status != "accepted" || trackedAfter.AcceptedAt == nil || trackedAfter.TotalCents != 2500 {
		t.Fatalf("public tracking after accept wrong: status=%q acceptedAt=%v", trackedAfter.Status, trackedAfter.AcceptedAt != nil)
	}
}

func TestIntegrationReservationsLifecycle(t *testing.T) {
	env := newIntegrationEnv(t)
	base := "/api/v1/restaurants/" + env.restaurantID

	day := time.Now().UTC().AddDate(0, 0, 2)
	date := day.Format("2006-01-02")
	slotStart := time.Date(day.Year(), day.Month(), day.Day(), 19, 0, 0, 0, time.UTC)
	startsAt := slotStart.Format(time.RFC3339)

	availability := decodeJSONBody[reservationAvailabilityDTO](t, env.request(
		http.MethodGet,
		"/api/v1/public/restaurants/"+env.restaurantID+"/reservation-availability?date="+date+"&party_size=2",
		nil, false, http.StatusOK,
	))
	if availability.Date != date || availability.Timezone != "UTC" || availability.PartySize != 2 || availability.DurationMinutes != 90 {
		t.Fatalf("unexpected availability header: date=%q tz=%q party=%d duration=%d", availability.Date, availability.Timezone, availability.PartySize, availability.DurationMinutes)
	}
	var slot1900 *reservationAvailabilitySlotDTO
	for i := range availability.Slots {
		if availability.Slots[i].StartsAt.Equal(slotStart) {
			slot1900 = &availability.Slots[i]
		}
	}
	if slot1900 == nil || !slot1900.Available || slot1900.Label == "" {
		t.Fatal("19:00 slot should be available before any reservation")
	}

	createPublic := func(name string, partySize int) reservationDTO {
		t.Helper()
		raw := env.request(http.MethodPost, "/api/v1/public/restaurants/"+env.restaurantID+"/reservations", map[string]any{
			"customer_name": name,
			"phone":         "+351 912 345 677",
			"email":         "guest@example.test",
			"party_size":    partySize,
			"starts_at":     startsAt,
			"notes":         "Janela",
		}, false, http.StatusCreated)
		return decodeJSONBody[reservationDTO](t, raw)
	}

	res1 := createPublic("Guest Two", 2)
	if res1.Status != "confirmed" || res1.PartySize != 2 || res1.TableID == nil || !sameStringPtr(res1.TableID, env.table1ID) || res1.TableLabel != "1" || res1.CancelToken == "" {
		t.Fatalf("party of 2 should be confirmed on table 1: status=%q table=%q", res1.Status, res1.TableLabel)
	}
	if res1.Reference == "" || !strings.HasPrefix(res1.Reference, "RSV-") || res1.LocalDate != date || res1.LocalTime != "19:00" || !res1.StartsAt.Equal(slotStart) || !res1.EndsAt.Equal(slotStart.Add(90*time.Minute)) {
		t.Fatalf("unexpected reservation 1 timing/reference: local=%q %q start=%v end=%v", res1.LocalDate, res1.LocalTime, res1.StartsAt, res1.EndsAt)
	}
	token1 := res1.CancelToken

	res2 := createPublic("Guest Four", 4)
	if res2.Status != "confirmed" || res2.PartySize != 4 || res2.TableID == nil || !sameStringPtr(res2.TableID, env.table2ID) || res2.TableLabel != "2" || res2.CancelToken == "" {
		t.Fatalf("party of 4 should be confirmed on table 2: status=%q table=%q", res2.Status, res2.TableLabel)
	}
	token2 := res2.CancelToken

	// Third booking conflicts because both tables are occupied for the window.
	env.request(http.MethodPost, "/api/v1/public/restaurants/"+env.restaurantID+"/reservations", map[string]any{
		"customer_name": "Guest Three", "phone": "+351 912 345 678", "party_size": 2, "starts_at": startsAt,
	}, false, http.StatusConflict)

	availabilityAfter := decodeJSONBody[reservationAvailabilityDTO](t, env.request(
		http.MethodGet,
		"/api/v1/public/restaurants/"+env.restaurantID+"/reservation-availability?date="+date+"&party_size=2",
		nil, false, http.StatusOK,
	))
	slotAvailable := false
	for _, slot := range availabilityAfter.Slots {
		if slot.StartsAt.Equal(slotStart) {
			slotAvailable = slot.Available
		}
	}
	if slotAvailable {
		t.Fatal("19:00 slot must be unavailable after both tables are booked")
	}

	// Staff list exposes reservations without cancel tokens.
	staffList := decodeJSONBody[[]reservationDTO](t, env.request(
		http.MethodGet, base+"/reservations?from="+date+"&to="+date, nil, true, http.StatusOK,
	))
	if len(staffList) != 2 {
		t.Fatalf("staff reservation list should have 2 bookings, got %d", len(staffList))
	}
	for _, res := range staffList {
		if res.CancelToken != "" {
			t.Fatal("staff reservation list must not expose cancel tokens")
		}
	}

	// Seat first reservation: opens a table session and occupies the floor.
	seated := decodeJSONBody[reservationDTO](t, env.request(
		http.MethodPost, "/api/v1/reservations/"+res1.ID+"/seat", map[string]any{}, true, http.StatusOK,
	))
	if seated.Status != "seated" || seated.SessionID == nil || seated.SeatedAt == nil || !sameStringPtr(seated.TableID, env.table1ID) {
		t.Fatalf("seat failed: status=%q session=%v", seated.Status, seated.SessionID != nil)
	}
	sessionID := *seated.SessionID
	session := decodeJSONBody[sessionDetailDTO](t, env.request(http.MethodGet, "/api/v1/sessions/"+sessionID, nil, true, http.StatusOK))
	if session.Status != "open" || session.TableID != env.table1ID || session.GuestCount != 2 || session.TableLabel != "1" {
		t.Fatalf("seated session wrong: status=%q table=%q guests=%d", session.Status, session.TableLabel, session.GuestCount)
	}
	floor := decodeJSONBody[floorView](t, env.request(http.MethodGet, base+"/floor", nil, true, http.StatusOK))
	t1 := floorTableByID(t, floor, env.table1ID)
	if t1.Status != "occupied" || !sameStringPtr(t1.SessionID, sessionID) {
		t.Fatalf("floor should show seated table as occupied: status=%q", t1.Status)
	}

	seatedAgain := decodeJSONBody[reservationDTO](t, env.request(
		http.MethodPost, "/api/v1/reservations/"+res1.ID+"/seat", map[string]any{}, true, http.StatusOK,
	))
	if seatedAgain.Status != "seated" || !sameStringPtr(seatedAgain.SessionID, sessionID) {
		t.Fatal("seat must be idempotent for an already seated reservation")
	}

	completed := decodeJSONBody[reservationDTO](t, env.request(
		http.MethodPost, "/api/v1/reservations/"+res1.ID+"/complete", nil, true, http.StatusOK,
	))
	if completed.Status != "completed" {
		t.Fatalf("complete failed: status=%q", completed.Status)
	}
	env.request(http.MethodPost, "/api/v1/reservations/"+res1.ID+"/complete", nil, true, http.StatusOK)

	// Completed reservations can no longer be cancelled by the customer.
	env.request(http.MethodPost, "/api/v1/public/reservations/"+token1+"/cancel", nil, false, http.StatusConflict)

	// Second reservation can be viewed and cancelled through its capability token.
	viewed := decodeJSONBody[reservationDTO](t, env.request(http.MethodGet, "/api/v1/public/reservations/"+token2, nil, false, http.StatusOK))
	if viewed.ID != res2.ID || viewed.Status != "confirmed" || viewed.CancelToken != token2 {
		t.Fatalf("public reservation view mismatch: status=%q", viewed.Status)
	}
	cancelled := decodeJSONBody[reservationDTO](t, env.request(http.MethodPost, "/api/v1/public/reservations/"+token2+"/cancel", nil, false, http.StatusOK))
	if cancelled.Status != "cancelled" || cancelled.CancelledAt == nil || cancelled.CancellationReason == "" {
		t.Fatalf("public cancel failed: status=%q", cancelled.Status)
	}
	cancelledAgain := decodeJSONBody[reservationDTO](t, env.request(http.MethodPost, "/api/v1/public/reservations/"+token2+"/cancel", nil, false, http.StatusOK))
	if cancelledAgain.Status != "cancelled" || cancelledAgain.CancellationReason != cancelled.CancellationReason {
		t.Fatal("public cancel must be idempotent")
	}
	trackedCancelled := decodeJSONBody[reservationDTO](t, env.request(http.MethodGet, "/api/v1/public/reservations/"+token2, nil, false, http.StatusOK))
	if trackedCancelled.Status != "cancelled" {
		t.Fatalf("public view after cancel = %q", trackedCancelled.Status)
	}

	// Unknown token returns 404 without leaking details.
	env.request(http.MethodGet, "/api/v1/public/reservations/"+uuid.NewString(), nil, false, http.StatusNotFound)
}

func minInt(a, b int) int {
	if a < b {
		return a
	}
	return b
}
