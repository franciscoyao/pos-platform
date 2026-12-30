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

type recipeItemInput struct {
	IngredientID string `json:"ingredient_id"`
	Quantity     string `json:"quantity"`
	Unit         string `json:"unit,omitempty"`
	PrepLossBps  int32  `json:"prep_loss_bps,omitempty"`
}

type recipeItemDTO struct {
	ID             string `json:"id"`
	IngredientID   string `json:"ingredient_id"`
	IngredientName string `json:"ingredient_name"`
	BaseUnit       string `json:"base_unit"`
	Quantity       string `json:"quantity"`
	Unit           string `json:"unit"`
	PrepLossBps    int32  `json:"prep_loss_bps"`
}

type recipeVersionDTO struct {
	ID            string          `json:"id"`
	RecipeID      string          `json:"recipe_id"`
	VersionNumber int32           `json:"version_number"`
	YieldPortions string          `json:"yield_portions"`
	EffectiveFrom time.Time       `json:"effective_from"`
	EffectiveTo   *time.Time      `json:"effective_to"`
	Notes         string          `json:"notes"`
	CreatedAt     time.Time       `json:"created_at"`
	Items         []recipeItemDTO `json:"items"`
}

type recipeDTO struct {
	ID            string             `json:"id"`
	RestaurantID  string             `json:"restaurant_id"`
	ProductID     string             `json:"product_id"`
	ProductNamePt string             `json:"product_name_pt"`
	ProductNameEn string             `json:"product_name_en"`
	Name          string             `json:"name"`
	Notes         string             `json:"notes"`
	Active        bool               `json:"active"`
	CreatedAt     time.Time          `json:"created_at"`
	UpdatedAt     time.Time          `json:"updated_at"`
	Versions      []recipeVersionDTO `json:"versions"`
}

type recipeConsumptionDTO struct {
	LocalDate       string  `json:"local_date"`
	ProductID       *string `json:"product_id"`
	RecipeID        string  `json:"recipe_id"`
	RecipeVersionID string  `json:"recipe_version_id"`
	VersionNumber   int32   `json:"version_number"`
	IngredientID    string  `json:"ingredient_id"`
	IngredientName  string  `json:"ingredient_name"`
	BaseUnit        string  `json:"base_unit"`
	TheoreticalQty  string  `json:"theoretical_qty"`
}

func (s *server) loadRecipeVersionsDTO(ctx context.Context, q *sqlc.Queries, recipeID uuid.UUID) ([]recipeVersionDTO, error) {
	versions, err := q.ListRecipeVersions(ctx, recipeID)
	if err != nil {
		return nil, err
	}
	out := make([]recipeVersionDTO, 0, len(versions))
	for _, v := range versions {
		items, err := q.ListRecipeItemsByVersion(ctx, v.ID)
		if err != nil {
			return nil, err
		}
		itemDTOs := make([]recipeItemDTO, 0, len(items))
		for _, it := range items {
			itemDTOs = append(itemDTOs, recipeItemDTO{
				ID: it.ID.String(), IngredientID: it.IngredientID.String(),
				IngredientName: it.IngredientName, BaseUnit: it.BaseUnit,
				Quantity: formatNumeric(it.Quantity), Unit: it.Unit, PrepLossBps: it.PrepLossBps,
			})
		}
		out = append(out, recipeVersionDTO{
			ID: v.ID.String(), RecipeID: v.RecipeID.String(), VersionNumber: v.VersionNumber,
			YieldPortions: formatNumeric(v.YieldPortions), EffectiveFrom: v.EffectiveFrom.UTC(),
			EffectiveTo: optionalTime(v.EffectiveTo), Notes: v.Notes, CreatedAt: v.CreatedAt.UTC(),
			Items: itemDTOs,
		})
	}
	return out, nil
}

