package api

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"sort"
	"strconv"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

type menuVersionDTO struct {
	ID        string    `json:"id"`
	MenuID    string    `json:"menu_id"`
	Version   int       `json:"version"`
	Note      string    `json:"note"`
	CreatedAt time.Time `json:"created_at"`
}

type menuSnapshot struct {
	Name           string                      `json:"name"`
	Active         bool                        `json:"active"`
	AvailableFrom  *string                     `json:"available_from"`
	AvailableUntil *string                     `json:"available_until"`
	AvailableDays  []int                       `json:"available_days"`
	Categories     []menuSnapshotCategory      `json:"categories"`
	Products       []menuSnapshotProduct       `json:"products"`
	ModifierGroups []menuSnapshotModifierGroup `json:"modifier_groups"`
}

type menuSnapshotModifierGroup struct {
	ID            string                       `json:"id"`
	NamePt        string                       `json:"name_pt"`
	NameEn        string                       `json:"name_en"`
	Required      bool                         `json:"required"`
	MinSelections int                          `json:"min_selections"`
	MaxSelections int                          `json:"max_selections"`
	SortOrder     int                          `json:"sort_order"`
	Options       []menuSnapshotModifierOption `json:"options"`
}

type menuSnapshotModifierOption struct {
	ID                   string `json:"id"`
	GroupID              string `json:"group_id"`
	NamePt               string `json:"name_pt"`
	NameEn               string `json:"name_en"`
	PriceAdjustmentCents int64  `json:"price_adjustment_cents"`
	SortOrder            int    `json:"sort_order"`
}

type menuSnapshotCategory struct {
	ID        string `json:"id"`
	NamePt    string `json:"name_pt"`
	NameEn    string `json:"name_en"`
	SortOrder int    `json:"sort_order"`
}

type menuSnapshotProduct struct {
	ID                 string             `json:"id"`
	CategoryID         *string            `json:"category_id"`
	NamePt             string             `json:"name_pt"`
	NameEn             string             `json:"name_en"`
	DescriptionPt      string             `json:"description_pt"`
	DescriptionEn      string             `json:"description_en"`
	PriceCents         int64              `json:"price_cents"`
	VatRateBps         int32              `json:"vat_rate_bps"`
	Allergens          []string           `json:"allergens"`
	Dietary            []string           `json:"dietary"`
	Station            string             `json:"station"`
	PrepMinutes        int                `json:"prep_minutes"`
	InStock            bool               `json:"in_stock"`
	Enabled            bool               `json:"enabled"`
	SortOrder          int                `json:"sort_order"`
	AvailableFrom      *string            `json:"available_from"`
	AvailableUntil     *string            `json:"available_until"`
	AvailableDays      []int              `json:"available_days"`
	AvailableStartTime string             `json:"available_start_time"`
	AvailableEndTime   string             `json:"available_end_time"`
	DailySpecial       bool               `json:"daily_special"`
	SharedKey          *string            `json:"shared_key"`
	ModifierGroupIDs   []string           `json:"modifier_group_ids"`
	Photo              *menuSnapshotPhoto `json:"photo"`
}

type menuSnapshotPhoto struct {
	ContentType      string `json:"content_type"`
	Data             []byte `json:"data"`
	ThumbContentType string `json:"thumb_content_type"`
	ThumbData        []byte `json:"thumb_data"`
	Width            int    `json:"width"`
	Height           int    `json:"height"`
}

