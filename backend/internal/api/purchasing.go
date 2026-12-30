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
	"pos-platform/backend/internal/money"
)

type catalogProductDTO struct {
	ID             string    `json:"id"`
	OrganizationID string    `json:"organization_id"`
	Name           string    `json:"name"`
	Category       string    `json:"category"`
	Brand          string    `json:"brand"`
	Barcode        string    `json:"barcode"`
	Specification  string    `json:"specification"`
	StorageState   string    `json:"storage_state"`
	BaseUnit       string    `json:"base_unit"`
	Notes          string    `json:"notes"`
	CreatedAt      time.Time `json:"created_at"`
}

type supplierDTO struct {
	ID                         string    `json:"id"`
	RestaurantID               string    `json:"restaurant_id"`
	Name                       string    `json:"name"`
	TaxID                      string    `json:"tax_id"`
	Email                      string    `json:"email"`
	Phone                      string    `json:"phone"`
	LeadTimeDays               int32     `json:"lead_time_days"`
	MinOrderCents              int64     `json:"min_order_cents"`
	DeliveryFeeCents           int64     `json:"delivery_fee_cents"`
	FreeDeliveryThresholdCents *int64    `json:"free_delivery_threshold_cents"`
	DeliveryDays               []int16   `json:"delivery_days"`
	PaymentTerms               string    `json:"payment_terms"`
	Active                     bool      `json:"active"`
	CreatedAt                  time.Time `json:"created_at"`
	UpdatedAt                  time.Time `json:"updated_at"`
}

type supplierInputBody struct {
	Name                       string  `json:"name"`
	TaxID                      string  `json:"tax_id,omitempty"`
	Email                      string  `json:"email,omitempty"`
	Phone                      string  `json:"phone,omitempty"`
	LeadTimeDays               int32   `json:"lead_time_days,omitempty"`
	MinOrderCents              int64   `json:"min_order_cents,omitempty"`
	DeliveryFeeCents           int64   `json:"delivery_fee_cents,omitempty"`
	FreeDeliveryThresholdCents *int64  `json:"free_delivery_threshold_cents,omitempty"`
	DeliveryDays               []int16 `json:"delivery_days,omitempty"`
	PaymentTerms               string  `json:"payment_terms,omitempty"`
	Active                     *bool   `json:"active,omitempty"`
}

type supplierProductDTO struct {
	ID               string    `json:"id"`
	RestaurantID     string    `json:"restaurant_id"`
	SupplierID       string    `json:"supplier_id"`
	SupplierName     string    `json:"supplier_name,omitempty"`
	IngredientID     *string   `json:"ingredient_id"`
	IngredientName   string    `json:"ingredient_name,omitempty"`
	CatalogProductID *string   `json:"catalog_product_id"`
	SupplierSku      string    `json:"supplier_sku"`
	Description      string    `json:"description"`
	PackSize         string    `json:"pack_size"`
	PackUnit         string    `json:"pack_unit"`
	BaseQtyPerPack   string    `json:"base_qty_per_pack"`
	VatRateBps       int32     `json:"vat_rate_bps"`
	DiscountBps      int32     `json:"discount_bps"`
	YieldBpsOverride *int32    `json:"yield_bps_override"`
	StorageState     string    `json:"storage_state"`
	SpecGrade        string    `json:"spec_grade"`
	Active           bool      `json:"active"`
	CreatedAt        time.Time `json:"created_at"`
	UpdatedAt        time.Time `json:"updated_at"`
}

type purchaseItemDTO struct {
	ID                string  `json:"id"`
	SupplierProductID *string `json:"supplier_product_id"`
	IngredientID      string  `json:"ingredient_id"`
	IngredientName    string  `json:"ingredient_name"`
	Description       string  `json:"description"`
	PackCount         string  `json:"pack_count"`
	PackSize          string  `json:"pack_size"`
	PackUnit          string  `json:"pack_unit"`
	BaseQuantity      string  `json:"base_quantity"`
	UnitPriceCents    int64   `json:"unit_price_cents"`
	DiscountBps       int32   `json:"discount_bps"`
	VatRateBps        int32   `json:"vat_rate_bps"`
	VatCents          int64   `json:"vat_cents"`
	LineTotalCents    int64   `json:"line_total_cents"`
}

type purchaseRecordDTO struct {
	ID                 string            `json:"id"`
	RestaurantID       string            `json:"restaurant_id"`
	SupplierID         string            `json:"supplier_id"`
	SupplierName       string            `json:"supplier_name"`
	Status             string            `json:"status"`
	InvoiceReference   string            `json:"invoice_reference"`
	Currency           string            `json:"currency"`
	OrderedAt          *time.Time        `json:"ordered_at"`
	DeliveredAt        *time.Time        `json:"delivered_at"`
	SubtotalCents      int64             `json:"subtotal_cents"`
	DiscountCents      int64             `json:"discount_cents"`
	DeliveryFeeCents   int64             `json:"delivery_fee_cents"`
	VatCents           int64             `json:"vat_cents"`
	TotalCents         int64             `json:"total_cents"`
	SourceDocumentHash string            `json:"source_document_hash"`
	Notes              string            `json:"notes"`
	IdempotencyKey     string            `json:"idempotency_key"`
	CreatedAt          time.Time         `json:"created_at"`
	Items              []purchaseItemDTO `json:"items"`
}

