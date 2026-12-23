package api

import (
	"context"
	"encoding/json"
	"errors"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

func errInvalidSnapshot(field string) error {
	return errInternal(errors.New("invalid published menu snapshot: " + field))
}

func loadPublishedMenuSnapshot(ctx context.Context, q *sqlc.Queries, menu sqlc.Menu) (*menuSnapshot, error) {
	if menu.PublishedVersion <= 0 {
		return nil, nil
	}
	row, err := q.GetMenuVersion(ctx, sqlc.GetMenuVersionParams{MenuID: menu.ID, Version: menu.PublishedVersion})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}
	var snap menuSnapshot
	if err := json.Unmarshal(row.Snapshot, &snap); err != nil {
		return nil, err
	}
	return &snap, nil
}

func snapshotMenuRow(live sqlc.Menu, snap menuSnapshot) (sqlc.Menu, error) {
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
	out := live
	if trimmed(snap.Name) != "" {
		out.Name = snap.Name
	}
	out.Active = snap.Active
	out.AvailableFrom = from
	out.AvailableUntil = until
	out.AvailableDays = days
	return out, nil
}

func (sp menuSnapshotProduct) productRow(menuID uuid.UUID) (sqlc.Product, error) {
	id, err := uuid.Parse(sp.ID)
	if err != nil {
		return sqlc.Product{}, errInvalidSnapshot("product id")
	}
	catID := pgtype.UUID{}
	if sp.CategoryID != nil && *sp.CategoryID != "" {
		parsed, err := uuid.Parse(*sp.CategoryID)
		if err != nil {
			return sqlc.Product{}, errInvalidSnapshot("product category id")
		}
		catID = pgtype.UUID{Bytes: parsed, Valid: true}
	}
	from, err := parseOptionalDate(valueOrEmpty(sp.AvailableFrom), "available_from")
	if err != nil {
		return sqlc.Product{}, errInvalidSnapshot("product available_from")
	}
	until, err := parseOptionalDate(valueOrEmpty(sp.AvailableUntil), "available_until")
	if err != nil {
		return sqlc.Product{}, errInvalidSnapshot("product available_until")
	}
	days, err := normalizeAvailableDays(sp.AvailableDays)
	if err != nil {
		return sqlc.Product{}, errInvalidSnapshot("product available_days")
	}
	if days == nil {
		days = []int16{}
	}
	start, err := parseOptionalTimeOfDay(sp.AvailableStartTime, "available_start_time")
	if err != nil {
		return sqlc.Product{}, errInvalidSnapshot("product available_start_time")
	}
	end, err := parseOptionalTimeOfDay(sp.AvailableEndTime, "available_end_time")
	if err != nil {
		return sqlc.Product{}, errInvalidSnapshot("product available_end_time")
	}
	shared := pgtype.UUID{}
	if sp.SharedKey != nil && *sp.SharedKey != "" {
		parsed, err := uuid.Parse(*sp.SharedKey)
		if err != nil {
			return sqlc.Product{}, errInvalidSnapshot("product shared_key")
		}
		shared = pgtype.UUID{Bytes: parsed, Valid: true}
	}
	allergens := sp.Allergens
	if allergens == nil {
		allergens = []string{}
	}
	dietary := sp.Dietary
	if dietary == nil {
		dietary = []string{}
	}
	return sqlc.Product{
		ID: id, MenuID: menuID, CategoryID: catID,
		NamePt: sp.NamePt, NameEn: sp.NameEn, DescriptionPt: sp.DescriptionPt, DescriptionEn: sp.DescriptionEn,
		PriceCents: sp.PriceCents, VatRateBps: sp.VatRateBps, Allergens: allergens, Dietary: dietary,
		Station: sp.Station, InStock: sp.InStock, Enabled: sp.Enabled, SortOrder: int32(sp.SortOrder),
		AvailableFrom: from, AvailableUntil: until, AvailableDays: days,
		AvailableStartTime: start, AvailableEndTime: end,
		DailySpecial: sp.DailySpecial, SharedKey: shared, PrepMinutes: int32(sp.PrepMinutes),
	}, nil
}

func snapshotModifierGroupsByID(snap menuSnapshot) (map[uuid.UUID]menuSnapshotModifierGroup, error) {
	out := make(map[uuid.UUID]menuSnapshotModifierGroup, len(snap.ModifierGroups))
	for _, g := range snap.ModifierGroups {
		id, err := uuid.Parse(g.ID)
		if err != nil {
			return nil, errInvalidSnapshot("modifier group id")
		}
		out[id] = g
	}
	return out, nil
}

func snapshotPhotoForProduct(snap *menuSnapshot, productID uuid.UUID) *menuSnapshotPhoto {
	if snap == nil {
		return nil
	}
	for i := range snap.Products {
		if snap.Products[i].ID != productID.String() {
			continue
		}
		return snap.Products[i].Photo
	}
	return nil
}
