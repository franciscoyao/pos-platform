package api

import (
	"context"
	"errors"
	"net/http"

	"github.com/danielgtaylor/huma/v2"
	"github.com/jackc/pgx/v5"

	"pos-platform/backend/internal/database/sqlc"
)

type modifierOptionDTO struct {
	ID                   string `json:"id"`
	GroupID              string `json:"group_id"`
	NamePt               string `json:"name_pt"`
	NameEn               string `json:"name_en"`
	PriceAdjustmentCents int64  `json:"price_adjustment_cents"`
	SortOrder            int    `json:"sort_order"`
}

type modifierGroupDTO struct {
	ID            string              `json:"id"`
	RestaurantID  string              `json:"restaurant_id"`
	NamePt        string              `json:"name_pt"`
	NameEn        string              `json:"name_en"`
	Required      bool                `json:"required"`
	MinSelections int                 `json:"min_selections"`
	MaxSelections int                 `json:"max_selections"`
	SortOrder     int                 `json:"sort_order"`
	Options       []modifierOptionDTO `json:"options"`
}

type modifierGroupBody struct {
	NamePt        string `json:"name_pt"`
	NameEn        string `json:"name_en"`
	Required      bool   `json:"required"`
	MinSelections int    `json:"min_selections"`
	MaxSelections int    `json:"max_selections"`
	Options       []struct {
		NamePt               string `json:"name_pt"`
		NameEn               string `json:"name_en"`
		PriceAdjustmentCents int64  `json:"price_adjustment_cents"`
	} `json:"options"`
}

func normalizedModifierBody(body *modifierGroupBody) error {
	body.NamePt = trimmed(body.NamePt)
	body.NameEn = trimmed(body.NameEn)
	if body.NamePt == "" {
		return errors.New("name_pt is required")
	}
	if body.MinSelections < 0 {
		return errors.New("min_selections must be zero or greater")
	}
	if body.MaxSelections < 1 {
		return errors.New("max_selections must be at least 1")
	}
	if body.MinSelections > body.MaxSelections {
		return errors.New("min_selections cannot exceed max_selections")
	}
	if body.Required && body.MinSelections < 1 {
		return errors.New("required groups need min_selections of at least 1")
	}
	if len(body.Options) == 0 {
		return errors.New("at least one option is required")
	}
	for i := range body.Options {
		opt := &body.Options[i]
		opt.NamePt = trimmed(opt.NamePt)
		opt.NameEn = trimmed(opt.NameEn)
		if opt.NamePt == "" {
			return errors.New("every option needs a name_pt")
		}
		if opt.PriceAdjustmentCents < -100000 || opt.PriceAdjustmentCents > 100000 {
			return errors.New("price adjustments must be between -1000.00 and 1000.00")
		}
	}
	return nil
}

func (s *server) modifierGroupDTO(ctx context.Context, q *sqlc.Queries, group sqlc.ModifierGroup) (modifierGroupDTO, error) {
	options, err := q.ListModifierOptionsByGroup(ctx, group.ID)
	if err != nil {
		return modifierGroupDTO{}, err
	}
	out := modifierGroupDTO{
		ID:            group.ID.String(),
		RestaurantID:  group.RestaurantID.String(),
		NamePt:        group.NamePt,
		NameEn:        group.NameEn,
		Required:      group.Required,
		MinSelections: int(group.MinSelections),
		MaxSelections: int(group.MaxSelections),
		SortOrder:     int(group.SortOrder),
		Options:       make([]modifierOptionDTO, 0, len(options)),
	}
	for _, o := range options {
		out.Options = append(out.Options, modifierOptionDTO{
			ID:                   o.ID.String(),
			GroupID:              o.GroupID.String(),
			NamePt:               o.NamePt,
			NameEn:               o.NameEn,
			PriceAdjustmentCents: o.PriceAdjustmentCents,
			SortOrder:            int(o.SortOrder),
		})
	}
	return out, nil
}

