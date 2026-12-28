package api

import (
	"context"
	"encoding/base64"
	"errors"
	"fmt"
	"net/http"
	"sort"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
	"pos-platform/backend/internal/money"
	"pos-platform/backend/internal/printing"
)

var cashierRoles = []string{"cashier", "waiter", "manager"}

const fiscalDisclaimer = "Documento de desenvolvimento (não fiscal). A emissão de fatura certificada pela AT está pendente de integração com um fornecedor de software certificado."

type billItemDTO struct {
	ID             string    `json:"id"`
	BillID         string    `json:"bill_id"`
	OrderID        *string   `json:"order_id"`
	OrderItemID    *string   `json:"order_item_id"`
	ProductID      *string   `json:"product_id"`
	NamePt         string    `json:"name_pt"`
	NameEn         string    `json:"name_en"`
	Quantity       int       `json:"quantity"`
	UnitPriceCents int64     `json:"unit_price_cents"`
	LineTotalCents int64     `json:"line_total_cents"`
	VatRateBps     int32     `json:"vat_rate_bps"`
	VatCents       int64     `json:"vat_cents"`
	AllocatedCents int64     `json:"allocated_cents"`
	Station        string    `json:"station"`
	Course         string    `json:"course"`
	ModifiersText  string    `json:"modifiers_text"`
	CreatedAt      time.Time `json:"created_at"`
}

type billDiscountDTO struct {
	ID            string    `json:"id"`
	BillID        string    `json:"bill_id"`
	AmountCents   int64     `json:"amount_cents"`
	Reason        string    `json:"reason"`
	CreatedBy     *string   `json:"created_by"`
	CreatedByName *string   `json:"created_by_name"`
	CreatedAt     time.Time `json:"created_at"`
}

type paymentDTO struct {
	ID              string                 `json:"id"`
	BillID          string                 `json:"bill_id"`
	RestaurantID    string                 `json:"restaurant_id"`
	ShiftID         *string                `json:"shift_id"`
	Method          string                 `json:"method"`
	AmountCents     int64                  `json:"amount_cents"`
	TenderedCents   *int64                 `json:"tendered_cents"`
	ChangeCents     int64                  `json:"change_cents"`
	Reference       string                 `json:"reference"`
	RefundedCents   int64                  `json:"refunded_cents"`
	RefundableCents int64                  `json:"refundable_cents"`
	CreatedBy       *string                `json:"created_by"`
	CreatedByName   *string                `json:"created_by_name"`
	CreatedAt       time.Time              `json:"created_at"`
	SessionID       *string                `json:"session_id,omitempty"`
	TableLabel      string                 `json:"table_label,omitempty"`
	Allocations     []paymentAllocationDTO `json:"allocations,omitempty"`
}

type paymentAllocationDTO struct {
	BillItemID  string `json:"bill_item_id"`
	NamePt      string `json:"name_pt"`
	AmountCents int64  `json:"amount_cents"`
}

type refundDTO struct {
	ID            string    `json:"id"`
	PaymentID     string    `json:"payment_id"`
	BillID        string    `json:"bill_id"`
	RestaurantID  string    `json:"restaurant_id"`
	ShiftID       *string   `json:"shift_id"`
	AmountCents   int64     `json:"amount_cents"`
	Reason        string    `json:"reason"`
	AuthorizedBy  string    `json:"authorized_by"`
	CreatedBy     *string   `json:"created_by"`
	CreatedByName *string   `json:"created_by_name"`
	CreatedAt     time.Time `json:"created_at"`
}

type billDetailDTO struct {
	ID             string            `json:"id"`
	RestaurantID   string            `json:"restaurant_id"`
	SessionID      *string           `json:"session_id"`
	OrderID        *string           `json:"order_id"`
	Type           string            `json:"type"`
	Status         string            `json:"status"`
	SubtotalCents  int64             `json:"subtotal_cents"`
	DiscountCents  int64             `json:"discount_cents"`
	VatCents       int64             `json:"vat_cents"`
	TotalCents     int64             `json:"total_cents"`
	PaidCents      int64             `json:"paid_cents"`
	RemainingCents int64             `json:"remaining_cents"`
	TableLabel     string            `json:"table_label"`
	PickupNumber   *int32            `json:"pickup_number"`
	GuestCount     int               `json:"guest_count"`
	CreatedAt      time.Time         `json:"created_at"`
	UpdatedAt      time.Time         `json:"updated_at"`
	ClosedAt       *time.Time        `json:"closed_at"`
	Items          []billItemDTO     `json:"items"`
	Discounts      []billDiscountDTO `json:"discounts"`
	Payments       []paymentDTO      `json:"payments"`
	Refunds        []refundDTO       `json:"refunds"`
}

type billSummaryDTO struct {
	ID             string     `json:"id"`
	RestaurantID   string     `json:"restaurant_id"`
	SessionID      *string    `json:"session_id"`
	OrderID        *string    `json:"order_id"`
	Type           string     `json:"type"`
	Status         string     `json:"status"`
	SubtotalCents  int64      `json:"subtotal_cents"`
	DiscountCents  int64      `json:"discount_cents"`
	VatCents       int64      `json:"vat_cents"`
	TotalCents     int64      `json:"total_cents"`
	PaidCents      int64      `json:"paid_cents"`
	RemainingCents int64      `json:"remaining_cents"`
	TableLabel     string     `json:"table_label"`
	PickupNumber   *int32     `json:"pickup_number"`
	CreatedAt      time.Time  `json:"created_at"`
	UpdatedAt      time.Time  `json:"updated_at"`
	ClosedAt       *time.Time `json:"closed_at"`
}

// lockSessionForBill locks the bill's table session before the bill row so
// orders, merges, separations and payments always acquire locks in the same
// order (sessions -> orders -> bills) and cannot deadlock or race.
func lockSessionForBill(ctx context.Context, tx pgx.Tx, bill sqlc.Bill) error {
	if !bill.SessionID.Valid {
		return nil
	}
	_, err := tx.Exec(ctx, "SELECT id FROM table_sessions WHERE id = $1 FOR UPDATE", optionalUUID(bill.SessionID))
	return err
}

func (s *server) recomputeBill(ctx context.Context, q *sqlc.Queries, billID uuid.UUID) (sqlc.Bill, error) {
	if _, err := q.GetBillForUpdate(ctx, billID); err != nil {
		return sqlc.Bill{}, err
	}
	items, err := q.ListBillItemsByBill(ctx, billID)
	if err != nil {
		return sqlc.Bill{}, err
	}
	discounts, err := q.ListBillDiscountsByBill(ctx, billID)
	if err != nil {
		return sqlc.Bill{}, err
	}
	payments, err := q.ListPaymentsByBill(ctx, billID)
	if err != nil {
		return sqlc.Bill{}, err
	}
	var subtotal int64
	for _, it := range items {
		subtotal += it.LineTotalCents
	}
	var discountTotal int64
	for _, d := range discounts {
		discountTotal += d.AmountCents
	}
	if discountTotal > subtotal {
		discountTotal = subtotal
	}
	total := subtotal - discountTotal
	if total < 0 {
		total = 0
	}
	var vatTotal int64
	for _, line := range computeVatBreakdown(items, total) {
		vatTotal += line.VatCents
	}
	var paid int64
	for _, p := range payments {
		paid += p.AmountCents
	}
	return q.UpdateBillTotals(ctx, sqlc.UpdateBillTotalsParams{
		ID:            billID,
		SubtotalCents: subtotal,
		DiscountCents: discountTotal,
		VatCents:      vatTotal,
		TotalCents:    total,
		PaidCents:     paid,
	})
}

type vatAgg struct {
	rate  int32
	gross int64
}

type billItemLike struct {
	rate int32
	line int64
}

