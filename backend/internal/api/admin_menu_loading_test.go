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

func legacyMenuDetail(ctx context.Context, q *sqlc.Queries, menu sqlc.Menu, s *server) (menuDetailDTO, error) {
	cats, err := q.ListCategoriesByMenu(ctx, menu.ID)
	if err != nil {
		return menuDetailDTO{}, err
	}
	products, err := q.ListProductsByMenu(ctx, menu.ID)
	if err != nil {
		return menuDetailDTO{}, err
	}
	detail := menuDetailDTO{
		ID:             menu.ID.String(),
		RestaurantID:   menu.RestaurantID.String(),
		Type:           menu.Type,
		Name:           menu.Name,
		Active:         menu.Active,
		AvailableFrom:  formatOptionalDate(menu.AvailableFrom),
		AvailableUntil: formatOptionalDate(menu.AvailableUntil),
		AvailableDays:  daysToInts(menu.AvailableDays),
		Categories:     make([]categoryDTO, 0, len(cats)),
		Products:       make([]productDTO, 0, len(products)),
		CreatedAt:      menu.CreatedAt,
		UpdatedAt:      menu.UpdatedAt,
	}
	if detail.AvailableDays == nil {
		detail.AvailableDays = []int{}
	}
	for _, c := range cats {
		detail.Categories = append(detail.Categories, toCategoryDTO(c))
	}
	for _, p := range products {
		dto, err := s.productDTOFromFields(ctx, q, productFieldsFromListRow(p), p.HasPhoto)
		if err != nil {
			return menuDetailDTO{}, err
		}
		detail.Products = append(detail.Products, dto)
	}
	return detail, nil
}

func TestAdminMenuDetailBatchLoadingMatchesLegacyAndReducesQueries(t *testing.T) {
	env := newIntegrationEnv(t)
	ctx := context.Background()

	childRaw := env.request(http.MethodPost, "/api/v1/menus/"+env.dineMenuID+"/categories", map[string]any{
		"name_pt": "Grelhados", "name_en": "Grills", "parent_id": env.dineCategoryID,
	}, true, http.StatusCreated)
	childCat := decodeJSONBody[categoryDTO](t, childRaw)
	bifeID := env.createProduct(env.dineMenuID, childCat.ID, "Bife", 3200, 2300, "kitchen", true, true, 18)
	frangoID := env.createProduct(env.dineMenuID, childCat.ID, "Frango", 2200, 1300, "kitchen", true, true, 15)

	if _, err := env.pool.Exec(ctx, `UPDATE products SET archived_at = now(), enabled = FALSE WHERE id = $1`, uuid.MustParse(env.soldOutID)); err != nil {
		t.Fatalf("archive product fixture: %v", err)
	}
	if _, err := env.pool.Exec(ctx, `INSERT INTO product_photos (product_id, content_type, data) VALUES ($1, 'image/png', $2)`, uuid.MustParse(env.picanhaID), []byte{0x89, 0x50, 0x4e, 0x47}); err != nil {
		t.Fatalf("insert product photo: %v", err)
	}

	ponto := env.createModifierGroup("Ponto", "Doneness", true, 1, 1,
		[3]any{"Mal passado", "Medium rare", int64(0)},
		[3]any{"Bem passado", "Well done", int64(0)},
	)
	extras := env.createModifierGroup("Extras", "Extras", false, 0, 3,
		[3]any{"Bacon", "Bacon", int64(150)},
		[3]any{"Queijo", "Cheese", int64(120)},
	)
	molho := env.createModifierGroup("Molho", "Sauce", false, 0, 1,
		[3]any{"Alho", "Garlic", int64(50)},
	)
	promo := env.createModifierGroup("Promo", "Promo", false, 0, 1,
		[3]any{"Grátis", "Free", int64(-50)},
	)
	env.assignModifierGroups(env.picanhaID,
		map[string]any{"id": extras.ID, "required": false, "min": 0, "max": 3},
		map[string]any{"id": ponto.ID, "required": true, "min": 1, "max": 1},
	)
	env.assignModifierGroups(env.aguaID,
		map[string]any{"id": molho.ID, "required": false, "min": 0, "max": 1},
	)
	env.assignModifierGroups(bifeID,
		map[string]any{"id": extras.ID, "required": true, "min": 1, "max": 2},
		map[string]any{"id": molho.ID, "required": false, "min": 0, "max": 1},
	)
	env.assignModifierGroups(frangoID, map[string]any{"id": promo.ID, "required": false, "min": 0, "max": 1})

	if _, err := env.pool.Exec(ctx, `UPDATE modifier_groups SET archived_at = now() WHERE id = $1`, uuid.MustParse(promo.ID)); err != nil {
		t.Fatalf("archive group fixture: %v", err)
	}

	var otherRestaurantID, foreignGroupID uuid.UUID
	if err := env.pool.QueryRow(ctx, `INSERT INTO restaurants (organization_id, name) SELECT organization_id, 'Other Bistro' FROM restaurants WHERE id = $1 RETURNING id`, uuid.MustParse(env.restaurantID)).Scan(&otherRestaurantID); err != nil {
		t.Fatalf("create other restaurant fixture: %v", err)
	}
	if err := env.pool.QueryRow(ctx, `INSERT INTO modifier_groups (restaurant_id, name_pt, name_en) VALUES ($1, 'Foreign', 'Foreign') RETURNING id`, otherRestaurantID).Scan(&foreignGroupID); err != nil {
		t.Fatalf("create foreign group fixture: %v", err)
	}
	if _, err := env.pool.Exec(ctx, `INSERT INTO product_modifier_groups (product_id, group_id, sort_order) VALUES ($1, $2, 99)`, uuid.MustParse(env.picanhaID), foreignGroupID); err != nil {
		t.Fatalf("link foreign group fixture: %v", err)
	}

	q := sqlc.New(env.pool)
	menu, err := q.GetMenu(ctx, uuid.MustParse(env.dineMenuID))
	if err != nil {
		t.Fatalf("load menu: %v", err)
	}

	legacyCounter := &countingDBTX{db: env.pool}
	legacy, err := legacyMenuDetail(ctx, sqlc.New(legacyCounter), menu, &server{})
	if err != nil {
		t.Fatalf("legacy menu detail: %v", err)
	}
	optimizedCounter := &countingDBTX{db: env.pool}
	optimized, err := (&server{}).menuDetail(ctx, sqlc.New(optimizedCounter), menu)
	if err != nil {
		t.Fatalf("optimized menu detail: %v", err)
	}

	if len(optimized.Products) != 5 {
		t.Fatalf("expected 5 active products, got %d", len(optimized.Products))
	}
	if legacyCounter.count != 2+len(optimized.Products) {
		t.Fatalf("legacy query count = %d, want %d", legacyCounter.count, 2+len(optimized.Products))
	}
	if optimizedCounter.count != 3 {
		t.Fatalf("optimized query count = %d, want 3 (categories, products, modifier groups)", optimizedCounter.count)
	}
	if !reflect.DeepEqual(optimized, legacy) {
		a, _ := json.MarshalIndent(optimized, "", "  ")
		b, _ := json.MarshalIndent(legacy, "", "  ")
		t.Fatalf("optimized admin menu differs from legacy:\noptimized=%s\nlegacy=%s", a, b)
	}
	for _, p := range optimized.Products {
		if p.ModifierGroups == nil || p.ModifierGroupIDs == nil {
			t.Fatalf("product %s must keep non-nil modifier slices", p.NamePt)
		}
	}
}