func buildMenuSnapshot(ctx context.Context, q *sqlc.Queries, menuID uuid.UUID) (menuSnapshot, error) {
	menu, err := q.GetMenu(ctx, menuID)
	if err != nil {
		return menuSnapshot{}, err
	}
	cats, err := q.ListAllCategoriesByMenu(ctx, menuID)
	if err != nil {
		return menuSnapshot{}, err
	}
	products, err := q.ListAllProductsByMenu(ctx, menuID)
	if err != nil {
		return menuSnapshot{}, err
	}
	snap := menuSnapshot{
		Name: menu.Name, Active: menu.Active,
		AvailableFrom: formatOptionalDate(menu.AvailableFrom), AvailableUntil: formatOptionalDate(menu.AvailableUntil),
		AvailableDays:  daysToInts(menu.AvailableDays),
		Categories:     make([]menuSnapshotCategory, 0, len(cats)),
		Products:       make([]menuSnapshotProduct, 0, len(products)),
		ModifierGroups: []menuSnapshotModifierGroup{},
	}
	if snap.AvailableDays == nil {
		snap.AvailableDays = []int{}
	}
	for _, c := range cats {
		if c.ArchivedAt.Valid {
			continue
		}
		snap.Categories = append(snap.Categories, menuSnapshotCategory{
			ID: c.ID.String(), NamePt: c.NamePt, NameEn: c.NameEn, SortOrder: int(c.SortOrder),
		})
	}
	groupsByID := map[uuid.UUID]menuSnapshotModifierGroup{}
	for _, p := range products {
		if p.ArchivedAt.Valid {
			continue
		}
		groupIDs, err := q.ListProductModifierGroupIDs(ctx, p.ID)
		if err != nil {
			return menuSnapshot{}, err
		}
		sp := menuSnapshotProduct{
			ID: p.ID.String(), CategoryID: optionalUUIDPtr(p.CategoryID),
			NamePt: p.NamePt, NameEn: p.NameEn, DescriptionPt: p.DescriptionPt, DescriptionEn: p.DescriptionEn,
			PriceCents: p.PriceCents, VatRateBps: p.VatRateBps, Allergens: p.Allergens, Dietary: p.Dietary,
			Station: p.Station, PrepMinutes: int(p.PrepMinutes), InStock: p.InStock, Enabled: p.Enabled,
			SortOrder: int(p.SortOrder), AvailableFrom: formatOptionalDate(p.AvailableFrom),
			AvailableUntil: formatOptionalDate(p.AvailableUntil), AvailableDays: daysToInts(p.AvailableDays),
			AvailableStartTime: formatOptionalTimeOfDay(p.AvailableStartTime),
			AvailableEndTime:   formatOptionalTimeOfDay(p.AvailableEndTime),
			DailySpecial:       p.DailySpecial, SharedKey: sharedKeyString(p.SharedKey),
			ModifierGroupIDs: make([]string, 0, len(groupIDs)),
		}
		if sp.Allergens == nil {
			sp.Allergens = []string{}
		}
		if sp.Dietary == nil {
			sp.Dietary = []string{}
		}
		if sp.AvailableDays == nil {
			sp.AvailableDays = []int{}
		}
		for _, gid := range groupIDs {
			group, ok := groupsByID[gid]
			if !ok {
				liveGroup, err := q.GetModifierGroup(ctx, gid)
				if err != nil {
					if errors.Is(err, pgx.ErrNoRows) {
						continue
					}
					return menuSnapshot{}, err
				}
				if liveGroup.ArchivedAt.Valid || liveGroup.RestaurantID != menu.RestaurantID {
					continue
				}
				options, err := q.ListModifierOptionsByGroup(ctx, gid)
				if err != nil {
					return menuSnapshot{}, err
				}
				group = menuSnapshotModifierGroup{
					ID: liveGroup.ID.String(), NamePt: liveGroup.NamePt, NameEn: liveGroup.NameEn,
					Required: liveGroup.Required, MinSelections: int(liveGroup.MinSelections),
					MaxSelections: int(liveGroup.MaxSelections), SortOrder: int(liveGroup.SortOrder),
					Options: make([]menuSnapshotModifierOption, 0, len(options)),
				}
				for _, o := range options {
					if o.ArchivedAt.Valid {
						continue
					}
					group.Options = append(group.Options, menuSnapshotModifierOption{
						ID: o.ID.String(), GroupID: o.GroupID.String(), NamePt: o.NamePt, NameEn: o.NameEn,
						PriceAdjustmentCents: o.PriceAdjustmentCents, SortOrder: int(o.SortOrder),
					})
				}
				groupsByID[gid] = group
			}
			sp.ModifierGroupIDs = append(sp.ModifierGroupIDs, gid.String())
		}
		if p.HasPhoto {
			photo, err := q.GetProductPhoto(ctx, p.ID)
			if err == nil {
				tc := photo.ThumbContentType
				if tc == "" {
					tc = photo.ContentType
				}
				td := photo.ThumbData
				if len(td) == 0 {
					td = photo.Data
				}
				sp.Photo = &menuSnapshotPhoto{
					ContentType: photo.ContentType, Data: photo.Data,
					ThumbContentType: tc, ThumbData: td, Width: int(photo.Width), Height: int(photo.Height),
				}
			}
		}
		snap.Products = append(snap.Products, sp)
	}
	for _, g := range groupsByID {
		snap.ModifierGroups = append(snap.ModifierGroups, g)
	}
	sort.SliceStable(snap.ModifierGroups, func(i, j int) bool {
		a, b := snap.ModifierGroups[i], snap.ModifierGroups[j]
		if a.SortOrder != b.SortOrder {
			return a.SortOrder < b.SortOrder
		}
		if a.NamePt != b.NamePt {
			return a.NamePt < b.NamePt
		}
		return a.ID < b.ID
	})
	return snap, nil
}

