package api

import (
	"context"
	"encoding/json"
	"net/http"
	"reflect"
	"testing"

	"github.com/google/uuid"

	"pos-platform/backend/internal/database/sqlc"
)

func TestSubmitOrderResponseAndNewBillTotalsMatchRecompute(t *testing.T) {
	env := newIntegrationEnv(t)
	ctx := context.Background()
	q := sqlc.New(env.pool)

	ponto := env.createModifierGroup("Ponto", "Doneness", true, 1, 1,
		[3]any{"Mal passado", "Medium rare", int64(0)},
		[3]any{"Bem passado", "Well done", int64(0)},
	)
	env.assignModifierGroups(env.picanhaID, map[string]any{"id": ponto.ID, "required": true, "min": 1, "max": 1})

	session := env.openSession(env.table1ID, 2)
	base := "/api/v1/restaurants/" + env.restaurantID
	submissionID := uuid.NewString()
	orderRaw := env.request(http.MethodPost, base+"/orders", map[string]any{
		"session_id":    session.ID,
		"type":          "dine_in",
		"submission_id": submissionID,
		"notes":         "round 1",
		"items": []map[string]any{
			{"product_id": env.picanhaID, "quantity": 2, "course": "main", "notes": "mal", "modifier_option_ids": []string{ponto.Options[0].ID}},
			{"product_id": env.aguaID, "quantity": 1, "course": "drink", "notes": "", "modifier_option_ids": []string{}},
		},
	}, true, http.StatusCreated)
	order := decodeJSONBody[orderDTO](t, orderRaw)

	orderRow, err := q.GetOrder(ctx, uuid.MustParse(order.ID))
	if err != nil {
		t.Fatalf("get order: %v", err)
	}
	reloaded, err := (&server{}).orderDTOFor(ctx, q, orderRow)
	if err != nil {
		t.Fatalf("reload order DTO: %v", err)
	}
	reloaded = roundTripJSON(t, reloaded)
	if !reflect.DeepEqual(order, reloaded) {
		t.Fatalf("in-memory order response differs from reloaded DTO:\nresponse=%+v\nreloaded=%+v", order, reloaded)
	}
	if order.BillID == nil {
		t.Fatal("order response missing bill id")
	}
	billID := uuid.MustParse(*order.BillID)
	storedBill, err := q.GetBill(ctx, billID)
	if err != nil {
		t.Fatalf("get bill: %v", err)
	}
	recomputed, err := (&server{}).recomputeBill(ctx, q, billID)
	if err != nil {
		t.Fatalf("recompute bill: %v", err)
	}
	if storedBill.SubtotalCents != recomputed.SubtotalCents || storedBill.DiscountCents != recomputed.DiscountCents ||
		storedBill.VatCents != recomputed.VatCents || storedBill.TotalCents != recomputed.TotalCents || storedBill.PaidCents != recomputed.PaidCents {
		t.Fatalf("stored bill totals differ from recomputeBill:\nstored=%+v\nrecomputed=%+v", storedBill, recomputed)
	}

	// Second round on the same open bill must still use the full recompute path.
	sessionRaw := env.request(http.MethodGet, "/api/v1/sessions/"+session.ID, nil, true, http.StatusOK)
	sessionDetail := decodeJSONBody[sessionDetailDTO](t, sessionRaw)
	if sessionDetail.Bill == nil || sessionDetail.Bill.TotalCents != storedBill.TotalCents {
		t.Fatalf("unexpected session bill totals: %+v", sessionDetail.Bill)
	}
	round2Raw := env.request(http.MethodPost, base+"/orders", map[string]any{
		"session_id":    session.ID,
		"type":          "dine_in",
		"submission_id": uuid.NewString(),
		"notes":         "",
		"items": []map[string]any{
			{"product_id": env.aguaID, "quantity": 3, "course": "drink", "notes": "", "modifier_option_ids": []string{}},
		},
	}, true, http.StatusCreated)
	round2 := decodeJSONBody[orderDTO](t, round2Raw)
	if round2.BillID == nil || *round2.BillID != *order.BillID {
		t.Fatalf("round 2 bill mismatch: %v vs %v", round2.BillID, order.BillID)
	}
	round2OrderRow, err := q.GetOrder(ctx, uuid.MustParse(round2.ID))
	if err != nil {
		t.Fatalf("get round 2 order: %v", err)
	}
	round2Reloaded, err := (&server{}).orderDTOFor(ctx, q, round2OrderRow)
	if err != nil {
		t.Fatalf("reload round 2 order DTO: %v", err)
	}
	round2Reloaded = roundTripJSON(t, round2Reloaded)
	if !reflect.DeepEqual(round2, round2Reloaded) {
		t.Fatalf("round 2 response differs from reloaded DTO:\nresponse=%+v\nreloaded=%+v", round2, round2Reloaded)
	}
	updatedBill, err := q.GetBill(ctx, billID)
	if err != nil {
		t.Fatalf("get updated bill: %v", err)
	}
	recomputed2, err := (&server{}).recomputeBill(ctx, q, billID)
	if err != nil {
		t.Fatalf("recompute updated bill: %v", err)
	}
	if updatedBill.SubtotalCents != recomputed2.SubtotalCents || updatedBill.VatCents != recomputed2.VatCents ||
		updatedBill.TotalCents != recomputed2.TotalCents || updatedBill.PaidCents != recomputed2.PaidCents {
		t.Fatalf("updated bill totals differ from recomputeBill:\nstored=%+v\nrecomputed=%+v", updatedBill, recomputed2)
	}
}

func roundTripJSON[T any](t *testing.T, value T) T {
	t.Helper()
	raw, err := json.Marshal(value)
	if err != nil {
		t.Fatalf("marshal JSON: %v", err)
	}
	var out T
	if err := json.Unmarshal(raw, &out); err != nil {
		t.Fatalf("unmarshal JSON: %v", err)
	}
	return out
}
