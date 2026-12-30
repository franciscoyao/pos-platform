package api

import (
	"context"
	"errors"
	"fmt"
	"math/big"
	"net/http"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

var (
	inventoryReadRoles = []string{"manager", "kitchen", "bar"}
	validBaseUnits     = map[string]bool{"kg": true, "g": true, "l": true, "ml": true, "unit": true}
	validStorageStates = map[string]bool{
		"fresh": true, "frozen": true, "chilled": true, "dry": true, "ambient": true, "liquid": true, "other": true,
	}
	validMovementTypes = map[string]bool{
		"purchase": true, "sale_consumption": true, "waste": true, "return": true,
		"adjustment": true, "stocktake_adjustment": true, "transfer_in": true, "transfer_out": true,
	}
)

// parseNumeric parses a plain decimal string (never floats) into pgtype.Numeric.
func parseNumeric(raw, field string) (pgtype.Numeric, error) {
	s := strings.TrimSpace(raw)
	if s == "" {
		return pgtype.Numeric{}, errUnprocessable(field + " is required")
	}
	if strings.ContainsAny(s, "eE") {
		return pgtype.Numeric{}, errUnprocessable(field + " must be a plain decimal string")
	}
	var n pgtype.Numeric
	if err := n.Scan(s); err != nil || !n.Valid || n.NaN {
		return pgtype.Numeric{}, errUnprocessable(field + " must be a valid decimal number")
	}
	return n, nil
}

func parseOptionalNumeric(raw, fallback, field string) (pgtype.Numeric, error) {
	if strings.TrimSpace(raw) == "" {
		return parseNumeric(fallback, field)
	}
	return parseNumeric(raw, field)
}

func numericToRat(n pgtype.Numeric) *big.Rat {
	if !n.Valid || n.Int == nil {
		return big.NewRat(0, 1)
	}
	r := new(big.Rat).SetInt(n.Int)
	if n.Exp > 0 {
		scale := new(big.Int).Exp(big.NewInt(10), big.NewInt(int64(n.Exp)), nil)
		r.Mul(r, new(big.Rat).SetInt(scale))
	} else if n.Exp < 0 {
		scale := new(big.Int).Exp(big.NewInt(10), big.NewInt(int64(-n.Exp)), nil)
		r.Quo(r, new(big.Rat).SetInt(scale))
	}
	return r
}

func numericFromRat(r *big.Rat, scale int) pgtype.Numeric {
	if r == nil {
		r = big.NewRat(0, 1)
	}
	pow := new(big.Int).Exp(big.NewInt(10), big.NewInt(int64(scale)), nil)
	scaled := new(big.Rat).Mul(r, new(big.Rat).SetInt(pow))
	// Round half away from zero to integer at target scale.
	num := new(big.Int).Set(scaled.Num())
	den := scaled.Denom()
	neg := num.Sign() < 0
	if neg {
		num.Neg(num)
	}
	q, rem := new(big.Int).QuoRem(num, den, new(big.Int))
	if new(big.Int).Lsh(rem, 1).Cmp(den) >= 0 {
		q.Add(q, big.NewInt(1))
	}
	if neg {
		q.Neg(q)
	}
	return pgtype.Numeric{Int: q, Exp: int32(-scale), Valid: true}
}

func roundRatToInt64(r *big.Rat) int64 {
	if r == nil {
		return 0
	}
	num := new(big.Int).Set(r.Num())
	den := r.Denom()
	neg := num.Sign() < 0
	if neg {
		num.Neg(num)
	}
	q, rem := new(big.Int).QuoRem(num, den, new(big.Int))
	if new(big.Int).Lsh(rem, 1).Cmp(den) >= 0 {
		q.Add(q, big.NewInt(1))
	}
	if neg {
		q.Neg(q)
	}
	return q.Int64()
}

// formatNumeric renders pgtype.Numeric as an exact plain decimal string.
func formatNumeric(n pgtype.Numeric) string {
	if !n.Valid || n.Int == nil {
		return "0"
	}
	val := new(big.Int).Set(n.Int)
	neg := val.Sign() < 0
	if neg {
		val.Neg(val)
	}
	digits := val.String()
	exp := int(n.Exp)
	var out string
	switch {
	case exp >= 0:
		out = digits + strings.Repeat("0", exp)
	case -exp >= len(digits):
		out = "0." + strings.Repeat("0", -exp-len(digits)) + digits
	default:
		split := len(digits) + exp
		out = digits[:split] + "." + digits[split:]
	}
	if strings.Contains(out, ".") {
		out = strings.TrimRight(out, "0")
		out = strings.TrimRight(out, ".")
	}
	if out == "" || out == "0" {
		return "0"
	}
	if neg {
		return "-" + out
	}
	return out
}

func numericSign(n pgtype.Numeric) int {
	if !n.Valid || n.Int == nil {
		return 0
	}
	return n.Int.Sign()
}

func parseOptionalUUIDPtr(raw *string, field string) (pgtype.UUID, error) {
	if raw == nil || strings.TrimSpace(*raw) == "" {
		return pgtype.UUID{}, nil
	}
	id, err := parseUUID(*raw, field)
	if err != nil {
		return pgtype.UUID{}, err
	}
	return pgtype.UUID{Bytes: id, Valid: true}, nil
}

// --- DTOs -------------------------------------------------------------------

type ingredientDTO struct {
	ID                string    `json:"id"`
	RestaurantID      string    `json:"restaurant_id"`
	CatalogProductID  *string   `json:"catalog_product_id"`
	Name              string    `json:"name"`
	Category          string    `json:"category"`
	BaseUnit          string    `json:"base_unit"`
	YieldBps          int32     `json:"yield_bps"`
	SafetyStockQty    string    `json:"safety_stock_qty"`
	ParLevelQty       string    `json:"par_level_qty"`
	WasteAllowanceBps int32     `json:"waste_allowance_bps"`
	StorageState      string    `json:"storage_state"`
	Specification     string    `json:"specification"`
	Active            bool      `json:"active"`
	CreatedAt         time.Time `json:"created_at"`
	UpdatedAt         time.Time `json:"updated_at"`
}

func toIngredientDTO(i sqlc.Ingredient) ingredientDTO {
	return ingredientDTO{
		ID:                i.ID.String(),
		RestaurantID:      i.RestaurantID.String(),
		CatalogProductID:  optionalUUIDPtr(i.CatalogProductID),
		Name:              i.Name,
		Category:          i.Category,
		BaseUnit:          i.BaseUnit,
		YieldBps:          i.YieldBps,
		SafetyStockQty:    formatNumeric(i.SafetyStockQty),
		ParLevelQty:       formatNumeric(i.ParLevelQty),
		WasteAllowanceBps: i.WasteAllowanceBps,
		StorageState:      i.StorageState,
		Specification:     i.Specification,
		Active:            i.Active,
		CreatedAt:         i.CreatedAt.UTC(),
		UpdatedAt:         i.UpdatedAt.UTC(),
	}
}

type ingredientInputBody struct {
	CatalogProductID  *string `json:"catalog_product_id,omitempty"`
	Name              string  `json:"name"`
	Category          string  `json:"category,omitempty"`
	BaseUnit          string  `json:"base_unit"`
	YieldBps          *int32  `json:"yield_bps,omitempty"`
	SafetyStockQty    string  `json:"safety_stock_qty,omitempty"`
	ParLevelQty       string  `json:"par_level_qty,omitempty"`
	WasteAllowanceBps *int32  `json:"waste_allowance_bps,omitempty"`
	StorageState      string  `json:"storage_state,omitempty"`
	Specification     string  `json:"specification,omitempty"`
	Active            *bool   `json:"active,omitempty"`
}

type unitConversionDTO struct {
	ID           string    `json:"id"`
	RestaurantID string    `json:"restaurant_id"`
	IngredientID *string   `json:"ingredient_id"`
	FromUnit     string    `json:"from_unit"`
	ToUnit       string    `json:"to_unit"`
	Factor       string    `json:"factor"`
	CreatedAt    time.Time `json:"created_at"`
}

type inventoryPositionDTO struct {
	ID                string    `json:"id"`
	RestaurantID      string    `json:"restaurant_id"`
	IngredientID      string    `json:"ingredient_id"`
	IngredientName    string    `json:"ingredient_name"`
	Category          string    `json:"category"`
	BaseUnit          string    `json:"base_unit"`
	YieldBps          int32     `json:"yield_bps"`
	SafetyStockQty    string    `json:"safety_stock_qty"`
	ParLevelQty       string    `json:"par_level_qty"`
	WasteAllowanceBps int32     `json:"waste_allowance_bps"`
	StorageState      string    `json:"storage_state"`
	Location          string    `json:"location"`
	OnHandQty         string    `json:"on_hand_qty"`
	UsableQty         string    `json:"usable_qty"`
	BelowSafetyStock  bool      `json:"below_safety_stock"`
	UpdatedAt         time.Time `json:"updated_at"`
}

type stockMovementDTO struct {
	ID             string    `json:"id"`
	RestaurantID   string    `json:"restaurant_id"`
	IngredientID   string    `json:"ingredient_id"`
	IngredientName string    `json:"ingredient_name"`
	Location       string    `json:"location"`
	MovementType   string    `json:"movement_type"`
	QuantityDelta  string    `json:"quantity_delta"`
	Unit           string    `json:"unit"`
	UnitCostCents  *int64    `json:"unit_cost_cents"`
	Reason         string    `json:"reason"`
	SourceType     string    `json:"source_type"`
	SourceRef      string    `json:"source_ref"`
	IdempotencyKey string    `json:"idempotency_key"`
	OccurredAt     time.Time `json:"occurred_at"`
	CreatedBy      *string   `json:"created_by"`
	CreatedAt      time.Time `json:"created_at"`
}

type stockMovementInput struct {
	IngredientID   string     `json:"ingredient_id"`
	Location       string     `json:"location,omitempty"`
	MovementType   string     `json:"movement_type"`
	QuantityDelta  string     `json:"quantity_delta"`
	Unit           string     `json:"unit,omitempty"`
	UnitCostCents  *int64     `json:"unit_cost_cents,omitempty"`
	Reason         string     `json:"reason,omitempty"`
	SourceType     string     `json:"source_type,omitempty"`
	SourceRef      string     `json:"source_ref,omitempty"`
	IdempotencyKey string     `json:"idempotency_key"`
	OccurredAt     *time.Time `json:"occurred_at,omitempty"`
}

type stocktakeItemDTO struct {
	ID             string `json:"id"`
	IngredientID   string `json:"ingredient_id"`
	IngredientName string `json:"ingredient_name"`
	BaseUnit       string `json:"base_unit"`
	ExpectedQty    string `json:"expected_qty"`
	CountedQty     string `json:"counted_qty"`
	DiscrepancyQty string `json:"discrepancy_qty"`
}

type stocktakeDTO struct {
	ID           string             `json:"id"`
	RestaurantID string             `json:"restaurant_id"`
	Location     string             `json:"location"`
	Status       string             `json:"status"`
	CountedAt    time.Time          `json:"counted_at"`
	Notes        string             `json:"notes"`
	AppliedAt    *time.Time         `json:"applied_at"`
	CreatedAt    time.Time          `json:"created_at"`
	Items        []stocktakeItemDTO `json:"items"`
}

func (s *server) recordStockMovementTx(
	ctx context.Context,
	q *sqlc.Queries,
	restID uuid.UUID,
	userID uuid.UUID,
	in stockMovementInput,
) (stockMovementDTO, bool, error) {
	ingID, err := parseUUID(in.IngredientID, "ingredient_id")
	if err != nil {
		return stockMovementDTO{}, false, err
	}
	idemKey := trimmed(in.IdempotencyKey)
	if idemKey == "" {
		return stockMovementDTO{}, false, errUnprocessable("idempotency_key is required")
	}
	if existing, err := q.GetStockMovementByIdempotencyKey(ctx, idemKey); err == nil {
		if existing.RestaurantID != restID {
			return stockMovementDTO{}, false, errConflict("idempotency_key already used for another restaurant")
		}
		ing, _ := q.GetIngredient(ctx, sqlc.GetIngredientParams{ID: existing.IngredientID, RestaurantID: restID})
		return stockMovementDTO{
			ID: existing.ID.String(), RestaurantID: existing.RestaurantID.String(),
			IngredientID: existing.IngredientID.String(), IngredientName: ing.Name,
			Location: existing.Location, MovementType: existing.MovementType,
			QuantityDelta: formatNumeric(existing.QuantityDelta), Unit: existing.Unit,
			UnitCostCents: existing.UnitCostCents, Reason: existing.Reason,
			SourceType: existing.SourceType, SourceRef: existing.SourceRef,
			IdempotencyKey: existing.IdempotencyKey, OccurredAt: existing.OccurredAt.UTC(),
			CreatedBy: optionalUUIDPtr(existing.CreatedBy), CreatedAt: existing.CreatedAt.UTC(),
		}, true, nil
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return stockMovementDTO{}, false, err
	}

	ing, err := q.GetIngredient(ctx, sqlc.GetIngredientParams{ID: ingID, RestaurantID: restID})
	if err != nil {
		return stockMovementDTO{}, false, mapDBError(err, "ingredient not found")
	}
	mtype := strings.ToLower(trimmed(in.MovementType))
	if !validMovementTypes[mtype] {
		return stockMovementDTO{}, false, errUnprocessable("invalid movement_type")
	}
	delta, err := parseNumeric(in.QuantityDelta, "quantity_delta")
	if err != nil {
		return stockMovementDTO{}, false, err
	}
	if numericSign(delta) == 0 {
		return stockMovementDTO{}, false, errUnprocessable("quantity_delta must not be zero")
	}
	unit := strings.ToLower(trimmed(in.Unit))
	if unit == "" {
		unit = ing.BaseUnit
	}
	if unit != ing.BaseUnit {
		return stockMovementDTO{}, false, errUnprocessable(fmt.Sprintf("quantity unit %q must match ingredient base unit %q", unit, ing.BaseUnit))
	}
	if in.UnitCostCents != nil && *in.UnitCostCents < 0 {
		return stockMovementDTO{}, false, errUnprocessable("unit_cost_cents must be non-negative")
	}
	location := trimmed(in.Location)
	if location == "" {
		location = "main"
	}
	sourceType := trimmed(in.SourceType)
	if sourceType == "" {
		sourceType = "manual"
	}
	occurredAt := time.Now().UTC()
	if in.OccurredAt != nil {
		occurredAt = in.OccurredAt.UTC()
	}

	mov, err := q.CreateStockMovement(ctx, sqlc.CreateStockMovementParams{
		RestaurantID:   restID,
		IngredientID:   ingID,
		Location:       location,
		MovementType:   mtype,
		QuantityDelta:  delta,
		Unit:           unit,
		UnitCostCents:  in.UnitCostCents,
		Reason:         trimmed(in.Reason),
		SourceType:     sourceType,
		SourceRef:      trimmed(in.SourceRef),
		IdempotencyKey: idemKey,
		OccurredAt:     occurredAt,
		CreatedBy:      pgtype.UUID{Bytes: userID, Valid: userID != uuid.Nil},
	})
	if err != nil {
		return stockMovementDTO{}, false, err
	}
	if _, err := q.UpsertInventoryPositionDelta(ctx, sqlc.UpsertInventoryPositionDeltaParams{
		RestaurantID: restID,
		IngredientID: ingID,
		Location:     location,
		OnHandQty:    delta,
	}); err != nil {
		return stockMovementDTO{}, false, err
	}
	return stockMovementDTO{
		ID: mov.ID.String(), RestaurantID: mov.RestaurantID.String(),
		IngredientID: mov.IngredientID.String(), IngredientName: ing.Name,
		Location: mov.Location, MovementType: mov.MovementType,
		QuantityDelta: formatNumeric(mov.QuantityDelta), Unit: mov.Unit,
		UnitCostCents: mov.UnitCostCents, Reason: mov.Reason,
		SourceType: mov.SourceType, SourceRef: mov.SourceRef,
		IdempotencyKey: mov.IdempotencyKey, OccurredAt: mov.OccurredAt.UTC(),
		CreatedBy: optionalUUIDPtr(mov.CreatedBy), CreatedAt: mov.CreatedAt.UTC(),
	}, false, nil
}

func (s *server) registerInventory(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listIngredients",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/ingredients",
		Summary:     "List ingredients for a restaurant",
		Tags:        []string{"inventory"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []ingredientDTO }, error) {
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
		rows, err := s.q.ListIngredientsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]ingredientDTO, 0, len(rows))
		for _, r := range rows {
			out = append(out, toIngredientDTO(r))
		}
		return &struct{ Body []ingredientDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createIngredient",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/ingredients",
		Summary:       "Create an ingredient",
		Tags:          []string{"inventory"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         ingredientInputBody
	}) (*struct{ Body ingredientDTO }, error) {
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
		params, err := validateIngredientInput(restID, input.Body)
		if err != nil {
			return nil, err
		}
		row, err := s.q.CreateIngredient(ctx, params)
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body ingredientDTO }{Body: toIngredientDTO(row)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateIngredient",
		Method:      http.MethodPut,
		Path:        "/api/v1/restaurants/{restaurantId}/ingredients/{ingredientId}",
		Summary:     "Update an ingredient",
		Tags:        []string{"inventory"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		IngredientID string `path:"ingredientId"`
		Body         ingredientInputBody
	}) (*struct{ Body ingredientDTO }, error) {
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
		ingID, err := parseUUID(input.IngredientID, "ingredientId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, adminRole...); err != nil {
			return nil, err
		}
		createParams, err := validateIngredientInput(restID, input.Body)
		if err != nil {
			return nil, err
		}
		row, err := s.q.UpdateIngredient(ctx, sqlc.UpdateIngredientParams{
			ID:                ingID,
			RestaurantID:      restID,
			CatalogProductID:  createParams.CatalogProductID,
			Name:              createParams.Name,
			Category:          createParams.Category,
			BaseUnit:          createParams.BaseUnit,
			YieldBps:          createParams.YieldBps,
			SafetyStockQty:    createParams.SafetyStockQty,
			ParLevelQty:       createParams.ParLevelQty,
			WasteAllowanceBps: createParams.WasteAllowanceBps,
			StorageState:      createParams.StorageState,
			Specification:     createParams.Specification,
			Active:            createParams.Active,
		})
		if err != nil {
			return nil, mapDBError(err, "ingredient not found")
		}
		return &struct{ Body ingredientDTO }{Body: toIngredientDTO(row)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listUnitConversions",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/unit-conversions",
		Summary:     "List unit conversions for a restaurant",
		Tags:        []string{"inventory"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []unitConversionDTO }, error) {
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
		rows, err := s.q.ListUnitConversionsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]unitConversionDTO, 0, len(rows))
		for _, r := range rows {
			out = append(out, unitConversionDTO{
				ID: r.ID.String(), RestaurantID: r.RestaurantID.String(),
				IngredientID: optionalUUIDPtr(r.IngredientID), FromUnit: r.FromUnit,
				ToUnit: r.ToUnit, Factor: formatNumeric(r.Factor), CreatedAt: r.CreatedAt.UTC(),
			})
		}
		return &struct{ Body []unitConversionDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createUnitConversion",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/unit-conversions",
		Summary:       "Create a unit conversion rule",
		Tags:          []string{"inventory"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			IngredientID *string `json:"ingredient_id,omitempty"`
			FromUnit     string  `json:"from_unit"`
			ToUnit       string  `json:"to_unit"`
			Factor       string  `json:"factor"`
		}
	}) (*struct{ Body unitConversionDTO }, error) {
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
		ingID, err := parseOptionalUUIDPtr(input.Body.IngredientID, "ingredient_id")
		if err != nil {
			return nil, err
		}
		fromUnit := strings.ToLower(trimmed(input.Body.FromUnit))
		toUnit := strings.ToLower(trimmed(input.Body.ToUnit))
		if fromUnit == "" || toUnit == "" {
			return nil, errUnprocessable("from_unit and to_unit are required")
		}
		factor, err := parseNumeric(input.Body.Factor, "factor")
		if err != nil {
			return nil, err
		}
		if numericSign(factor) <= 0 {
			return nil, errUnprocessable("factor must be positive")
		}
		row, err := s.q.CreateUnitConversion(ctx, sqlc.CreateUnitConversionParams{
			RestaurantID: restID, IngredientID: ingID, FromUnit: fromUnit, ToUnit: toUnit, Factor: factor,
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body unitConversionDTO }{Body: unitConversionDTO{
			ID: row.ID.String(), RestaurantID: row.RestaurantID.String(),
			IngredientID: optionalUUIDPtr(row.IngredientID), FromUnit: row.FromUnit,
			ToUnit: row.ToUnit, Factor: formatNumeric(row.Factor), CreatedAt: row.CreatedAt.UTC(),
		}}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listInventoryPositions",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/inventory",
		Summary:     "List current inventory positions by ingredient and location",
		Tags:        []string{"inventory"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []inventoryPositionDTO }, error) {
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
		rows, err := s.q.ListInventoryPositions(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]inventoryPositionDTO, 0, len(rows))
		for _, r := range rows {
			onHandRat := numericToRat(r.OnHandQty)
			safetyRat := numericToRat(r.SafetyStockQty)
			usableRat := new(big.Rat).Mul(onHandRat, big.NewRat(int64(r.YieldBps), 10000))
			out = append(out, inventoryPositionDTO{
				ID: r.ID.String(), RestaurantID: r.RestaurantID.String(),
				IngredientID: r.IngredientID.String(), IngredientName: r.IngredientName,
				Category: r.Category, BaseUnit: r.BaseUnit, YieldBps: r.YieldBps,
				SafetyStockQty: formatNumeric(r.SafetyStockQty), ParLevelQty: formatNumeric(r.ParLevelQty),
				WasteAllowanceBps: r.WasteAllowanceBps, StorageState: r.StorageState,
				Location: r.Location, OnHandQty: formatNumeric(r.OnHandQty),
				UsableQty:        formatNumeric(numericFromRat(usableRat, 6)),
				BelowSafetyStock: onHandRat.Cmp(safetyRat) < 0,
				UpdatedAt:        r.UpdatedAt.UTC(),
			})
		}
		return &struct{ Body []inventoryPositionDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listStockMovements",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/stock-movements",
		Summary:     "List stock movement ledger entries",
		Tags:        []string{"inventory"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		IngredientID string `query:"ingredientId"`
		MovementType string `query:"movementType"`
		Limit        int    `query:"limit"`
	}) (*struct{ Body []stockMovementDTO }, error) {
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
		var ingFilter pgtype.UUID
		if s := trimmed(input.IngredientID); s != "" {
			id, err := parseUUID(s, "ingredientId")
			if err != nil {
				return nil, err
			}
			ingFilter = pgtype.UUID{Bytes: id, Valid: true}
		}
		var typeFilter *string
		if s := strings.ToLower(trimmed(input.MovementType)); s != "" {
			if !validMovementTypes[s] {
				return nil, errUnprocessable("invalid movementType")
			}
			typeFilter = &s
		}
		limit := input.Limit
		if limit <= 0 || limit > 500 {
			limit = 100
		}
		rows, err := s.q.ListStockMovements(ctx, sqlc.ListStockMovementsParams{
			RestaurantID: restID, IngredientID: ingFilter, MovementType: typeFilter, RowLimit: int32(limit),
		})
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]stockMovementDTO, 0, len(rows))
		for _, r := range rows {
			out = append(out, stockMovementDTO{
				ID: r.ID.String(), RestaurantID: r.RestaurantID.String(),
				IngredientID: r.IngredientID.String(), IngredientName: r.IngredientName,
				Location: r.Location, MovementType: r.MovementType,
				QuantityDelta: formatNumeric(r.QuantityDelta), Unit: r.Unit,
				UnitCostCents: r.UnitCostCents, Reason: r.Reason,
				SourceType: r.SourceType, SourceRef: r.SourceRef,
				IdempotencyKey: r.IdempotencyKey, OccurredAt: r.OccurredAt.UTC(),
				CreatedBy: optionalUUIDPtr(r.CreatedBy), CreatedAt: r.CreatedAt.UTC(),
			})
		}
		return &struct{ Body []stockMovementDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createStockMovement",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/stock-movements",
		Summary:       "Record an idempotent stock movement and update inventory position",
		Tags:          []string{"inventory"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         stockMovementInput
	}) (*struct{ Body stockMovementDTO }, error) {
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
		var result stockMovementDTO
		txErr := s.tx(ctx, func(_ pgx.Tx, q *sqlc.Queries) error {
			var err error
			result, _, err = s.recordStockMovementTx(ctx, q, restID, user.UserID, input.Body)
			return err
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body stockMovementDTO }{Body: result}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listStocktakes",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/stocktakes",
		Summary:     "List stocktakes for a restaurant",
		Tags:        []string{"inventory"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Limit        int    `query:"limit"`
	}) (*struct{ Body []stocktakeDTO }, error) {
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
		limit := input.Limit
		if limit <= 0 || limit > 100 {
			limit = 30
		}
		rows, err := s.q.ListStocktakes(ctx, sqlc.ListStocktakesParams{RestaurantID: restID, Limit: int32(limit)})
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]stocktakeDTO, 0, len(rows))
		for _, st := range rows {
			items, err := s.loadStocktakeItemsDTO(ctx, s.q, st.ID)
			if err != nil {
				return nil, errInternal(err)
			}
			out = append(out, toStocktakeDTO(st, items))
		}
		return &struct{ Body []stocktakeDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createStocktake",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/stocktakes",
		Summary:       "Create a draft stocktake capturing current expected quantities",
		Tags:          []string{"inventory"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Location  string     `json:"location,omitempty"`
			CountedAt *time.Time `json:"counted_at,omitempty"`
			Notes     string     `json:"notes,omitempty"`
			Items     []struct {
				IngredientID string `json:"ingredient_id"`
				CountedQty   string `json:"counted_qty"`
			} `json:"items"`
		}
	}) (*struct{ Body stocktakeDTO }, error) {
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
		if len(input.Body.Items) == 0 {
			return nil, errUnprocessable("at least one stocktake item is required")
		}
		location := trimmed(input.Body.Location)
		if location == "" {
			location = "main"
		}
		countedAt := time.Now().UTC()
		if input.Body.CountedAt != nil {
			countedAt = input.Body.CountedAt.UTC()
		}
		var result stocktakeDTO
		txErr := s.tx(ctx, func(_ pgx.Tx, q *sqlc.Queries) error {
			st, err := q.CreateStocktake(ctx, sqlc.CreateStocktakeParams{
				RestaurantID: restID, Location: location, CountedAt: countedAt,
				Notes: trimmed(input.Body.Notes), CreatedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
			})
			if err != nil {
				return err
			}
			seen := map[uuid.UUID]bool{}
			for _, it := range input.Body.Items {
				ingID, err := parseUUID(it.IngredientID, "ingredient_id")
				if err != nil {
					return err
				}
				if seen[ingID] {
					return errUnprocessable("duplicate ingredient_id in stocktake")
				}
				seen[ingID] = true
				if _, err := q.GetIngredient(ctx, sqlc.GetIngredientParams{ID: ingID, RestaurantID: restID}); err != nil {
					return mapDBError(err, "ingredient not found")
				}
				counted, err := parseNumeric(it.CountedQty, "counted_qty")
				if err != nil {
					return err
				}
				if numericSign(counted) < 0 {
					return errUnprocessable("counted_qty cannot be negative")
				}
				expected := pgtype.Numeric{Int: big.NewInt(0), Exp: 0, Valid: true}
				if pos, err := q.GetInventoryPositionForUpdate(ctx, sqlc.GetInventoryPositionForUpdateParams{
					RestaurantID: restID, IngredientID: ingID, Location: location,
				}); err == nil {
					expected = pos.OnHandQty
				} else if !errors.Is(err, pgx.ErrNoRows) {
					return err
				}
				diffRat := new(big.Rat).Sub(numericToRat(counted), numericToRat(expected))
				diff := numericFromRat(diffRat, 6)
				if _, err := q.InsertStocktakeItem(ctx, sqlc.InsertStocktakeItemParams{
					StocktakeID: st.ID, IngredientID: ingID,
					ExpectedQty: expected, CountedQty: counted, DiscrepancyQty: diff,
				}); err != nil {
					return err
				}
			}
			items, err := s.loadStocktakeItemsDTO(ctx, q, st.ID)
			if err != nil {
				return err
			}
			result = toStocktakeDTO(st, items)
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body stocktakeDTO }{Body: result}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "applyStocktake",
		Method:      http.MethodPost,
		Path:        "/api/v1/restaurants/{restaurantId}/stocktakes/{stocktakeId}/apply",
		Summary:     "Apply a draft stocktake by creating idempotent adjustment movements",
		Tags:        []string{"inventory"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		StocktakeID  string `path:"stocktakeId"`
	}) (*struct{ Body stocktakeDTO }, error) {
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
		stID, err := parseUUID(input.StocktakeID, "stocktakeId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, adminRole...); err != nil {
			return nil, err
		}
		var result stocktakeDTO
		txErr := s.tx(ctx, func(_ pgx.Tx, q *sqlc.Queries) error {
			st, err := q.MarkStocktakeApplied(ctx, sqlc.MarkStocktakeAppliedParams{
				ID: stID, RestaurantID: restID, AppliedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
			})
			if err != nil {
				if errors.Is(err, pgx.ErrNoRows) {
					return errConflict("stocktake not found or already applied")
				}
				return err
			}
			items, err := q.ListStocktakeItems(ctx, st.ID)
			if err != nil {
				return err
			}
			for _, it := range items {
				if numericSign(it.DiscrepancyQty) == 0 {
					continue
				}
				if _, _, err := s.recordStockMovementTx(ctx, q, restID, user.UserID, stockMovementInput{
					IngredientID:   it.IngredientID.String(),
					Location:       st.Location,
					MovementType:   "stocktake_adjustment",
					QuantityDelta:  formatNumeric(it.DiscrepancyQty),
					Unit:           it.BaseUnit,
					Reason:         "stocktake adjustment",
					SourceType:     "stocktake",
					SourceRef:      st.ID.String(),
					IdempotencyKey: fmt.Sprintf("stocktake:%s:%s", st.ID.String(), it.ID.String()),
					OccurredAt:     &st.CountedAt,
				}); err != nil {
					return err
				}
			}
			dtos, err := s.loadStocktakeItemsDTO(ctx, q, st.ID)
			if err != nil {
				return err
			}
			result = toStocktakeDTO(st, dtos)
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body stocktakeDTO }{Body: result}, nil
	})
}