func (s *server) insertRecipeVersionTx(
	ctx context.Context,
	q *sqlc.Queries,
	restID, recipeID, userID uuid.UUID,
	yieldRaw string,
	effectiveFrom time.Time,
	notes string,
	items []recipeItemInput,
) (recipeVersionDTO, error) {
	if len(items) == 0 {
		return recipeVersionDTO{}, errUnprocessable("at least one recipe item is required")
	}
	yieldPortions, err := parseOptionalNumeric(yieldRaw, "1", "yield_portions")
	if err != nil {
		return recipeVersionDTO{}, err
	}
	if numericSign(yieldPortions) <= 0 {
		return recipeVersionDTO{}, errUnprocessable("yield_portions must be positive")
	}
	nextVersion := int32(1)
	if prev, err := q.GetLatestRecipeVersion(ctx, recipeID); err == nil {
		if !effectiveFrom.After(prev.EffectiveFrom) {
			return recipeVersionDTO{}, errUnprocessable("effective_from must be after the previous recipe version's effective_from")
		}
		if err := q.CloseOpenRecipeVersion(ctx, sqlc.CloseOpenRecipeVersionParams{
			ID: prev.ID, EffectiveTo: pgtype.Timestamptz{Time: effectiveFrom.UTC(), Valid: true},
		}); err != nil {
			return recipeVersionDTO{}, err
		}
		nextVersion = prev.VersionNumber + 1
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return recipeVersionDTO{}, err
	}

	ver, err := q.CreateRecipeVersion(ctx, sqlc.CreateRecipeVersionParams{
		RecipeID: recipeID, VersionNumber: nextVersion, YieldPortions: yieldPortions,
		EffectiveFrom: effectiveFrom.UTC(), Notes: trimmed(notes),
		CreatedBy: pgtype.UUID{Bytes: userID, Valid: userID != uuid.Nil},
	})
	if err != nil {
		return recipeVersionDTO{}, err
	}
	seen := map[uuid.UUID]bool{}
	itemDTOs := make([]recipeItemDTO, 0, len(items))
	for _, it := range items {
		ingID, err := parseUUID(it.IngredientID, "ingredient_id")
		if err != nil {
			return recipeVersionDTO{}, err
		}
		if seen[ingID] {
			return recipeVersionDTO{}, errUnprocessable("duplicate ingredient_id in recipe version")
		}
		seen[ingID] = true
		ing, err := q.GetIngredient(ctx, sqlc.GetIngredientParams{ID: ingID, RestaurantID: restID})
		if err != nil {
			return recipeVersionDTO{}, mapDBError(err, "ingredient not found")
		}
		qty, err := parseNumeric(it.Quantity, "quantity")
		if err != nil {
			return recipeVersionDTO{}, err
		}
		if numericSign(qty) <= 0 {
			return recipeVersionDTO{}, errUnprocessable("recipe item quantity must be positive")
		}
		unit := strings.ToLower(trimmed(it.Unit))
		if unit == "" {
			unit = ing.BaseUnit
		}
		if unit != ing.BaseUnit {
			return recipeVersionDTO{}, errUnprocessable(fmt.Sprintf("recipe item unit %q must match ingredient base unit %q", unit, ing.BaseUnit))
		}
		if it.PrepLossBps < 0 || it.PrepLossBps >= 10000 {
			return recipeVersionDTO{}, errUnprocessable("prep_loss_bps must be between 0 and 9999")
		}
		row, err := q.InsertRecipeItem(ctx, sqlc.InsertRecipeItemParams{
			RecipeVersionID: ver.ID, IngredientID: ingID, Quantity: qty, Unit: unit, PrepLossBps: it.PrepLossBps,
		})
		if err != nil {
			return recipeVersionDTO{}, err
		}
		itemDTOs = append(itemDTOs, recipeItemDTO{
			ID: row.ID.String(), IngredientID: row.IngredientID.String(),
			IngredientName: ing.Name, BaseUnit: ing.BaseUnit,
			Quantity: formatNumeric(row.Quantity), Unit: row.Unit, PrepLossBps: row.PrepLossBps,
		})
	}
	return recipeVersionDTO{
		ID: ver.ID.String(), RecipeID: ver.RecipeID.String(), VersionNumber: ver.VersionNumber,
		YieldPortions: formatNumeric(ver.YieldPortions), EffectiveFrom: ver.EffectiveFrom.UTC(),
		EffectiveTo: optionalTime(ver.EffectiveTo), Notes: ver.Notes, CreatedAt: ver.CreatedAt.UTC(),
		Items: itemDTOs,
	}, nil
}

