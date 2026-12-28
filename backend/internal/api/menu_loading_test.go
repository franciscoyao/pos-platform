package api

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"reflect"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"

	"pos-platform/backend/internal/database/sqlc"
)

// countingDBTX counts every SQL statement issued through sqlc so tests can
// assert query counts for a single publicMenu request.
type countingDBTX struct {
	db    sqlc.DBTX
	mu    sync.Mutex
	count int
}

func (c *countingDBTX) Exec(ctx context.Context, sql string, args ...interface{}) (pgconn.CommandTag, error) {
	c.mu.Lock()
	c.count++
	c.mu.Unlock()
	return c.db.Exec(ctx, sql, args...)
}

func (c *countingDBTX) Query(ctx context.Context, sql string, args ...interface{}) (pgx.Rows, error) {
	c.mu.Lock()
	c.count++
	c.mu.Unlock()
	return c.db.Query(ctx, sql, args...)
}

func (c *countingDBTX) QueryRow(ctx context.Context, sql string, args ...interface{}) pgx.Row {
	c.mu.Lock()
	c.count++
	c.mu.Unlock()
	return c.db.QueryRow(ctx, sql, args...)
}

// legacyPublicMenu reproduces the original per-product/per-group implementation
// so regression tests can prove the batched implementation returns identical DTOs.
func legacyPublicMenu(ctx context.Context, q *sqlc.Queries, restID uuid.UUID, menuType string) (publicMenuDTO, error) {
	menu, err := q.GetMenuByRestaurantType(ctx, sqlc.GetMenuByRestaurantTypeParams{RestaurantID: restID, Type: menuType})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return publicMenuDTO{
				RestaurantID: restID.String(), Type: menuType, Name: "", Active: false, MenuAvailable: false,
				AvailableDays: []int{}, Categories: []categoryDTO{},
				Products: []publicProductDTO{}, GeneratedAt: time.Now().UTC(),
			}, nil
		}
		return publicMenuDTO{}, err
	}
	rest, restErr := q.GetRestaurant(ctx, restID)
	loc := time.UTC
	if restErr == nil {
		loc = restaurantLocation(rest)
	}
	now := time.Now()
	menuAvailable := menuAvailableNow(menu, now, loc)
	out := publicMenuDTO{
		RestaurantID: restID.String(), Type: menu.Type, Name: menu.Name,
		Active: menu.Active, MenuAvailable: menuAvailable,
		AvailableFrom: formatOptionalDate(menu.AvailableFrom), AvailableUntil: formatOptionalDate(menu.AvailableUntil),
		AvailableDays: nonNilInts(daysToInts(menu.AvailableDays)),
		Categories:    []categoryDTO{},
		Products:      []publicProductDTO{},
		GeneratedAt:   time.Now().UTC(),
	}
	cats, err := q.ListCategoriesByMenu(ctx, menu.ID)
	if err != nil {
		return publicMenuDTO{}, err
	}
	activeCats := make(map[uuid.UUID]sqlc.MenuCategory, len(cats))
	for _, c := range cats {
		activeCats[c.ID] = c
	}
	out.Categories = make([]categoryDTO, 0, len(cats))
	for _, c := range cats {
		var parentID *string
		if c.ParentID.Valid {
			pid := uuid.UUID(c.ParentID.Bytes)
			if parent, ok := activeCats[pid]; ok && pid != c.ID && !parent.ParentID.Valid {
				id := pid.String()
				parentID = &id
			}
		}
		out.Categories = append(out.Categories, categoryDTO{
			ID: c.ID.String(), MenuID: menu.ID.String(), ParentID: parentID,
			NamePt: c.NamePt, NameEn: c.NameEn, SortOrder: int(c.SortOrder),
		})
	}
	products, err := q.ListProductsByMenu(ctx, menu.ID)
	if err != nil {
		return publicMenuDTO{}, err
	}
	out.Products = make([]publicProductDTO, 0, len(products))
	for _, p := range products {
		if !p.Enabled || !menuAvailable {
			continue
		}
		row := sqlc.Product{
			AvailableFrom: p.AvailableFrom, AvailableUntil: p.AvailableUntil,
			AvailableDays: p.AvailableDays, AvailableStartTime: p.AvailableStartTime,
			AvailableEndTime: p.AvailableEndTime,
		}
		availableNow := p.InStock && productAvailableNow(row, now, loc)
		allergens := p.Allergens
		if allergens == nil {
			allergens = []string{}
		}
		dietary := p.Dietary
		if dietary == nil {
			dietary = []string{}
		}
		var photoUpdatedAt *time.Time
		if p.HasPhoto {
			t := p.UpdatedAt
			photoUpdatedAt = &t
		}
		dto := publicProductDTO{
			ID: p.ID.String(), CategoryID: optionalUUIDPtr(p.CategoryID),
			NamePt: p.NamePt, NameEn: p.NameEn,
			DescriptionPt: p.DescriptionPt, DescriptionEn: p.DescriptionEn,
			PriceCents: p.PriceCents, VatRateBps: p.VatRateBps,
			Allergens: allergens, Dietary: dietary, Station: p.Station,
			InStock: p.InStock, Available: availableNow, SortOrder: int(p.SortOrder),
			HasPhoto: p.HasPhoto, DailySpecial: p.DailySpecial,
			PhotoUpdatedAt: photoUpdatedAt,
			ModifierGroups: []publicModifierGroupDTO{},
		}
		groups, err := q.ListModifierGroupsForProduct(ctx, p.ID)
		if err != nil {
			return publicMenuDTO{}, err
		}
		for _, g := range groups {
			if g.ArchivedAt.Valid || g.RestaurantID != restID {
				continue
			}
			options, err := q.ListModifierOptionsByGroup(ctx, g.ID)
			if err != nil {
				return publicMenuDTO{}, err
			}
			pg := publicModifierGroupDTO{
				ID: g.ID.String(), NamePt: g.NamePt, NameEn: g.NameEn, Required: g.Required,
				MinSelections: int(g.MinSelections), MaxSelections: int(g.MaxSelections),
				SortOrder: int(g.SortOrder), Options: make([]publicModifierOptionDTO, 0, len(options)),
			}
			for _, o := range options {
				if o.ArchivedAt.Valid {
					continue
				}
				pg.Options = append(pg.Options, publicModifierOptionDTO{
					ID: o.ID.String(), GroupID: o.GroupID.String(), NamePt: o.NamePt, NameEn: o.NameEn,
					PriceAdjustmentCents: o.PriceAdjustmentCents, SortOrder: int(o.SortOrder),
				})
			}
			dto.ModifierGroups = append(dto.ModifierGroups, pg)
		}
		out.Products = append(out.Products, dto)
	}
	return out, nil
}