func publishMenu(ctx context.Context, q *sqlc.Queries, menuID uuid.UUID, userID uuid.UUID, note string) (sqlc.Menu, error) {
	menu, err := q.GetMenu(ctx, menuID)
	if err != nil {
		return sqlc.Menu{}, err
	}
	snap, err := buildMenuSnapshot(ctx, q, menuID)
	if err != nil {
		return sqlc.Menu{}, err
	}
	payload, err := json.Marshal(snap)
	if err != nil {
		return sqlc.Menu{}, err
	}
	createdBy := pgtype.UUID{}
	if userID != uuid.Nil {
		createdBy = pgtype.UUID{Bytes: userID, Valid: true}
	}
	nextVersion := menu.PublishedVersion + 1
	updated, err := q.SetMenuStatus(ctx, sqlc.SetMenuStatusParams{
		ID: menuID, Status: "published", PublishedVersion: nextVersion,
	})
	if err != nil {
		return sqlc.Menu{}, err
	}
	if _, err := q.InsertMenuVersion(ctx, sqlc.InsertMenuVersionParams{
		MenuID: menuID, Version: nextVersion, Note: trimmed(note), Snapshot: payload,
		CreatedBy: createdBy,
	}); err != nil {
		return sqlc.Menu{}, err
	}
	return updated, nil
}

// PublishMenu creates a new immutable published snapshot for the given menu.
func PublishMenu(ctx context.Context, q *sqlc.Queries, menuID, userID uuid.UUID, note string) (sqlc.Menu, error) {
	return publishMenu(ctx, q, menuID, userID, note)
}

