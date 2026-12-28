package api

import (
	"context"
	"fmt"
	"reflect"
	"sort"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

// legacyResolveOrderItems keeps the original per-item/per-option lookup
// pattern so tests can verify the batched implementation is equivalent.
func legacyResolveOrderItems(ctx context.Context, q *sqlc.Queries, restID uuid.UUID, orderType string, inputs []orderItemInput) ([]pricedItem, error) {
	if len(inputs) == 0 {
		return nil, errUnprocessable("at least one item is required")
	}
	if len(inputs) > 100 {
		return nil, errUnprocessable("an order can contain at most 100 items")
	}
	rest, err := q.GetRestaurant(ctx, restID)
	if err != nil {
		return nil, errUnprocessable("restaurant not found")
	}
	loc := restaurantLocation(rest)
	now := time.Now()
	productIDs := make([]uuid.UUID, len(inputs))
	uniqueIDs := make([]uuid.UUID, 0, len(inputs))
	seenIDs := make(map[uuid.UUID]struct{}, len(inputs))
	for idx, in := range inputs {
		label := fmt.Sprintf("items[%d]", idx)
		productID, err := parseUUID(in.ProductID, label+".product_id")
		if err != nil {
			return nil, errUnprocessable(label + ".product_id must be a valid UUID")
		}
		if in.Quantity < 1 || in.Quantity > 99 {
			return nil, errUnprocessable(label + ".quantity must be between 1 and 99")
		}
		if len([]rune(trimmed(in.Notes))) > 500 {
			return nil, errUnprocessable(label + ".notes must be 500 characters or fewer")
		}
		productIDs[idx] = productID
		if _, ok := seenIDs[productID]; !ok {
			seenIDs[productID] = struct{}{}
			uniqueIDs = append(uniqueIDs, productID)
		}
	}
	sort.Slice(uniqueIDs, func(i, j int) bool { return uniqueIDs[i].String() < uniqueIDs[j].String() })
	prelocked := make(map[uuid.UUID]sqlc.Product, len(uniqueIDs))
	lockErrs := make(map[uuid.UUID]error)
	for _, id := range uniqueIDs {
		p, err := q.GetProductForUpdate(ctx, id)
		if err != nil {
			lockErrs[id] = err
		} else {
			prelocked[id] = p
		}
	}
	out := make([]pricedItem, 0, len(inputs))
	for idx, in := range inputs {
		label := fmt.Sprintf("items[%d]", idx)
		productID := productIDs[idx]
		notes := trimmed(in.Notes)
		if _, failed := lockErrs[productID]; failed {
			return nil, errUnprocessable(label + ": product not found")
		}
		liveProduct := prelocked[productID]
		menu, err := q.GetMenu(ctx, liveProduct.MenuID)
		if err != nil || menu.RestaurantID != restID {
			return nil, errUnprocessable(label + ": product does not belong to this restaurant")
		}
		if menu.Type != orderType {
			return nil, errUnprocessable(label + ": product '" + liveProduct.NamePt + "' is not on the " + orderType + " menu")
		}
		if liveProduct.ArchivedAt.Valid {
			return nil, errUnprocessable(label + ": product '" + liveProduct.NamePt + "' is not available")
		}
		if !menuAvailableNow(menu, now, loc) {
			return nil, errUnprocessable(label + ": the " + orderType + " menu is not available now")
		}
		product := liveProduct
		if !product.Enabled {
			return nil, errUnprocessable(label + ": product '" + product.NamePt + "' is not available")
		}
		if !product.InStock {
			return nil, errUnprocessable(label + ": product '" + product.NamePt + "' is sold out")
		}
		if !productAvailableNow(product, now, loc) {
			return nil, errUnprocessable(label + ": product '" + product.NamePt + "' is not available now")
		}
		course := strings.ToLower(trimmed(in.Course))
		if course == "" {
			if product.Station == "bar" {
				course = "drink"
			} else {
				course = "main"
			}
		}
		switch course {
		case "starter", "main", "dessert", "drink":
		default:
			return nil, errUnprocessable(label + ".course must be starter, main, dessert or drink")
		}
		selected := map[string]bool{}
		perGroup := map[uuid.UUID]int{}
		resolved := make([]resolvedOption, 0, len(in.ModifierOptionIDs))
		assignedGroups, err := q.ListModifierGroupsForProduct(ctx, productID)
		if err != nil {
			return nil, errInternal(err)
		}
		assigned := map[uuid.UUID]sqlc.ListModifierGroupsForProductRow{}
		for _, g := range assignedGroups {
			assigned[g.ID] = g
		}
		for _, raw := range in.ModifierOptionIDs {
			optID, err := uuid.Parse(strings.TrimSpace(raw))
			if err != nil {
				return nil, errUnprocessable(label + ".modifier_option_ids contains an invalid UUID")
			}
			if selected[optID.String()] {
				return nil, errUnprocessable(label + ": modifier option selected more than once")
			}
			selected[optID.String()] = true
			row, err := q.GetModifierOptionWithGroup(ctx, optID)
			if err != nil {
				return nil, errUnprocessable(label + ": modifier option not found")
			}
			group, ok := assigned[row.GroupID]
			if !ok || row.RestaurantID != restID || row.ArchivedAt.Valid || group.ArchivedAt.Valid {
				return nil, errUnprocessable(label + ": modifier option is not available for '" + product.NamePt + "'")
			}
			perGroup[row.GroupID]++
			if perGroup[row.GroupID] > int(group.MaxSelections) {
				return nil, errUnprocessable(label + ": too many choices for modifier group '" + group.NamePt + "' (max " + fmt.Sprint(group.MaxSelections) + ")")
			}
			resolved = append(resolved, resolvedOption{row: row, persistedOptionID: pgtype.UUID{Bytes: row.ID, Valid: true}})
		}
		for _, g := range assignedGroups {
			count := perGroup[g.ID]
			if g.Required && count < int(g.MinSelections) {
				return nil, errUnprocessable(label + ": group '" + g.NamePt + "' requires at least " + fmt.Sprint(g.MinSelections) + " choice(s)")
			}
			if count > 0 && count < int(g.MinSelections) {
				return nil, errUnprocessable(label + ": group '" + g.NamePt + "' requires at least " + fmt.Sprint(g.MinSelections) + " choice(s)")
			}
		}
		unit := product.PriceCents
		for _, r := range resolved {
			unit += r.row.PriceAdjustmentCents
		}
		if unit < 0 {
			return nil, errUnprocessable(label + ": modifier adjustments cannot make the price negative")
		}
		out = append(out, pricedItem{
			input: in, product: product, unitPrice: unit, lineTotal: unit * int64(in.Quantity),
			course: course, notes: notes, modifiers: resolved,
		})
	}
	return out, nil
}

func TestResolveOrderItemsBatchedMatchesLegacyAndReducesQueries(t *testing.T) {
	env := newIntegrationEnv(t)
	ctx := context.Background()

	ponto := env.createModifierGroup("Ponto", "Doneness", true, 1, 1,
		[3]any{"Mal passado", "Medium rare", int64(0)},
		[3]any{"Bem passado", "Well done", int64(0)},
	)
	extras := env.createModifierGroup("Extras", "Extras", false, 0, 2,
		[3]any{"Bacon", "Bacon", int64(150)},
		[3]any{"Queijo", "Cheese", int64(120)},
	)
	molho := env.createModifierGroup("Molho", "Sauce", false, 0, 1,
		[3]any{"Alho", "Garlic", int64(50)},
	)
	env.assignModifierGroups(env.picanhaID,
		map[string]any{"id": ponto.ID, "required": true, "min": 1, "max": 1},
		map[string]any{"id": extras.ID, "required": false, "min": 0, "max": 2},
	)
	env.assignModifierGroups(env.aguaID, map[string]any{"id": molho.ID, "required": false, "min": 0, "max": 1})

	pontoOpts := ponto.Options
	extrasOpts := extras.Options
	molhoOpts := molho.Options
	inputs := []orderItemInput{
		{ProductID: env.picanhaID, Quantity: 2, Course: "main", Notes: "mal", ModifierOptionIDs: []string{pontoOpts[0].ID, extrasOpts[0].ID}},
		{ProductID: env.picanhaID, Quantity: 1, Course: "main", ModifierOptionIDs: []string{pontoOpts[1].ID}},
		{ProductID: env.aguaID, Quantity: 1, ModifierOptionIDs: []string{molhoOpts[0].ID}},
	}

	restID := uuid.MustParse(env.restaurantID)
	legacyCounter := &countingDBTX{db: env.pool}
	legacy, err := legacyResolveOrderItems(ctx, sqlc.New(legacyCounter), restID, "dine_in", inputs)
	if err != nil {
		t.Fatalf("legacy resolve: %v", err)
	}
	optimizedCounter := &countingDBTX{db: env.pool}
	optimized, err := resolveOrderItems(ctx, sqlc.New(optimizedCounter), restID, "dine_in", inputs)
	if err != nil {
		t.Fatalf("optimized resolve: %v", err)
	}
	if !reflect.DeepEqual(optimized, legacy) {
		t.Fatalf("optimized order items differ from legacy:\noptimized=%+v\nlegacy=%+v", optimized, legacy)
	}
	if optimizedCounter.count >= legacyCounter.count {
		t.Fatalf("optimized queries = %d, legacy = %d; expected fewer", optimizedCounter.count, legacyCounter.count)
	}
	// 1 restaurant + 1 batched product lock + 1 batch groups + 1 cached menu + 1 option batch.
	if optimizedCounter.count != 5 {
		t.Fatalf("optimized query count = %d, want 5", optimizedCounter.count)
	}

	validOpt := pontoOpts[0].ID
	errorCases := []struct {
		name   string
		inputs []orderItemInput
	}{
		{name: "invalid uuid after valid option", inputs: []orderItemInput{
			{ProductID: env.picanhaID, Quantity: 1, ModifierOptionIDs: []string{validOpt}},
			{ProductID: env.aguaID, Quantity: 1, ModifierOptionIDs: []string{"not-a-uuid"}},
		}},
		{name: "missing option before duplicate", inputs: []orderItemInput{
			{ProductID: env.aguaID, Quantity: 1, ModifierOptionIDs: []string{uuid.NewString(), molhoOpts[0].ID, molhoOpts[0].ID}},
		}},
		{name: "duplicate before missing", inputs: []orderItemInput{
			{ProductID: env.aguaID, Quantity: 1, ModifierOptionIDs: []string{molhoOpts[0].ID, molhoOpts[0].ID, uuid.NewString()}},
		}},
		{name: "option not assigned to product", inputs: []orderItemInput{
			{ProductID: env.aguaID, Quantity: 1, ModifierOptionIDs: []string{pontoOpts[0].ID}},
		}},
		{name: "required group missing", inputs: []orderItemInput{
			{ProductID: env.picanhaID, Quantity: 1, ModifierOptionIDs: []string{extrasOpts[0].ID}},
		}},
		{name: "max selections exceeded", inputs: []orderItemInput{
			{ProductID: env.picanhaID, Quantity: 1, ModifierOptionIDs: []string{pontoOpts[0].ID, pontoOpts[1].ID}},
		}},
		{name: "unknown product", inputs: []orderItemInput{
			{ProductID: uuid.NewString(), Quantity: 1},
		}},
	}
	for _, tc := range errorCases {
		_, legacyErr := legacyResolveOrderItems(ctx, sqlc.New(env.pool), restID, "dine_in", tc.inputs)
		_, optErr := resolveOrderItems(ctx, sqlc.New(env.pool), restID, "dine_in", tc.inputs)
		if legacyErr == nil || optErr == nil {
			t.Fatalf("%s: expected errors, legacy=%v optimized=%v", tc.name, legacyErr, optErr)
		}
		if legacyErr.Error() != optErr.Error() {
			t.Fatalf("%s: error mismatch: legacy=%q optimized=%q", tc.name, legacyErr.Error(), optErr.Error())
		}
	}

}