func compareMenus(t *testing.T, label string, optimized, legacy publicMenuDTO) {
	t.Helper()
	got, want := optimized, legacy
	got.GeneratedAt = time.Time{}
	want.GeneratedAt = time.Time{}
	if reflect.DeepEqual(got, want) {
		return
	}
	gotJSON, _ := json.MarshalIndent(got, "", "  ")
	wantJSON, _ := json.MarshalIndent(want, "", "  ")
	t.Fatalf("%s: optimized menu differs from legacy\noptimized:\n%s\nlegacy:\n%s", label, gotJSON, wantJSON)
}

func menuQueryCounts(t *testing.T, env *testEnv, menuType string) (optimized publicMenuDTO, optimizedCount int, legacy publicMenuDTO, legacyCount int) {
	t.Helper()
	ctx := context.Background()
	q := sqlc.New(env.pool)
	rest, err := q.GetRestaurant(ctx, uuid.MustParse(env.restaurantID))
	if err != nil {
		t.Fatalf("load restaurant: %v", err)
	}
	optCounter := &countingDBTX{db: env.pool}
	optimized, err = (&server{}).publicMenu(ctx, sqlc.New(optCounter), rest, menuType)
	if err != nil {
		t.Fatalf("optimized publicMenu(%s): %v", menuType, err)
	}
	legacyCounter := &countingDBTX{db: env.pool}
	legacy, err = legacyPublicMenu(ctx, sqlc.New(legacyCounter), rest.ID, menuType)
	if err != nil {
		t.Fatalf("legacy publicMenu(%s): %v", menuType, err)
	}
	return optimized, optCounter.count, legacy, legacyCounter.count
}