func (s *server) restoreMenuVersion(ctx context.Context, q *sqlc.Queries, menuID uuid.UUID, version int32, userID uuid.UUID, note string) (sqlc.Menu, error) {
	row, err := q.GetMenuVersion(ctx, sqlc.GetMenuVersionParams{MenuID: menuID, Version: version})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return sqlc.Menu{}, errNotFound("menu version not found")
		}
		return sqlc.Menu{}, err
	}
	var snap menuSnapshot
	if err := json.Unmarshal(row.Snapshot, &snap); err != nil {
		return sqlc.Menu{}, errInternal(err)
	}
	menu, err := q.GetMenu(ctx, menuID)
	if err != nil {
		return sqlc.Menu{}, err
	}
	if trimmed(snap.Name) != "" && snap.Name != menu.Name {
		if _, err := q.UpdateMenu(ctx, sqlc.UpdateMenuParams{ID: menuID, Name: snap.Name}); err != nil {
			return sqlc.Menu{}, err
		}
	}
	from, err := parseOptionalDate(valueOrEmpty(snap.AvailableFrom), "available_from")
	if err != nil {
		return sqlc.Menu{}, err
	}
	until, err := parseOptionalDate(valueOrEmpty(snap.AvailableUntil), "available_until")
	if err != nil {
		return sqlc.Menu{}, err
	}
	days, err := normalizeAvailableDays(snap.AvailableDays)
	if err != nil {
		return sqlc.Menu{}, err
	}
	if days == nil {
		days = []int16{}
	}
	if _, err := q.SetMenuSchedule(ctx, sqlc.SetMenuScheduleParams{
		ID: menuID, Active: snap.Active, AvailableFrom: from, AvailableUntil: until, AvailableDays: days,
	}); err != nil {
		return sqlc.Menu{}, err
	}

	keepCats := map[uuid.UUID]bool{}
	for _, c := range snap.Categories {
		id, err := uuid.Parse(c.ID)
		if err != nil {
			return sqlc.Menu{}, errUnprocessable("menu version contains an invalid category id")
		}
		keepCats[id] = true
		if _, err := q.UpsertMenuCategorySnapshot(ctx, sqlc.UpsertMenuCategorySnapshotParams{
			ID: id, MenuID: menuID, NamePt: c.NamePt, NameEn: c.NameEn, SortOrder: int32(c.SortOrder),
		}); err != nil {
			return sqlc.Menu{}, err
		}
	}
	currentCats, err := q.ListAllCategoriesByMenu(ctx, menuID)
	if err != nil {
		return sqlc.Menu{}, err
	}
	for _, c := range currentCats {
		if !c.ArchivedAt.Valid && !keepCats[c.ID] {
			if _, err := q.ArchiveCategory(ctx, c.ID); err != nil && !errors.Is(err, pgx.ErrNoRows) {
				return sqlc.Menu{}, err
			}
		}
	}

	snapshotGroups := map[uuid.UUID]bool{}
	if snap.ModifierGroups != nil {
		for _, g := range snap.ModifierGroups {
			gid, err := uuid.Parse(g.ID)
			if err != nil {
				return sqlc.Menu{}, errUnprocessable("menu version contains an invalid modifier group id")
			}
			snapshotGroups[gid] = true
			if _, err := q.UpsertModifierGroupSnapshot(ctx, sqlc.UpsertModifierGroupSnapshotParams{
				ID: gid, RestaurantID: menu.RestaurantID, NamePt: g.NamePt, NameEn: g.NameEn,
				Required: g.Required, MinSelections: int32(g.MinSelections),
				MaxSelections: int32(g.MaxSelections), SortOrder: int32(g.SortOrder),
			}); err != nil {
				return sqlc.Menu{}, err
			}
			if err := q.DeleteModifierOptionsForGroup(ctx, gid); err != nil {
				return sqlc.Menu{}, err
			}
			for _, o := range g.Options {
				optID, err := uuid.Parse(o.ID)
				if err != nil {
					return sqlc.Menu{}, errUnprocessable("menu version contains an invalid modifier option id")
				}
				if strings.TrimSpace(o.GroupID) != "" {
					optionGroupID, err := uuid.Parse(o.GroupID)
					if err != nil || optionGroupID != gid {
						return sqlc.Menu{}, errUnprocessable("menu version contains a modifier option with an invalid group")
					}
				}
				if _, err := q.UpsertModifierOptionSnapshot(ctx, sqlc.UpsertModifierOptionSnapshotParams{
					ID: optID, GroupID: gid, NamePt: o.NamePt, NameEn: o.NameEn,
					PriceAdjustmentCents: o.PriceAdjustmentCents, SortOrder: int32(o.SortOrder),
				}); err != nil {
					return sqlc.Menu{}, err
				}
			}
		}
	}

	keepProducts := map[uuid.UUID]bool{}
	for _, p := range snap.Products {
		id, err := uuid.Parse(p.ID)
		if err != nil {
			return sqlc.Menu{}, errUnprocessable("menu version contains an invalid product id")
		}
		keepProducts[id] = true
		catID := pgtype.UUID{}
		if p.CategoryID != nil {
			if parsed, err := uuid.Parse(*p.CategoryID); err == nil {
				catID = pgtype.UUID{Bytes: parsed, Valid: true}
			}
		}
		pFrom, err := parseOptionalDate(valueOrEmpty(p.AvailableFrom), "available_from")
		if err != nil {
			return sqlc.Menu{}, err
		}
		pUntil, err := parseOptionalDate(valueOrEmpty(p.AvailableUntil), "available_until")
		if err != nil {
			return sqlc.Menu{}, err
		}
		pDays, err := normalizeAvailableDays(p.AvailableDays)
		if err != nil {
			return sqlc.Menu{}, err
		}
		if pDays == nil {
			pDays = []int16{}
		}
		pStart, err := parseOptionalTimeOfDay(p.AvailableStartTime, "available_start_time")
		if err != nil {
			return sqlc.Menu{}, err
		}
		pEnd, err := parseOptionalTimeOfDay(p.AvailableEndTime, "available_end_time")
		if err != nil {
			return sqlc.Menu{}, err
		}
		shared := pgtype.UUID{}
		if p.SharedKey != nil {
			if parsed, err := uuid.Parse(*p.SharedKey); err == nil {
				shared = pgtype.UUID{Bytes: parsed, Valid: true}
			}
		}
		if _, err := q.UpsertMenuProductSnapshot(ctx, sqlc.UpsertMenuProductSnapshotParams{
			ID: id, MenuID: menuID, CategoryID: catID, NamePt: p.NamePt, NameEn: p.NameEn,
			DescriptionPt: p.DescriptionPt, DescriptionEn: p.DescriptionEn, PriceCents: p.PriceCents,
			VatRateBps: p.VatRateBps, Allergens: p.Allergens, Dietary: p.Dietary, Station: p.Station,
			InStock: p.InStock, Enabled: p.Enabled, SortOrder: int32(p.SortOrder), PrepMinutes: int32(p.PrepMinutes),
			AvailableFrom: pFrom, AvailableUntil: pUntil, AvailableDays: pDays,
			AvailableStartTime: pStart, AvailableEndTime: pEnd, DailySpecial: p.DailySpecial, SharedKey: shared,
		}); err != nil {
			return sqlc.Menu{}, err
		}
		if err := q.DeleteProductModifierGroups(ctx, id); err != nil {
			return sqlc.Menu{}, err
		}
		for i, raw := range p.ModifierGroupIDs {
			gid, err := uuid.Parse(raw)
			if err != nil {
				continue
			}
			if snap.ModifierGroups != nil {
				if !snapshotGroups[gid] {
					continue
				}
			} else {
				group, err := q.GetModifierGroup(ctx, gid)
				if err != nil || group.ArchivedAt.Valid || group.RestaurantID != menu.RestaurantID {
					continue
				}
			}
			if err := q.InsertProductModifierGroup(ctx, sqlc.InsertProductModifierGroupParams{
				ProductID: id, GroupID: gid, SortOrder: int32(i),
			}); err != nil {
				return sqlc.Menu{}, err
			}
		}
		if p.Photo != nil {
			thumbType := p.Photo.ThumbContentType
			if thumbType == "" {
				thumbType = p.Photo.ContentType
			}
			thumbData := p.Photo.ThumbData
			if len(thumbData) == 0 {
				thumbData = p.Photo.Data
			}
			if err := q.UpsertProductPhoto(ctx, sqlc.UpsertProductPhotoParams{
				ID: id, ContentType: p.Photo.ContentType, Data: p.Photo.Data,
				ThumbContentType: thumbType, ThumbData: thumbData,
				Width: int32(p.Photo.Width), Height: int32(p.Photo.Height),
			}); err != nil {
				return sqlc.Menu{}, err
			}
		} else if err := q.DeleteProductPhoto(ctx, id); err != nil {
			return sqlc.Menu{}, err
		}
	}
	currentProducts, err := q.ListAllProductsByMenu(ctx, menuID)
	if err != nil {
		return sqlc.Menu{}, err
	}
	for _, p := range currentProducts {
		if !p.ArchivedAt.Valid && !keepProducts[p.ID] {
			if _, err := q.ArchiveProduct(ctx, p.ID); err != nil && !errors.Is(err, pgx.ErrNoRows) {
				return sqlc.Menu{}, err
			}
		}
	}

	restoreNote := "Restored from version " + formatVersion(version)
	if trimmed(note) != "" {
		restoreNote += ": " + trimmed(note)
	}
	return publishMenu(ctx, q, menuID, userID, restoreNote)
}

