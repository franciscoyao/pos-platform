package api

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

type productModifierGroupDTO struct {
	ID            string `json:"id"`
	NamePt        string `json:"name_pt"`
	NameEn        string `json:"name_en"`
	Required      bool   `json:"required"`
	MinSelections int    `json:"min_selections"`
	MaxSelections int    `json:"max_selections"`
	SortOrder     int    `json:"sort_order"`
}

type productGroupAssignment struct {
	GroupID       string `json:"group_id"`
	Required      *bool  `json:"required,omitempty"`
	MinSelections *int   `json:"min_selections,omitempty"`
	MaxSelections *int   `json:"max_selections,omitempty"`
}

type productDTO struct {
	ID                 string                    `json:"id"`
	MenuID             string                    `json:"menu_id"`
	CategoryID         *string                   `json:"category_id"`
	NamePt             string                    `json:"name_pt"`
	NameEn             string                    `json:"name_en"`
	DescriptionPt      string                    `json:"description_pt"`
	DescriptionEn      string                    `json:"description_en"`
	PriceCents         int64                     `json:"price_cents"`
	VatRateBps         int32                     `json:"vat_rate_bps"`
	Allergens          []string                  `json:"allergens"`
	Dietary            []string                  `json:"dietary"`
	Station            string                    `json:"station"`
	PrepMinutes        int                       `json:"prep_minutes"`
	InStock            bool                      `json:"in_stock"`
	Enabled            bool                      `json:"enabled"`
	SortOrder          int                       `json:"sort_order"`
	HasPhoto           bool                      `json:"has_photo"`
	ModifierGroupIDs   []string                  `json:"modifier_group_ids"`
	ModifierGroups     []productModifierGroupDTO `json:"modifier_groups"`
	AvailableFrom      *string                   `json:"available_from"`
	AvailableUntil     *string                   `json:"available_until"`
	AvailableDays      []int                     `json:"available_days"`
	AvailableStartTime string                    `json:"available_start_time"`
	AvailableEndTime   string                    `json:"available_end_time"`
	DailySpecial       bool                      `json:"daily_special"`
	SharedKey          *string                   `json:"shared_key"`
	ArchivedAt         *time.Time                `json:"archived_at"`
	CreatedAt          time.Time                 `json:"created_at"`
	UpdatedAt          time.Time                 `json:"updated_at"`
}

type categoryDTO struct {
	ID        string  `json:"id"`
	MenuID    string  `json:"menu_id"`
	ParentID  *string `json:"parent_id"`
	NamePt    string  `json:"name_pt"`
	NameEn    string  `json:"name_en"`
	SortOrder int     `json:"sort_order"`
}

func toCategoryDTO(c sqlc.MenuCategory) categoryDTO {
	return categoryDTO{
		ID: c.ID.String(), MenuID: c.MenuID.String(), ParentID: optionalUUIDPtr(c.ParentID),
		NamePt: c.NamePt, NameEn: c.NameEn, SortOrder: int(c.SortOrder),
	}
}

type menuDetailDTO struct {
	ID             string        `json:"id"`
	RestaurantID   string        `json:"restaurant_id"`
	Type           string        `json:"type"`
	Name           string        `json:"name"`
	Active         bool          `json:"active"`
	AvailableFrom  *string       `json:"available_from"`
	AvailableUntil *string       `json:"available_until"`
	AvailableDays  []int         `json:"available_days"`
	Categories     []categoryDTO `json:"categories"`
	Products       []productDTO  `json:"products"`
	CreatedAt      time.Time     `json:"created_at"`
	UpdatedAt      time.Time     `json:"updated_at"`
}

func (s *server) productDTOFromFields(ctx context.Context, q *sqlc.Queries, fields sqlc.Product, hasPhoto bool) (productDTO, error) {
	groups, err := q.ListModifierGroupsForProduct(ctx, fields.ID)
	if err != nil {
		return productDTO{}, err
	}
	dtos := make([]productModifierGroupDTO, 0, len(groups))
	for _, g := range groups {
		dtos = append(dtos, productModifierGroupDTO{
			ID: g.ID.String(), NamePt: g.NamePt, NameEn: g.NameEn,
			Required: g.Required, MinSelections: int(g.MinSelections),
			MaxSelections: int(g.MaxSelections), SortOrder: int(g.SortOrder),
		})
	}
	return productDTOFromFieldsWithGroups(fields, hasPhoto, dtos), nil
}

func productDTOFromFieldsWithGroups(fields sqlc.Product, hasPhoto bool, groups []productModifierGroupDTO) productDTO {
	out := productDTO{
		ID:                 fields.ID.String(),
		MenuID:             fields.MenuID.String(),
		CategoryID:         optionalUUIDPtr(fields.CategoryID),
		NamePt:             fields.NamePt,
		NameEn:             fields.NameEn,
		DescriptionPt:      fields.DescriptionPt,
		DescriptionEn:      fields.DescriptionEn,
		PriceCents:         fields.PriceCents,
		VatRateBps:         fields.VatRateBps,
		Allergens:          fields.Allergens,
		Dietary:            fields.Dietary,
		Station:            fields.Station,
		PrepMinutes:        int(fields.PrepMinutes),
		InStock:            fields.InStock,
		Enabled:            fields.Enabled,
		SortOrder:          int(fields.SortOrder),
		HasPhoto:           hasPhoto,
		ModifierGroupIDs:   make([]string, 0, len(groups)),
		ModifierGroups:     make([]productModifierGroupDTO, 0, len(groups)),
		AvailableFrom:      formatOptionalDate(fields.AvailableFrom),
		AvailableUntil:     formatOptionalDate(fields.AvailableUntil),
		AvailableDays:      daysToInts(fields.AvailableDays),
		AvailableStartTime: formatOptionalTimeOfDay(fields.AvailableStartTime),
		AvailableEndTime:   formatOptionalTimeOfDay(fields.AvailableEndTime),
		DailySpecial:       fields.DailySpecial,
		SharedKey:          sharedKeyString(fields.SharedKey),
		ArchivedAt:         optionalTime(fields.ArchivedAt),
		CreatedAt:          fields.CreatedAt,
		UpdatedAt:          fields.UpdatedAt,
	}
	if out.Allergens == nil {
		out.Allergens = []string{}
	}
	if out.Dietary == nil {
		out.Dietary = []string{}
	}
	if out.AvailableDays == nil {
		out.AvailableDays = []int{}
	}
	for _, g := range groups {
		out.ModifierGroupIDs = append(out.ModifierGroupIDs, g.ID)
		out.ModifierGroups = append(out.ModifierGroups, g)
	}
	return out
}

