package api

import (
	"math/big"
	"net/http"
	"testing"
	"time"

	"github.com/google/uuid"
)

func TestNumericExactHelpers(t *testing.T) {
	cases := []string{"0", "0.180", "12.345000", "-4.2500", "100", "0.000001"}
	want := []string{"0", "0.18", "12.345", "-4.25", "100", "0.000001"}
	for i, raw := range cases {
		n, err := parseNumeric(raw, "qty")
		if err != nil {
			t.Fatalf("parseNumeric(%q) unexpected error: %v", raw, err)
		}
		if got := formatNumeric(n); got != want[i] {
			t.Fatalf("formatNumeric(parseNumeric(%q)) = %q, want %q", raw, got, want[i])
		}
	}
	if _, err := parseNumeric("1e5", "qty"); err == nil {
		t.Fatal("expected scientific notation to be rejected")
	}
	if got := roundRatToInt64(big.NewRat(5, 2)); got != 3 {
		t.Fatalf("roundRatToInt64(5/2) = %d, want 3", got)
	}
	if got := roundRatToInt64(big.NewRat(-5, 2)); got != -3 {
		t.Fatalf("roundRatToInt64(-5/2) = %d, want -3", got)
	}
}

func TestInventoryRecipesPurchasingAndAISyncIntegration(t *testing.T) {
	env := newIntegrationEnv(t)

	// 1. Create ingredient (chicken breast, fresh, kg, 85% yield) and supplier.
	chicken := decodeJSONBody[ingredientDTO](t, env.request(
		http.MethodPost,
		"/api/v1/restaurants/"+env.restaurantID+"/ingredients",
		map[string]any{
			"name":                "Chicken breast fresh",
			"category":            "Meat",
			"base_unit":           "kg",
			"yield_bps":           8500,
			"safety_stock_qty":    "5.0",
			"par_level_qty":       "15.0",
			"waste_allowance_bps": 300,
			"storage_state":       "fresh",
		},
		true, http.StatusCreated,
	))
	if chicken.SafetyStockQty != "5" {
		t.Fatalf("expected safety stock '5', got %q", chicken.SafetyStockQty)
	}

	supplier := decodeJSONBody[supplierDTO](t, env.request(
		http.MethodPost,
		"/api/v1/restaurants/"+env.restaurantID+"/suppliers",
		map[string]any{
			"name":               "Fornecedor Norte",
			"lead_time_days":     2,
			"min_order_cents":    5000,
			"delivery_fee_cents": 800,
		},
		true, http.StatusCreated,
	))

	// 2. Receive a purchase (2 packs x 5 kg = 10 kg at €24.50/pack, 10% discount, 6% VAT).
	// Gross = 4900 cents, discount = 490 cents, line total = 4410, delivery = 800, total = 5210.
	purchase := decodeJSONBody[purchaseRecordDTO](t, env.request(
		http.MethodPost,
		"/api/v1/restaurants/"+env.restaurantID+"/purchases",
		map[string]any{
			"supplier_id":        supplier.ID,
			"status":             "received",
			"invoice_reference":  "FT-2026-001",
			"delivery_fee_cents": 800,
			"idempotency_key":    "pur-test-001",
			"items": []map[string]any{
				{
					"ingredient_id":    chicken.ID,
					"description":      "Peito de frango fresco 5kg",
					"pack_count":       "2",
					"pack_size":        "5",
					"pack_unit":        "kg",
					"base_quantity":    "10",
					"unit_price_cents": 2450,
					"discount_bps":     1000,
					"vat_rate_bps":     600,
				},
			},
		},
		true, http.StatusCreated,
	))
	if purchase.SubtotalCents != 4900 || purchase.DiscountCents != 490 || purchase.TotalCents != 5210 {
		t.Fatalf("unexpected purchase totals: subtotal=%d discount=%d total=%d",
			purchase.SubtotalCents, purchase.DiscountCents, purchase.TotalCents)
	}

	// Duplicate idempotency key must not double-add inventory.
	env.request(
		http.MethodPost,
		"/api/v1/restaurants/"+env.restaurantID+"/purchases",
		map[string]any{
			"supplier_id":     supplier.ID,
			"status":          "received",
			"idempotency_key": "pur-test-001",
			"items": []map[string]any{
				{
					"ingredient_id": chicken.ID, "pack_count": "2", "pack_size": "5",
					"pack_unit": "kg", "base_quantity": "10", "unit_price_cents": 2450, "vat_rate_bps": 600,
				},
			},
		},
		true, http.StatusCreated,
	)

	positions := decodeJSONBody[[]inventoryPositionDTO](t, env.request(
		http.MethodGet,
		"/api/v1/restaurants/"+env.restaurantID+"/inventory",
		nil, true, http.StatusOK,
	))
	if len(positions) != 1 || positions[0].OnHandQty != "10" {
		t.Fatalf("expected single inventory position of 10 kg, got %+v", positions)
	}

	// 3. Stocktake count 8.5 kg -> discrepancy -1.5 kg -> apply updates on-hand to 8.5 kg.
	st := decodeJSONBody[stocktakeDTO](t, env.request(
		http.MethodPost,
		"/api/v1/restaurants/"+env.restaurantID+"/stocktakes",
		map[string]any{
			"items": []map[string]any{
				{"ingredient_id": chicken.ID, "counted_qty": "8.5"},
			},
		},
		true, http.StatusCreated,
	))
	if st.Items[0].DiscrepancyQty != "-1.5" {
		t.Fatalf("expected discrepancy -1.5, got %q", st.Items[0].DiscrepancyQty)
	}
	applied := decodeJSONBody[stocktakeDTO](t, env.request(
		http.MethodPost,
		"/api/v1/restaurants/"+env.restaurantID+"/stocktakes/"+st.ID+"/apply",
		nil, true, http.StatusOK,
	))
	if applied.Status != "applied" {
		t.Fatalf("expected applied stocktake status, got %q", applied.Status)
	}
	positions = decodeJSONBody[[]inventoryPositionDTO](t, env.request(
		http.MethodGet,
		"/api/v1/restaurants/"+env.restaurantID+"/inventory",
		nil, true, http.StatusOK,
	))
	if positions[0].OnHandQty != "8.5" {
		t.Fatalf("expected on-hand 8.5 after stocktake, got %q", positions[0].OnHandQty)
	}

	// 4. Create a menu product, settled bill in June, and effective-dated recipe versions.
	menuResp := decodeJSONBody[struct {
		ID string `json:"id"`
	}](t, env.request(
		http.MethodPost,
		"/api/v1/restaurants/"+env.restaurantID+"/menus",
		map[string]any{"type": "dine_in", "name": "Dine-In"},
		true, http.StatusCreated,
	))
	catID := env.createCategory(menuResp.ID, "Pratos", "Mains")
	prodID := env.createProduct(menuResp.ID, catID, "Frango com arroz", 1200, 1300, "kitchen", true, true, 15)
	juneTS := time.Date(2026, 6, 15, 13, 0, 0, 0, time.UTC)
	novTS := time.Date(2026, 11, 1, 0, 0, 0, 0, time.UTC)
	recipe := decodeJSONBody[recipeDTO](t, env.request(
		http.MethodPost,
		"/api/v1/restaurants/"+env.restaurantID+"/recipes",
		map[string]any{
			"product_id":     prodID,
			"effective_from": juneTS.Add(-24 * time.Hour).Format(time.RFC3339),
			"items": []map[string]any{
				{"ingredient_id": chicken.ID, "quantity": "0.180", "unit": "kg"},
			},
		},
		true, http.StatusCreated,
	))
	// Insert a version 2 starting November changing chicken from 0.180 kg to 0.250 kg.
	env.request(
		http.MethodPost,
		"/api/v1/restaurants/"+env.restaurantID+"/recipes/"+recipe.ID+"/versions",
		map[string]any{
			"effective_from": novTS.Format(time.RFC3339),
			"items": []map[string]any{
				{"ingredient_id": chicken.ID, "quantity": "0.250", "unit": "kg"},
			},
		},
		true, http.StatusCreated,
	)

	// Insert settled bill directly in test DB representing 10 portions sold in June.
	billID := uuid.New()
	if _, err := env.pool.Exec(t.Context(), `
		INSERT INTO bills (id, restaurant_id, type, status, subtotal_cents, discount_cents, vat_cents, total_cents, paid_cents, created_at, updated_at, closed_at)
		VALUES ($1, $2, 'dine_in', 'closed', 12000, 0, 1381, 12000, 12000, $3, $3, $3)
	`, billID, env.restaurantID, juneTS); err != nil {
		t.Fatalf("insert june bill: %v", err)
	}
	if _, err := env.pool.Exec(t.Context(), `
		INSERT INTO bill_items (bill_id, product_id, name_pt, quantity, unit_price_cents, line_total_cents, vat_rate_bps, vat_cents)
		VALUES ($1, $2, 'Frango com arroz', 10, 1200, 12000, 1300, 1381)
	`, billID, prodID); err != nil {
		t.Fatalf("insert june bill_item: %v", err)
	}

	cons := decodeJSONBody[[]recipeConsumptionDTO](t, env.request(
		http.MethodGet,
		"/api/v1/restaurants/"+env.restaurantID+"/recipes/consumption?from=2026-06-01&to=2026-06-30",
		nil, true, http.StatusOK,
	))
	if len(cons) != 1 || cons[0].VersionNumber != 1 || cons[0].TheoreticalQty != "1.8" {
		t.Fatalf("June consumption must use v1 (1.8 kg), got %+v", cons)
	}

	// 5. Analytics allowlist & AI sync operation safeguard (purchase_draft forces draft).
	env.request(http.MethodGet, "/api/v1/analytics/views/pg_shadow", nil, true, http.StatusNotFound)
	views := decodeJSONBody[[]analyticsViewSpec](t, env.request(
		http.MethodGet, "/api/v1/analytics/views", nil, true, http.StatusOK,
	))
	if len(views) != 9 {
		t.Fatalf("expected 9 approved analytics views, got %d", len(views))
	}
	viewResp := decodeJSONBody[analyticsViewQueryResponse](t, env.request(
		http.MethodGet,
		"/api/v1/analytics/views/inventory_position?restaurantId="+env.restaurantID,
		nil, true, http.StatusOK,
	))
	if viewResp.RowCount != 1 {
		t.Fatalf("expected analytics.inventory_position row count 1, got %+v", viewResp)
	}
	firstRow, ok := viewResp.Rows[0].(map[string]any)
	if !ok || firstRow["on_hand_qty"] != "8.5" {
		t.Fatalf("expected analytics.inventory_position on_hand_qty='8.5', got %+v", viewResp)
	}

	op := decodeJSONBody[aiSyncOperationDTO](t, env.request(
		http.MethodPost,
		"/api/v1/ai-sync/operations",
		map[string]any{
			"restaurant_id":   env.restaurantID,
			"idempotency_key": "ai-op-001",
			"operation_type":  "purchase_draft",
			"payload": map[string]any{
				"supplier_id": supplier.ID,
				"status":      "received", // Must be downgraded to draft!
				"items": []map[string]any{
					{
						"ingredient_id": chicken.ID, "pack_count": "1", "pack_size": "5",
						"pack_unit": "kg", "base_quantity": "5", "unit_price_cents": 2450, "vat_rate_bps": 600,
					},
				},
			},
		},
		true, http.StatusOK,
	))
	if op.Status != "applied" || op.ResultRef == "" {
		t.Fatalf("expected applied sync op, got %+v", op)
	}
	purchases := decodeJSONBody[[]purchaseRecordDTO](t, env.request(
		http.MethodGet,
		"/api/v1/restaurants/"+env.restaurantID+"/purchases",
		nil, true, http.StatusOK,
	))
	foundDraft := false
	for _, p := range purchases {
		if p.ID == op.ResultRef {
			if p.Status != "draft" {
				t.Fatalf("ai-sync purchase_draft must remain 'draft', got %q", p.Status)
			}
			foundDraft = true
		}
	}
	if !foundDraft {
		t.Fatalf("did not find purchase draft %s in list", op.ResultRef)
	}

	// Snapshot export records cursor.
	snap := decodeJSONBody[aiSyncSnapshotDTO](t, env.request(
		http.MethodGet,
		"/api/v1/ai-sync/snapshot?restaurantId="+env.restaurantID+"&from=2026-06-01&to=2026-06-30",
		nil, true, http.StatusOK,
	))
	if len(snap.Ingredients) != 1 || len(snap.SalesDaily) != 1 {
		t.Fatalf("unexpected snapshot: ingredients=%d sales_daily=%d", len(snap.Ingredients), len(snap.SalesDaily))
	}
}