// computeVatBreakdown splits a (possibly discounted) total across VAT rates
// proportionally to each rate's share of the undiscounted subtotal. The split
// is deterministic and always sums exactly to totalCents.
func computeVatBreakdownFrom(entries []billItemLike, totalCents int64) []printing.VatLine {
	grossByRate := map[int32]int64{}
	var subtotal int64
	for _, e := range entries {
		grossByRate[e.rate] += e.line
		subtotal += e.line
	}
	if subtotal <= 0 || totalCents <= 0 {
		return []printing.VatLine{}
	}
	aggs := make([]vatAgg, 0, len(grossByRate))
	for rate, g := range grossByRate {
		aggs = append(aggs, vatAgg{rate: rate, gross: g})
	}
	sort.Slice(aggs, func(i, j int) bool {
		if aggs[i].gross != aggs[j].gross {
			return aggs[i].gross > aggs[j].gross
		}
		return aggs[i].rate < aggs[j].rate
	})
	lines := make([]printing.VatLine, 0, len(aggs))
	var allocated int64
	for _, a := range aggs {
		scaled := a.gross * totalCents / subtotal
		allocated += scaled
		lines = append(lines, printing.VatLine{RateBps: a.rate, GrossCents: scaled})
	}
	if diff := totalCents - allocated; diff != 0 && len(lines) > 0 {
		lines[0].GrossCents += diff
	}
	for i := range lines {
		v := money.VatIncluded(lines[i].GrossCents, lines[i].RateBps)
		lines[i].VatCents = v
		lines[i].NetCents = lines[i].GrossCents - v
	}
	sort.Slice(lines, func(i, j int) bool { return lines[i].RateBps < lines[j].RateBps })
	return lines
}

func computeVatBreakdown(items []sqlc.BillItem, totalCents int64) []printing.VatLine {
	entries := make([]billItemLike, 0, len(items))
	for _, it := range items {
		entries = append(entries, billItemLike{rate: it.VatRateBps, line: it.LineTotalCents})
	}
	return computeVatBreakdownFrom(entries, totalCents)
}

func (s *server) billDetailDTO(ctx context.Context, q *sqlc.Queries, bill sqlc.Bill) (billDetailDTO, error) {
	items, err := q.ListBillItemsByBill(ctx, bill.ID)
	if err != nil {
		return billDetailDTO{}, err
	}
	discounts, err := q.ListBillDiscountsByBill(ctx, bill.ID)
	if err != nil {
		return billDetailDTO{}, err
	}
	payments, err := q.ListPaymentsByBill(ctx, bill.ID)
	if err != nil {
		return billDetailDTO{}, err
	}
	refunds, err := q.ListRefundsByBill(ctx, bill.ID)
	if err != nil {
		return billDetailDTO{}, err
	}
	allocations, err := q.ListBillAllocations(ctx, bill.ID)
	if err != nil {
		return billDetailDTO{}, err
	}
	allocatedByItem := map[uuid.UUID]int64{}
	allocatedByPayment := map[uuid.UUID][]paymentAllocationDTO{}
	for _, a := range allocations {
		allocatedByItem[a.BillItemID] += a.AmountCents
		allocatedByPayment[a.PaymentID] = append(allocatedByPayment[a.PaymentID], paymentAllocationDTO{
			BillItemID: a.BillItemID.String(), NamePt: a.NamePt, AmountCents: a.AmountCents,
		})
	}
	dto := billDetailDTO{
		ID:             bill.ID.String(),
		RestaurantID:   bill.RestaurantID.String(),
		SessionID:      optionalUUIDPtr(bill.SessionID),
		OrderID:        optionalUUIDPtr(bill.OrderID),
		Type:           bill.Type,
		Status:         bill.Status,
		SubtotalCents:  bill.SubtotalCents,
		DiscountCents:  bill.DiscountCents,
		VatCents:       bill.VatCents,
		TotalCents:     bill.TotalCents,
		PaidCents:      bill.PaidCents,
		RemainingCents: maxInt64(bill.TotalCents-bill.PaidCents, 0),
		CreatedAt:      bill.CreatedAt,
		UpdatedAt:      bill.UpdatedAt,
		ClosedAt:       optionalTime(bill.ClosedAt),
		Items:          make([]billItemDTO, 0, len(items)),
		Discounts:      make([]billDiscountDTO, 0, len(discounts)),
		Payments:       make([]paymentDTO, 0, len(payments)),
		Refunds:        make([]refundDTO, 0, len(refunds)),
	}
	for _, it := range items {
		dto.Items = append(dto.Items, billItemDTO{
			ID: it.ID.String(), BillID: it.BillID.String(), OrderID: optionalUUIDPtr(it.OrderID),
			OrderItemID: optionalUUIDPtr(it.OrderItemID), ProductID: optionalUUIDPtr(it.ProductID),
			NamePt: it.NamePt, NameEn: it.NameEn, Quantity: int(it.Quantity),
			UnitPriceCents: it.UnitPriceCents, LineTotalCents: it.LineTotalCents,
			VatRateBps: it.VatRateBps, VatCents: it.VatCents, AllocatedCents: allocatedByItem[it.ID],
			Station: it.Station, Course: it.Course, ModifiersText: it.ModifiersText, CreatedAt: it.CreatedAt,
		})
	}
	for _, d := range discounts {
		dto.Discounts = append(dto.Discounts, billDiscountDTO{
			ID: d.ID.String(), BillID: d.BillID.String(), AmountCents: d.AmountCents,
			Reason: d.Reason, CreatedBy: optionalUUIDPtr(d.CreatedBy), CreatedByName: d.CreatedByName, CreatedAt: d.CreatedAt,
		})
	}
	for _, p := range payments {
		dto.Payments = append(dto.Payments, paymentDTO{
			ID: p.ID.String(), BillID: p.BillID.String(), RestaurantID: p.RestaurantID.String(),
			ShiftID: optionalUUIDPtr(p.ShiftID), Method: p.Method, AmountCents: p.AmountCents,
			TenderedCents: p.TenderedCents, ChangeCents: p.ChangeCents, Reference: p.Reference,
			RefundedCents: p.RefundedCents, RefundableCents: maxInt64(p.AmountCents-p.RefundedCents, 0),
			CreatedBy: optionalUUIDPtr(p.CreatedBy), CreatedByName: p.CreatedByName, CreatedAt: p.CreatedAt,
			Allocations: allocatedByPayment[p.ID],
		})
	}
	for _, r := range refunds {
		dto.Refunds = append(dto.Refunds, refundDTO{
			ID: r.ID.String(), PaymentID: r.PaymentID.String(), BillID: r.BillID.String(),
			RestaurantID: r.RestaurantID.String(), ShiftID: optionalUUIDPtr(r.ShiftID),
			AmountCents: r.AmountCents, Reason: r.Reason, AuthorizedBy: r.AuthorizedBy,
			CreatedBy: optionalUUIDPtr(r.CreatedBy), CreatedByName: r.CreatedByName, CreatedAt: r.CreatedAt,
		})
	}
	if contextRow, err := q.GetBillContext(ctx, bill.ID); err == nil {
		dto.TableLabel = contextRow.TableLabel
		dto.GuestCount = int(contextRow.GuestCount)
		dto.PickupNumber = contextRow.PickupNumber
	}
	return dto, nil
}

func maxInt64(a, b int64) int64 {
	if a > b {
		return a
	}
	return b
}

func (s *server) billSummaryFromRow(bill sqlc.Bill, tableLabel string, orderTableLabel *string, pickupNumber *int32) billSummaryDTO {
	out := billSummaryDTO{
		ID: bill.ID.String(), RestaurantID: bill.RestaurantID.String(),
		SessionID: optionalUUIDPtr(bill.SessionID), OrderID: optionalUUIDPtr(bill.OrderID),
		Type: bill.Type, Status: bill.Status, SubtotalCents: bill.SubtotalCents,
		DiscountCents: bill.DiscountCents, VatCents: bill.VatCents, TotalCents: bill.TotalCents,
		PaidCents: bill.PaidCents, RemainingCents: maxInt64(bill.TotalCents-bill.PaidCents, 0),
		TableLabel: tableLabel, CreatedAt: bill.CreatedAt, UpdatedAt: bill.UpdatedAt, ClosedAt: optionalTime(bill.ClosedAt),
	}
	if out.TableLabel == "" && orderTableLabel != nil {
		out.TableLabel = *orderTableLabel
	}
	if bill.Type == "takeaway" {
		out.PickupNumber = pickupNumber
	}
	return out
}

// --- Cash shifts ------------------------------------------------------------

type cashMovementDTO struct {
	ID           string    `json:"id"`
	ShiftID      string    `json:"shift_id"`
	MovementType string    `json:"movement_type"`
	AmountCents  int64     `json:"amount_cents"`
	Reason       string    `json:"reason"`
	CreatedBy    *string   `json:"created_by"`
	CreatedAt    time.Time `json:"created_at"`
}