func validateIngredientInput(restID uuid.UUID, body ingredientInputBody) (sqlc.CreateIngredientParams, error) {
	name := trimmed(body.Name)
	if name == "" {
		return sqlc.CreateIngredientParams{}, errUnprocessable("name is required")
	}
	unit := strings.ToLower(trimmed(body.BaseUnit))
	if !validBaseUnits[unit] {
		return sqlc.CreateIngredientParams{}, errUnprocessable("base_unit must be one of kg, g, l, ml, unit")
	}
	yieldBps := int32(10000)
	if body.YieldBps != nil {
		yieldBps = *body.YieldBps
	}
	if yieldBps < 1 || yieldBps > 10000 {
		return sqlc.CreateIngredientParams{}, errUnprocessable("yield_bps must be between 1 and 10000")
	}
	wasteBps := int32(0)
	if body.WasteAllowanceBps != nil {
		wasteBps = *body.WasteAllowanceBps
	}
	if wasteBps < 0 || wasteBps > 10000 {
		return sqlc.CreateIngredientParams{}, errUnprocessable("waste_allowance_bps must be between 0 and 10000")
	}
	safety, err := parseOptionalNumeric(body.SafetyStockQty, "0", "safety_stock_qty")
	if err != nil {
		return sqlc.CreateIngredientParams{}, err
	}
	if numericSign(safety) < 0 {
		return sqlc.CreateIngredientParams{}, errUnprocessable("safety_stock_qty cannot be negative")
	}
	par, err := parseOptionalNumeric(body.ParLevelQty, "0", "par_level_qty")
	if err != nil {
		return sqlc.CreateIngredientParams{}, err
	}
	if numericSign(par) < 0 {
		return sqlc.CreateIngredientParams{}, errUnprocessable("par_level_qty cannot be negative")
	}
	state := strings.ToLower(trimmed(body.StorageState))
	if state == "" {
		state = "other"
	}
	if !validStorageStates[state] {
		return sqlc.CreateIngredientParams{}, errUnprocessable("invalid storage_state")
	}
	catalogID, err := parseOptionalUUIDPtr(body.CatalogProductID, "catalog_product_id")
	if err != nil {
		return sqlc.CreateIngredientParams{}, err
	}
	active := true
	if body.Active != nil {
		active = *body.Active
	}
	return sqlc.CreateIngredientParams{
		RestaurantID: restID, CatalogProductID: catalogID, Name: name,
		Category: trimmed(body.Category), BaseUnit: unit, YieldBps: yieldBps,
		SafetyStockQty: safety, ParLevelQty: par, WasteAllowanceBps: wasteBps,
		StorageState: state, Specification: trimmed(body.Specification), Active: active,
	}, nil
}