func (s *server) productDTO(ctx context.Context, q *sqlc.Queries, id uuid.UUID) (productDTO, error) {
	row, err := q.GetProduct(ctx, id)
	if err != nil {
		return productDTO{}, err
	}
	fields := productFieldsFromGetRow(row)
	return s.productDTOFromFields(ctx, q, fields, row.HasPhoto)
}

func productFieldsFromListRow(row sqlc.ListProductsByMenuRow) sqlc.Product {
	return sqlc.Product{
		ID: row.ID, MenuID: row.MenuID, CategoryID: row.CategoryID, NamePt: row.NamePt,
		NameEn: row.NameEn, DescriptionPt: row.DescriptionPt, DescriptionEn: row.DescriptionEn,
		PriceCents: row.PriceCents, VatRateBps: row.VatRateBps, Allergens: row.Allergens,
		Dietary: row.Dietary, Station: row.Station, PrepMinutes: row.PrepMinutes, InStock: row.InStock, Enabled: row.Enabled,
		SortOrder: row.SortOrder, ArchivedAt: row.ArchivedAt, CreatedAt: row.CreatedAt, UpdatedAt: row.UpdatedAt,
		AvailableFrom: row.AvailableFrom, AvailableUntil: row.AvailableUntil, AvailableDays: row.AvailableDays,
		AvailableStartTime: row.AvailableStartTime, AvailableEndTime: row.AvailableEndTime,
		DailySpecial: row.DailySpecial, SharedKey: row.SharedKey,
	}
}

func productFieldsFromGetRow(row sqlc.GetProductRow) sqlc.Product {
	return sqlc.Product{
		ID: row.ID, MenuID: row.MenuID, CategoryID: row.CategoryID, NamePt: row.NamePt,
		NameEn: row.NameEn, DescriptionPt: row.DescriptionPt, DescriptionEn: row.DescriptionEn,
		PriceCents: row.PriceCents, VatRateBps: row.VatRateBps, Allergens: row.Allergens,
		Dietary: row.Dietary, Station: row.Station, PrepMinutes: row.PrepMinutes, InStock: row.InStock, Enabled: row.Enabled,
		SortOrder: row.SortOrder, ArchivedAt: row.ArchivedAt, CreatedAt: row.CreatedAt, UpdatedAt: row.UpdatedAt,
		AvailableFrom: row.AvailableFrom, AvailableUntil: row.AvailableUntil, AvailableDays: row.AvailableDays,
		AvailableStartTime: row.AvailableStartTime, AvailableEndTime: row.AvailableEndTime,
		DailySpecial: row.DailySpecial, SharedKey: row.SharedKey,
	}
}

func (s *server) menuDetail(ctx context.Context, q *sqlc.Queries, menu sqlc.Menu) (menuDetailDTO, error) {
	cats, err := q.ListCategoriesByMenu(ctx, menu.ID)
	if err != nil {
		return menuDetailDTO{}, err
	}
	products, err := q.ListProductsByMenu(ctx, menu.ID)
	if err != nil {
		return menuDetailDTO{}, err
	}
	groupsByProduct := make(map[uuid.UUID][]productModifierGroupDTO, len(products))
	if len(products) > 0 {
		productIDs := make([]uuid.UUID, 0, len(products))
		for _, p := range products {
			productIDs = append(productIDs, p.ID)
		}
		groupRows, err := q.ListModifierGroupsForProducts(ctx, productIDs)
		if err != nil {
			return menuDetailDTO{}, err
		}
		for _, g := range groupRows {
			groupsByProduct[g.ProductID] = append(groupsByProduct[g.ProductID], productModifierGroupDTO{
				ID: g.ID.String(), NamePt: g.NamePt, NameEn: g.NameEn,
				Required: g.Required, MinSelections: int(g.MinSelections),
				MaxSelections: int(g.MaxSelections), SortOrder: int(g.SortOrder),
			})
		}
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
		detail.Products = append(detail.Products, productDTOFromFieldsWithGroups(productFieldsFromListRow(p), p.HasPhoto, groupsByProduct[p.ID]))
	}
	return detail, nil
}

type productBody struct {
	CategoryID         *string  `json:"category_id"`
	NamePt             string   `json:"name_pt"`
	NameEn             string   `json:"name_en"`
	DescriptionPt      string   `json:"description_pt"`
	DescriptionEn      string   `json:"description_en"`
	PriceCents         int64    `json:"price_cents"`
	VatRateBps         int32    `json:"vat_rate_bps"`
	Allergens          []string `json:"allergens"`
	Dietary            []string `json:"dietary"`
	Station            string   `json:"station"`
	PrepMinutes        *int     `json:"prep_minutes,omitempty"`
	InStock            *bool    `json:"in_stock"`
	Enabled            *bool    `json:"enabled"`
	AvailableFrom      *string  `json:"available_from,omitempty"`
	AvailableUntil     *string  `json:"available_until,omitempty"`
	AvailableDays      []int    `json:"available_days,omitempty"`
	AvailableStartTime *string  `json:"available_start_time,omitempty"`
	AvailableEndTime   *string  `json:"available_end_time,omitempty"`
	DailySpecial       *bool    `json:"daily_special,omitempty"`
}

type productAvailabilityValues struct {
	from, until pgtype.Date
	days        []int16
	start, end  pgtype.Time
	daily       bool
}