func (e *testEnv) createModifierGroup(namePt, nameEn string, required bool, minSel, maxSel int, options ...[3]any) modifierGroupDTO {
	e.t.Helper()
	payloadOptions := make([]map[string]any, 0, len(options))
	for _, opt := range options {
		payloadOptions = append(payloadOptions, map[string]any{
			"name_pt": opt[0], "name_en": opt[1], "price_adjustment_cents": opt[2],
		})
	}
	raw := e.request(http.MethodPost, "/api/v1/restaurants/"+e.restaurantID+"/modifier-groups", map[string]any{
		"name_pt": namePt, "name_en": nameEn, "required": required,
		"min_selections": minSel, "max_selections": maxSel, "options": payloadOptions,
	}, true, http.StatusCreated)
	return decodeJSONBody[modifierGroupDTO](e.t, raw)
}

func (e *testEnv) assignModifierGroups(productID string, groups ...map[string]any) {
	e.t.Helper()
	payload := make([]map[string]any, 0, len(groups))
	for _, g := range groups {
		payload = append(payload, map[string]any{"group_id": g["id"], "required": g["required"], "min_selections": g["min"], "max_selections": g["max"]})
	}
	e.request(http.MethodPut, "/api/v1/products/"+productID+"/modifier-groups", map[string]any{"groups": payload}, true, http.StatusOK)
}

// TestIntegrationPublicMenuEmptyAndNoModifiers verifies empty-menu behavior and
// query counts for a simple menu with no modifier groups.
func TestIntegrationPublicMenuEmptyAndNoModifiers(t *testing.T) {
	env := newIntegrationEnv(t)

	emptyOpt, emptyOptCount, emptyLegacy, emptyLegacyCount := menuQueryCounts(t, env, "takeaway")
	compareMenus(t, "empty menu", emptyOpt, emptyLegacy)
	if emptyLegacyCount != 1 || emptyOptCount != 1 {
		t.Fatalf("empty menu query counts: legacy=%d optimized=%d, want 1/1", emptyLegacyCount, emptyOptCount)
	}
	if emptyOpt.Categories == nil || emptyOpt.Products == nil {
		t.Fatal("empty menu must return non-nil categories and products slices")
	}

	opt, optCount, legacy, legacyCount := menuQueryCounts(t, env, "dine_in")
	compareMenus(t, "menu without modifiers", opt, legacy)
	// 3 included products (Picanha, Água, Vinho) query groups individually in legacy.
	if legacyCount != 7 {
		t.Fatalf("legacy query count = %d, want 7", legacyCount)
	}
	if optCount != 4 {
		t.Fatalf("optimized query count = %d, want 4 (menu, categories, products, modifier groups)", optCount)
	}
	if len(opt.Products) != 3 {
		t.Fatalf("expected 3 enabled products, got %d", len(opt.Products))
	}
	for _, p := range opt.Products {
		if p.ModifierGroups == nil || len(p.ModifierGroups) != 0 {
			t.Fatalf("product %s should have an empty non-nil modifier group list", p.NamePt)
		}
	}
}