func valueOrEmpty(v *string) string {
	if v == nil {
		return ""
	}
	return *v
}

func formatVersion(v int32) string {
	return strconv.Itoa(int(v))
}

func (s *server) registerMenuVersions(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "setMenuStatus",
		Method:      http.MethodPut,
		Path:        "/api/v1/menus/{menuId}/status",
		Summary:     "Move a menu between draft, published and archived",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		MenuID string `path:"menuId"`
		Body   struct {
			Status string `json:"status"`
			Note   string `json:"note,omitempty"`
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
		status := strings.ToLower(trimmed(input.Body.Status))
		if status != "draft" && status != "published" && status != "archived" {
			return nil, errUnprocessable("status must be 'draft', 'published' or 'archived'")
		}
		if len([]rune(input.Body.Note)) > 300 {
			return nil, errUnprocessable("note must be 300 characters or fewer")
		}
		var updated sqlc.Menu
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			var txErr error
			if status == "published" {
				updated, txErr = publishMenu(ctx, q, menuID, user.UserID, input.Body.Note)
			} else {
				current, err := q.GetMenu(ctx, menuID)
				if err != nil {
					return err
				}
				updated, txErr = q.SetMenuStatus(ctx, sqlc.SetMenuStatusParams{
					ID: menuID, Status: status, PublishedVersion: current.PublishedVersion,
				})
			}
			return txErr
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		detail, err := s.menuDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body menuDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listMenuVersions",
		Method:      http.MethodGet,
		Path:        "/api/v1/menus/{menuId}/versions",
		Summary:     "List published versions of a menu",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		MenuID string `path:"menuId"`
	}) (*struct{ Body []menuVersionDTO }, error) {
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
		rows, err := s.q.ListMenuVersions(ctx, menuID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]menuVersionDTO, 0, len(rows))
		for _, row := range rows {
			out = append(out, menuVersionDTO{
				ID: row.ID.String(), MenuID: row.MenuID.String(), Version: int(row.Version),
				Note: row.Note, CreatedAt: row.CreatedAt,
			})
		}
		return &struct{ Body []menuVersionDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "restoreMenuVersion",
		Method:      http.MethodPost,
		Path:        "/api/v1/menus/{menuId}/versions/{version}/restore",
		Summary:     "Restore a published menu version and publish it as a new version",
		Tags:        []string{"menus"},
	}, func(ctx context.Context, input *struct {
		MenuID  string `path:"menuId"`
		Version int    `path:"version"`
		Body    struct {
			Note string `json:"note,omitempty"`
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
		if input.Version <= 0 {
			return nil, errUnprocessable("version must be positive")
		}
		var updated sqlc.Menu
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			var err error
			updated, err = s.restoreMenuVersion(ctx, q, menuID, int32(input.Version), user.UserID, input.Body.Note)
			return err
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		detail, err := s.menuDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body menuDetailDTO }{Body: detail}, nil
	})
}