func resolveProductAvailability(body productBody, current *sqlc.Product) (productAvailabilityValues, error) {
	var out productAvailabilityValues
	var err error
	if body.AvailableFrom != nil {
		out.from, err = parseOptionalDate(*body.AvailableFrom, "available_from")
		if err != nil {
			return out, err
		}
	} else if current != nil {
		out.from = current.AvailableFrom
	}
	if body.AvailableUntil != nil {
		out.until, err = parseOptionalDate(*body.AvailableUntil, "available_until")
		if err != nil {
			return out, err
		}
	} else if current != nil {
		out.until = current.AvailableUntil
	}
	if out.from.Valid && out.until.Valid && out.from.Time.After(out.until.Time) {
		return out, errors.New("available_from must be on or before available_until")
	}
	if body.AvailableDays != nil {
		out.days, err = normalizeAvailableDays(body.AvailableDays)
		if err != nil {
			return out, err
		}
	} else if current != nil {
		out.days = current.AvailableDays
	}
	if out.days == nil {
		out.days = []int16{}
	}
	if body.AvailableStartTime != nil {
		out.start, err = parseOptionalTimeOfDay(*body.AvailableStartTime, "available_start_time")
		if err != nil {
			return out, err
		}
	} else if current != nil {
		out.start = current.AvailableStartTime
	}
	if body.AvailableEndTime != nil {
		out.end, err = parseOptionalTimeOfDay(*body.AvailableEndTime, "available_end_time")
		if err != nil {
			return out, err
		}
	} else if current != nil {
		out.end = current.AvailableEndTime
	}
	if body.DailySpecial != nil {
		out.daily = *body.DailySpecial
	} else if current != nil {
		out.daily = current.DailySpecial
	}
	return out, nil
}

func cleanTags(tags []string) []string {
	out := make([]string, 0, len(tags))
	seen := map[string]bool{}
	for _, t := range tags {
		t = strings.TrimSpace(t)
		if t == "" {
			continue
		}
		key := strings.ToLower(t)
		if seen[key] {
			continue
		}
		seen[key] = true
		out = append(out, t)
	}
	return out
}

func validateProductBody(body *productBody) error {
	body.NamePt = trimmed(body.NamePt)
	body.NameEn = trimmed(body.NameEn)
	body.DescriptionPt = trimmed(body.DescriptionPt)
	body.DescriptionEn = trimmed(body.DescriptionEn)
	body.Station = strings.ToLower(trimmed(body.Station))
	body.Allergens = cleanTags(body.Allergens)
	body.Dietary = cleanTags(body.Dietary)
	if body.NamePt == "" {
		return errors.New("name_pt is required")
	}
	if len([]rune(body.NamePt)) > 120 || len([]rune(body.NameEn)) > 120 {
		return errors.New("product names must be 120 characters or fewer")
	}
	if len([]rune(body.DescriptionPt)) > 1000 || len([]rune(body.DescriptionEn)) > 1000 {
		return errors.New("product descriptions must be 1000 characters or fewer")
	}
	if body.PriceCents < 0 {
		return errors.New("price_cents must be zero or greater")
	}
	if body.VatRateBps < 0 || body.VatRateBps > 10000 {
		return errors.New("vat_rate_bps must be between 0 and 10000")
	}
	if body.Station != "kitchen" && body.Station != "bar" {
		return errors.New("station must be 'kitchen' or 'bar'")
	}
	if body.PrepMinutes != nil && (*body.PrepMinutes < 0 || *body.PrepMinutes > 240) {
		return errors.New("prep_minutes must be between 0 and 240")
	}
	return nil
}

func (s *server) menuRestaurantID(ctx context.Context, q *sqlc.Queries, menuID uuid.UUID) (sqlc.Menu, error) {
	menu, err := q.GetMenu(ctx, menuID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return sqlc.Menu{}, errNotFound("menu not found")
		}
		return sqlc.Menu{}, errInternal(err)
	}
	return menu, nil
}