type priceHistoryDTO struct {
	ID                string    `json:"id"`
	RestaurantID      string    `json:"restaurant_id"`
	SupplierID        string    `json:"supplier_id"`
	SupplierName      string    `json:"supplier_name,omitempty"`
	SupplierProductID *string   `json:"supplier_product_id"`
	IngredientID      string    `json:"ingredient_id"`
	IngredientName    string    `json:"ingredient_name,omitempty"`
	BaseUnit          string    `json:"base_unit,omitempty"`
	ObservedAt        time.Time `json:"observed_at"`
	PriceCents        int64     `json:"price_cents"`
	Currency          string    `json:"currency"`
	PackSize          string    `json:"pack_size"`
	PackUnit          string    `json:"pack_unit"`
	BaseQtyPerPack    string    `json:"base_qty_per_pack"`
	VatRateBps        int32     `json:"vat_rate_bps"`
	DiscountBps       int32     `json:"discount_bps"`
	DeliveryFeeCents  int64     `json:"delivery_fee_cents"`
	SourceType        string    `json:"source_type"`
	SourceRef         string    `json:"source_ref"`
	IdempotencyKey    string    `json:"idempotency_key"`
}

type priceObservationInput struct {
	SupplierID        string     `json:"supplier_id"`
	SupplierProductID *string    `json:"supplier_product_id,omitempty"`
	IngredientID      string     `json:"ingredient_id"`
	ObservedAt        *time.Time `json:"observed_at,omitempty"`
	PriceCents        int64      `json:"price_cents"`
	Currency          string     `json:"currency,omitempty"`
	PackSize          string     `json:"pack_size"`
	PackUnit          string     `json:"pack_unit"`
	BaseQtyPerPack    string     `json:"base_qty_per_pack"`
	VatRateBps        int32      `json:"vat_rate_bps"`
	DiscountBps       int32      `json:"discount_bps,omitempty"`
	DeliveryFeeCents  int64      `json:"delivery_fee_cents,omitempty"`
	SourceType        string     `json:"source_type,omitempty"`
	SourceRef         string     `json:"source_ref,omitempty"`
	IdempotencyKey    string     `json:"idempotency_key"`
}

type purchaseItemInput struct {
	SupplierProductID *string `json:"supplier_product_id,omitempty"`
	IngredientID      string  `json:"ingredient_id"`
	Description       string  `json:"description,omitempty"`
	PackCount         string  `json:"pack_count"`
	PackSize          string  `json:"pack_size"`
	PackUnit          string  `json:"pack_unit"`
	BaseQuantity      string  `json:"base_quantity"`
	UnitPriceCents    int64   `json:"unit_price_cents"`
	DiscountBps       int32   `json:"discount_bps,omitempty"`
	VatRateBps        int32   `json:"vat_rate_bps"`
}

type purchaseCreateInput struct {
	SupplierID         string              `json:"supplier_id"`
	Status             string              `json:"status,omitempty"`
	InvoiceReference   string              `json:"invoice_reference,omitempty"`
	Currency           string              `json:"currency,omitempty"`
	OrderedAt          *time.Time          `json:"ordered_at,omitempty"`
	DeliveredAt        *time.Time          `json:"delivered_at,omitempty"`
	DeliveryFeeCents   int64               `json:"delivery_fee_cents,omitempty"`
	SourceDocumentHash string              `json:"source_document_hash,omitempty"`
	Notes              string              `json:"notes,omitempty"`
	IdempotencyKey     string              `json:"idempotency_key"`
	Items              []purchaseItemInput `json:"items"`
}

func (s *server) createPriceObservationTx(ctx context.Context, q *sqlc.Queries, restID uuid.UUID, defaultCurrency string, in priceObservationInput) (priceHistoryDTO, bool, error) {
	idemKey := trimmed(in.IdempotencyKey)
	if idemKey == "" {
		return priceHistoryDTO{}, false, errUnprocessable("idempotency_key is required")
	}
	if existing, err := q.GetPriceObservationByIdempotencyKey(ctx, idemKey); err == nil {
		if existing.RestaurantID != restID {
			return priceHistoryDTO{}, false, errConflict("idempotency_key already used for another restaurant")
		}
		return toPriceHistoryDTO(existing, "", "", ""), true, nil
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return priceHistoryDTO{}, false, err
	}

	supID, err := parseUUID(in.SupplierID, "supplier_id")
	if err != nil {
		return priceHistoryDTO{}, false, err
	}
	sup, err := q.GetSupplier(ctx, sqlc.GetSupplierParams{ID: supID, RestaurantID: restID})
	if err != nil {
		return priceHistoryDTO{}, false, mapDBError(err, "supplier not found")
	}
	ingID, err := parseUUID(in.IngredientID, "ingredient_id")
	if err != nil {
		return priceHistoryDTO{}, false, err
	}
	ing, err := q.GetIngredient(ctx, sqlc.GetIngredientParams{ID: ingID, RestaurantID: restID})
	if err != nil {
		return priceHistoryDTO{}, false, mapDBError(err, "ingredient not found")
	}
	spID, err := parseOptionalUUIDPtr(in.SupplierProductID, "supplier_product_id")
	if err != nil {
		return priceHistoryDTO{}, false, err
	}
	packSize, err := parseNumeric(in.PackSize, "pack_size")
	if err != nil || numericSign(packSize) <= 0 {
		return priceHistoryDTO{}, false, errUnprocessable("pack_size must be positive")
	}
	baseQty, err := parseNumeric(in.BaseQtyPerPack, "base_qty_per_pack")
	if err != nil || numericSign(baseQty) <= 0 {
		return priceHistoryDTO{}, false, errUnprocessable("base_qty_per_pack must be positive")
	}
	packUnit := strings.ToLower(trimmed(in.PackUnit))
	if !validBaseUnits[packUnit] {
		return priceHistoryDTO{}, false, errUnprocessable("pack_unit must be one of kg, g, l, ml, unit")
	}
	if in.PriceCents < 0 || in.DeliveryFeeCents < 0 {
		return priceHistoryDTO{}, false, errUnprocessable("price_cents and delivery_fee_cents must be non-negative")
	}
	if in.VatRateBps < 0 || in.VatRateBps > 10000 || in.DiscountBps < 0 || in.DiscountBps > 10000 {
		return priceHistoryDTO{}, false, errUnprocessable("vat_rate_bps and discount_bps must be between 0 and 10000")
	}
	currency := strings.ToUpper(trimmed(in.Currency))
	if currency == "" {
		currency = defaultCurrency
	}
	obsAt := time.Now().UTC()
	if in.ObservedAt != nil {
		obsAt = in.ObservedAt.UTC()
	}
	srcType := trimmed(in.SourceType)
	if srcType == "" {
		srcType = "manual"
	}
	row, err := q.CreatePriceObservation(ctx, sqlc.CreatePriceObservationParams{
		RestaurantID: restID, SupplierID: supID, SupplierProductID: spID, IngredientID: ingID,
		ObservedAt: obsAt, PriceCents: in.PriceCents, Currency: currency,
		PackSize: packSize, PackUnit: packUnit, BaseQtyPerPack: baseQty,
		VatRateBps: in.VatRateBps, DiscountBps: in.DiscountBps, DeliveryFeeCents: in.DeliveryFeeCents,
		SourceType: srcType, SourceRef: trimmed(in.SourceRef), IdempotencyKey: idemKey,
	})
	if err != nil {
		return priceHistoryDTO{}, false, err
	}
	return toPriceHistoryDTO(row, sup.Name, ing.Name, ing.BaseUnit), false, nil
}