type shiftSummaryDTO struct {
	OpeningFloatCents    int64  `json:"opening_float_cents"`
	CashSalesCents       int64  `json:"cash_sales_cents"`
	CashRefundsCents     int64  `json:"cash_refunds_cents"`
	PayInCents           int64  `json:"pay_in_cents"`
	PayOutCents          int64  `json:"pay_out_cents"`
	ExpectedClosingCents int64  `json:"expected_closing_cents"`
	CountedClosingCents  *int64 `json:"counted_closing_cents"`
	DifferenceCents      *int64 `json:"difference_cents"`
}

type shiftDTO struct {
	ID                   string          `json:"id"`
	RestaurantID         string          `json:"restaurant_id"`
	Status               string          `json:"status"`
	OpenedBy             *string         `json:"opened_by"`
	OpenedByName         string          `json:"opened_by_name"`
	OpenedAt             time.Time       `json:"opened_at"`
	OpeningFloatCents    int64           `json:"opening_float_cents"`
	CountedClosingCents  *int64          `json:"counted_closing_cents"`
	ExpectedClosingCents *int64          `json:"expected_closing_cents"`
	DifferenceCents      *int64          `json:"difference_cents"`
	ClosedBy             *string         `json:"closed_by"`
	ClosedByName         string          `json:"closed_by_name"`
	ClosedAt             *time.Time      `json:"closed_at"`
	Notes                string          `json:"notes"`
	Summary              shiftSummaryDTO `json:"summary"`
}

type shiftDetailDTO struct {
	shiftDTO
	Movements []cashMovementDTO `json:"movements"`
	Payments  []paymentDTO      `json:"payments"`
}

func (s *server) shiftSummary(ctx context.Context, q *sqlc.Queries, shift sqlc.CashShift) (shiftSummaryDTO, error) {
	shiftUUID := pgtype.UUID{Bytes: shift.ID, Valid: true}
	cashSales, err := q.SumCashPaymentsForShift(ctx, shiftUUID)
	if err != nil {
		return shiftSummaryDTO{}, err
	}
	cashRefunds, err := q.SumCashRefundsForShift(ctx, shiftUUID)
	if err != nil {
		return shiftSummaryDTO{}, err
	}
	mov, err := q.SumCashMovements(ctx, shift.ID)
	if err != nil {
		return shiftSummaryDTO{}, err
	}
	expected := shift.OpeningFloatCents + cashSales - cashRefunds + mov.PayIn - mov.PayOut
	out := shiftSummaryDTO{
		OpeningFloatCents:    shift.OpeningFloatCents,
		CashSalesCents:       cashSales,
		CashRefundsCents:     cashRefunds,
		PayInCents:           mov.PayIn,
		PayOutCents:          mov.PayOut,
		ExpectedClosingCents: expected,
		CountedClosingCents:  shift.CountedClosingCents,
		DifferenceCents:      shift.DifferenceCents,
	}
	return out, nil
}

func (s *server) shiftDTO(ctx context.Context, q *sqlc.Queries, shift sqlc.CashShift) (shiftDTO, error) {
	summary, err := s.shiftSummary(ctx, q, shift)
	if err != nil {
		return shiftDTO{}, err
	}
	out := shiftDTO{
		ID: shift.ID.String(), RestaurantID: shift.RestaurantID.String(), Status: shift.Status,
		OpenedBy: optionalUUIDPtr(shift.OpenedBy), OpenedAt: shift.OpenedAt,
		OpeningFloatCents: shift.OpeningFloatCents, CountedClosingCents: shift.CountedClosingCents,
		ExpectedClosingCents: shift.ExpectedClosingCents, DifferenceCents: shift.DifferenceCents,
		ClosedBy: optionalUUIDPtr(shift.ClosedBy), ClosedAt: optionalTime(shift.ClosedAt),
		Notes: shift.Notes, Summary: summary,
	}
	if shift.OpenedBy.Valid {
		if u, err := q.GetUser(ctx, optionalUUID(shift.OpenedBy)); err == nil {
			out.OpenedByName = u.Name
		}
	}
	if shift.ClosedBy.Valid {
		if u, err := q.GetUser(ctx, optionalUUID(shift.ClosedBy)); err == nil {
			out.ClosedByName = u.Name
		}
	}
	return out, nil
}

func (s *server) shiftDetailDTO(ctx context.Context, q *sqlc.Queries, shift sqlc.CashShift) (shiftDetailDTO, error) {
	base, err := s.shiftDTO(ctx, q, shift)
	if err != nil {
		return shiftDetailDTO{}, err
	}
	movements, err := q.ListCashMovementsByShift(ctx, shift.ID)
	if err != nil {
		return shiftDetailDTO{}, err
	}
	payments, err := q.ListPaymentsForShift(ctx, pgtype.UUID{Bytes: shift.ID, Valid: true})
	if err != nil {
		return shiftDetailDTO{}, err
	}
	out := shiftDetailDTO{shiftDTO: base, Movements: make([]cashMovementDTO, 0, len(movements)), Payments: make([]paymentDTO, 0, len(payments))}
	for _, m := range movements {
		out.Movements = append(out.Movements, cashMovementDTO{
			ID: m.ID.String(), ShiftID: m.ShiftID.String(), MovementType: m.MovementType,
			AmountCents: m.AmountCents, Reason: m.Reason, CreatedBy: optionalUUIDPtr(m.CreatedBy), CreatedAt: m.CreatedAt,
		})
	}
	for _, p := range payments {
		out.Payments = append(out.Payments, paymentDTO{
			ID: p.ID.String(), BillID: p.BillID.String(), RestaurantID: p.RestaurantID.String(),
			ShiftID: optionalUUIDPtr(p.ShiftID), Method: p.Method, AmountCents: p.AmountCents,
			TenderedCents: p.TenderedCents, ChangeCents: p.ChangeCents, Reference: p.Reference,
			RefundedCents: p.RefundedCents, RefundableCents: maxInt64(p.AmountCents-p.RefundedCents, 0),
			CreatedBy: optionalUUIDPtr(p.CreatedBy), CreatedAt: p.CreatedAt,
		})
	}
	return out, nil
}