func (s *server) registerMenus(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listMenus",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/menus",
		Summary:     "List the Dine-In and Takeaway menus of a restaurant",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []menuDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID); err != nil {
			return nil, err
		}
		menus, err := s.q.ListMenusByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]menuDetailDTO, 0, len(menus))
		for _, m := range menus {
			detail, err := s.menuDetail(ctx, s.q, m)
			if err != nil {
				return nil, errInternal(err)
			}
			out = append(out, detail)
		}
		return &struct{ Body []menuDetailDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createMenu",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/menus",
		Summary:       "Create (or rename) the Dine-In or Takeaway menu of a restaurant",
		Tags:          []string{"menus"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Type string `json:"type"`
			Name string `json:"name"`
		}
	}) (*struct{ Body menuDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, adminRole...); err != nil {
			return nil, err
		}
		menuType := strings.TrimSpace(input.Body.Type)
		if menuType != "dine_in" && menuType != "takeaway" {
			return nil, errUnprocessable("type must be 'dine_in' or 'takeaway'")
		}
		name := trimmed(input.Body.Name)
		if name == "" {
			if menuType == "dine_in" {
				name = "Dine-In"
			} else {
				name = "Takeaway"
			}
		}
		menu, err := s.q.UpsertMenu(ctx, sqlc.UpsertMenuParams{RestaurantID: restID, Type: menuType, Name: name})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		detail, err := s.menuDetail(ctx, s.q, menu)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body menuDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "deleteMenu",
		Method:      http.MethodDelete,
		Path:        "/api/v1/menus/{menuId}",
		Summary:     "Delete a menu",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		MenuID string `path:"menuId"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		menuID, err := parseUUID(input.MenuID, "menuId")
		if err != nil {
			return nil, err
		}
		menu, err := s.menuRestaurantID(ctx, s.q, menuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		if err := s.q.DeleteMenu(ctx, menuID); err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{}{}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getMenu",
		Method:      http.MethodGet,
		Path:        "/api/v1/menus/{menuId}",
		Summary:     "Get a menu with categories and products",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		MenuID string `path:"menuId"`
	}) (*struct{ Body menuDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		menuID, err := parseUUID(input.MenuID, "menuId")
		if err != nil {
			return nil, err
		}
		menu, err := s.menuRestaurantID(ctx, s.q, menuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID); err != nil {
			return nil, err
		}
		detail, err := s.menuDetail(ctx, s.q, menu)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body menuDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createCategory",
		Method:        http.MethodPost,
		Path:          "/api/v1/menus/{menuId}/categories",
		Summary:       "Create a menu category",
		Tags:          []string{"menus"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		MenuID string `path:"menuId"`
		Body   struct {
			NamePt   string  `json:"name_pt"`
			NameEn   string  `json:"name_en"`
			ParentID *string `json:"parent_id,omitempty"`
		}
	}) (*struct{ Body categoryDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		menuID, err := parseUUID(input.MenuID, "menuId")
		if err != nil {
			return nil, err
		}
		menu, err := s.menuRestaurantID(ctx, s.q, menuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		namePT := trimmed(input.Body.NamePt)
		if namePT == "" {
			return nil, errUnprocessable("name_pt is required")
		}
		parentID, err := s.categoryParentForMenu(ctx, input.Body.ParentID, menuID, nil)
		if err != nil {
			return nil, err
		}
		cat, err := s.q.CreateCategory(ctx, sqlc.CreateCategoryParams{
			MenuID: menuID, ParentID: parentID, NamePt: namePT, NameEn: trimmed(input.Body.NameEn),
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body categoryDTO }{Body: toCategoryDTO(cat)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateCategory",
		Method:      http.MethodPut,
		Path:        "/api/v1/categories/{categoryId}",
		Summary:     "Rename a menu category",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		CategoryID string `path:"categoryId"`
		Body       struct {
			NamePt   string  `json:"name_pt"`
			NameEn   string  `json:"name_en"`
			ParentID *string `json:"parent_id,omitempty"`
		}
	}) (*struct{ Body categoryDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		catID, err := parseUUID(input.CategoryID, "categoryId")
		if err != nil {
			return nil, err
		}
		cat, err := s.q.GetCategory(ctx, catID)
		if err != nil {
			return nil, mapDBError(err, "category not found")
		}
		menu, err := s.menuRestaurantID(ctx, s.q, cat.MenuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		namePT := trimmed(input.Body.NamePt)
		if namePT == "" {
			return nil, errUnprocessable("name_pt is required")
		}
		var parentID pgtype.UUID
		updateParent := input.Body.ParentID != nil
		if updateParent {
			parentID, err = s.categoryParentForMenu(ctx, input.Body.ParentID, cat.MenuID, &catID)
			if err != nil {
				return nil, err
			}
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := q.UpdateCategory(ctx, sqlc.UpdateCategoryParams{ID: catID, NamePt: namePT, NameEn: trimmed(input.Body.NameEn)}); err != nil {
				return err
			}
			if updateParent {
				if _, err := q.SetCategoryParent(ctx, sqlc.SetCategoryParentParams{ID: catID, ParentID: parentID}); err != nil {
					return err
				}
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "category not found")
		}
		updated, err := s.q.GetCategory(ctx, catID)
		if err != nil {
			return nil, mapDBError(err, "category not found")
		}
		return &struct{ Body categoryDTO }{Body: toCategoryDTO(updated)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "archiveCategory",
		Method:      http.MethodDelete,
		Path:        "/api/v1/categories/{categoryId}",
		Summary:     "Delete a menu category",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		CategoryID string `path:"categoryId"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		catID, err := parseUUID(input.CategoryID, "categoryId")
		if err != nil {
			return nil, err
		}
		cat, err := s.q.GetCategory(ctx, catID)
		if err != nil {
			return nil, mapDBError(err, "category not found")
		}
		menu, err := s.menuRestaurantID(ctx, s.q, cat.MenuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			cats, err := q.ListCategoriesByMenu(ctx, cat.MenuID)
			if err != nil {
				return err
			}
			toArchive := []uuid.UUID{catID}
			for i := 0; i < len(toArchive); i++ {
				current := toArchive[i]
				for _, c := range cats {
					if c.ParentID.Valid && uuid.UUID(c.ParentID.Bytes) == current {
						toArchive = append(toArchive, c.ID)
					}
				}
			}
			seen := map[uuid.UUID]bool{}
			for _, id := range toArchive {
				if seen[id] {
					continue
				}
				seen[id] = true
				if err := q.DeleteCategory(ctx, id); err != nil && !errors.Is(err, pgx.ErrNoRows) {
					return err
				}
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{}{}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "reorderCategories",
		Method:      http.MethodPut,
		Path:        "/api/v1/menus/{menuId}/categories/reorder",
		Summary:     "Reorder categories of a menu",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		MenuID string `path:"menuId"`
		Body   struct {
			CategoryIDs []string `json:"category_ids"`
		}
	}) (*struct{ Body []categoryDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		menuID, err := parseUUID(input.MenuID, "menuId")
		if err != nil {
			return nil, err
		}
		menu, err := s.menuRestaurantID(ctx, s.q, menuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		existing, err := s.q.ListCategoriesByMenu(ctx, menuID)
		if err != nil {
			return nil, errInternal(err)
		}
		belongs := map[uuid.UUID]bool{}
		for _, c := range existing {
			belongs[c.ID] = true
		}
		ids := make([]uuid.UUID, 0, len(input.Body.CategoryIDs))
		seen := map[uuid.UUID]bool{}
		for _, raw := range input.Body.CategoryIDs {
			id, err := uuid.Parse(raw)
			if err != nil || !belongs[id] || seen[id] {
				return nil, errUnprocessable("category_ids must list each category of this menu exactly once")
			}
			seen[id] = true
			ids = append(ids, id)
		}
		if len(ids) != len(existing) {
			return nil, errUnprocessable("category_ids must include every active category of this menu")
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			for i, id := range ids {
				if err := q.SetCategorySortOrder(ctx, sqlc.SetCategorySortOrderParams{ID: id, SortOrder: int32(i)}); err != nil {
					return err
				}
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		rows, err := s.q.ListCategoriesByMenu(ctx, menuID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]categoryDTO, 0, len(rows))
		for _, c := range rows {
			out = append(out, toCategoryDTO(c))
		}
		return &struct{ Body []categoryDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createProduct",
		Method:        http.MethodPost,
		Path:          "/api/v1/menus/{menuId}/products",
		Summary:       "Create a product on a menu",
		Tags:          []string{"menus"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		MenuID string `path:"menuId"`
		Body   productBody
	}) (*struct{ Body productDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		menuID, err := parseUUID(input.MenuID, "menuId")
		if err != nil {
			return nil, err
		}
		menu, err := s.menuRestaurantID(ctx, s.q, menuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		body := input.Body
		if err := validateProductBody(&body); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		catID, err := s.categoryForMenu(ctx, body.CategoryID, menuID)
		if err != nil {
			return nil, err
		}
		inStock := true
		if body.InStock != nil {
			inStock = *body.InStock
		}
		enabled := true
		if body.Enabled != nil {
			enabled = *body.Enabled
		}
		prepMinutes := 0
		if body.PrepMinutes != nil {
			prepMinutes = *body.PrepMinutes
		}
		availability, err := resolveProductAvailability(body, nil)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		product, err := s.q.CreateProduct(ctx, sqlc.CreateProductParams{
			MenuID:        menuID,
			CategoryID:    catID,
			NamePt:        body.NamePt,
			NameEn:        body.NameEn,
			DescriptionPt: body.DescriptionPt,
			DescriptionEn: body.DescriptionEn,
			PriceCents:    body.PriceCents,
			VatRateBps:    body.VatRateBps,
			Allergens:     body.Allergens,
			Dietary:       body.Dietary,
			Station:       body.Station,
			PrepMinutes:   int32(prepMinutes),
			InStock:       inStock,
			Enabled:       enabled,
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		if _, err := s.q.UpdateProductAvailability(ctx, sqlc.UpdateProductAvailabilityParams{
			ID: product.ID, AvailableFrom: availability.from, AvailableUntil: availability.until,
			AvailableDays: availability.days, AvailableStartTime: availability.start,
			AvailableEndTime: availability.end, DailySpecial: availability.daily,
		}); err != nil {
			return nil, mapDBError(err, "")
		}
		dto, err := s.productDTO(ctx, s.q, product.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body productDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateProduct",
		Method:      http.MethodPut,
		Path:        "/api/v1/products/{productId}",
		Summary:     "Edit a product",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		ProductID string `path:"productId"`
		Body      productBody
	}) (*struct{ Body productDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		productID, err := parseUUID(input.ProductID, "productId")
		if err != nil {
			return nil, err
		}
		current, err := s.q.GetProduct(ctx, productID)
		if err != nil {
			return nil, mapDBError(err, "product not found")
		}
		if current.ArchivedAt.Valid {
			return nil, errConflict("Archived products cannot be edited.")
		}
		menu, err := s.menuRestaurantID(ctx, s.q, current.MenuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		body := input.Body
		if body.CategoryID == nil {
			body.CategoryID = optionalUUIDPtr(current.CategoryID)
		}
		if err := validateProductBody(&body); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		catID, err := s.categoryForMenu(ctx, body.CategoryID, current.MenuID)
		if err != nil {
			return nil, err
		}
		inStock := current.InStock
		if body.InStock != nil {
			inStock = *body.InStock
		}
		enabled := current.Enabled
		if body.Enabled != nil {
			enabled = *body.Enabled
		}
		prepMinutes := int(current.PrepMinutes)
		if body.PrepMinutes != nil {
			prepMinutes = *body.PrepMinutes
		}
		currentFields := productFieldsFromGetRow(current)
		availability, err := resolveProductAvailability(body, &currentFields)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		if _, err := s.q.UpdateProduct(ctx, sqlc.UpdateProductParams{
			ID:            productID,
			CategoryID:    catID,
			NamePt:        body.NamePt,
			NameEn:        body.NameEn,
			DescriptionPt: body.DescriptionPt,
			DescriptionEn: body.DescriptionEn,
			PriceCents:    body.PriceCents,
			VatRateBps:    body.VatRateBps,
			Allergens:     body.Allergens,
			Dietary:       body.Dietary,
			Station:       body.Station,
			PrepMinutes:   int32(prepMinutes),
			InStock:       inStock,
			Enabled:       enabled,
		}); err != nil {
			return nil, mapDBError(err, "product not found")
		}
		if _, err := s.q.UpdateProductAvailability(ctx, sqlc.UpdateProductAvailabilityParams{
			ID: productID, AvailableFrom: availability.from, AvailableUntil: availability.until,
			AvailableDays: availability.days, AvailableStartTime: availability.start,
			AvailableEndTime: availability.end, DailySpecial: availability.daily,
		}); err != nil {
			return nil, mapDBError(err, "product not found")
		}
		dto, err := s.productDTO(ctx, s.q, productID)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body productDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "archiveProduct",
		Method:      http.MethodDelete,
		Path:        "/api/v1/products/{productId}",
		Summary:     "Delete a product",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		ProductID string `path:"productId"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		productID, err := parseUUID(input.ProductID, "productId")
		if err != nil {
			return nil, err
		}
		current, err := s.q.GetProduct(ctx, productID)
		if err != nil {
			return nil, mapDBError(err, "product not found")
		}
		menu, err := s.menuRestaurantID(ctx, s.q, current.MenuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		if err := s.q.DeleteProduct(ctx, productID); err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{}{}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setProductStock",
		Method:      http.MethodPut,
		Path:        "/api/v1/products/{productId}/stock",
		Summary:     "Mark a product In Stock or Sold Out",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		ProductID string `path:"productId"`
		Body      struct {
			InStock bool `json:"in_stock"`
		}
	}) (*struct{ Body productDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		productID, err := parseUUID(input.ProductID, "productId")
		if err != nil {
			return nil, err
		}
		current, err := s.q.GetProduct(ctx, productID)
		if err != nil {
			return nil, mapDBError(err, "product not found")
		}
		menu, err := s.menuRestaurantID(ctx, s.q, current.MenuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		if _, err := s.q.SetProductStock(ctx, sqlc.SetProductStockParams{ID: productID, InStock: input.Body.InStock}); err != nil {
			return nil, mapDBError(err, "product not found")
		}
		dto, err := s.productDTO(ctx, s.q, productID)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body productDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setProductEnabled",
		Method:      http.MethodPut,
		Path:        "/api/v1/products/{productId}/enabled",
		Summary:     "Enable or disable a product",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		ProductID string `path:"productId"`
		Body      struct {
			Enabled bool `json:"enabled"`
		}
	}) (*struct{ Body productDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		productID, err := parseUUID(input.ProductID, "productId")
		if err != nil {
			return nil, err
		}
		current, err := s.q.GetProduct(ctx, productID)
		if err != nil {
			return nil, mapDBError(err, "product not found")
		}
		menu, err := s.menuRestaurantID(ctx, s.q, current.MenuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		if _, err := s.q.SetProductEnabled(ctx, sqlc.SetProductEnabledParams{ID: productID, Enabled: input.Body.Enabled}); err != nil {
			return nil, mapDBError(err, "product not found")
		}
		dto, err := s.productDTO(ctx, s.q, productID)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body productDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "cloneProduct",
		Method:        http.MethodPost,
		Path:          "/api/v1/products/{productId}/clone",
		Summary:       "Clone a product to another menu of the same restaurant",
		Tags:          []string{"menus"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		ProductID string `path:"productId"`
		Body      struct {
			TargetMenuID string  `json:"target_menu_id"`
			CategoryID   *string `json:"category_id"`
		}
	}) (*struct{ Body productDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		productID, err := parseUUID(input.ProductID, "productId")
		if err != nil {
			return nil, err
		}
		source, err := s.q.GetProduct(ctx, productID)
		if err != nil {
			return nil, mapDBError(err, "product not found")
		}
		if source.ArchivedAt.Valid {
			return nil, errConflict("Archived products cannot be cloned.")
		}
		sourceMenu, err := s.menuRestaurantID(ctx, s.q, source.MenuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, sourceMenu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		targetMenuID, err := parseUUID(input.Body.TargetMenuID, "target_menu_id")
		if err != nil {
			return nil, err
		}
		targetMenu, err := s.menuRestaurantID(ctx, s.q, targetMenuID)
		if err != nil {
			return nil, err
		}
		if targetMenu.RestaurantID != sourceMenu.RestaurantID {
			return nil, errUnprocessable("target menu must belong to the same restaurant")
		}
		if targetMenu.ID == sourceMenu.ID {
			return nil, errUnprocessable("target menu must be a different menu")
		}
		var catID pgtype.UUID
		if input.Body.CategoryID != nil && strings.TrimSpace(*input.Body.CategoryID) != "" {
			catID, err = s.categoryForMenu(ctx, input.Body.CategoryID, targetMenu.ID)
			if err != nil {
				return nil, err
			}
		}
		var created sqlc.Product
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			var err error
			created, err = q.CreateProduct(ctx, sqlc.CreateProductParams{
				MenuID:        targetMenu.ID,
				CategoryID:    catID,
				NamePt:        source.NamePt,
				NameEn:        source.NameEn,
				DescriptionPt: source.DescriptionPt,
				DescriptionEn: source.DescriptionEn,
				PriceCents:    source.PriceCents,
				VatRateBps:    source.VatRateBps,
				Allergens:     source.Allergens,
				Dietary:       source.Dietary,
				Station:       source.Station,
				PrepMinutes:   source.PrepMinutes,
				InStock:       source.InStock,
				Enabled:       source.Enabled,
			})
			if err != nil {
				return err
			}
			if _, err := q.UpdateProductAvailability(ctx, sqlc.UpdateProductAvailabilityParams{
				ID: created.ID, AvailableFrom: source.AvailableFrom, AvailableUntil: source.AvailableUntil,
				AvailableDays: source.AvailableDays, AvailableStartTime: source.AvailableStartTime,
				AvailableEndTime: source.AvailableEndTime, DailySpecial: source.DailySpecial,
			}); err != nil {
				return err
			}
			groups, err := q.ListModifierGroupsForProduct(ctx, productID)
			if err != nil {
				return err
			}
			for i, g := range groups {
				if err := q.InsertProductModifierGroup(ctx, sqlc.InsertProductModifierGroupParams{
					ProductID: created.ID, GroupID: g.ID, SortOrder: int32(i),
					Required: g.Required, MinSelections: g.MinSelections, MaxSelections: g.MaxSelections,
				}); err != nil {
					return err
				}
			}
			photo, err := q.GetProductPhoto(ctx, productID)
			if err == nil {
				if err := q.UpsertProductPhoto(ctx, sqlc.UpsertProductPhotoParams{
					ID: created.ID, ContentType: photo.ContentType, Data: photo.Data,
					ThumbContentType: photo.ThumbContentType, ThumbData: photo.ThumbData,
					Width: photo.Width, Height: photo.Height,
				}); err != nil {
					return err
				}
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		dto, err := s.productDTOFromFields(ctx, s.q, created, false)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body productDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setProductModifierGroups",
		Method:      http.MethodPut,
		Path:        "/api/v1/products/{productId}/modifier-groups",
		Summary:     "Assign modifier groups to a product",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		ProductID string `path:"productId"`
		Body      struct {
			GroupIDs []string                 `json:"group_ids,omitempty"`
			Groups   []productGroupAssignment `json:"groups,omitempty"`
		}
	}) (*struct{ Body productDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		productID, err := parseUUID(input.ProductID, "productId")
		if err != nil {
			return nil, err
		}
		current, err := s.q.GetProduct(ctx, productID)
		if err != nil {
			return nil, mapDBError(err, "product not found")
		}
		menu, err := s.menuRestaurantID(ctx, s.q, current.MenuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		type assignment struct {
			group         sqlc.ModifierGroup
			required      bool
			minSelections int
			maxSelections int
		}
		assignments := make([]assignment, 0, len(input.Body.Groups)+len(input.Body.GroupIDs))
		seen := map[uuid.UUID]bool{}
		addAssignment := func(raw string, requiredOverride *bool, minOverride, maxOverride *int) error {
			gid, err := uuid.Parse(strings.TrimSpace(raw))
			if err != nil {
				return errUnprocessable("modifier group contains an invalid UUID")
			}
			if seen[gid] {
				return nil
			}
			group, err := s.q.GetModifierGroup(ctx, gid)
			if err != nil || group.RestaurantID != menu.RestaurantID || group.ArchivedAt.Valid {
				return errUnprocessable("modifier group not found for this restaurant")
			}
			required := group.Required
			if requiredOverride != nil {
				required = *requiredOverride
			}
			minSelections := int(group.MinSelections)
			if minOverride != nil {
				minSelections = *minOverride
			}
			maxSelections := int(group.MaxSelections)
			if maxOverride != nil {
				maxSelections = *maxOverride
			}
			if minSelections < 0 {
				return errUnprocessable("min_selections must be zero or greater")
			}
			if maxSelections < 1 {
				return errUnprocessable("max_selections must be at least 1")
			}
			if minSelections > maxSelections {
				return errUnprocessable("min_selections cannot exceed max_selections")
			}
			if required && minSelections < 1 {
				return errUnprocessable("required groups need min_selections of at least 1")
			}
			seen[gid] = true
			assignments = append(assignments, assignment{
				group: group, required: required, minSelections: minSelections, maxSelections: maxSelections,
			})
			return nil
		}
		if len(input.Body.Groups) > 0 {
			for _, g := range input.Body.Groups {
				if err := addAssignment(g.GroupID, g.Required, g.MinSelections, g.MaxSelections); err != nil {
					return nil, err
				}
			}
		} else {
			for _, raw := range input.Body.GroupIDs {
				if err := addAssignment(raw, nil, nil, nil); err != nil {
					return nil, err
				}
			}
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := q.DeleteProductModifierGroups(ctx, productID); err != nil {
				return err
			}
			for i, a := range assignments {
				if err := q.InsertProductModifierGroup(ctx, sqlc.InsertProductModifierGroupParams{
					ProductID: productID, GroupID: a.group.ID, SortOrder: int32(i),
					Required: a.required, MinSelections: int32(a.minSelections), MaxSelections: int32(a.maxSelections),
				}); err != nil {
					return err
				}
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		dto, err := s.productDTO(ctx, s.q, productID)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body productDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setMenuSchedule",
		Method:      http.MethodPut,
		Path:        "/api/v1/menus/{menuId}/schedule",
		Summary:     "Set menu availability schedule",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		MenuID string `path:"menuId"`
		Body   struct {
			Active         *bool   `json:"active,omitempty"`
			AvailableFrom  *string `json:"available_from,omitempty"`
			AvailableUntil *string `json:"available_until,omitempty"`
			AvailableDays  []int   `json:"available_days,omitempty"`
		}
	}) (*struct{ Body menuDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		menuID, err := parseUUID(input.MenuID, "menuId")
		if err != nil {
			return nil, err
		}
		menu, err := s.menuRestaurantID(ctx, s.q, menuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		active := menu.Active
		if input.Body.Active != nil {
			active = *input.Body.Active
		}
		from, until := menu.AvailableFrom, menu.AvailableUntil
		if input.Body.AvailableFrom != nil {
			from, err = parseOptionalDate(*input.Body.AvailableFrom, "available_from")
			if err != nil {
				return nil, errUnprocessable(err.Error())
			}
		}
		if input.Body.AvailableUntil != nil {
			until, err = parseOptionalDate(*input.Body.AvailableUntil, "available_until")
			if err != nil {
				return nil, errUnprocessable(err.Error())
			}
		}
		if from.Valid && until.Valid && from.Time.After(until.Time) {
			return nil, errUnprocessable("available_from must be on or before available_until")
		}
		days := menu.AvailableDays
		if input.Body.AvailableDays != nil {
			days, err = normalizeAvailableDays(input.Body.AvailableDays)
			if err != nil {
				return nil, errUnprocessable(err.Error())
			}
		}
		if days == nil {
			days = []int16{}
		}
		updated, err := s.q.SetMenuSchedule(ctx, sqlc.SetMenuScheduleParams{
			ID: menuID, Active: active, AvailableFrom: from, AvailableUntil: until, AvailableDays: days,
		})
		if err != nil {
			return nil, mapDBError(err, "menu not found")
		}
		detail, err := s.menuDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body menuDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "bulkUpdateProductPrices",
		Method:      http.MethodPut,
		Path:        "/api/v1/restaurants/{restaurantId}/product-prices",
		Summary:     "Update prices for multiple products of a restaurant",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Updates []struct {
				ProductID  string `json:"product_id"`
				PriceCents int64  `json:"price_cents"`
			} `json:"updates"`
		}
	}) (*struct{ Body []productDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, adminRole...); err != nil {
			return nil, err
		}
		if len(input.Body.Updates) == 0 {
			return nil, errUnprocessable("updates is required")
		}
		if len(input.Body.Updates) > 500 {
			return nil, errUnprocessable("at most 500 price updates are allowed")
		}
		type update struct {
			id    uuid.UUID
			price int64
		}
		updates := make([]update, 0, len(input.Body.Updates))
		seen := map[uuid.UUID]bool{}
		for i, up := range input.Body.Updates {
			id, err := parseUUID(up.ProductID, "updates["+fmt.Sprint(i)+"].product_id")
			if err != nil {
				return nil, err
			}
			if seen[id] {
				return nil, errUnprocessable("updates contains a duplicate product_id")
			}
			seen[id] = true
			if up.PriceCents < 0 {
				return nil, errUnprocessable("price_cents must be zero or greater")
			}
			product, err := s.q.GetProduct(ctx, id)
			if err != nil || product.ArchivedAt.Valid {
				return nil, errUnprocessable("updates[" + fmt.Sprint(i) + "]: product not found")
			}
			menu, err := s.menuRestaurantID(ctx, s.q, product.MenuID)
			if err != nil || menu.RestaurantID != restID {
				return nil, errUnprocessable("updates[" + fmt.Sprint(i) + "]: product does not belong to this restaurant")
			}
			updates = append(updates, update{id: id, price: up.PriceCents})
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			for _, up := range updates {
				if _, err := q.SetProductPrice(ctx, sqlc.SetProductPriceParams{ID: up.id, PriceCents: up.price}); err != nil {
					return err
				}
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		out := make([]productDTO, 0, len(updates))
		for _, up := range updates {
			dto, err := s.productDTO(ctx, s.q, up.id)
			if err != nil {
				return nil, errInternal(err)
			}
			out = append(out, dto)
		}
		return &struct{ Body []productDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "shareProduct",
		Method:        http.MethodPost,
		Path:          "/api/v1/products/{productId}/share",
		Summary:       "Share a product as a linked copy across menus and locations",
		Tags:          []string{"menus"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		ProductID string `path:"productId"`
		Body      struct {
			TargetMenuIDs []string `json:"target_menu_ids"`
			CopyPhoto     *bool    `json:"copy_photo,omitempty"`
		}
	}) (*struct{ Body []productDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		productID, err := parseUUID(input.ProductID, "productId")
		if err != nil {
			return nil, err
		}
		source, err := s.q.GetProduct(ctx, productID)
		if err != nil {
			return nil, mapDBError(err, "product not found")
		}
		if source.ArchivedAt.Valid {
			return nil, errConflict("Archived products cannot be shared.")
		}
		sourceMenu, err := s.menuRestaurantID(ctx, s.q, source.MenuID)
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, sourceMenu.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		if len(input.Body.TargetMenuIDs) == 0 {
			return nil, errUnprocessable("target_menu_ids is required")
		}
		type target struct {
			menu sqlc.Menu
			cat  pgtype.UUID
		}
		targets := make([]target, 0, len(input.Body.TargetMenuIDs))
		seen := map[uuid.UUID]bool{}
		for _, raw := range input.Body.TargetMenuIDs {
			menuID, err := parseUUID(raw, "target_menu_ids")
			if err != nil {
				return nil, err
			}
			if menuID == source.MenuID || seen[menuID] {
				return nil, errUnprocessable("target_menu_ids must list distinct menus other than the source menu")
			}
			seen[menuID] = true
			menu, err := s.menuRestaurantID(ctx, s.q, menuID)
			if err != nil {
				return nil, err
			}
			if _, err := s.authorizeRestaurant(ctx, user, menu.RestaurantID, adminRole...); err != nil {
				return nil, err
			}
			targets = append(targets, target{menu: menu})
		}
		sharedKey := uuid.New()
		if source.SharedKey.Valid {
			sharedKey = uuid.UUID(source.SharedKey.Bytes)
		}
		copyPhoto := true
		if input.Body.CopyPhoto != nil {
			copyPhoto = *input.Body.CopyPhoto
		}
		createdIDs := make([]uuid.UUID, 0, len(targets))
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := q.SetProductSharedKey(ctx, sqlc.SetProductSharedKeyParams{
				ID: productID, SharedKey: pgtype.UUID{Bytes: sharedKey, Valid: true},
			}); err != nil {
				return err
			}
			var groups []sqlc.ListModifierGroupsForProductRow
			for _, t := range targets {
				created, err := q.CreateProduct(ctx, sqlc.CreateProductParams{
					MenuID: t.menu.ID, CategoryID: t.cat, NamePt: source.NamePt, NameEn: source.NameEn,
					DescriptionPt: source.DescriptionPt, DescriptionEn: source.DescriptionEn,
					PriceCents: source.PriceCents, VatRateBps: source.VatRateBps,
					Allergens: source.Allergens, Dietary: source.Dietary, Station: source.Station,
					PrepMinutes: source.PrepMinutes, InStock: source.InStock, Enabled: source.Enabled,
				})
				if err != nil {
					return err
				}
				if _, err := q.UpdateProductAvailability(ctx, sqlc.UpdateProductAvailabilityParams{
					ID: created.ID, AvailableFrom: source.AvailableFrom, AvailableUntil: source.AvailableUntil,
					AvailableDays: source.AvailableDays, AvailableStartTime: source.AvailableStartTime,
					AvailableEndTime: source.AvailableEndTime, DailySpecial: source.DailySpecial,
				}); err != nil {
					return err
				}
				if _, err := q.SetProductSharedKey(ctx, sqlc.SetProductSharedKeyParams{
					ID: created.ID, SharedKey: pgtype.UUID{Bytes: sharedKey, Valid: true},
				}); err != nil {
					return err
				}
				if t.menu.RestaurantID == sourceMenu.RestaurantID {
					if groups == nil {
						groups, err = q.ListModifierGroupsForProduct(ctx, productID)
						if err != nil {
							return err
						}
					}
					for i, g := range groups {
						if err := q.InsertProductModifierGroup(ctx, sqlc.InsertProductModifierGroupParams{
							ProductID: created.ID, GroupID: g.ID, SortOrder: int32(i),
							Required: g.Required, MinSelections: g.MinSelections, MaxSelections: g.MaxSelections,
						}); err != nil {
							return err
						}
					}
				}
				if copyPhoto {
					photo, err := q.GetProductPhoto(ctx, productID)
					if err == nil {
						if err := q.UpsertProductPhoto(ctx, sqlc.UpsertProductPhotoParams{
							ID: created.ID, ContentType: photo.ContentType, Data: photo.Data,
							ThumbContentType: photo.ThumbContentType, ThumbData: photo.ThumbData,
							Width: photo.Width, Height: photo.Height,
						}); err != nil {
							return err
						}
					}
				}
				createdIDs = append(createdIDs, created.ID)
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		out := make([]productDTO, 0, len(createdIDs))
		for _, id := range createdIDs {
			dto, err := s.productDTO(ctx, s.q, id)
			if err != nil {
				return nil, errInternal(err)
			}
			out = append(out, dto)
		}
		return &struct{ Body []productDTO }{Body: out}, nil
	})
}

// categoryParentForMenu validates a one-level parent category for a menu category.
func (s *server) categoryParentForMenu(ctx context.Context, raw *string, menuID uuid.UUID, categoryID *uuid.UUID) (pgtype.UUID, error) {
	if raw == nil || strings.TrimSpace(*raw) == "" {
		return pgtype.UUID{}, nil
	}
	parentID, err := uuid.Parse(strings.TrimSpace(*raw))
	if err != nil {
		return pgtype.UUID{}, errUnprocessable("parent_id must be a valid UUID")
	}
	if categoryID != nil && parentID == *categoryID {
		return pgtype.UUID{}, errUnprocessable("a category cannot be its own parent")
	}
	parent, err := s.q.GetCategory(ctx, parentID)
	if err != nil || parent.MenuID != menuID || parent.ArchivedAt.Valid {
		return pgtype.UUID{}, errUnprocessable("parent category not found on this menu")
	}
	if parent.ParentID.Valid {
		return pgtype.UUID{}, errUnprocessable("subcategories cannot have their own subcategories")
	}
	if categoryID != nil {
		cats, err := s.q.ListCategoriesByMenu(ctx, menuID)
		if err != nil {
			return pgtype.UUID{}, errInternal(err)
		}
		for _, c := range cats {
			if c.ParentID.Valid && uuid.UUID(c.ParentID.Bytes) == *categoryID {
				return pgtype.UUID{}, errUnprocessable("a category with subcategories cannot become a subcategory")
			}
		}
	}
	return pgtype.UUID{Bytes: parentID, Valid: true}, nil
}

// categoryForMenu validates that the category (when set) belongs to the menu.
func (s *server) categoryForMenu(ctx context.Context, raw *string, menuID uuid.UUID) (pgtype.UUID, error) {
	if raw == nil || strings.TrimSpace(*raw) == "" {
		return pgtype.UUID{}, nil
	}
	catID, err := uuid.Parse(strings.TrimSpace(*raw))
	if err != nil {
		return pgtype.UUID{}, errUnprocessable("category_id must be a valid UUID")
	}
	cat, err := s.q.GetCategory(ctx, catID)
	if err != nil || cat.MenuID != menuID || cat.ArchivedAt.Valid {
		return pgtype.UUID{}, errUnprocessable("category not found on this menu")
	}
	return pgtype.UUID{Bytes: catID, Valid: true}, nil
}