// TestIntegrationPublicMenuMatchesLegacy covers representative menu data:
// shared modifier groups with per-product overrides, archived groups/options and
// products, disabled products, products without modifiers, parent categories,
// photos, option ordering, unavailable menus and cross-restaurant groups.
func TestIntegrationPublicMenuMatchesLegacy(t *testing.T) {
	env := newIntegrationEnv(t)
	ctx := context.Background()

	// Parent/child categories.
	childRaw := env.request(http.MethodPost, "/api/v1/menus/"+env.dineMenuID+"/categories", map[string]any{
		"name_pt": "Grelhados", "name_en": "Grills", "parent_id": env.dineCategoryID,
	}, true, http.StatusCreated)
	childCat := decodeJSONBody[categoryDTO](t, childRaw)

	bifeID := env.createProduct(env.dineMenuID, childCat.ID, "Bife", 3200, 2300, "kitchen", true, true, 18)
	frangoID := env.createProduct(env.dineMenuID, childCat.ID, "Frango", 2200, 1300, "kitchen", true, true, 15)
	archivedID := env.createProduct(env.dineMenuID, env.dineCategoryID, "Arquivado", 1000, 1300, "kitchen", true, true, 5)
	disabledID := env.createProduct(env.dineMenuID, env.dineCategoryID, "Desativado", 900, 1300, "kitchen", true, false, 5)

	// Photo reference on Picanha.
	if _, err := env.pool.Exec(ctx, `INSERT INTO product_photos (product_id, content_type, data) VALUES ($1, 'image/png', $2)`, uuid.MustParse(env.picanhaID), []byte{0x89, 0x50, 0x4e, 0x47}); err != nil {
		t.Fatalf("insert product photo: %v", err)
	}

	// Archived product (schema column, not exposed through the hard-delete endpoint).
	if _, err := env.pool.Exec(ctx, `UPDATE products SET archived_at = now(), enabled = FALSE WHERE id = $1`, uuid.MustParse(archivedID)); err != nil {
		t.Fatalf("archive product fixture: %v", err)
	}

	ponto := env.createModifierGroup("Ponto", "Doneness", true, 1, 1,
		[3]any{"Mal passado", "Medium rare", int64(0)},
		[3]any{"Bem passado", "Well done", int64(0)},
		[3]any{"Queimado", "Burnt", int64(0)},
	)
	extras := env.createModifierGroup("Extras", "Extras", false, 0, 3,
		[3]any{"Bacon", "Bacon", int64(150)},
		[3]any{"Queijo", "Cheese", int64(120)},
		[3]any{"Ovo", "Egg", int64(100)},
	)
	molho := env.createModifierGroup("Molho", "Sauce", false, 0, 1,
		[3]any{"Alho", "Garlic", int64(50)},
		[3]any{"Piri-piri", "Chili", int64(25)},
	)
	promo := env.createModifierGroup("Promo", "Promo", false, 0, 1,
		[3]any{"Grátis", "Free", int64(-50)},
	)

	env.assignModifierGroups(env.picanhaID,
		map[string]any{"id": ponto.ID, "required": true, "min": 1, "max": 1},
		map[string]any{"id": extras.ID, "required": false, "min": 0, "max": 3},
		map[string]any{"id": promo.ID, "required": false, "min": 0, "max": 1},
	)
	env.assignModifierGroups(bifeID,
		map[string]any{"id": extras.ID, "required": true, "min": 1, "max": 2},
		map[string]any{"id": molho.ID, "required": false, "min": 0, "max": 1},
	)
	env.assignModifierGroups(frangoID,
		map[string]any{"id": molho.ID, "required": false, "min": 0, "max": 1},
	)
	env.assignModifierGroups(disabledID,
		map[string]any{"id": molho.ID, "required": false, "min": 0, "max": 1},
	)
	env.assignModifierGroups(archivedID,
		map[string]any{"id": ponto.ID, "required": true, "min": 1, "max": 1},
	)

	// Archive one option, one group and create a cross-restaurant group linked
	// directly to a product to verify restaurant isolation filters.
	if _, err := env.pool.Exec(ctx, `UPDATE modifier_options SET archived_at = now() WHERE group_id = $1 AND name_pt = 'Queimado'`, uuid.MustParse(ponto.ID)); err != nil {
		t.Fatalf("archive option fixture: %v", err)
	}
	if _, err := env.pool.Exec(ctx, `UPDATE modifier_groups SET archived_at = now() WHERE id = $1`, uuid.MustParse(promo.ID)); err != nil {
		t.Fatalf("archive group fixture: %v", err)
	}
	// Shuffle option sort_order so both implementations must sort identically.
	if _, err := env.pool.Exec(ctx, `UPDATE modifier_options SET sort_order = CASE name_pt WHEN 'Mal passado' THEN 2 WHEN 'Bem passado' THEN 0 ELSE sort_order END WHERE group_id = $1`, uuid.MustParse(ponto.ID)); err != nil {
		t.Fatalf("reorder options fixture: %v", err)
	}

	var otherRestaurantID uuid.UUID
	if err := env.pool.QueryRow(ctx, `INSERT INTO restaurants (organization_id, name) SELECT organization_id, 'Other Bistro' FROM restaurants WHERE id = $1 RETURNING id`, uuid.MustParse(env.restaurantID)).Scan(&otherRestaurantID); err != nil {
		t.Fatalf("create other restaurant fixture: %v", err)
	}
	var foreignGroupID uuid.UUID
	if err := env.pool.QueryRow(ctx, `INSERT INTO modifier_groups (restaurant_id, name_pt, name_en) VALUES ($1, 'Foreign', 'Foreign') RETURNING id`, otherRestaurantID).Scan(&foreignGroupID); err != nil {
		t.Fatalf("create foreign group fixture: %v", err)
	}
	if _, err := env.pool.Exec(ctx, `INSERT INTO modifier_options (group_id, name_pt, name_en) VALUES ($1, 'Foreign option', 'Foreign option')`, foreignGroupID); err != nil {
		t.Fatalf("create foreign option fixture: %v", err)
	}
	if _, err := env.pool.Exec(ctx, `INSERT INTO product_modifier_groups (product_id, group_id, sort_order) VALUES ($1, $2, 99)`, uuid.MustParse(env.picanhaID), foreignGroupID); err != nil {
		t.Fatalf("link foreign group fixture: %v", err)
	}

	opt, optCount, legacy, legacyCount := menuQueryCounts(t, env, "dine_in")
	compareMenus(t, "representative menu", opt, legacy)

	// Included products: Picanha, Água, Vinho (sold out), Bife, Frango = 5.
	// Legacy: menu+restaurant+categories+products (4) + 5 per-product group
	// queries + 5 per-group option queries = 14.
	if legacyCount != 14 {
		t.Fatalf("legacy query count = %d, want 14", legacyCount)
	}
	// Optimized: menu+categories+products+modifier groups+options = 5.
	if optCount != 5 {
		t.Fatalf("optimized query count = %d, want 5", optCount)
	}
	if len(opt.Products) != 5 {
		t.Fatalf("expected 5 enabled non-archived products, got %d", len(opt.Products))
	}
	byName := map[string]publicProductDTO{}
	for _, p := range opt.Products {
		byName[p.NamePt] = p
	}
	if _, ok := byName["Sopa"]; ok {
		t.Fatal("disabled product must not be returned")
	}
	if _, ok := byName["Desativado"]; ok {
		t.Fatal("disabled product must not be returned")
	}
	if _, ok := byName["Arquivado"]; ok {
		t.Fatal("archived product must not be returned")
	}
	picanha := byName["Picanha"]
	if !picanha.HasPhoto || picanha.PhotoUpdatedAt == nil {
		t.Fatal("Picanha photo reference was not preserved")
	}
	if len(picanha.ModifierGroups) != 2 {
		t.Fatalf("Picanha should have 2 active groups (archived and foreign excluded), got %d", len(picanha.ModifierGroups))
	}
	if picanha.ModifierGroups[0].NamePt != "Ponto" || len(picanha.ModifierGroups[0].Options) != 2 {
		t.Fatalf("Picanha first group mismatch: %+v", picanha.ModifierGroups[0])
	}
	if picanha.ModifierGroups[0].Options[0].NamePt != "Bem passado" || picanha.ModifierGroups[0].Options[1].NamePt != "Mal passado" {
		t.Fatalf("option ordering mismatch: %+v", picanha.ModifierGroups[0].Options)
	}
	if picanha.ModifierGroups[1].NamePt != "Extras" || picanha.ModifierGroups[1].Required {
		t.Fatalf("Picanha shared group override mismatch: %+v", picanha.ModifierGroups[1])
	}
	bife := byName["Bife"]
	if len(bife.ModifierGroups) != 2 || !bife.ModifierGroups[0].Required || bife.ModifierGroups[0].MinSelections != 1 || bife.ModifierGroups[0].MaxSelections != 2 {
		t.Fatalf("Bife shared group overrides mismatch: %+v", bife.ModifierGroups)
	}
	if len(byName["Água"].ModifierGroups) != 0 {
		t.Fatal("product without modifiers must keep empty modifier_groups")
	}
	if byName["Vinho"].Available {
		t.Fatal("out-of-stock product must remain unavailable")
	}

	// Unavailable menu: products are excluded and no modifier queries run.
	env.request(http.MethodPut, "/api/v1/menus/"+env.dineMenuID+"/schedule", map[string]any{"active": false}, true, http.StatusOK)
	unavailOpt, unavailOptCount, unavailLegacy, unavailLegacyCount := menuQueryCounts(t, env, "dine_in")
	compareMenus(t, "unavailable menu", unavailOpt, unavailLegacy)
	if len(unavailOpt.Products) != 0 || len(unavailOpt.Categories) != 2 {
		t.Fatalf("unavailable menu should keep categories (%d) and drop products (%d)", len(unavailOpt.Categories), len(unavailOpt.Products))
	}
	if unavailLegacyCount != 4 || unavailOptCount != 3 {
		t.Fatalf("unavailable menu query counts: legacy=%d optimized=%d, want 4/3", unavailLegacyCount, unavailOptCount)
	}
}