func (s *server) createPurchaseRecordTx(
	ctx context.Context,
	q *sqlc.Queries,
	rest sqlc.Restaurant,
	userID uuid.UUID,
	in purchaseCreateInput,
) (purchaseRecordDTO, bool, error) {
	idemKey := trimmed(in.IdempotencyKey)
	if idemKey == "" {
		return purchaseRecordDTO{}, false, errUnprocessable("idempotency_key is required")
	}
	if existing, err := q.GetPurchaseByIdempotencyKey(ctx, idemKey); err == nil {
		if existing.RestaurantID != rest.ID {
			return purchaseRecordDTO{}, false, errConflict("idempotency_key already used for another restaurant")
		}
		sup, _ := q.GetSupplier(ctx, sqlc.GetSupplierParams{ID: existing.SupplierID, RestaurantID: rest.ID})
		items, _ := loadPurchaseItemsDTO(ctx, q, existing.ID)
		return toPurchaseDTO(existing, sup.Name, items), true, nil
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return purchaseRecordDTO{}, false, err
	}

	supID, err := parseUUID(in.SupplierID, "supplier_id")
	if err != nil {
		return purchaseRecordDTO{}, false, err
	}
	sup, err := q.GetSupplier(ctx, sqlc.GetSupplierParams{ID: supID, RestaurantID: rest.ID})
	if err != nil {
		return purchaseRecordDTO{}, false, mapDBError(err, "supplier not found")
	}
	status := strings.ToLower(trimmed(in.Status))
	if status == "" {
		status = "draft"
	}
	if status != "draft" && status != "ordered" && status != "received" && status != "cancelled" {
		return purchaseRecordDTO{}, false, errUnprocessable("invalid purchase status")
	}
	if len(in.Items) == 0 {
		return purchaseRecordDTO{}, false, errUnprocessable("at least one purchase item is required")
	}
	if in.DeliveryFeeCents < 0 {
		return purchaseRecordDTO{}, false, errUnprocessable("delivery_fee_cents must be non-negative")
	}
	currency := strings.ToUpper(trimmed(in.Currency))
	if currency == "" {
		currency = rest.Currency
	}

	type preparedItem struct {
		params     sqlc.InsertPurchaseItemParams
		ing        sqlc.Ingredient
		netUnitRat *big.Rat
	}
	prepared := make([]preparedItem, 0, len(in.Items))
	var subtotalCents, discountCents, vatCents int64
	for _, it := range in.Items {
		ingID, err := parseUUID(it.IngredientID, "ingredient_id")
		if err != nil {
			return purchaseRecordDTO{}, false, err
		}
		ing, err := q.GetIngredient(ctx, sqlc.GetIngredientParams{ID: ingID, RestaurantID: rest.ID})
		if err != nil {
			return purchaseRecordDTO{}, false, mapDBError(err, "ingredient not found")
		}
		spID, err := parseOptionalUUIDPtr(it.SupplierProductID, "supplier_product_id")
		if err != nil {
			return purchaseRecordDTO{}, false, err
		}
		packCount, err := parseNumeric(it.PackCount, "pack_count")
		if err != nil || numericSign(packCount) <= 0 {
			return purchaseRecordDTO{}, false, errUnprocessable("pack_count must be positive")
		}
		packSize, err := parseNumeric(it.PackSize, "pack_size")
		if err != nil || numericSign(packSize) <= 0 {
			return purchaseRecordDTO{}, false, errUnprocessable("pack_size must be positive")
		}
		baseQty, err := parseNumeric(it.BaseQuantity, "base_quantity")
		if err != nil || numericSign(baseQty) <= 0 {
			return purchaseRecordDTO{}, false, errUnprocessable("base_quantity must be positive")
		}
		packUnit := strings.ToLower(trimmed(it.PackUnit))
		if !validBaseUnits[packUnit] {
			return purchaseRecordDTO{}, false, errUnprocessable("pack_unit must be one of kg, g, l, ml, unit")
		}
		if it.UnitPriceCents < 0 {
			return purchaseRecordDTO{}, false, errUnprocessable("unit_price_cents must be non-negative")
		}
		if it.DiscountBps < 0 || it.DiscountBps > 10000 || it.VatRateBps < 0 || it.VatRateBps > 10000 {
			return purchaseRecordDTO{}, false, errUnprocessable("discount_bps and vat_rate_bps must be between 0 and 10000")
		}
		// Exact rational math (prices are VAT-inclusive integer cents per pack).
		grossRat := new(big.Rat).Mul(numericToRat(packCount), big.NewRat(it.UnitPriceCents, 1))
		grossCents := roundRatToInt64(grossRat)
		discRat := new(big.Rat).Mul(big.NewRat(grossCents, 1), big.NewRat(int64(it.DiscountBps), 10000))
		lineDisc := roundRatToInt64(discRat)
		lineTotal := grossCents - lineDisc
		lineVat := money.VatIncluded(lineTotal, it.VatRateBps)
		subtotalCents += grossCents
		discountCents += lineDisc
		vatCents += lineVat

		unitCostBase := new(big.Rat).Quo(big.NewRat(lineTotal, 1), numericToRat(baseQty))
		prepared = append(prepared, preparedItem{
			params: sqlc.InsertPurchaseItemParams{
				SupplierProductID: spID, IngredientID: ingID, Description: trimmed(it.Description),
				PackCount: packCount, PackSize: packSize, PackUnit: packUnit, BaseQuantity: baseQty,
				UnitPriceCents: it.UnitPriceCents, DiscountBps: it.DiscountBps,
				VatRateBps: it.VatRateBps, VatCents: lineVat, LineTotalCents: lineTotal,
			},
			ing:        ing,
			netUnitRat: unitCostBase,
		})
	}
	totalCents := subtotalCents - discountCents + in.DeliveryFeeCents
	var orderedAt, deliveredAt pgtype.Timestamptz
	if in.OrderedAt != nil {
		orderedAt = pgtype.Timestamptz{Time: in.OrderedAt.UTC(), Valid: true}
	}
	if in.DeliveredAt != nil {
		deliveredAt = pgtype.Timestamptz{Time: in.DeliveredAt.UTC(), Valid: true}
	}
	rec, err := q.CreatePurchaseRecord(ctx, sqlc.CreatePurchaseRecordParams{
		RestaurantID: rest.ID, SupplierID: supID, Status: status,
		InvoiceReference: trimmed(in.InvoiceReference), Currency: currency,
		OrderedAt: orderedAt, DeliveredAt: deliveredAt,
		SubtotalCents: subtotalCents, DiscountCents: discountCents,
		DeliveryFeeCents: in.DeliveryFeeCents, VatCents: vatCents, TotalCents: totalCents,
		SourceDocumentHash: trimmed(in.SourceDocumentHash), Notes: trimmed(in.Notes),
		IdempotencyKey: idemKey, CreatedBy: pgtype.UUID{Bytes: userID, Valid: userID != uuid.Nil},
	})
	if err != nil {
		return purchaseRecordDTO{}, false, err
	}
	itemsOut := make([]purchaseItemDTO, 0, len(prepared))
	for idx, p := range prepared {
		p.params.PurchaseID = rec.ID
		item, err := q.InsertPurchaseItem(ctx, p.params)
		if err != nil {
			return purchaseRecordDTO{}, false, err
		}
		itemsOut = append(itemsOut, purchaseItemDTO{
			ID: item.ID.String(), SupplierProductID: optionalUUIDPtr(item.SupplierProductID),
			IngredientID: item.IngredientID.String(), IngredientName: p.ing.Name,
			Description: item.Description, PackCount: formatNumeric(item.PackCount),
			PackSize: formatNumeric(item.PackSize), PackUnit: item.PackUnit,
			BaseQuantity: formatNumeric(item.BaseQuantity), UnitPriceCents: item.UnitPriceCents,
			DiscountBps: item.DiscountBps, VatRateBps: item.VatRateBps,
			VatCents: item.VatCents, LineTotalCents: item.LineTotalCents,
		})
		if status == "received" {
			unitCost := roundRatToInt64(p.netUnitRat)
			occ := rec.CreatedAt
			if deliveredAt.Valid {
				occ = deliveredAt.Time
			}
			if _, _, err := s.recordStockMovementTx(ctx, q, rest.ID, userID, stockMovementInput{
				IngredientID:   item.IngredientID.String(),
				Location:       "main",
				MovementType:   "purchase",
				QuantityDelta:  formatNumeric(item.BaseQuantity),
				Unit:           p.ing.BaseUnit,
				UnitCostCents:  &unitCost,
				Reason:         "purchase received " + rec.InvoiceReference,
				SourceType:     "purchase",
				SourceRef:      rec.ID.String(),
				IdempotencyKey: fmt.Sprintf("purchase:%s:item:%s", rec.ID.String(), item.ID.String()),
				OccurredAt:     &occ,
			}); err != nil {
				return purchaseRecordDTO{}, false, err
			}
			basePerPack := new(big.Rat).Quo(numericToRat(item.BaseQuantity), numericToRat(item.PackCount))
			if _, _, err := s.createPriceObservationTx(ctx, q, rest.ID, currency, priceObservationInput{
				SupplierID:        supID.String(),
				SupplierProductID: optionalUUIDPtr(item.SupplierProductID),
				IngredientID:      item.IngredientID.String(),
				ObservedAt:        &occ,
				PriceCents:        item.UnitPriceCents,
				Currency:          currency,
				PackSize:          formatNumeric(item.PackSize),
				PackUnit:          item.PackUnit,
				BaseQtyPerPack:    formatNumeric(numericFromRat(basePerPack, 6)),
				VatRateBps:        item.VatRateBps,
				DiscountBps:       item.DiscountBps,
				DeliveryFeeCents:  in.DeliveryFeeCents,
				SourceType:        "purchase",
				SourceRef:         fmt.Sprintf("%s#%d", rec.ID.String(), idx),
				IdempotencyKey:    fmt.Sprintf("purchase-price:%s:item:%s", rec.ID.String(), item.ID.String()),
			}); err != nil {
				return purchaseRecordDTO{}, false, err
			}
		}
	}
	return toPurchaseDTO(rec, sup.Name, itemsOut), false, nil
}

