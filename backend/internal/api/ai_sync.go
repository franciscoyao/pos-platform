package api

import (
	"context"
	"encoding/json"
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

type analyticsViewSpec struct {
	Name        string `json:"name"`
	Description string `json:"description"`
	DateColumn  string `json:"date_column"`
}

// Strict allowlist of read-only analytics.* views. Never build SQL from
// unvalidated caller identifiers.
var approvedAnalyticsViews = []analyticsViewSpec{
	{Name: "sales_daily", Description: "Settled daily sales totals per restaurant (matching reports.sql rules)", DateColumn: "local_date"},
	{Name: "sales_by_product", Description: "Settled product quantities and net/VAT revenue by local date and channel", DateColumn: "local_date"},
	{Name: "sales_by_restaurant", Description: "Cumulative settled sales totals and average ticket per restaurant", DateColumn: ""},
	{Name: "recipe_consumption", Description: "Theoretical ingredient consumption joined against effective-dated recipe versions", DateColumn: "local_date"},
	{Name: "stock_movements", Description: "Immutable stock movement ledger entries with local dates", DateColumn: "local_date"},
	{Name: "waste_history", Description: "Waste stock movements per ingredient and local date", DateColumn: "local_date"},
	{Name: "supplier_price_history", Description: "Timestamped supplier price observations", DateColumn: "local_date"},
	{Name: "purchase_history", Description: "Purchase order and invoice line history", DateColumn: "local_date"},
	{Name: "inventory_position", Description: "Current on-hand and usable inventory position vs safety stock", DateColumn: ""},
}

func lookupAnalyticsView(name string) (analyticsViewSpec, bool) {
	key := strings.ToLower(strings.TrimSpace(name))
	for _, spec := range approvedAnalyticsViews {
		if spec.Name == key {
			return spec, true
		}
	}
	return analyticsViewSpec{}, false
}

type analyticsViewQueryResponse struct {
	View          string    `json:"view"`
	RestaurantIDs []string  `json:"restaurant_ids"`
	From          *string   `json:"from"`
	To            *string   `json:"to"`
	Limit         int       `json:"limit"`
	RowCount      int       `json:"row_count"`
	ExecutedAt    time.Time `json:"executed_at"`
	Rows          []any     `json:"rows"`
}

type aiSyncCursorDTO struct {
	RestaurantID string    `json:"restaurant_id"`
	StreamName   string    `json:"stream_name"`
	CursorValue  string    `json:"cursor_value"`
	LastSyncedAt time.Time `json:"last_synced_at"`
}

type aiSyncOperationDTO struct {
	ID             string    `json:"id"`
	RestaurantID   string    `json:"restaurant_id"`
	IdempotencyKey string    `json:"idempotency_key"`
	OperationType  string    `json:"operation_type"`
	Status         string    `json:"status"`
	ResultRef      string    `json:"result_ref"`
	ErrorDetail    string    `json:"error_detail"`
	CreatedAt      time.Time `json:"created_at"`
}

type aiSyncSnapshotDTO struct {
	RestaurantID       string                 `json:"restaurant_id"`
	RestaurantName     string                 `json:"restaurant_name"`
	Currency           string                 `json:"currency"`
	Timezone           string                 `json:"timezone"`
	Cursor             string                 `json:"cursor"`
	GeneratedAt        time.Time              `json:"generated_at"`
	Ingredients        []ingredientDTO        `json:"ingredients"`
	InventoryPositions []inventoryPositionDTO `json:"inventory_positions"`
	Recipes            []recipeDTO            `json:"recipes"`
	Suppliers          []supplierDTO          `json:"suppliers"`
	SupplierProducts   []supplierProductDTO   `json:"supplier_products"`
	PriceHistory       []priceHistoryDTO      `json:"price_history"`
	RecentPurchases    []purchaseRecordDTO    `json:"recent_purchases"`
	SalesDaily         []any                  `json:"sales_daily"`
}

type aiSyncStatusDTO struct {
	RestaurantID string               `json:"restaurant_id"`
	Cursors      []aiSyncCursorDTO    `json:"cursors"`
	Operations   []aiSyncOperationDTO `json:"operations"`
}

func (s *server) registerAISync(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listAnalyticsViews",
		Method:      http.MethodGet,
		Path:        "/api/v1/analytics/views",
		Summary:     "List approved read-only analytics.* SQL views",
		Tags:        []string{"analytics"},
	}, func(ctx context.Context, _ *struct{}) (*struct{ Body []analyticsViewSpec }, error) {
		if _, err := s.requireAuth(ctx); err != nil {
			return nil, err
		}
		return &struct{ Body []analyticsViewSpec }{Body: approvedAnalyticsViews}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "queryAnalyticsView",
		Method:      http.MethodGet,
		Path:        "/api/v1/analytics/views/{viewName}",
		Summary:     "Query an approved read-only analytics.* view scoped to authorized restaurants",
		Tags:        []string{"analytics"},
	}, func(ctx context.Context, input *struct {
		ViewName     string `path:"viewName"`
		RestaurantID string `query:"restaurantId"`
		From         string `query:"from"`
		To           string `query:"to"`
		Limit        int    `query:"limit"`
	}) (*struct{ Body analyticsViewQueryResponse }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		spec, ok := lookupAnalyticsView(input.ViewName)
		if !ok {
			return nil, errNotFound("analytics view is not in the approved allowlist")
		}
		restaurants, err := s.reportRestaurants(ctx, user, input.RestaurantID)
		if err != nil {
			return nil, err
		}
		restIDs := make([]uuid.UUID, 0, len(restaurants))
		restIDStrings := make([]string, 0, len(restaurants))
		for _, r := range restaurants {
			restIDs = append(restIDs, r.ID)
			restIDStrings = append(restIDStrings, r.ID.String())
		}
		limit := input.Limit
		if limit <= 0 || limit > 1000 {
			limit = 200
		}
		var fromPtr, toPtr *string
		if spec.DateColumn != "" && (trimmed(input.From) != "" || trimmed(input.To) != "") {
			primaryLoc := time.UTC
			if len(restaurants) > 0 {
				primaryLoc = restaurantLocation(restaurants[0])
			}
			fromDay, toDay, err := reportDateRange(input.From, input.To, primaryLoc)
			if err != nil {
				return nil, err
			}
			f := fromDay.Format("2006-01-02")
			t := toDay.Format("2006-01-02")
			fromPtr = &f
			toPtr = &t
		}
		rows := []any{}
		if len(restIDs) > 0 {
			qctx, cancel := context.WithTimeout(ctx, 10*time.Second)
			defer cancel()
			rawRows, err := s.execApprovedViewQuery(qctx, spec, restIDs, fromPtr, toPtr, limit)
			if err != nil {
				return nil, errInternal(err)
			}
			rows = make([]any, 0, len(rawRows))
			for _, rr := range rawRows {
				rows = append(rows, rr)
			}
		}
		return &struct{ Body analyticsViewQueryResponse }{Body: analyticsViewQueryResponse{
			View: "analytics." + spec.Name, RestaurantIDs: restIDStrings,
			From: fromPtr, To: toPtr, Limit: limit, RowCount: len(rows),
			ExecutedAt: time.Now().UTC(), Rows: rows,
		}}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getAISyncSnapshot",
		Method:      http.MethodGet,
		Path:        "/api/v1/ai-sync/snapshot",
		Summary:     "Cursor-tagged operational snapshot for the local AI workstation",
		Tags:        []string{"ai-sync"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `query:"restaurantId"`
		From         string `query:"from"`
		To           string `query:"to"`
	}) (*struct{ Body aiSyncSnapshotDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		if trimmed(input.RestaurantID) == "" {
			return nil, errUnprocessable("restaurantId is required")
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID, adminRole...)
		if err != nil {
			return nil, err
		}
		fromDay, toDay, err := reportDateRange(input.From, input.To, restaurantLocation(*rest))
		if err != nil {
			return nil, err
		}
		fromStr, toStr := fromDay.Format("2006-01-02"), toDay.Format("2006-01-02")

		ingRows, err := s.q.ListIngredientsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		ings := make([]ingredientDTO, 0, len(ingRows))
		for _, r := range ingRows {
			ings = append(ings, toIngredientDTO(r))
		}
		posRows, err := s.q.ListInventoryPositions(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		positions := make([]inventoryPositionDTO, 0, len(posRows))
		for _, r := range posRows {
			onHand := numericToRat(r.OnHandQty)
			safety := numericToRat(r.SafetyStockQty)
			usable := new(big.Rat).Mul(onHand, big.NewRat(int64(r.YieldBps), 10000))
			positions = append(positions, inventoryPositionDTO{
				ID: r.ID.String(), RestaurantID: r.RestaurantID.String(),
				IngredientID: r.IngredientID.String(), IngredientName: r.IngredientName,
				Category: r.Category, BaseUnit: r.BaseUnit, YieldBps: r.YieldBps,
				SafetyStockQty: formatNumeric(r.SafetyStockQty), ParLevelQty: formatNumeric(r.ParLevelQty),
				WasteAllowanceBps: r.WasteAllowanceBps, StorageState: r.StorageState,
				Location: r.Location, OnHandQty: formatNumeric(r.OnHandQty),
				UsableQty:        formatNumeric(numericFromRat(usable, 6)),
				BelowSafetyStock: onHand.Cmp(safety) < 0,
				UpdatedAt:        r.UpdatedAt.UTC(),
			})
		}
		recRows, err := s.q.ListRecipesByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		recipes := make([]recipeDTO, 0, len(recRows))
		for _, r := range recRows {
			vers, err := s.loadRecipeVersionsDTO(ctx, s.q, r.ID)
			if err != nil {
				return nil, errInternal(err)
			}
			recipes = append(recipes, recipeDTO{
				ID: r.ID.String(), RestaurantID: r.RestaurantID.String(), ProductID: r.ProductID.String(),
				ProductNamePt: r.ProductNamePt, ProductNameEn: r.ProductNameEn,
				Name: r.Name, Notes: r.Notes, Active: r.Active,
				CreatedAt: r.CreatedAt.UTC(), UpdatedAt: r.UpdatedAt.UTC(), Versions: vers,
			})
		}
		supRows, err := s.q.ListSuppliersByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		suppliers := make([]supplierDTO, 0, len(supRows))
		for _, r := range supRows {
			suppliers = append(suppliers, toSupplierDTO(r))
		}
		spRows, err := s.q.ListSupplierProductsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		supplierProducts := make([]supplierProductDTO, 0, len(spRows))
		for _, r := range spRows {
			supplierProducts = append(supplierProducts, supplierProductDTO{
				ID: r.ID.String(), RestaurantID: r.RestaurantID.String(),
				SupplierID: r.SupplierID.String(), SupplierName: r.SupplierName,
				IngredientID: optionalUUIDPtr(r.IngredientID), IngredientName: r.IngredientName,
				CatalogProductID: optionalUUIDPtr(r.CatalogProductID), SupplierSku: r.SupplierSku,
				Description: r.Description, PackSize: formatNumeric(r.PackSize),
				PackUnit: r.PackUnit, BaseQtyPerPack: formatNumeric(r.BaseQtyPerPack),
				VatRateBps: r.VatRateBps, DiscountBps: r.DiscountBps,
				YieldBpsOverride: r.YieldBpsOverride, StorageState: r.StorageState,
				SpecGrade: r.SpecGrade, Active: r.Active,
				CreatedAt: r.CreatedAt.UTC(), UpdatedAt: r.UpdatedAt.UTC(),
			})
		}
		phRows, err := s.q.ListPriceHistory(ctx, sqlc.ListPriceHistoryParams{RestaurantID: restID, RowLimit: 500})
		if err != nil {
			return nil, errInternal(err)
		}
		priceHistory := make([]priceHistoryDTO, 0, len(phRows))
		for _, r := range phRows {
			priceHistory = append(priceHistory, toPriceHistoryDTO(sqlc.SupplierPriceHistory{
				ID: r.ID, RestaurantID: r.RestaurantID, SupplierID: r.SupplierID,
				SupplierProductID: r.SupplierProductID, IngredientID: r.IngredientID,
				ObservedAt: r.ObservedAt, PriceCents: r.PriceCents, Currency: r.Currency,
				PackSize: r.PackSize, PackUnit: r.PackUnit, BaseQtyPerPack: r.BaseQtyPerPack,
				VatRateBps: r.VatRateBps, DiscountBps: r.DiscountBps,
				DeliveryFeeCents: r.DeliveryFeeCents, SourceType: r.SourceType,
				SourceRef: r.SourceRef, IdempotencyKey: r.IdempotencyKey, CreatedAt: r.CreatedAt,
			}, r.SupplierName, r.IngredientName, r.BaseUnit))
		}
		prRows, err := s.q.ListPurchaseRecords(ctx, sqlc.ListPurchaseRecordsParams{RestaurantID: restID, Limit: 100})
		if err != nil {
			return nil, errInternal(err)
		}
		purchases := make([]purchaseRecordDTO, 0, len(prRows))
		for _, r := range prRows {
			items, _ := loadPurchaseItemsDTO(ctx, s.q, r.ID)
			purchases = append(purchases, toPurchaseDTO(sqlc.PurchaseRecord{
				ID: r.ID, RestaurantID: r.RestaurantID, SupplierID: r.SupplierID, Status: r.Status,
				InvoiceReference: r.InvoiceReference, Currency: r.Currency, OrderedAt: r.OrderedAt,
				DeliveredAt: r.DeliveredAt, SubtotalCents: r.SubtotalCents, DiscountCents: r.DiscountCents,
				DeliveryFeeCents: r.DeliveryFeeCents, VatCents: r.VatCents, TotalCents: r.TotalCents,
				SourceDocumentHash: r.SourceDocumentHash, Notes: r.Notes, IdempotencyKey: r.IdempotencyKey,
				CreatedBy: r.CreatedBy, CreatedAt: r.CreatedAt, UpdatedAt: r.UpdatedAt,
			}, r.SupplierName, items))
		}
		salesSpec, _ := lookupAnalyticsView("sales_daily")
		rawSalesDaily, err := s.execApprovedViewQuery(ctx, salesSpec, []uuid.UUID{restID}, &fromStr, &toStr, 366)
		if err != nil {
			return nil, errInternal(err)
		}
		salesDaily := make([]any, 0, len(rawSalesDaily))
		for _, sr := range rawSalesDaily {
			salesDaily = append(salesDaily, sr)
		}
		now := time.Now().UTC()
		cursor := now.Format(time.RFC3339Nano)
		_, _ = s.q.UpsertSyncCursor(ctx, sqlc.UpsertSyncCursorParams{
			RestaurantID: restID, StreamName: "snapshot", CursorValue: cursor,
		})
		return &struct{ Body aiSyncSnapshotDTO }{Body: aiSyncSnapshotDTO{
			RestaurantID: rest.ID.String(), RestaurantName: rest.Name,
			Currency: rest.Currency, Timezone: rest.Timezone,
			Cursor: cursor, GeneratedAt: now,
			Ingredients: ings, InventoryPositions: positions, Recipes: recipes,
			Suppliers: suppliers, SupplierProducts: supplierProducts,
			PriceHistory: priceHistory, RecentPurchases: purchases, SalesDaily: salesDaily,
		}}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "submitAISyncOperation",
		Method:      http.MethodPost,
		Path:        "/api/v1/ai-sync/operations",
		Summary:     "Apply an approved, idempotent operational write from the local AI workstation",
		Tags:        []string{"ai-sync"},
	}, func(ctx context.Context, input *struct {
		Body struct {
			RestaurantID   string          `json:"restaurant_id"`
			IdempotencyKey string          `json:"idempotency_key"`
			OperationType  string          `json:"operation_type"`
			Payload        json.RawMessage `json:"payload"`
		}
	}) (*struct{ Body aiSyncOperationDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.Body.RestaurantID, "restaurant_id")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID, adminRole...)
		if err != nil {
			return nil, err
		}
		idemKey := trimmed(input.Body.IdempotencyKey)
		if idemKey == "" {
			return nil, errUnprocessable("idempotency_key is required")
		}
		opType := strings.ToLower(trimmed(input.Body.OperationType))
		var out aiSyncOperationDTO
		txErr := s.tx(ctx, func(_ pgx.Tx, q *sqlc.Queries) error {
			if existing, err := q.GetSyncOperationByIdempotencyKey(ctx, idemKey); err == nil {
				if existing.RestaurantID != restID {
					return errConflict("idempotency_key already used for another restaurant")
				}
				out = toAISyncOpDTO(existing)
				return nil
			} else if !errors.Is(err, pgx.ErrNoRows) {
				return err
			}

			var resultRef string
			switch opType {
			case "stock_movement":
				var p stockMovementInput
				if err := json.Unmarshal(input.Body.Payload, &p); err != nil {
					return errUnprocessable("invalid stock_movement payload")
				}
				if trimmed(p.IdempotencyKey) == "" {
					p.IdempotencyKey = "sync:" + idemKey
				}
				if trimmed(p.SourceType) == "" {
					p.SourceType = "ai_sync"
				}
				mov, _, err := s.recordStockMovementTx(ctx, q, restID, user.UserID, p)
				if err != nil {
					return err
				}
				resultRef = mov.ID
			case "price_observation":
				var p priceObservationInput
				if err := json.Unmarshal(input.Body.Payload, &p); err != nil {
					return errUnprocessable("invalid price_observation payload")
				}
				if trimmed(p.IdempotencyKey) == "" {
					p.IdempotencyKey = "sync:" + idemKey
				}
				if trimmed(p.SourceType) == "" {
					p.SourceType = "ai_sync"
				}
				obs, _, err := s.createPriceObservationTx(ctx, q, restID, rest.Currency, p)
				if err != nil {
					return err
				}
				resultRef = obs.ID
			case "purchase_draft":
				var p purchaseCreateInput
				if err := json.Unmarshal(input.Body.Payload, &p); err != nil {
					return errUnprocessable("invalid purchase_draft payload")
				}
				// High-impact safeguard: AI sync may only submit draft purchases;
				// confirming/receiving orders stays a human-approved operation.
				p.Status = "draft"
				if trimmed(p.IdempotencyKey) == "" {
					p.IdempotencyKey = "sync:" + idemKey
				}
				rec, _, err := s.createPurchaseRecordTx(ctx, q, *rest, user.UserID, p)
				if err != nil {
					return err
				}
				resultRef = rec.ID
			default:
				return errUnprocessable("unsupported operation_type: must be stock_movement, price_observation, or purchase_draft")
			}

			rawPayload := input.Body.Payload
			if len(rawPayload) == 0 {
				rawPayload = json.RawMessage(`{}`)
			}
			op, err := q.CreateSyncOperation(ctx, sqlc.CreateSyncOperationParams{
				RestaurantID: restID, IdempotencyKey: idemKey, OperationType: opType,
				Payload: rawPayload, Status: "applied", ResultRef: resultRef,
				CreatedBy: uuidFromPtr(strPtr(user.UserID.String())),
			})
			if err != nil {
				return err
			}
			out = toAISyncOpDTO(op)
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body aiSyncOperationDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getAISyncStatus",
		Method:      http.MethodGet,
		Path:        "/api/v1/ai-sync/status",
		Summary:     "Get sync cursors and recent AI-submitted operations",
		Tags:        []string{"ai-sync"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `query:"restaurantId"`
	}) (*struct{ Body aiSyncStatusDTO }, error) {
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
		cursors, err := s.q.ListSyncCursors(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		ops, err := s.q.ListSyncOperations(ctx, sqlc.ListSyncOperationsParams{RestaurantID: restID, Limit: 50})
		if err != nil {
			return nil, errInternal(err)
		}
		cOut := make([]aiSyncCursorDTO, 0, len(cursors))
		for _, c := range cursors {
			cOut = append(cOut, aiSyncCursorDTO{
				RestaurantID: c.RestaurantID.String(), StreamName: c.StreamName,
				CursorValue: c.CursorValue, LastSyncedAt: c.LastSyncedAt.UTC(),
			})
		}
		oOut := make([]aiSyncOperationDTO, 0, len(ops))
		for _, op := range ops {
			oOut = append(oOut, toAISyncOpDTO(op))
		}
		return &struct{ Body aiSyncStatusDTO }{Body: aiSyncStatusDTO{
			RestaurantID: restID.String(), Cursors: cOut, Operations: oOut,
		}}, nil
	})
}

func strPtr(s string) *string { return &s }

func toAISyncOpDTO(op sqlc.AiSyncOperation) aiSyncOperationDTO {
	return aiSyncOperationDTO{
		ID: op.ID.String(), RestaurantID: op.RestaurantID.String(),
		IdempotencyKey: op.IdempotencyKey, OperationType: op.OperationType,
		Status: op.Status, ResultRef: op.ResultRef, ErrorDetail: op.ErrorDetail,
		CreatedAt: op.CreatedAt.UTC(),
	}
}

func (s *server) execApprovedViewQuery(
	ctx context.Context,
	spec analyticsViewSpec,
	restIDs []uuid.UUID,
	fromPtr, toPtr *string,
	limit int,
) ([]map[string]any, error) {
	// spec.Name and spec.DateColumn come exclusively from approvedAnalyticsViews.
	args := []any{restIDs}
	sql := fmt.Sprintf("SELECT * FROM analytics.%s WHERE restaurant_id = ANY($1)", spec.Name)
	idx := 2
	if spec.DateColumn != "" && fromPtr != nil {
		sql += fmt.Sprintf(" AND %s >= $%d", spec.DateColumn, idx)
		args = append(args, *fromPtr)
		idx++
	}
	if spec.DateColumn != "" && toPtr != nil {
		sql += fmt.Sprintf(" AND %s <= $%d", spec.DateColumn, idx)
		args = append(args, *toPtr)
		idx++
	}
	if spec.DateColumn != "" {
		sql += fmt.Sprintf(" ORDER BY %s DESC", spec.DateColumn)
	}
	sql += fmt.Sprintf(" LIMIT $%d", idx)
	args = append(args, limit)

	rows, err := s.pool.Query(ctx, sql, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	fields := rows.FieldDescriptions()
	result := make([]map[string]any, 0)
	for rows.Next() {
		vals, err := rows.Values()
		if err != nil {
			return nil, err
		}
		entry := make(map[string]any, len(fields))
		for i, fd := range fields {
			v := vals[i]
			switch x := v.(type) {
			case [16]byte:
				entry[string(fd.Name)] = uuid.UUID(x).String()
			case pgtype.Numeric:
				entry[string(fd.Name)] = formatNumeric(x)
			case time.Time:
				entry[string(fd.Name)] = x.UTC().Format(time.RFC3339)
			case []byte:
				entry[string(fd.Name)] = string(x)
			default:
				entry[string(fd.Name)] = x
			}
		}
		result = append(result, entry)
	}
	return result, rows.Err()
}