func (s *server) registerRecipes(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listRecipes",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/recipes",
		Summary:     "List recipes and version histories for a restaurant",
		Tags:        []string{"recipes"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []recipeDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, inventoryReadRoles...); err != nil {
			return nil, err
		}
		rows, err := s.q.ListRecipesByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]recipeDTO, 0, len(rows))
		for _, r := range rows {
			vers, err := s.loadRecipeVersionsDTO(ctx, s.q, r.ID)
			if err != nil {
				return nil, errInternal(err)
			}
			out = append(out, recipeDTO{
				ID: r.ID.String(), RestaurantID: r.RestaurantID.String(), ProductID: r.ProductID.String(),
				ProductNamePt: r.ProductNamePt, ProductNameEn: r.ProductNameEn, Name: r.Name,
				Notes: r.Notes, Active: r.Active, CreatedAt: r.CreatedAt.UTC(), UpdatedAt: r.UpdatedAt.UTC(),
				Versions: vers,
			})
		}
		return &struct{ Body []recipeDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createRecipe",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/recipes",
		Summary:       "Create a recipe with its initial effective-dated version",
		Tags:          []string{"recipes"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			ProductID     string            `json:"product_id"`
			Name          string            `json:"name,omitempty"`
			Notes         string            `json:"notes,omitempty"`
			YieldPortions string            `json:"yield_portions,omitempty"`
			EffectiveFrom *time.Time        `json:"effective_from,omitempty"`
			Items         []recipeItemInput `json:"items"`
		}
	}) (*struct{ Body recipeDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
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
		prodID, err := parseUUID(input.Body.ProductID, "product_id")
		if err != nil {
			return nil, err
		}
		eff := time.Now().UTC()
		if input.Body.EffectiveFrom != nil {
			eff = input.Body.EffectiveFrom.UTC()
		}
		var result recipeDTO
		txErr := s.tx(ctx, func(_ pgx.Tx, q *sqlc.Queries) error {
			rec, err := q.CreateRecipe(ctx, sqlc.CreateRecipeParams{
				RestaurantID: restID, ProductID: prodID, Name: trimmed(input.Body.Name),
				Notes: trimmed(input.Body.Notes), Active: true,
			})
			if err != nil {
				return err
			}
			ver, err := s.insertRecipeVersionTx(ctx, q, restID, rec.ID, user.UserID, input.Body.YieldPortions, eff, input.Body.Notes, input.Body.Items)
			if err != nil {
				return err
			}
			full, err := q.GetRecipe(ctx, sqlc.GetRecipeParams{ID: rec.ID, RestaurantID: restID})
			if err != nil {
				return err
			}
			result = recipeDTO{
				ID: full.ID.String(), RestaurantID: full.RestaurantID.String(), ProductID: full.ProductID.String(),
				ProductNamePt: full.ProductNamePt, ProductNameEn: full.ProductNameEn, Name: full.Name,
				Notes: full.Notes, Active: full.Active, CreatedAt: full.CreatedAt.UTC(), UpdatedAt: full.UpdatedAt.UTC(),
				Versions: []recipeVersionDTO{ver},
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body recipeDTO }{Body: result}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createRecipeVersion",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/recipes/{recipeId}/versions",
		Summary:       "Add a new effective-dated recipe version without altering historical sales consumption",
		Tags:          []string{"recipes"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		RecipeID     string `path:"recipeId"`
		Body         struct {
			YieldPortions string            `json:"yield_portions,omitempty"`
			EffectiveFrom *time.Time        `json:"effective_from,omitempty"`
			Notes         string            `json:"notes,omitempty"`
			Items         []recipeItemInput `json:"items"`
		}
	}) (*struct{ Body recipeVersionDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		recID, err := parseUUID(input.RecipeID, "recipeId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, adminRole...); err != nil {
			return nil, err
		}
		eff := time.Now().UTC()
		if input.Body.EffectiveFrom != nil {
			eff = input.Body.EffectiveFrom.UTC()
		}
		var result recipeVersionDTO
		txErr := s.tx(ctx, func(_ pgx.Tx, q *sqlc.Queries) error {
			if _, err := q.GetRecipe(ctx, sqlc.GetRecipeParams{ID: recID, RestaurantID: restID}); err != nil {
				return mapDBError(err, "recipe not found")
			}
			var err error
			result, err = s.insertRecipeVersionTx(ctx, q, restID, recID, user.UserID, input.Body.YieldPortions, eff, input.Body.Notes, input.Body.Items)
			return err
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body recipeVersionDTO }{Body: result}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getRecipeConsumption",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/recipes/consumption",
		Summary:     "Theoretical ingredient consumption computed from settled bills and effective-dated recipe versions",
		Tags:        []string{"recipes"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		From         string `query:"from"`
		To           string `query:"to"`
	}) (*struct{ Body []recipeConsumptionDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID, inventoryReadRoles...)
		if err != nil {
			return nil, err
		}
		fromDay, toDay, err := reportDateRange(input.From, input.To, restaurantLocation(*rest))
		if err != nil {
			return nil, err
		}
		rows, err := s.q.ListRecipeConsumption(ctx, sqlc.ListRecipeConsumptionParams{
			RestaurantID: restID,
			FromDate:     fromDay.Format("2006-01-02"),
			ToDate:       toDay.Format("2006-01-02"),
		})
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]recipeConsumptionDTO, 0, len(rows))
		for _, r := range rows {
			qty := r.TheoreticalQty
			if n, err := parseNumeric(qty, "theoretical_qty"); err == nil {
				qty = formatNumeric(n)
			}
			out = append(out, recipeConsumptionDTO{
				LocalDate: r.LocalDate, ProductID: optionalUUIDPtr(r.ProductID),
				RecipeID: r.RecipeID.String(), RecipeVersionID: r.RecipeVersionID.String(),
				VersionNumber: r.VersionNumber, IngredientID: r.IngredientID.String(),
				IngredientName: r.IngredientName, BaseUnit: r.BaseUnit,
				TheoreticalQty: qty,
			})
		}
		return &struct{ Body []recipeConsumptionDTO }{Body: out}, nil
	})
}