func (s *server) registerPurchasing(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listCatalogProducts",
		Method:      http.MethodGet,
		Path:        "/api/v1/catalog-products",
		Summary:     "List canonical organization catalog products",
		Tags:        []string{"purchasing"},
	}, func(ctx context.Context, _ *struct{}) (*struct{ Body []catalogProductDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		rows, err := s.q.ListCatalogProducts(ctx, user.OrganizationID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]catalogProductDTO, 0, len(rows))
		for _, r := range rows {
			out = append(out, catalogProductDTO{
				ID: r.ID.String(), OrganizationID: r.OrganizationID.String(), Name: r.Name,
				Category: r.Category, Brand: r.Brand, Barcode: r.Barcode,
				Specification: r.Specification, StorageState: r.StorageState,
				BaseUnit: r.BaseUnit, Notes: r.Notes, CreatedAt: r.CreatedAt.UTC(),
			})
		}
		return &struct{ Body []catalogProductDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createCatalogProduct",
		Method:        http.MethodPost,
		Path:          "/api/v1/catalog-products",
		Summary:       "Create a canonical catalog product",
		Tags:          []string{"purchasing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		Body struct {
			Name          string `json:"name"`
			Category      string `json:"category,omitempty"`
			Brand         string `json:"brand,omitempty"`
			Barcode       string `json:"barcode,omitempty"`
			Specification string `json:"specification,omitempty"`
			StorageState  string `json:"storage_state,omitempty"`
			BaseUnit      string `json:"base_unit"`
			Notes         string `json:"notes,omitempty"`
		}
	}) (*struct{ Body catalogProductDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		if trimmed(input.Body.Name) == "" {
			return nil, errUnprocessable("name is required")
		}
		unit := strings.ToLower(trimmed(input.Body.BaseUnit))
		if !validBaseUnits[unit] {
			return nil, errUnprocessable("base_unit must be one of kg, g, l, ml, unit")
		}
		state := strings.ToLower(trimmed(input.Body.StorageState))
		if state == "" {
			state = "other"
		}
		if !validStorageStates[state] {
			return nil, errUnprocessable("invalid storage_state")
		}
		r, err := s.q.CreateCatalogProduct(ctx, sqlc.CreateCatalogProductParams{
			OrganizationID: user.OrganizationID, Name: trimmed(input.Body.Name),
			Category: trimmed(input.Body.Category), Brand: trimmed(input.Body.Brand),
			Barcode: trimmed(input.Body.Barcode), Specification: trimmed(input.Body.Specification),
			StorageState: state, BaseUnit: unit, Notes: trimmed(input.Body.Notes),
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body catalogProductDTO }{Body: catalogProductDTO{
			ID: r.ID.String(), OrganizationID: r.OrganizationID.String(), Name: r.Name,
			Category: r.Category, Brand: r.Brand, Barcode: r.Barcode,
			Specification: r.Specification, StorageState: r.StorageState,
			BaseUnit: r.BaseUnit, Notes: r.Notes, CreatedAt: r.CreatedAt.UTC(),
		}}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listSuppliers",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/suppliers",
		Summary:     "List suppliers for a restaurant",
		Tags:        []string{"purchasing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []supplierDTO }, error) {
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
		rows, err := s.q.ListSuppliersByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]supplierDTO, 0, len(rows))
		for _, r := range rows {
			out = append(out, toSupplierDTO(r))
		}
		return &struct{ Body []supplierDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createSupplier",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/suppliers",
		Summary:       "Create a supplier",
		Tags:          []string{"purchasing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         supplierInputBody
	}) (*struct{ Body supplierDTO }, error) {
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
		p, err := validateSupplierInput(restID, input.Body)
		if err != nil {
			return nil, err
		}
		r, err := s.q.CreateSupplier(ctx, p)
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body supplierDTO }{Body: toSupplierDTO(r)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateSupplier",
		Method:      http.MethodPut,
		Path:        "/api/v1/restaurants/{restaurantId}/suppliers/{supplierId}",
		Summary:     "Update a supplier",
		Tags:        []string{"purchasing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		SupplierID   string `path:"supplierId"`
		Body         supplierInputBody
	}) (*struct{ Body supplierDTO }, error) {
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
		supID, err := parseUUID(input.SupplierID, "supplierId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, adminRole...); err != nil {
			return nil, err
		}
		p, err := validateSupplierInput(restID, input.Body)
		if err != nil {
			return nil, err
		}
		r, err := s.q.UpdateSupplier(ctx, sqlc.UpdateSupplierParams{
			ID: supID, RestaurantID: restID, Name: p.Name, TaxID: p.TaxID,
			Email: p.Email, Phone: p.Phone, LeadTimeDays: p.LeadTimeDays,
			MinOrderCents: p.MinOrderCents, DeliveryFeeCents: p.DeliveryFeeCents,
			FreeDeliveryThresholdCents: p.FreeDeliveryThresholdCents,
			DeliveryDays:               p.DeliveryDays, PaymentTerms: p.PaymentTerms, Active: p.Active,
		})
		if err != nil {
			return nil, mapDBError(err, "supplier not found")
		}
		return &struct{ Body supplierDTO }{Body: toSupplierDTO(r)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listSupplierProducts",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/supplier-products",
		Summary:     "List supplier product SKUs and package definitions",
		Tags:        []string{"purchasing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []supplierProductDTO }, error) {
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
		rows, err := s.q.ListSupplierProductsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]supplierProductDTO, 0, len(rows))
		for _, r := range rows {
			out = append(out, supplierProductDTO{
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
		return &struct{ Body []supplierProductDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createSupplierProduct",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/supplier-products",
		Summary:       "Create a supplier product SKU mapping",
		Tags:          []string{"purchasing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			SupplierID       string  `json:"supplier_id"`
			IngredientID     *string `json:"ingredient_id,omitempty"`
			CatalogProductID *string `json:"catalog_product_id,omitempty"`
			SupplierSku      string  `json:"supplier_sku,omitempty"`
			Description      string  `json:"description"`
			PackSize         string  `json:"pack_size"`
			PackUnit         string  `json:"pack_unit"`
			BaseQtyPerPack   string  `json:"base_qty_per_pack"`
			VatRateBps       int32   `json:"vat_rate_bps"`
			DiscountBps      int32   `json:"discount_bps,omitempty"`
			YieldBpsOverride *int32  `json:"yield_bps_override,omitempty"`
			StorageState     string  `json:"storage_state,omitempty"`
			SpecGrade        string  `json:"spec_grade,omitempty"`
			Active           *bool   `json:"active,omitempty"`
		}
	}) (*struct{ Body supplierProductDTO }, error) {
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
		supID, err := parseUUID(input.Body.SupplierID, "supplier_id")
		if err != nil {
			return nil, err
		}
		ingID, err := parseOptionalUUIDPtr(input.Body.IngredientID, "ingredient_id")
		if err != nil {
			return nil, err
		}
		catID, err := parseOptionalUUIDPtr(input.Body.CatalogProductID, "catalog_product_id")
		if err != nil {
			return nil, err
		}
		if trimmed(input.Body.Description) == "" {
			return nil, errUnprocessable("description is required")
		}
		packSize, err := parseNumeric(input.Body.PackSize, "pack_size")
		if err != nil || numericSign(packSize) <= 0 {
			return nil, errUnprocessable("pack_size must be positive")
		}
		baseQty, err := parseNumeric(input.Body.BaseQtyPerPack, "base_qty_per_pack")
		if err != nil || numericSign(baseQty) <= 0 {
			return nil, errUnprocessable("base_qty_per_pack must be positive")
		}
		packUnit := strings.ToLower(trimmed(input.Body.PackUnit))
		if !validBaseUnits[packUnit] {
			return nil, errUnprocessable("pack_unit must be one of kg, g, l, ml, unit")
		}
		state := strings.ToLower(trimmed(input.Body.StorageState))
		if state == "" {
			state = "other"
		}
		if !validStorageStates[state] {
			return nil, errUnprocessable("invalid storage_state")
		}
		active := true
		if input.Body.Active != nil {
			active = *input.Body.Active
		}
		r, err := s.q.CreateSupplierProduct(ctx, sqlc.CreateSupplierProductParams{
			RestaurantID: restID, SupplierID: supID, IngredientID: ingID, CatalogProductID: catID,
			SupplierSku: trimmed(input.Body.SupplierSku), Description: trimmed(input.Body.Description),
			PackSize: packSize, PackUnit: packUnit, BaseQtyPerPack: baseQty,
			VatRateBps: input.Body.VatRateBps, DiscountBps: input.Body.DiscountBps,
			YieldBpsOverride: input.Body.YieldBpsOverride, StorageState: state,
			SpecGrade: trimmed(input.Body.SpecGrade), Active: active,
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body supplierProductDTO }{Body: supplierProductDTO{
			ID: r.ID.String(), RestaurantID: r.RestaurantID.String(), SupplierID: r.SupplierID.String(),
			IngredientID: optionalUUIDPtr(r.IngredientID), CatalogProductID: optionalUUIDPtr(r.CatalogProductID),
			SupplierSku: r.SupplierSku, Description: r.Description,
			PackSize: formatNumeric(r.PackSize), PackUnit: r.PackUnit,
			BaseQtyPerPack: formatNumeric(r.BaseQtyPerPack), VatRateBps: r.VatRateBps,
			DiscountBps: r.DiscountBps, YieldBpsOverride: r.YieldBpsOverride,
			StorageState: r.StorageState, SpecGrade: r.SpecGrade, Active: r.Active,
			CreatedAt: r.CreatedAt.UTC(), UpdatedAt: r.UpdatedAt.UTC(),
		}}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listPurchases",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/purchases",
		Summary:     "List purchase records",
		Tags:        []string{"purchasing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Limit        int    `query:"limit"`
	}) (*struct{ Body []purchaseRecordDTO }, error) {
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
		limit := input.Limit
		if limit <= 0 || limit > 200 {
			limit = 50
		}
		rows, err := s.q.ListPurchaseRecords(ctx, sqlc.ListPurchaseRecordsParams{RestaurantID: restID, Limit: int32(limit)})
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]purchaseRecordDTO, 0, len(rows))
		for _, r := range rows {
			items, err := loadPurchaseItemsDTO(ctx, s.q, r.ID)
			if err != nil {
				return nil, errInternal(err)
			}
			out = append(out, toPurchaseDTO(sqlc.PurchaseRecord{
				ID: r.ID, RestaurantID: r.RestaurantID, SupplierID: r.SupplierID, Status: r.Status,
				InvoiceReference: r.InvoiceReference, Currency: r.Currency, OrderedAt: r.OrderedAt,
				DeliveredAt: r.DeliveredAt, SubtotalCents: r.SubtotalCents, DiscountCents: r.DiscountCents,
				DeliveryFeeCents: r.DeliveryFeeCents, VatCents: r.VatCents, TotalCents: r.TotalCents,
				SourceDocumentHash: r.SourceDocumentHash, Notes: r.Notes, IdempotencyKey: r.IdempotencyKey,
				CreatedBy: r.CreatedBy, CreatedAt: r.CreatedAt, UpdatedAt: r.UpdatedAt,
			}, r.SupplierName, items))
		}
		return &struct{ Body []purchaseRecordDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createPurchase",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/purchases",
		Summary:       "Create a purchase record; when received, atomically posts stock movements and price observations",
		Tags:          []string{"purchasing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         purchaseCreateInput
	}) (*struct{ Body purchaseRecordDTO }, error) {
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
		rest, err := s.authorizeRestaurant(ctx, user, restID, adminRole...)
		if err != nil {
			return nil, err
		}
		var result purchaseRecordDTO
		txErr := s.tx(ctx, func(_ pgx.Tx, q *sqlc.Queries) error {
			var err error
			result, _, err = s.createPurchaseRecordTx(ctx, q, *rest, user.UserID, input.Body)
			return err
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body purchaseRecordDTO }{Body: result}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listPriceHistory",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/price-history",
		Summary:     "List historical supplier price observations",
		Tags:        []string{"purchasing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		IngredientID string `query:"ingredientId"`
		SupplierID   string `query:"supplierId"`
		Limit        int    `query:"limit"`
	}) (*struct{ Body []priceHistoryDTO }, error) {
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
		var ingFilter, supFilter pgtype.UUID
		if s := trimmed(input.IngredientID); s != "" {
			id, err := parseUUID(s, "ingredientId")
			if err != nil {
				return nil, err
			}
			ingFilter = pgtype.UUID{Bytes: id, Valid: true}
		}
		if s := trimmed(input.SupplierID); s != "" {
			id, err := parseUUID(s, "supplierId")
			if err != nil {
				return nil, err
			}
			supFilter = pgtype.UUID{Bytes: id, Valid: true}
		}
		limit := input.Limit
		if limit <= 0 || limit > 500 {
			limit = 100
		}
		rows, err := s.q.ListPriceHistory(ctx, sqlc.ListPriceHistoryParams{
			RestaurantID: restID, IngredientID: ingFilter, SupplierID: supFilter, RowLimit: int32(limit),
		})
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]priceHistoryDTO, 0, len(rows))
		for _, r := range rows {
			out = append(out, toPriceHistoryDTO(sqlc.SupplierPriceHistory{
				ID: r.ID, RestaurantID: r.RestaurantID, SupplierID: r.SupplierID,
				SupplierProductID: r.SupplierProductID, IngredientID: r.IngredientID,
				ObservedAt: r.ObservedAt, PriceCents: r.PriceCents, Currency: r.Currency,
				PackSize: r.PackSize, PackUnit: r.PackUnit, BaseQtyPerPack: r.BaseQtyPerPack,
				VatRateBps: r.VatRateBps, DiscountBps: r.DiscountBps,
				DeliveryFeeCents: r.DeliveryFeeCents, SourceType: r.SourceType,
				SourceRef: r.SourceRef, IdempotencyKey: r.IdempotencyKey, CreatedAt: r.CreatedAt,
			}, r.SupplierName, r.IngredientName, r.BaseUnit))
		}
		return &struct{ Body []priceHistoryDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createPriceObservation",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/price-observations",
		Summary:       "Record an idempotent supplier price observation",
		Tags:          []string{"purchasing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         priceObservationInput
	}) (*struct{ Body priceHistoryDTO }, error) {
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
		rest, err := s.authorizeRestaurant(ctx, user, restID, adminRole...)
		if err != nil {
			return nil, err
		}
		var result priceHistoryDTO
		txErr := s.tx(ctx, func(_ pgx.Tx, q *sqlc.Queries) error {
			var err error
			result, _, err = s.createPriceObservationTx(ctx, q, restID, rest.Currency, input.Body)
			return err
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body priceHistoryDTO }{Body: result}, nil
	})
}

func validateSupplierInput(restID uuid.UUID, body supplierInputBody) (sqlc.CreateSupplierParams, error) {
	if trimmed(body.Name) == "" {
		return sqlc.CreateSupplierParams{}, errUnprocessable("name is required")
	}
	if body.LeadTimeDays < 0 || body.MinOrderCents < 0 || body.DeliveryFeeCents < 0 {
		return sqlc.CreateSupplierParams{}, errUnprocessable("lead_time_days, min_order_cents and delivery_fee_cents must be non-negative")
	}
	if body.FreeDeliveryThresholdCents != nil && *body.FreeDeliveryThresholdCents < 0 {
		return sqlc.CreateSupplierParams{}, errUnprocessable("free_delivery_threshold_cents must be non-negative")
	}
	days := body.DeliveryDays
	if len(days) == 0 {
		days = []int16{0, 1, 2, 3, 4}
	}
	for _, d := range days {
		if d < 0 || d > 6 {
			return sqlc.CreateSupplierParams{}, errUnprocessable("delivery_days values must be between 0 and 6")
		}
	}
	active := true
	if body.Active != nil {
		active = *body.Active
	}
	return sqlc.CreateSupplierParams{
		RestaurantID: restID, Name: trimmed(body.Name), TaxID: trimmed(body.TaxID),
		Email: strings.ToLower(trimmed(body.Email)), Phone: trimmed(body.Phone),
		LeadTimeDays: body.LeadTimeDays, MinOrderCents: body.MinOrderCents,
		DeliveryFeeCents: body.DeliveryFeeCents, FreeDeliveryThresholdCents: body.FreeDeliveryThresholdCents,
		DeliveryDays: days, PaymentTerms: trimmed(body.PaymentTerms), Active: active,
	}, nil
}

func toSupplierDTO(r sqlc.Supplier) supplierDTO {
	days := r.DeliveryDays
	if days == nil {
		days = []int16{}
	}
	return supplierDTO{
		ID: r.ID.String(), RestaurantID: r.RestaurantID.String(), Name: r.Name,
		TaxID: r.TaxID, Email: r.Email, Phone: r.Phone, LeadTimeDays: r.LeadTimeDays,
		MinOrderCents: r.MinOrderCents, DeliveryFeeCents: r.DeliveryFeeCents,
		FreeDeliveryThresholdCents: r.FreeDeliveryThresholdCents,
		DeliveryDays:               days, PaymentTerms: r.PaymentTerms, Active: r.Active,
		CreatedAt: r.CreatedAt.UTC(), UpdatedAt: r.UpdatedAt.UTC(),
	}
}

func loadPurchaseItemsDTO(ctx context.Context, q *sqlc.Queries, purchaseID uuid.UUID) ([]purchaseItemDTO, error) {
	rows, err := q.ListPurchaseItems(ctx, purchaseID)
	if err != nil {
		return nil, err
	}
	out := make([]purchaseItemDTO, 0, len(rows))
	for _, r := range rows {
		out = append(out, purchaseItemDTO{
			ID: r.ID.String(), SupplierProductID: optionalUUIDPtr(r.SupplierProductID),
			IngredientID: r.IngredientID.String(), IngredientName: r.IngredientName,
			Description: r.Description, PackCount: formatNumeric(r.PackCount),
			PackSize: formatNumeric(r.PackSize), PackUnit: r.PackUnit,
			BaseQuantity: formatNumeric(r.BaseQuantity), UnitPriceCents: r.UnitPriceCents,
			DiscountBps: r.DiscountBps, VatRateBps: r.VatRateBps,
			VatCents: r.VatCents, LineTotalCents: r.LineTotalCents,
		})
	}
	return out, nil
}

func toPurchaseDTO(r sqlc.PurchaseRecord, supplierName string, items []purchaseItemDTO) purchaseRecordDTO {
	if items == nil {
		items = []purchaseItemDTO{}
	}
	return purchaseRecordDTO{
		ID: r.ID.String(), RestaurantID: r.RestaurantID.String(),
		SupplierID: r.SupplierID.String(), SupplierName: supplierName, Status: r.Status,
		InvoiceReference: r.InvoiceReference, Currency: r.Currency,
		OrderedAt: optionalTime(r.OrderedAt), DeliveredAt: optionalTime(r.DeliveredAt),
		SubtotalCents: r.SubtotalCents, DiscountCents: r.DiscountCents,
		DeliveryFeeCents: r.DeliveryFeeCents, VatCents: r.VatCents, TotalCents: r.TotalCents,
		SourceDocumentHash: r.SourceDocumentHash, Notes: r.Notes,
		IdempotencyKey: r.IdempotencyKey, CreatedAt: r.CreatedAt.UTC(), Items: items,
	}
}

func toPriceHistoryDTO(r sqlc.SupplierPriceHistory, supplierName, ingredientName, baseUnit string) priceHistoryDTO {
	return priceHistoryDTO{
		ID: r.ID.String(), RestaurantID: r.RestaurantID.String(),
		SupplierID: r.SupplierID.String(), SupplierName: supplierName,
		SupplierProductID: optionalUUIDPtr(r.SupplierProductID),
		IngredientID:      r.IngredientID.String(), IngredientName: ingredientName,
		BaseUnit: baseUnit, ObservedAt: r.ObservedAt.UTC(),
		PriceCents: r.PriceCents, Currency: r.Currency,
		PackSize: formatNumeric(r.PackSize), PackUnit: r.PackUnit,
		BaseQtyPerPack: formatNumeric(r.BaseQtyPerPack),
		VatRateBps:     r.VatRateBps, DiscountBps: r.DiscountBps,
		DeliveryFeeCents: r.DeliveryFeeCents, SourceType: r.SourceType,
		SourceRef: r.SourceRef, IdempotencyKey: r.IdempotencyKey,
	}
}