func (s *server) registerModifiers(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listModifierGroups",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/modifier-groups",
		Summary:     "List modifier groups and options of a restaurant",
		Tags:        []string{"modifiers"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []modifierGroupDTO }, error) {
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
		groups, err := s.q.ListModifierGroupsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]modifierGroupDTO, 0, len(groups))
		for _, g := range groups {
			dto, err := s.modifierGroupDTO(ctx, s.q, g)
			if err != nil {
				return nil, errInternal(err)
			}
			out = append(out, dto)
		}
		return &struct{ Body []modifierGroupDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createModifierGroup",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/modifier-groups",
		Summary:       "Create a modifier group with its options",
		Tags:          []string{"modifiers"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         modifierGroupBody
	}) (*struct{ Body modifierGroupDTO }, error) {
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
		body := input.Body
		if err := normalizedModifierBody(&body); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		var created sqlc.ModifierGroup
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			var err error
			created, err = q.CreateModifierGroup(ctx, sqlc.CreateModifierGroupParams{
				RestaurantID:  restID,
				NamePt:        body.NamePt,
				NameEn:        body.NameEn,
				Required:      body.Required,
				MinSelections: int32(body.MinSelections),
				MaxSelections: int32(body.MaxSelections),
			})
			if err != nil {
				return err
			}
			for _, opt := range body.Options {
				if _, err := q.CreateModifierOption(ctx, sqlc.CreateModifierOptionParams{
					GroupID:              created.ID,
					NamePt:               opt.NamePt,
					NameEn:               opt.NameEn,
					PriceAdjustmentCents: opt.PriceAdjustmentCents,
				}); err != nil {
					return err
				}
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		dto, err := s.modifierGroupDTO(ctx, s.q, created)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body modifierGroupDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateModifierGroup",
		Method:      http.MethodPut,
		Path:        "/api/v1/modifier-groups/{groupId}",
		Summary:     "Edit a modifier group and replace its options",
		Tags:        []string{"modifiers"},
	}, func(ctx context.Context, input *struct {
		GroupID string `path:"groupId"`
		Body    modifierGroupBody
	}) (*struct{ Body modifierGroupDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		groupID, err := parseUUID(input.GroupID, "groupId")
		if err != nil {
			return nil, err
		}
		group, err := s.q.GetModifierGroup(ctx, groupID)
		if err != nil {
			return nil, mapDBError(err, "modifier group not found")
		}
		if group.ArchivedAt.Valid {
			return nil, errConflict("Archived modifier groups cannot be edited.")
		}
		if _, err := s.authorizeRestaurant(ctx, user, group.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		body := input.Body
		if err := normalizedModifierBody(&body); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		var updated sqlc.ModifierGroup
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			var err error
			updated, err = q.UpdateModifierGroup(ctx, sqlc.UpdateModifierGroupParams{
				ID:            groupID,
				NamePt:        body.NamePt,
				NameEn:        body.NameEn,
				Required:      body.Required,
				MinSelections: int32(body.MinSelections),
				MaxSelections: int32(body.MaxSelections),
			})
			if err != nil {
				return err
			}
			if err := q.DeleteModifierOptionsForGroup(ctx, groupID); err != nil {
				return err
			}
			for _, opt := range body.Options {
				if _, err := q.CreateModifierOption(ctx, sqlc.CreateModifierOptionParams{
					GroupID:              groupID,
					NamePt:               opt.NamePt,
					NameEn:               opt.NameEn,
					PriceAdjustmentCents: opt.PriceAdjustmentCents,
				}); err != nil {
					return err
				}
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		dto, err := s.modifierGroupDTO(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body modifierGroupDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "archiveModifierGroup",
		Method:      http.MethodDelete,
		Path:        "/api/v1/modifier-groups/{groupId}",
		Summary:     "Archive a modifier group",
		Tags:        []string{"modifiers"},
	}, func(ctx context.Context, input *struct {
		GroupID string `path:"groupId"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		groupID, err := parseUUID(input.GroupID, "groupId")
		if err != nil {
			return nil, err
		}
		group, err := s.q.GetModifierGroup(ctx, groupID)
		if err != nil {
			return nil, mapDBError(err, "modifier group not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, group.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		if _, err := s.q.ArchiveModifierGroup(ctx, groupID); err != nil && !errors.Is(err, pgx.ErrNoRows) {
			return nil, mapDBError(err, "")
		}
		return &struct{}{}, nil
	})
}
