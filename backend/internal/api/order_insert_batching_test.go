package api

import (
	"context"
	"testing"

	"github.com/google/uuid"

	"pos-platform/backend/internal/database/sqlc"
)

func TestInsertPricedOrderItemsBatchesStatements(t *testing.T) {
	env := newIntegrationEnv(t)
	ctx := context.Background()
	q := sqlc.New(env.pool)

	extras := env.createModifierGroup("Extras", "Extras", false, 0, 2,
		[3]any{"Queijo", "Cheese", int64(100)},
		[3]any{"Bacon", "Bacon", int64(150)},
	)
	env.assignModifierGroups(env.picanhaID, map[string]any{"id": extras.ID, "required": false, "min": 0, "max": 2})
	opt1, opt2 := extras.Options[0].ID, extras.Options[1].ID

	session := env.openSession(env.table1ID, 2)
	order := env.submitDineInOrder(session.ID, env.aguaID, 1)

	priced, err := resolveOrderItems(ctx, q, uuid.MustParse(env.restaurantID), "dine_in", []orderItemInput{
		{ProductID: env.picanhaID, Quantity: 2, Course: "main", Notes: "one", ModifierOptionIDs: []string{opt1, opt2}},
		{ProductID: env.aguaID, Quantity: 1, Course: "drink", ModifierOptionIDs: []string{}},
		{ProductID: env.picanhaID, Quantity: 1, Course: "main", Notes: "two", ModifierOptionIDs: []string{opt2}},
	})
	if err != nil {
		t.Fatalf("resolve order items: %v", err)
	}
	orderID := uuid.MustParse(order.ID)

	counter := &countingDBTX{db: env.pool}
	counted := sqlc.New(counter)
	items, mods, err := insertPricedOrderItems(ctx, counted, orderID, priced)
	if err != nil {
		t.Fatalf("insert priced items: %v", err)
	}
	if counter.count != 2 {
		t.Fatalf("expected 2 statements for 3 items and 3 modifiers, got %d", counter.count)
	}
	if len(items) != 3 || len(mods) != 3 {
		t.Fatalf("expected 3 items and 3 modifiers, got items=%d mods=%d", len(items), len(mods))
	}
	if items[0].ProductNamePt != "Picanha" || items[0].Quantity != 2 || items[0].LineTotalCents != priced[0].lineTotal || items[1].ProductNamePt != "Água" || items[2].ProductNamePt != "Picanha" {
		t.Fatalf("inserted items do not match priced input: %+v", items)
	}
	if items[0].Allergens == nil || items[0].Dietary == nil {
		t.Fatalf("inserted item slices must be non-nil")
	}
	modsByItem := map[uuid.UUID]int{}
	for _, m := range mods {
		modsByItem[m.OrderItemID]++
	}
	if modsByItem[items[0].ID] != 2 || modsByItem[items[1].ID] != 0 || modsByItem[items[2].ID] != 1 {
		t.Fatalf("modifiers not linked to expected items: %+v", modsByItem)
	}

	productID := env.picanhaID
	rows := make([]billItemBatchInput, 0, 3)
	for i, item := range items {
		name := "Item " + string(rune('A'+i))
		rows = append(rows, billItemBatchInput{
			BillID: order.ID, OrderID: order.ID, OrderItemID: item.ID.String(), ProductID: &productID,
			NamePt: name, NameEn: name, Quantity: item.Quantity, UnitPriceCents: item.UnitPriceCents,
			LineTotalCents: item.LineTotalCents, VatRateBps: item.VatRateBps, VatCents: 0,
			Station: item.Station, Course: item.Course, ModifiersText: "",
		})
	}
	// Use the existing bill id but a fresh UUID for bill_id is not allowed by FK;
	// the order response carries the bill created for its session.
	if order.BillID == nil {
		t.Fatal("order response missing bill id")
	}
	for i := range rows {
		rows[i].BillID = *order.BillID
	}
	before := counter.count
	if err := insertBillItemsBatch(ctx, counted, rows); err != nil {
		t.Fatalf("insert bill items batch: %v", err)
	}
	if counter.count-before != 1 {
		t.Fatalf("expected 1 statement for 3 bill items, got %d", counter.count-before)
	}
	stored, err := q.ListBillItemsByBill(ctx, uuid.MustParse(*order.BillID))
	if err != nil {
		t.Fatalf("list bill items: %v", err)
	}
	if len(stored) != 4 {
		t.Fatalf("expected 4 bill items after batch insert, got %d", len(stored))
	}
}