func (s *server) registerShifts(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "getCurrentShift",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/shifts/current",
		Summary:     "Get the currently open cash shift, if any",
		Tags:        []string{"shifts"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct {
		Body struct {
			Shift *shiftDetailDTO `json:"shift"`
		}
	}, error) {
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
		out := &struct {
			Body struct {
				Shift *shiftDetailDTO `json:"shift"`
			}
		}{}
		shift, err := s.q.GetOpenShift(ctx, restID)
		if errors.Is(err, pgx.ErrNoRows) {
			return out, nil
		}
		if err != nil {
			return nil, errInternal(err)
		}
		detail, err := s.shiftDetailDTO(ctx, s.q, shift)
		if err != nil {
			return nil, errInternal(err)
		}
		out.Body.Shift = &detail
		return out, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "openShift",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/shifts",
		Summary:       "Open a cash shift with an opening float",
		Tags:          []string{"shifts"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			OpeningFloatCents int64 `json:"opening_float_cents"`
		}
	}) (*struct{ Body shiftDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, cashierRoles...); err != nil {
			return nil, err
		}
		if input.Body.OpeningFloatCents < 0 || input.Body.OpeningFloatCents > 100_000_000 {
			return nil, errUnprocessable("opening_float_cents must be zero or greater")
		}
		var created sqlc.CashShift
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "shift:"+restID.String()); err != nil {
				return err
			}
			if _, err := q.GetOpenShift(ctx, restID); err == nil {
				return errConflict("A cash shift is already open for this restaurant.")
			} else if !errors.Is(err, pgx.ErrNoRows) {
				return err
			}
			var err error
			created, err = q.CreateShift(ctx, sqlc.CreateShiftParams{
				RestaurantID:      restID,
				OpenedBy:          pgtype.UUID{Bytes: user.UserID, Valid: true},
				OpeningFloatCents: input.Body.OpeningFloatCents,
			})
			return err
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		detail, err := s.shiftDetailDTO(ctx, s.q, created)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body shiftDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getShift",
		Method:      http.MethodGet,
		Path:        "/api/v1/shifts/{shiftId}",
		Summary:     "Get a cash shift with movements, payments and reconciliation totals",
		Tags:        []string{"shifts"},
	}, func(ctx context.Context, input *struct {
		ShiftID string `path:"shiftId"`
	}) (*struct{ Body shiftDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		shiftID, err := parseUUID(input.ShiftID, "shiftId")
		if err != nil {
			return nil, err
		}
		shift, err := s.q.GetShift(ctx, shiftID)
		if err != nil {
			return nil, mapDBError(err, "shift not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, shift.RestaurantID); err != nil {
			return nil, err
		}
		detail, err := s.shiftDetailDTO(ctx, s.q, shift)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body shiftDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createCashMovement",
		Method:        http.MethodPost,
		Path:          "/api/v1/shifts/{shiftId}/movements",
		Summary:       "Record a pay-in or pay-out movement on an open shift",
		Tags:          []string{"shifts"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		ShiftID string `path:"shiftId"`
		Body    struct {
			MovementType string `json:"movement_type"`
			AmountCents  int64  `json:"amount_cents"`
			Reason       string `json:"reason"`
		}
	}) (*struct{ Body shiftDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		shiftID, err := parseUUID(input.ShiftID, "shiftId")
		if err != nil {
			return nil, err
		}
		shift, err := s.q.GetShift(ctx, shiftID)
		if err != nil {
			return nil, mapDBError(err, "shift not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, shift.RestaurantID, cashierRoles...); err != nil {
			return nil, err
		}
		if shift.Status != "open" {
			return nil, errConflict("Movements can only be recorded on an open shift.")
		}
		mtype := strings.ToLower(strings.TrimSpace(input.Body.MovementType))
		if mtype != "pay_in" && mtype != "pay_out" {
			return nil, errUnprocessable("movement_type must be 'pay_in' or 'pay_out'")
		}
		if input.Body.AmountCents <= 0 {
			return nil, errUnprocessable("amount_cents must be greater than zero")
		}
		reason := trimmed(input.Body.Reason)
		if len([]rune(reason)) > 300 {
			return nil, errUnprocessable("reason must be 300 characters or fewer")
		}
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			locked, err := q.GetShift(ctx, shiftID)
			if err != nil {
				return err
			}
			if locked.Status != "open" {
				return errConflict("Movements can only be recorded on an open shift.")
			}
			if _, err := q.CreateCashMovement(ctx, sqlc.CreateCashMovementParams{
				ShiftID: shiftID, MovementType: mtype, AmountCents: input.Body.AmountCents,
				Reason: reason, CreatedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
			}); err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, shift.RestaurantID, "shift.updated", pgtype.UUID{}, pgtype.UUID{}, map[string]any{
				"shift_id": shiftID.String(),
			})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		updated, err := s.q.GetShift(ctx, shiftID)
		if err != nil {
			return nil, errInternal(err)
		}
		detail, err := s.shiftDetailDTO(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body shiftDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "closeShift",
		Method:      http.MethodPost,
		Path:        "/api/v1/shifts/{shiftId}/close",
		Summary:     "Close an open cash shift and compute the cash difference",
		Tags:        []string{"shifts"},
	}, func(ctx context.Context, input *struct {
		ShiftID string `path:"shiftId"`
		Body    struct {
			CountedClosingCents int64  `json:"counted_closing_cents"`
			Notes               string `json:"notes"`
		}
	}) (*struct{ Body shiftDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		shiftID, err := parseUUID(input.ShiftID, "shiftId")
		if err != nil {
			return nil, err
		}
		shift, err := s.q.GetShift(ctx, shiftID)
		if err != nil {
			return nil, mapDBError(err, "shift not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, shift.RestaurantID, cashierRoles...); err != nil {
			return nil, err
		}
		if input.Body.CountedClosingCents < 0 {
			return nil, errUnprocessable("counted_closing_cents must be zero or greater")
		}
		notes := trimmed(input.Body.Notes)
		if len([]rune(notes)) > 500 {
			return nil, errUnprocessable("notes must be 500 characters or fewer")
		}
		var closed sqlc.CashShift
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM cash_shifts WHERE id = $1 FOR UPDATE", shiftID); err != nil {
				return err
			}
			current, err := q.GetShift(ctx, shiftID)
			if err != nil {
				return err
			}
			if current.Status != "open" {
				return errConflict("This shift is already closed.")
			}
			summary, err := s.shiftSummary(ctx, q, current)
			if err != nil {
				return err
			}
			expected := summary.ExpectedClosingCents
			counted := input.Body.CountedClosingCents
			diff := counted - expected
			closed, err = q.CloseShift(ctx, sqlc.CloseShiftParams{
				ID: shiftID, CountedClosingCents: &counted, ExpectedClosingCents: &expected,
				DifferenceCents: &diff, ClosedBy: pgtype.UUID{Bytes: user.UserID, Valid: true}, Notes: notes,
			})
			return err
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		detail, err := s.shiftDetailDTO(ctx, s.q, closed)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body shiftDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listShifts",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/shifts",
		Summary:     "List cash shifts with reconciliation summaries",
		Tags:        []string{"shifts"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []shiftDTO }, error) {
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
		rows, err := s.q.ListShiftsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		cashPayments, err := s.q.SumCashPaymentsForRestaurantShifts(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		cashRefunds, err := s.q.SumCashRefundsForRestaurantShifts(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		movements, err := s.q.SumCashMovementsForRestaurantShifts(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		cashSalesByShift := make(map[uuid.UUID]int64, len(cashPayments))
		for _, r := range cashPayments {
			if r.ShiftID.Valid {
				cashSalesByShift[uuid.UUID(r.ShiftID.Bytes)] = r.Total
			}
		}
		cashRefundsByShift := make(map[uuid.UUID]int64, len(cashRefunds))
		for _, r := range cashRefunds {
			if r.ShiftID.Valid {
				cashRefundsByShift[uuid.UUID(r.ShiftID.Bytes)] = r.Total
			}
		}
		movementsByShift := make(map[uuid.UUID]sqlc.SumCashMovementsForRestaurantShiftsRow, len(movements))
		for _, r := range movements {
			movementsByShift[r.ShiftID] = r
		}
		out := make([]shiftDTO, 0, len(rows))
		for _, row := range rows {
			cashSales := cashSalesByShift[row.ID]
			refunds := cashRefundsByShift[row.ID]
			mov := movementsByShift[row.ID]
			summary := shiftSummaryDTO{
				OpeningFloatCents:    row.OpeningFloatCents,
				CashSalesCents:       cashSales,
				CashRefundsCents:     refunds,
				PayInCents:           mov.PayIn,
				PayOutCents:          mov.PayOut,
				ExpectedClosingCents: row.OpeningFloatCents + cashSales - refunds + mov.PayIn - mov.PayOut,
				CountedClosingCents:  row.CountedClosingCents,
				DifferenceCents:      row.DifferenceCents,
			}
			dto := shiftDTO{
				ID: row.ID.String(), RestaurantID: row.RestaurantID.String(), Status: row.Status,
				OpenedBy: optionalUUIDPtr(row.OpenedBy), OpenedAt: row.OpenedAt,
				OpeningFloatCents: row.OpeningFloatCents, CountedClosingCents: row.CountedClosingCents,
				ExpectedClosingCents: row.ExpectedClosingCents, DifferenceCents: row.DifferenceCents,
				ClosedBy: optionalUUIDPtr(row.ClosedBy), ClosedAt: optionalTime(row.ClosedAt),
				Notes: row.Notes, Summary: summary,
			}
			if row.OpenedByName != nil {
				dto.OpenedByName = *row.OpenedByName
			}
			if row.ClosedByName != nil {
				dto.ClosedByName = *row.ClosedByName
			}
			out = append(out, dto)
		}
		return &struct{ Body []shiftDTO }{Body: out}, nil
	})
}

// --- Billing ----------------------------------------------------------------

type receiptPayloadDTO struct {
	PayloadBase64 string `json:"payload_base64"`
	PaperWidthMM  int    `json:"paper_width_mm"`
}

type receiptItemDTO struct {
	Quantity       int    `json:"quantity"`
	Name           string `json:"name"`
	Modifiers      string `json:"modifiers"`
	LineTotalCents int64  `json:"line_total_cents"`
	VatRateBps     int32  `json:"vat_rate_bps"`
	VatCents       int64  `json:"vat_cents"`
}

type vatLineDTO struct {
	RateBps    int32 `json:"rate_bps"`
	NetCents   int64 `json:"net_cents"`
	VatCents   int64 `json:"vat_cents"`
	GrossCents int64 `json:"gross_cents"`
}

type receiptDTO struct {
	BillID         string           `json:"bill_id"`
	RestaurantName string           `json:"restaurant_name"`
	Address        string           `json:"address"`
	Phone          string           `json:"phone"`
	Email          string           `json:"email"`
	OrderType      string           `json:"order_type"`
	TableLabel     string           `json:"table_label"`
	PickupNumber   *int32           `json:"pickup_number"`
	IssuedAt       time.Time        `json:"issued_at"`
	Items          []receiptItemDTO `json:"items"`
	SubtotalCents  int64            `json:"subtotal_cents"`
	DiscountCents  int64            `json:"discount_cents"`
	VatCents       int64            `json:"vat_cents"`
	TotalCents     int64            `json:"total_cents"`
	PaidCents      int64            `json:"paid_cents"`
	VatBreakdown   []vatLineDTO     `json:"vat_breakdown"`
	Payments       []paymentDTO     `json:"payments"`
	NonFiscal      bool             `json:"non_fiscal"`
	FiscalStatus   string           `json:"fiscal_status"`
	Disclaimer     string           `json:"disclaimer"`
}

func (s *server) buildReceipt(ctx context.Context, q *sqlc.Queries, billID uuid.UUID) (receiptDTO, printing.ReceiptPrint, error) {
	bill, err := q.GetBill(ctx, billID)
	if err != nil {
		return receiptDTO{}, printing.ReceiptPrint{}, err
	}
	detail, err := s.billDetailDTO(ctx, q, bill)
	if err != nil {
		return receiptDTO{}, printing.ReceiptPrint{}, err
	}
	rest, err := q.GetRestaurant(ctx, bill.RestaurantID)
	if err != nil {
		return receiptDTO{}, printing.ReceiptPrint{}, err
	}
	entries := make([]billItemLike, 0, len(detail.Items))
	for _, it := range detail.Items {
		entries = append(entries, billItemLike{rate: it.VatRateBps, line: it.LineTotalCents})
	}
	breakdown := computeVatBreakdownFrom(entries, bill.TotalCents)
	rec := receiptDTO{
		BillID: billID.String(), RestaurantName: rest.Name, Address: rest.Address, Phone: rest.Phone, Email: rest.Email,
		OrderType: bill.Type, TableLabel: detail.TableLabel, PickupNumber: detail.PickupNumber,
		IssuedAt: time.Now().UTC(), SubtotalCents: bill.SubtotalCents, DiscountCents: bill.DiscountCents,
		VatCents: bill.VatCents, TotalCents: bill.TotalCents, PaidCents: bill.PaidCents,
		Items: make([]receiptItemDTO, 0, len(detail.Items)), VatBreakdown: make([]vatLineDTO, 0, len(breakdown)),
		Payments: detail.Payments, NonFiscal: true, FiscalStatus: "pending_provider", Disclaimer: fiscalDisclaimer,
	}
	for _, it := range detail.Items {
		rec.Items = append(rec.Items, receiptItemDTO{
			Quantity: it.Quantity, Name: it.NamePt, Modifiers: it.ModifiersText,
			LineTotalCents: it.LineTotalCents, VatRateBps: it.VatRateBps, VatCents: it.VatCents,
		})
	}
	for _, l := range breakdown {
		rec.VatBreakdown = append(rec.VatBreakdown, vatLineDTO{RateBps: l.RateBps, NetCents: l.NetCents, VatCents: l.VatCents, GrossCents: l.GrossCents})
	}
	printRec := printing.ReceiptPrint{
		RestaurantName: rest.Name, Address: rest.Address, Phone: rest.Phone, Email: rest.Email,
		BillRef: billID.String(), TableLabel: detail.TableLabel, OrderType: bill.Type, IssuedAt: rec.IssuedAt,
		SubtotalCents: bill.SubtotalCents, DiscountCents: bill.DiscountCents, VatCents: bill.VatCents,
		TotalCents: bill.TotalCents, PaidCents: bill.PaidCents, VatBreakdown: breakdown,
	}
	for _, it := range detail.Items {
		printRec.Items = append(printRec.Items, printing.ReceiptItem{
			Quantity: int32(it.Quantity), Name: it.NamePt, Modifiers: it.ModifiersText, LineTotal: it.LineTotalCents,
		})
	}
	for _, p := range detail.Payments {
		printRec.Payments = append(printRec.Payments, printing.PaymentLine{
			Method: p.Method, Amount: p.AmountCents, Tendered: p.TenderedCents, Change: p.ChangeCents, Reference: p.Reference,
		})
	}
	return rec, printRec, nil
}

type paymentInput struct {
	IdempotencyKey string `json:"idempotency_key"`
	Method         string `json:"method"`
	AmountCents    int64  `json:"amount_cents"`
	TenderedCents  *int64 `json:"tendered_cents"`
	Reference      string `json:"reference"`
	Allocations    []struct {
		BillItemID  string `json:"bill_item_id"`
		AmountCents int64  `json:"amount_cents"`
	} `json:"allocations"`
}

type refundInput struct {
	IdempotencyKey string `json:"idempotency_key"`
	PaymentID      string `json:"payment_id"`
	AmountCents    int64  `json:"amount_cents"`
	Reason         string `json:"reason"`
	AuthorizedBy   string `json:"authorized_by"`
}

func (s *server) billForUser(ctx context.Context, user *authContext, raw string, roles ...string) (sqlc.Bill, error) {
	billID, err := parseUUID(raw, "billId")
	if err != nil {
		return sqlc.Bill{}, err
	}
	bill, err := s.q.GetBill(ctx, billID)
	if err != nil {
		return sqlc.Bill{}, mapDBError(err, "bill not found")
	}
	if _, err := s.authorizeRestaurant(ctx, user, bill.RestaurantID, roles...); err != nil {
		return sqlc.Bill{}, err
	}
	return bill, nil
}

func (s *server) registerBilling(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listBills",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/bills",
		Summary:     "List open, paid or closed bills for the cashier",
		Tags:        []string{"billing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Status       string `query:"status"`
		BillType     string `query:"type"`
		Search       string `query:"search"`
	}) (*struct{ Body []billSummaryDTO }, error) {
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
		status := strings.ToLower(trimmed(input.Status))
		if status == "" {
			status = "open"
		}
		typeFilter := strings.ToLower(trimmed(input.BillType))
		if typeFilter == "all" {
			typeFilter = ""
		}
		if typeFilter != "" && typeFilter != "dine_in" && typeFilter != "takeaway" {
			return nil, errUnprocessable("type must be dine_in, takeaway or all")
		}
		search := strings.ToLower(trimmed(input.Search))
		if status == "open" {
			rows, err := s.q.ListOpenBillsByRestaurant(ctx, restID)
			if err != nil {
				return nil, errInternal(err)
			}
			out := make([]billSummaryDTO, 0, len(rows))
			for _, r := range rows {
				bill := sqlc.Bill{
					ID: r.ID, RestaurantID: r.RestaurantID, SessionID: r.SessionID, OrderID: r.OrderID,
					Type: r.Type, Status: r.Status, SubtotalCents: r.SubtotalCents, DiscountCents: r.DiscountCents,
					VatCents: r.VatCents, TotalCents: r.TotalCents, PaidCents: r.PaidCents,
					CreatedAt: r.CreatedAt, UpdatedAt: r.UpdatedAt, ClosedAt: r.ClosedAt,
				}
				label := ""
				if r.TableLabel != nil {
					label = *r.TableLabel
				}
				summary := s.billSummaryFromRow(bill, label, r.OrderTableLabel, r.PickupNumber)
				if typeFilter != "" && summary.Type != typeFilter {
					continue
				}
				if search != "" && !billMatchesSearch(summary, search) {
					continue
				}
				out = append(out, summary)
			}
			return &struct{ Body []billSummaryDTO }{Body: out}, nil
		}
		rows, err := s.q.ListBillsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]billSummaryDTO, 0, len(rows))
		for _, r := range rows {
			if status != "all" && r.Status != status {
				continue
			}
			bill := sqlc.Bill{
				ID: r.ID, RestaurantID: r.RestaurantID, SessionID: r.SessionID, OrderID: r.OrderID,
				Type: r.Type, Status: r.Status, SubtotalCents: r.SubtotalCents, DiscountCents: r.DiscountCents,
				VatCents: r.VatCents, TotalCents: r.TotalCents, PaidCents: r.PaidCents,
				CreatedAt: r.CreatedAt, UpdatedAt: r.UpdatedAt, ClosedAt: r.ClosedAt,
			}
			label := ""
			if r.TableLabel != nil {
				label = *r.TableLabel
			}
			summary := s.billSummaryFromRow(bill, label, r.OrderTableLabel, r.PickupNumber)
			if typeFilter != "" && summary.Type != typeFilter {
				continue
			}
			if search != "" && !billMatchesSearch(summary, search) {
				continue
			}
			out = append(out, summary)
		}
		return &struct{ Body []billSummaryDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getBill",
		Method:      http.MethodGet,
		Path:        "/api/v1/bills/{billId}",
		Summary:     "Get an itemized bill with discounts, payments and refunds",
		Tags:        []string{"billing"},
	}, func(ctx context.Context, input *struct {
		BillID string `path:"billId"`
	}) (*struct{ Body billDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		bill, err := s.billForUser(ctx, user, input.BillID)
		if err != nil {
			return nil, err
		}
		detail, err := s.billDetailDTO(ctx, s.q, bill)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body billDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "addBillDiscount",
		Method:        http.MethodPost,
		Path:          "/api/v1/bills/{billId}/discounts",
		Summary:       "Apply a discount with a reason to an open bill",
		Tags:          []string{"billing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		BillID string `path:"billId"`
		Body   struct {
			AmountCents int64  `json:"amount_cents"`
			Reason      string `json:"reason"`
		}
	}) (*struct{ Body billDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		bill, err := s.billForUser(ctx, user, input.BillID, cashierRoles...)
		if err != nil {
			return nil, err
		}
		if input.Body.AmountCents <= 0 {
			return nil, errUnprocessable("amount_cents must be greater than zero")
		}
		reason := trimmed(input.Body.Reason)
		if reason == "" {
			return nil, errUnprocessable("reason is required for a discount")
		}
		if len([]rune(reason)) > 300 {
			return nil, errUnprocessable("reason must be 300 characters or fewer")
		}
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := lockSessionForBill(ctx, tx, bill); err != nil {
				return err
			}
			current, err := q.GetBillForUpdate(ctx, bill.ID)
			if err != nil {
				return err
			}
			if current.Status != "open" {
				return errConflict("Discounts can only be applied to open bills.")
			}
			items, err := q.ListBillItemsByBill(ctx, bill.ID)
			if err != nil {
				return err
			}
			var subtotal int64
			for _, it := range items {
				subtotal += it.LineTotalCents
			}
			existing, err := q.ListBillDiscountsByBill(ctx, bill.ID)
			if err != nil {
				return err
			}
			var already int64
			for _, d := range existing {
				already += d.AmountCents
			}
			newDiscount := already + input.Body.AmountCents
			if newDiscount > subtotal {
				return errUnprocessable("discount exceeds the bill subtotal")
			}
			if subtotal-newDiscount < current.PaidCents {
				return errConflict("Discount would make the bill total lower than the amount already paid.")
			}
			if _, err := q.CreateBillDiscount(ctx, sqlc.CreateBillDiscountParams{
				BillID: bill.ID, AmountCents: input.Body.AmountCents, Reason: reason,
				CreatedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
			}); err != nil {
				return err
			}
			if _, err := s.recomputeBill(ctx, q, bill.ID); err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, bill.RestaurantID, "bill.updated", pgtype.UUID{}, current.SessionID, map[string]any{
				"bill_id": bill.ID.String(),
			})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		updated, err := s.q.GetBill(ctx, bill.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		detail, err := s.billDetailDTO(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body billDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "deleteBillDiscount",
		Method:      http.MethodDelete,
		Path:        "/api/v1/bills/{billId}/discounts/{discountId}",
		Summary:     "Remove a discount from an open bill",
		Tags:        []string{"billing"},
	}, func(ctx context.Context, input *struct {
		BillID     string `path:"billId"`
		DiscountID string `path:"discountId"`
	}) (*struct{ Body billDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		bill, err := s.billForUser(ctx, user, input.BillID, cashierRoles...)
		if err != nil {
			return nil, err
		}
		discountID, err := parseUUID(input.DiscountID, "discountId")
		if err != nil {
			return nil, err
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := lockSessionForBill(ctx, tx, bill); err != nil {
				return err
			}
			current, err := q.GetBillForUpdate(ctx, bill.ID)
			if err != nil {
				return err
			}
			if current.Status != "open" {
				return errConflict("Discounts can only be removed from open bills.")
			}
			if _, err := tx.Exec(ctx, "DELETE FROM bill_discounts WHERE id = $1 AND bill_id = $2", discountID, bill.ID); err != nil {
				return err
			}
			_, err = s.recomputeBill(ctx, q, bill.ID)
			return err
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		updated, err := s.q.GetBill(ctx, bill.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		detail, err := s.billDetailDTO(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body billDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "recordPayment",
		Method:      http.MethodPost,
		Path:        "/api/v1/bills/{billId}/payments",
		Summary:     "Record an in-store payment (cash, card terminal or MB Way), idempotent by key",
		Tags:        []string{"billing"},
	}, func(ctx context.Context, input *struct {
		BillID string `path:"billId"`
		Body   paymentInput
	}) (*struct{ Body billDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		bill, err := s.billForUser(ctx, user, input.BillID, cashierRoles...)
		if err != nil {
			return nil, err
		}
		body := input.Body
		idemKey := trimmed(body.IdempotencyKey)
		if idemKey == "" {
			return nil, errUnprocessable("idempotency_key is required")
		}
		if len(idemKey) > 128 {
			return nil, errUnprocessable("idempotency_key must be 128 characters or fewer")
		}
		if existing, err := s.q.GetPaymentByIdempotencyKey(ctx, idemKey); err == nil {
			if existing.BillID != bill.ID || existing.RestaurantID != bill.RestaurantID {
				return nil, errConflict("idempotency_key was already used for another bill.")
			}
			detail, err := s.billDetailDTO(ctx, s.q, bill)
			if err != nil {
				return nil, errInternal(err)
			}
			return &struct{ Body billDetailDTO }{Body: detail}, nil
		} else if !errors.Is(err, pgx.ErrNoRows) {
			return nil, errInternal(err)
		}
		method := strings.ToLower(trimmed(body.Method))
		if method != "cash" && method != "card" && method != "mb_way" {
			return nil, errUnprocessable("method must be 'cash', 'card' or 'mb_way'")
		}
		if body.AmountCents <= 0 {
			return nil, errUnprocessable("amount_cents must be greater than zero")
		}
		reference := trimmed(body.Reference)
		if len([]rune(reference)) > 120 {
			return nil, errUnprocessable("reference must be 120 characters or fewer")
		}
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := lockSessionForBill(ctx, tx, bill); err != nil {
				return err
			}
			current, err := q.GetBillForUpdate(ctx, bill.ID)
			if err != nil {
				return err
			}
			// Re-check idempotency under the locks so concurrent retries of the
			// same payment return success instead of a conflict.
			if existing, err := q.GetPaymentByIdempotencyKey(ctx, idemKey); err == nil {
				if existing.BillID != bill.ID {
					return errConflict("idempotency_key was already used for another bill.")
				}
				return nil
			} else if !errors.Is(err, pgx.ErrNoRows) {
				return err
			}
			if current.Status != "open" {
				return errConflict("This bill is not open for payments.")
			}
			remaining := current.TotalCents - current.PaidCents
			if remaining <= 0 {
				return errConflict("This bill is already fully paid.")
			}
			if body.AmountCents > remaining {
				return errUnprocessable(fmt.Sprintf("amount_cents exceeds the remaining balance (%d)", remaining))
			}
			var shiftID pgtype.UUID
			var tendered *int64
			var change int64
			if method == "cash" {
				shift, err := q.GetOpenShift(ctx, current.RestaurantID)
				if err != nil {
					if errors.Is(err, pgx.ErrNoRows) {
						return errConflict("Open a cash shift before recording cash payments.")
					}
					return err
				}
				shiftID = pgtype.UUID{Bytes: shift.ID, Valid: true}
				if body.TenderedCents == nil || *body.TenderedCents < body.AmountCents {
					return errUnprocessable("tendered_cents must be greater than or equal to amount_cents for cash payments")
				}
				t := *body.TenderedCents
				tendered = &t
				change = t - body.AmountCents
			}
			if len(body.Allocations) > 0 {
				items, err := q.ListBillItemsByBill(ctx, bill.ID)
				if err != nil {
					return err
				}
				byID := map[uuid.UUID]sqlc.BillItem{}
				for _, it := range items {
					byID[it.ID] = it
				}
				var allocSum int64
				seen := map[uuid.UUID]bool{}
				for _, a := range body.Allocations {
					itemID, err := uuid.Parse(strings.TrimSpace(a.BillItemID))
					if _, ok := byID[itemID]; err != nil || !ok || seen[itemID] {
						return errUnprocessable("allocations must reference distinct items of this bill")
					}
					seen[itemID] = true
					if a.AmountCents <= 0 {
						return errUnprocessable("allocation amount_cents must be greater than zero")
					}
					used, err := q.SumAllocationsForBillItem(ctx, itemID)
					if err != nil {
						return err
					}
					if used+a.AmountCents > byID[itemID].LineTotalCents {
						return errUnprocessable("allocations exceed the item total for '" + byID[itemID].NamePt + "'")
					}
					allocSum += a.AmountCents
				}
				if allocSum != body.AmountCents {
					return errUnprocessable("allocations must sum to amount_cents")
				}
			}
			created, err := q.CreatePayment(ctx, sqlc.CreatePaymentParams{
				BillID: bill.ID, RestaurantID: bill.RestaurantID, ShiftID: shiftID, Method: method,
				AmountCents: body.AmountCents, TenderedCents: tendered, ChangeCents: change,
				Reference: reference, IdempotencyKey: idemKey, CreatedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
			})
			if err != nil {
				var pgErr *pgconn.PgError
				if errors.As(err, &pgErr) && pgErr.Code == "23505" {
					return errConflict("idempotency_key was already used.")
				}
				return err
			}
			for _, a := range body.Allocations {
				itemID, _ := uuid.Parse(strings.TrimSpace(a.BillItemID))
				if err := q.InsertPaymentAllocation(ctx, sqlc.InsertPaymentAllocationParams{
					PaymentID: created.ID, BillItemID: itemID, AmountCents: a.AmountCents,
				}); err != nil {
					return err
				}
			}
			updated, err := s.recomputeBill(ctx, q, bill.ID)
			if err != nil {
				return err
			}
			if updated.PaidCents >= updated.TotalCents {
				if _, err := q.UpdateBillStatus(ctx, sqlc.UpdateBillStatusParams{ID: bill.ID, Status: "paid"}); err != nil {
					return err
				}
				if current.SessionID.Valid {
					if _, err := q.UpdateSessionStatus(ctx, sqlc.UpdateSessionStatusParams{ID: optionalUUID(current.SessionID), Status: "closed"}); err != nil {
						return err
					}
				}
			}
			return s.emitEvent(ctx, q, &events, bill.RestaurantID, "payment.recorded", pgtype.UUID{}, current.SessionID, map[string]any{
				"bill_id":      bill.ID.String(),
				"payment_id":   created.ID.String(),
				"method":       created.Method,
				"amount_cents": created.AmountCents,
				"paid_cents":   updated.PaidCents,
				"total_cents":  updated.TotalCents,
				"bill_status":  statusOrPaid(updated),
			})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		updated, err := s.q.GetBill(ctx, bill.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		detail, err := s.billDetailDTO(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body billDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "closeBill",
		Method:      http.MethodPost,
		Path:        "/api/v1/bills/{billId}/close",
		Summary:     "Close a fully paid bill and its table session",
		Tags:        []string{"billing"},
	}, func(ctx context.Context, input *struct {
		BillID string `path:"billId"`
	}) (*struct{ Body billDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		bill, err := s.billForUser(ctx, user, input.BillID, cashierRoles...)
		if err != nil {
			return nil, err
		}
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := lockSessionForBill(ctx, tx, bill); err != nil {
				return err
			}
			current, err := q.GetBillForUpdate(ctx, bill.ID)
			if err != nil {
				return err
			}
			if current.Status != "open" {
				return nil
			}
			if current.PaidCents < current.TotalCents {
				return errConflict("Only fully paid bills can be closed.")
			}
			if _, err := q.UpdateBillStatus(ctx, sqlc.UpdateBillStatusParams{ID: bill.ID, Status: "paid"}); err != nil {
				return err
			}
			if current.SessionID.Valid {
				if _, err := q.UpdateSessionStatus(ctx, sqlc.UpdateSessionStatusParams{ID: optionalUUID(current.SessionID), Status: "closed"}); err != nil {
					return err
				}
			}
			return s.emitEvent(ctx, q, &events, bill.RestaurantID, "bill.closed", pgtype.UUID{}, current.SessionID, map[string]any{
				"bill_id": bill.ID.String(),
			})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		updated, err := s.q.GetBill(ctx, bill.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		detail, err := s.billDetailDTO(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body billDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "recordRefund",
		Method:        http.MethodPost,
		Path:          "/api/v1/bills/{billId}/refunds",
		Summary:       "Record a full or partial refund against a payment, idempotent by key",
		Tags:          []string{"billing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		BillID string `path:"billId"`
		Body   refundInput
	}) (*struct{ Body billDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		bill, err := s.billForUser(ctx, user, input.BillID, cashierRoles...)
		if err != nil {
			return nil, err
		}
		body := input.Body
		idemKey := trimmed(body.IdempotencyKey)
		if idemKey == "" {
			return nil, errUnprocessable("idempotency_key is required")
		}
		if existing, err := s.q.GetRefundByIdempotencyKey(ctx, idemKey); err == nil {
			if existing.BillID != bill.ID || existing.RestaurantID != bill.RestaurantID {
				return nil, errConflict("idempotency_key was already used for another bill.")
			}
			detail, err := s.billDetailDTO(ctx, s.q, bill)
			if err != nil {
				return nil, errInternal(err)
			}
			return &struct{ Body billDetailDTO }{Body: detail}, nil
		} else if !errors.Is(err, pgx.ErrNoRows) {
			return nil, errInternal(err)
		}
		paymentID, err := parseUUID(body.PaymentID, "payment_id")
		if err != nil {
			return nil, err
		}
		if body.AmountCents <= 0 {
			return nil, errUnprocessable("amount_cents must be greater than zero")
		}
		reason := trimmed(body.Reason)
		if reason == "" {
			return nil, errUnprocessable("reason is required for a refund")
		}
		if len([]rune(reason)) > 300 {
			return nil, errUnprocessable("reason must be 300 characters or fewer")
		}
		authorizedBy := trimmed(body.AuthorizedBy)
		if authorizedBy == "" {
			return nil, errUnprocessable("authorized_by is required for a refund")
		}
		if len([]rune(authorizedBy)) > 120 {
			return nil, errUnprocessable("authorized_by must be 120 characters or fewer")
		}
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := lockSessionForBill(ctx, tx, bill); err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, "SELECT id FROM bills WHERE id = $1 FOR UPDATE", bill.ID); err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, "SELECT id FROM payments WHERE id = $1 FOR UPDATE", paymentID); err != nil {
				return err
			}
			payment, err := q.GetPayment(ctx, paymentID)
			if err != nil {
				return errNotFound("payment not found")
			}
			if payment.BillID != bill.ID {
				return errUnprocessable("payment does not belong to this bill")
			}
			refundable := payment.AmountCents - payment.RefundedCents
			if body.AmountCents > refundable {
				return errUnprocessable(fmt.Sprintf("refund exceeds the refundable amount (%d cents)", refundable))
			}
			var shiftID pgtype.UUID
			if payment.Method == "cash" {
				shift, err := q.GetOpenShift(ctx, bill.RestaurantID)
				if err != nil {
					if errors.Is(err, pgx.ErrNoRows) {
						return errConflict("Open a cash shift before recording cash refunds.")
					}
					return err
				}
				shiftID = pgtype.UUID{Bytes: shift.ID, Valid: true}
			}
			if _, err := q.CreateRefund(ctx, sqlc.CreateRefundParams{
				PaymentID: payment.ID, BillID: bill.ID, RestaurantID: bill.RestaurantID, ShiftID: shiftID,
				AmountCents: body.AmountCents, Reason: reason, AuthorizedBy: authorizedBy,
				IdempotencyKey: idemKey, CreatedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
			}); err != nil {
				var pgErr *pgconn.PgError
				if errors.As(err, &pgErr) && pgErr.Code == "23505" {
					return errConflict("idempotency_key was already used.")
				}
				return err
			}
			if _, err := q.AddPaymentRefunded(ctx, sqlc.AddPaymentRefundedParams{
				ID: payment.ID, RefundedCents: payment.RefundedCents + body.AmountCents,
			}); err != nil {
				return err
			}
			current, err := q.GetBill(ctx, bill.ID)
			if err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, bill.RestaurantID, "refund.recorded", pgtype.UUID{}, current.SessionID, map[string]any{
				"bill_id":      bill.ID.String(),
				"payment_id":   payment.ID.String(),
				"amount_cents": body.AmountCents,
				"method":       payment.Method,
			})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		updated, err := s.q.GetBill(ctx, bill.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		detail, err := s.billDetailDTO(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body billDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listPaymentHistory",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/payments",
		Summary:     "Payment history for a restaurant",
		Tags:        []string{"billing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []paymentDTO }, error) {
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
		rows, err := s.q.ListPaymentsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]paymentDTO, 0, len(rows))
		for _, p := range rows {
			dto := paymentDTO{
				ID: p.ID.String(), BillID: p.BillID.String(), RestaurantID: p.RestaurantID.String(),
				ShiftID: optionalUUIDPtr(p.ShiftID), Method: p.Method, AmountCents: p.AmountCents,
				TenderedCents: p.TenderedCents, ChangeCents: p.ChangeCents, Reference: p.Reference,
				RefundedCents: p.RefundedCents, RefundableCents: maxInt64(p.AmountCents-p.RefundedCents, 0),
				CreatedBy: optionalUUIDPtr(p.CreatedBy), CreatedByName: p.CreatedByName,
				CreatedAt: p.CreatedAt, SessionID: optionalUUIDPtr(p.SessionID),
			}
			if p.TableLabel != nil {
				dto.TableLabel = *p.TableLabel
			}
			out = append(out, dto)
		}
		return &struct{ Body []paymentDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listRefundHistory",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/refunds",
		Summary:     "Refund history for a restaurant",
		Tags:        []string{"billing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []refundDTO }, error) {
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
		rows, err := s.q.ListRefundsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]refundDTO, 0, len(rows))
		for _, r := range rows {
			out = append(out, refundDTO{
				ID: r.ID.String(), PaymentID: r.PaymentID.String(), BillID: r.BillID.String(),
				RestaurantID: r.RestaurantID.String(), ShiftID: optionalUUIDPtr(r.ShiftID),
				AmountCents: r.AmountCents, Reason: r.Reason, AuthorizedBy: r.AuthorizedBy,
				CreatedBy: optionalUUIDPtr(r.CreatedBy), CreatedByName: r.CreatedByName, CreatedAt: r.CreatedAt,
			})
		}
		return &struct{ Body []refundDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getReceipt",
		Method:      http.MethodGet,
		Path:        "/api/v1/bills/{billId}/receipt",
		Summary:     "Non-fiscal receipt preview (fiscal invoicing is pending integration)",
		Tags:        []string{"billing"},
	}, func(ctx context.Context, input *struct {
		BillID string `path:"billId"`
	}) (*struct{ Body receiptDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		bill, err := s.billForUser(ctx, user, input.BillID)
		if err != nil {
			return nil, err
		}
		rec, _, err := s.buildReceipt(ctx, s.q, bill.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body receiptDTO }{Body: rec}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getReceiptPayload",
		Method:      http.MethodPost,
		Path:        "/api/v1/bills/{billId}/receipt-payload",
		Summary:     "Render a non-fiscal receipt as ESC/POS bytes for a local printer",
		Tags:        []string{"billing"},
	}, func(ctx context.Context, input *struct {
		BillID string `path:"billId"`
		Body   struct {
			PaperWidthMM int `json:"paper_width_mm"`
		}
	}) (*struct{ Body receiptPayloadDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		bill, err := s.billForUser(ctx, user, input.BillID, cashierRoles...)
		if err != nil {
			return nil, err
		}
		width := input.Body.PaperWidthMM
		if width == 0 {
			width = 80
		}
		if width != 58 && width != 80 {
			return nil, errUnprocessable("paper_width_mm must be 58 or 80.")
		}
		_, printRec, err := s.buildReceipt(ctx, s.q, bill.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		printRec.PaperWidthMM = width
		payload := printing.FormatReceipt(printRec)
		return &struct{ Body receiptPayloadDTO }{Body: receiptPayloadDTO{
			PayloadBase64: base64.StdEncoding.EncodeToString(payload),
			PaperWidthMM:  width,
		}}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "printReceipt",
		Method:        http.MethodPost,
		Path:          "/api/v1/bills/{billId}/print",
		Summary:       "Queue a receipt print job for the cashier printer (reprints create a new job)",
		Tags:          []string{"billing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		BillID string `path:"billId"`
		Body   struct {
			IdempotencyKey string `json:"idempotency_key"`
		}
	}) (*struct{ Body printJobDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		bill, err := s.billForUser(ctx, user, input.BillID, cashierRoles...)
		if err != nil {
			return nil, err
		}
		if input.Body.IdempotencyKey != "" {
			if existing, err := s.q.GetPrintJobByIdempotencyKey(ctx, input.Body.IdempotencyKey); err == nil {
				if existing.RestaurantID != bill.RestaurantID {
					return nil, errConflict("idempotency_key was already used for another restaurant.")
				}
				return &struct{ Body printJobDTO }{Body: toPrintJobDTO(existing)}, nil
			}
		}
		printers, err := s.q.ListEnabledPrintersForStation(ctx, sqlc.ListEnabledPrintersForStationParams{RestaurantID: bill.RestaurantID, Station: "cashier"})
		if err != nil {
			return nil, errInternal(err)
		}
		if len(printers) == 0 {
			return nil, errUnprocessable("No enabled cashier printer is configured for this restaurant.")
		}
		printer := printers[0]
		_, printRec, err := s.buildReceipt(ctx, s.q, bill.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		printRec.PaperWidthMM = int(printer.PaperWidthMm)
		payload := printing.FormatReceipt(printRec)
		key := trimmed(input.Body.IdempotencyKey)
		if key == "" {
			key = "receipt:" + bill.ID.String() + ":" + uuid.NewString()
		}
		label := "Recibo " + shortIDLabel(bill.ID.String())
		if printRec.TableLabel != "" {
			label += " - Mesa " + printRec.TableLabel
		}
		job, err := s.createPrintJobIdempotent(ctx, s.q, sqlc.CreatePrintJobParams{
			RestaurantID: bill.RestaurantID, PrinterID: pgtype.UUID{Bytes: printer.ID, Valid: true},
			Station: "cashier", JobType: "receipt", ReferenceID: pgtype.UUID{Bytes: bill.ID, Valid: true},
			ReferenceLabel: label, ContentText: label, Payload: payload, IdempotencyKey: key,
			CreatedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body printJobDTO }{Body: toPrintJobDTO(job)}, nil
	})
}

func statusOrPaid(bill sqlc.Bill) string {
	if bill.PaidCents >= bill.TotalCents {
		return "paid"
	}
	return bill.Status
}

func billMatchesSearch(b billSummaryDTO, search string) bool {
	if strings.Contains(strings.ToLower(b.TableLabel), search) {
		return true
	}
	if b.PickupNumber != nil && strings.Contains(fmt.Sprintf("%d", *b.PickupNumber), search) {
		return true
	}
	if strings.HasPrefix(strings.ToLower(b.ID), search) {
		return true
	}
	if b.OrderID != nil && strings.HasPrefix(strings.ToLower(*b.OrderID), search) {
		return true
	}
	return false
}

func shortIDLabel(id string) string {
	if len(id) > 8 {
		return strings.ToUpper(id[:8])
	}
	return strings.ToUpper(id)
}