func (s *server) loadStocktakeItemsDTO(ctx context.Context, q *sqlc.Queries, stocktakeID uuid.UUID) ([]stocktakeItemDTO, error) {
	rows, err := q.ListStocktakeItems(ctx, stocktakeID)
	if err != nil {
		return nil, err
	}
	out := make([]stocktakeItemDTO, 0, len(rows))
	for _, r := range rows {
		out = append(out, stocktakeItemDTO{
			ID: r.ID.String(), IngredientID: r.IngredientID.String(),
			IngredientName: r.IngredientName, BaseUnit: r.BaseUnit,
			ExpectedQty: formatNumeric(r.ExpectedQty), CountedQty: formatNumeric(r.CountedQty),
			DiscrepancyQty: formatNumeric(r.DiscrepancyQty),
		})
	}
	return out, nil
}

func toStocktakeDTO(st sqlc.Stocktake, items []stocktakeItemDTO) stocktakeDTO {
	return stocktakeDTO{
		ID: st.ID.String(), RestaurantID: st.RestaurantID.String(),
		Location: st.Location, Status: st.Status, CountedAt: st.CountedAt.UTC(),
		Notes: st.Notes, AppliedAt: optionalTime(st.AppliedAt), CreatedAt: st.CreatedAt.UTC(),
		Items: items,
	}
}
