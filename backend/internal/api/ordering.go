package api

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"sort"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
	"pos-platform/backend/internal/money"
)

type orderModifierDTO struct {
	ID                   string `json:"id"`
	GroupNamePt          string `json:"group_name_pt"`
	GroupNameEn          string `json:"group_name_en"`
	OptionNamePt         string `json:"option_name_pt"`
	OptionNameEn         string `json:"option_name_en"`
	PriceAdjustmentCents int64  `json:"price_adjustment_cents"`
}

type orderItemDTO struct {
	ID             string             `json:"id"`
	OrderID        string             `json:"order_id"`
	ProductID      *string            `json:"product_id"`
	NamePt         string             `json:"name_pt"`
	NameEn         string             `json:"name_en"`
	UnitPriceCents int64              `json:"unit_price_cents"`
	VatRateBps     int32              `json:"vat_rate_bps"`
	Quantity       int                `json:"quantity"`
	Course         string             `json:"course"`
	Station        string             `json:"station"`
	PrepMinutes    int                `json:"prep_minutes"`
	Allergens      []string           `json:"allergens"`
	Dietary        []string           `json:"dietary"`
	Notes          string             `json:"notes"`
	Status         string             `json:"status"`
	Held           bool               `json:"held"`
	HeldAt         *time.Time         `json:"held_at"`
	StartedAt      *time.Time         `json:"started_at"`
	ReadyAt        *time.Time         `json:"ready_at"`
	LineTotalCents int64              `json:"line_total_cents"`
	Modifiers      []orderModifierDTO `json:"modifiers"`
	CreatedAt      time.Time          `json:"created_at"`
	UpdatedAt      time.Time          `json:"updated_at"`
}

type orderDTO struct {
	ID           string         `json:"id"`
	RestaurantID string         `json:"restaurant_id"`
	SessionID    *string        `json:"session_id"`
	TableID      *string        `json:"table_id"`
	Type         string         `json:"type"`
	RoundNumber  int            `json:"round_number"`
	SubmissionID string         `json:"submission_id"`
	PickupNumber *int32         `json:"pickup_number"`
	Notes        string         `json:"notes"`
	Items        []orderItemDTO `json:"items"`
	BillID       *string        `json:"bill_id"`
	CreatedAt    time.Time      `json:"created_at"`
	UpdatedAt    time.Time      `json:"updated_at"`
}

type mergedSessionDTO struct {
	ID         string    `json:"session_id"`
	TableID    string    `json:"table_id"`
	TableLabel string    `json:"table_label"`
	GuestCount int       `json:"guest_count"`
	Status     string    `json:"status"`
	OpenedAt   time.Time `json:"opened_at"`
	OrderCount int       `json:"order_count"`
}

type sessionDetailDTO struct {
	ID             string             `json:"id"`
	RestaurantID   string             `json:"restaurant_id"`
	TableID        string             `json:"table_id"`
	TableLabel     string             `json:"table_label"`
	ZoneID         string             `json:"zone_id"`
	ZoneName       string             `json:"zone_name"`
	Status         string             `json:"status"`
	GuestCount     int                `json:"guest_count"`
	OpenedBy       *string            `json:"opened_by"`
	OpenedAt       time.Time          `json:"opened_at"`
	ClosedAt       *time.Time         `json:"closed_at"`
	Orders         []orderDTO         `json:"orders"`
	MergedSessions []mergedSessionDTO `json:"merged_sessions"`
	Bill           *billDetailDTO     `json:"bill"`
}

type floorTableDTO struct {
	tableDTO
	Status               string     `json:"status"`
	SessionID            *string    `json:"session_id"`
	GuestCount           int        `json:"guest_count"`
	OpenedAt             *time.Time `json:"opened_at"`
	BillID               *string    `json:"bill_id"`
	BillTotalCents       int64      `json:"bill_total_cents"`
	BillPaidCents        int64      `json:"bill_paid_cents"`
	MergedIntoSessionID  *string    `json:"merged_into_session_id"`
	MergedIntoTableLabel string     `json:"merged_into_table_label"`
}

type floorZoneDTO struct {
	ID        string          `json:"id"`
	Name      string          `json:"name"`
	SortOrder int             `json:"sort_order"`
	Tables    []floorTableDTO `json:"tables"`
}

type floorDTO struct {
	RestaurantID string         `json:"restaurant_id"`
	GeneratedAt  time.Time      `json:"generated_at"`
	Zones        []floorZoneDTO `json:"zones"`
}

func itemModifierDTOs(mods []sqlc.OrderItemModifier) []orderModifierDTO {
	out := make([]orderModifierDTO, 0, len(mods))
	for _, m := range mods {
		out = append(out, orderModifierDTO{
			ID:                   m.ID.String(),
			GroupNamePt:          m.GroupNamePt,
			GroupNameEn:          m.GroupNameEn,
			OptionNamePt:         m.OptionNamePt,
			OptionNameEn:         m.OptionNameEn,
			PriceAdjustmentCents: m.PriceAdjustmentCents,
		})
	}
	return out
}

func itemDTO(item sqlc.OrderItem, mods []sqlc.OrderItemModifier) orderItemDTO {
	allergens := item.Allergens
	if allergens == nil {
		allergens = []string{}
	}
	dietary := item.Dietary
	if dietary == nil {
		dietary = []string{}
	}
	return orderItemDTO{
		ID:             item.ID.String(),
		OrderID:        item.OrderID.String(),
		ProductID:      optionalUUIDPtr(item.ProductID),
		NamePt:         item.ProductNamePt,
		NameEn:         item.ProductNameEn,
		UnitPriceCents: item.UnitPriceCents,
		VatRateBps:     item.VatRateBps,
		Quantity:       int(item.Quantity),
		Course:         item.Course,
		Station:        item.Station,
		PrepMinutes:    int(item.PrepMinutes),
		Allergens:      allergens,
		Dietary:        dietary,
		Notes:          item.Notes,
		Status:         item.Status,
		Held:           item.Held,
		HeldAt:         optionalTime(item.HeldAt),
		StartedAt:      optionalTime(item.StartedAt),
		ReadyAt:        optionalTime(item.ReadyAt),
		LineTotalCents: item.LineTotalCents,
		Modifiers:      itemModifierDTOs(mods),
		CreatedAt:      item.CreatedAt,
		UpdatedAt:      item.UpdatedAt,
	}
}

func orderDTOWithItems(order sqlc.Order, items []sqlc.OrderItem, mods []sqlc.OrderItemModifier) orderDTO {
	sortedItems := append([]sqlc.OrderItem(nil), items...)
	sort.Slice(sortedItems, func(i, j int) bool {
		if !sortedItems[i].CreatedAt.Equal(sortedItems[j].CreatedAt) {
			return sortedItems[i].CreatedAt.Before(sortedItems[j].CreatedAt)
		}
		return sortedItems[i].ID.String() < sortedItems[j].ID.String()
	})
	sortedMods := append([]sqlc.OrderItemModifier(nil), mods...)
	sort.Slice(sortedMods, func(i, j int) bool { return sortedMods[i].ID.String() < sortedMods[j].ID.String() })
	modsByItem := map[uuid.UUID][]sqlc.OrderItemModifier{}
	for _, m := range sortedMods {
		modsByItem[m.OrderItemID] = append(modsByItem[m.OrderItemID], m)
	}
	dto := orderDTO{
		ID:           order.ID.String(),
		RestaurantID: order.RestaurantID.String(),
		SessionID:    optionalUUIDPtr(order.SessionID),
		TableID:      optionalUUIDPtr(order.TableID),
		Type:         order.Type,
		RoundNumber:  int(order.RoundNumber),
		SubmissionID: order.SubmissionID.String(),
		PickupNumber: order.PickupNumber,
		Notes:        order.Notes,
		Items:        make([]orderItemDTO, 0, len(sortedItems)),
		CreatedAt:    order.CreatedAt,
		UpdatedAt:    order.UpdatedAt,
	}
	for _, it := range sortedItems {
		dto.Items = append(dto.Items, itemDTO(it, modsByItem[it.ID]))
	}
	return dto
}

type orderBillInfo struct {
	ID         uuid.UUID
	TotalCents int64
	PaidCents  int64
}

func loadOrderItemsAndModifiers(ctx context.Context, q *sqlc.Queries, orderIDs []uuid.UUID) (map[uuid.UUID][]sqlc.OrderItem, map[uuid.UUID][]sqlc.OrderItemModifier, error) {
	itemsByOrder := make(map[uuid.UUID][]sqlc.OrderItem, len(orderIDs))
	modsByOrder := make(map[uuid.UUID][]sqlc.OrderItemModifier, len(orderIDs))
	if len(orderIDs) == 0 {
		return itemsByOrder, modsByOrder, nil
	}
	items, err := q.ListOrderItemsByOrders(ctx, orderIDs)
	if err != nil {
		return nil, nil, err
	}
	for _, it := range items {
		itemsByOrder[it.OrderID] = append(itemsByOrder[it.OrderID], it)
	}
	mods, err := q.ListOrderItemModifiersByOrders(ctx, orderIDs)
	if err != nil {
		return nil, nil, err
	}
	for _, m := range mods {
		modsByOrder[m.OrderID] = append(modsByOrder[m.OrderID], sqlc.OrderItemModifier{
			ID:                   m.ID,
			OrderItemID:          m.OrderItemID,
			ModifierOptionID:     m.ModifierOptionID,
			GroupNamePt:          m.GroupNamePt,
			GroupNameEn:          m.GroupNameEn,
			OptionNamePt:         m.OptionNamePt,
			OptionNameEn:         m.OptionNameEn,
			PriceAdjustmentCents: m.PriceAdjustmentCents,
		})
	}
	return itemsByOrder, modsByOrder, nil
}

func loadOrderDTOs(ctx context.Context, q *sqlc.Queries, orders []sqlc.Order) ([]orderDTO, error) {
	if len(orders) == 0 {
		return []orderDTO{}, nil
	}
	orderIDs := make([]uuid.UUID, 0, len(orders))
	nonSessionOrderIDs := make([]uuid.UUID, 0, len(orders))
	seenSessions := map[uuid.UUID]bool{}
	sessionIDsPlain := make([]uuid.UUID, 0, len(orders))
	for _, o := range orders {
		orderIDs = append(orderIDs, o.ID)
		if o.SessionID.Valid {
			sid := uuid.UUID(o.SessionID.Bytes)
			if !seenSessions[sid] {
				seenSessions[sid] = true
				sessionIDsPlain = append(sessionIDsPlain, sid)
			}
		} else {
			nonSessionOrderIDs = append(nonSessionOrderIDs, o.ID)
		}
	}
	itemsByOrder, modsByOrder, err := loadOrderItemsAndModifiers(ctx, q, orderIDs)
	if err != nil {
		return nil, err
	}

	// Resolve bills with the same precedence as orderDTOFor: open bill for the
	// order's session, then the merged target session's open bill, then the
	// latest non-cancelled bill containing the order. Non-session orders only
	// use their open bill.
	openBySession := map[uuid.UUID]uuid.UUID{}
	if len(sessionIDsPlain) > 0 {
		rows, err := q.ListOpenBillIDsBySessions(ctx, sessionIDsPlain)
		if err != nil {
			return nil, err
		}
		for _, row := range rows {
			if row.SessionID.Valid {
				if _, exists := openBySession[uuid.UUID(row.SessionID.Bytes)]; !exists {
					openBySession[uuid.UUID(row.SessionID.Bytes)] = row.BillID
				}
			}
		}
	}
	billByOrder := map[uuid.UUID]uuid.UUID{}
	resolvedSessions := map[uuid.UUID]bool{}
	for sid, billID := range openBySession {
		resolvedSessions[sid] = billID != uuid.Nil
	}
	var unresolvedSessionIDs []uuid.UUID
	seenUnresolved := map[uuid.UUID]bool{}
	for _, sid := range sessionIDsPlain {
		if !resolvedSessions[sid] && !seenUnresolved[sid] {
			seenUnresolved[sid] = true
			unresolvedSessionIDs = append(unresolvedSessionIDs, sid)
		}
	}
	sessionTargets := map[uuid.UUID]uuid.UUID{}
	if len(unresolvedSessionIDs) > 0 {
		targetRows, err := q.ListMergedSessionTargets(ctx, unresolvedSessionIDs)
		if err != nil {
			return nil, err
		}
		targetIDs := make([]uuid.UUID, 0, len(targetRows))
		seenTargets := map[uuid.UUID]bool{}
		for _, row := range targetRows {
			if row.MergedIntoSessionID.Valid {
				target := uuid.UUID(row.MergedIntoSessionID.Bytes)
				sessionTargets[row.ID] = target
				if !seenTargets[target] && !resolvedSessions[target] {
					seenTargets[target] = true
					targetIDs = append(targetIDs, target)
				}
			}
		}
		if len(targetIDs) > 0 {
			targetBills, err := q.ListOpenBillIDsBySessions(ctx, targetIDs)
			if err != nil {
				return nil, err
			}
			for _, row := range targetBills {
				if row.SessionID.Valid {
					sid := uuid.UUID(row.SessionID.Bytes)
					if _, exists := openBySession[sid]; !exists {
						openBySession[sid] = row.BillID
					}
				}
			}
		}
	}
	var unresolvedOrderIDs []uuid.UUID
	for _, o := range orders {
		if !o.SessionID.Valid {
			continue
		}
		sid := uuid.UUID(o.SessionID.Bytes)
		if billID, ok := openBySession[sid]; ok && billID != uuid.Nil {
			billByOrder[o.ID] = billID
			continue
		}
		if target, ok := sessionTargets[sid]; ok {
			if billID, ok := openBySession[target]; ok && billID != uuid.Nil {
				billByOrder[o.ID] = billID
				continue
			}
		}
		unresolvedOrderIDs = append(unresolvedOrderIDs, o.ID)
	}
	if len(unresolvedOrderIDs) > 0 {
		rows, err := q.ListOrderBillsContainingOrders(ctx, unresolvedOrderIDs)
		if err != nil {
			return nil, err
		}
		for _, row := range rows {
			if row.OrderID.Valid {
				billByOrder[uuid.UUID(row.OrderID.Bytes)] = row.BillID
			}
		}
	}
	if len(nonSessionOrderIDs) > 0 {
		rows, err := q.ListOpenBillsByOrders(ctx, nonSessionOrderIDs)
		if err != nil {
			return nil, err
		}
		for _, row := range rows {
			if row.OrderID.Valid {
				oid := uuid.UUID(row.OrderID.Bytes)
				if _, exists := billByOrder[oid]; !exists {
					billByOrder[oid] = row.BillID
				}
			}
		}
	}

	out := make([]orderDTO, 0, len(orders))
	for _, order := range orders {
		dto := orderDTOWithItems(order, itemsByOrder[order.ID], modsByOrder[order.ID])
		if billID, ok := billByOrder[order.ID]; ok && billID != uuid.Nil {
			id := billID.String()
			dto.BillID = &id
		}
		out = append(out, dto)
	}
	return out, nil
}

func (s *server) orderDTOFor(ctx context.Context, q *sqlc.Queries, order sqlc.Order) (orderDTO, error) {
	items, err := q.ListOrderItemsByOrder(ctx, order.ID)
	if err != nil {
		return orderDTO{}, err
	}
	mods, err := q.ListOrderItemModifiersByOrder(ctx, order.ID)
	if err != nil {
		return orderDTO{}, err
	}
	dto := orderDTOWithItems(order, items, mods)
	var bill sqlc.Bill
	var billErr error
	if order.SessionID.Valid {
		bill, billErr = q.GetOpenBillBySession(ctx, order.SessionID)
		if errors.Is(billErr, pgx.ErrNoRows) {
			if sess, err := q.GetSession(ctx, uuid.UUID(order.SessionID.Bytes)); err == nil && sess.MergedIntoSessionID.Valid {
				bill, billErr = q.GetOpenBillBySession(ctx, sess.MergedIntoSessionID)
			}
		}
		if errors.Is(billErr, pgx.ErrNoRows) {
			bill, billErr = q.GetBillContainingOrder(ctx, pgtype.UUID{Bytes: order.ID, Valid: true})
		}
	} else {
		bill, billErr = q.GetOpenBillByOrder(ctx, pgtype.UUID{Bytes: order.ID, Valid: true})
	}
	if billErr == nil {
		id := bill.ID.String()
		dto.BillID = &id
	}
	return dto, nil
}

func (s *server) sessionDetail(ctx context.Context, q *sqlc.Queries, session sqlc.TableSession) (sessionDetailDTO, error) {
	table, err := q.GetDiningTable(ctx, session.TableID)
	if err != nil {
		return sessionDetailDTO{}, err
	}
	zone, err := q.GetZone(ctx, table.ZoneID)
	if err != nil {
		return sessionDetailDTO{}, err
	}
	orders, err := q.ListOrdersBySessionWithMerged(ctx, session.ID)
	if err != nil {
		return sessionDetailDTO{}, err
	}
	merged, err := q.ListMergedSessionsByTarget(ctx, pgtype.UUID{Bytes: session.ID, Valid: true})
	if err != nil {
		return sessionDetailDTO{}, err
	}
	detail := sessionDetailDTO{
		ID:             session.ID.String(),
		RestaurantID:   session.RestaurantID.String(),
		TableID:        session.TableID.String(),
		TableLabel:     table.Label,
		ZoneID:         table.ZoneID.String(),
		ZoneName:       zone.Name,
		Status:         session.Status,
		GuestCount:     int(session.GuestCount),
		OpenedBy:       optionalUUIDPtr(session.OpenedBy),
		OpenedAt:       session.OpenedAt,
		ClosedAt:       optionalTime(session.ClosedAt),
		Orders:         make([]orderDTO, 0, len(orders)),
		MergedSessions: make([]mergedSessionDTO, 0, len(merged)),
	}
	for _, m := range merged {
		detail.MergedSessions = append(detail.MergedSessions, mergedSessionDTO{
			ID:         m.ID.String(),
			TableID:    m.TableID.String(),
			TableLabel: m.TableLabel,
			GuestCount: int(m.GuestCount),
			Status:     m.Status,
			OpenedAt:   m.OpenedAt,
			OrderCount: int(m.OrderCount),
		})
	}
	batchOrders, err := loadOrderDTOs(ctx, q, orders)
	if err != nil {
		return sessionDetailDTO{}, err
	}
	detail.Orders = append(detail.Orders, batchOrders...)
	bill, err := q.GetOpenBillBySession(ctx, pgtype.UUID{Bytes: session.ID, Valid: true})
	if err == nil {
		billDTO, err := s.billDetailDTO(ctx, q, bill)
		if err != nil {
			return sessionDetailDTO{}, err
		}
		detail.Bill = &billDTO
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return sessionDetailDTO{}, err
	}
	return detail, nil
}

func (s *server) loadSessionForUser(ctx context.Context, user *authContext, raw string, roles ...string) (sqlc.TableSession, error) {
	sessionID, err := parseUUID(raw, "sessionId")
	if err != nil {
		return sqlc.TableSession{}, err
	}
	session, err := s.q.GetSession(ctx, sessionID)
	if err != nil {
		return sqlc.TableSession{}, mapDBError(err, "session not found")
	}
	if _, err := s.authorizeRestaurant(ctx, user, session.RestaurantID, roles...); err != nil {
		return sqlc.TableSession{}, err
	}
	return session, nil
}

// --- Order submission -------------------------------------------------------

type orderItemInput struct {
	ProductID         string   `json:"product_id"`
	Quantity          int      `json:"quantity"`
	Course            string   `json:"course"`
	Notes             string   `json:"notes"`
	ModifierOptionIDs []string `json:"modifier_option_ids"`
}

type orderBody struct {
	SessionID    string           `json:"session_id"`
	Type         string           `json:"type"`
	SubmissionID string           `json:"submission_id"`
	Notes        string           `json:"notes"`
	Items        []orderItemInput `json:"items"`
}

type pendingEvent struct {
	restaurantID uuid.UUID
	row          sqlc.OrderEvent
}

func eventPayload(v any) []byte {
	b, err := json.Marshal(v)
	if err != nil {
		return []byte("{}")
	}
	return b
}

func (s *server) emitEvent(ctx context.Context, q *sqlc.Queries, events *[]pendingEvent, restaurantID uuid.UUID, eventType string, orderID, sessionID pgtype.UUID, payload any) error {
	row, err := q.InsertOrderEvent(ctx, sqlc.InsertOrderEventParams{
		RestaurantID: restaurantID,
		Type:         eventType,
		OrderID:      orderID,
		SessionID:    sessionID,
		Payload:      eventPayload(payload),
	})
	if err != nil {
		return err
	}
	*events = append(*events, pendingEvent{restaurantID: restaurantID, row: row})
	return nil
}

func (s *server) publishEvents(events []pendingEvent) {
	for _, ev := range events {
		s.hub.publish(ev.restaurantID, wsMessage{
			Type:      "event",
			ID:        ev.row.ID,
			Event:     ev.row.Type,
			OrderID:   optionalUUIDPtr(ev.row.OrderID),
			SessionID: optionalUUIDPtr(ev.row.SessionID),
			Payload:   json.RawMessage(ev.row.Payload),
			CreatedAt: ev.row.CreatedAt,
		})
	}
}

type resolvedOption struct {
	row               sqlc.GetModifierOptionWithGroupRow
	persistedOptionID pgtype.UUID
}

type pricedItem struct {
	input     orderItemInput
	product   sqlc.Product
	unitPrice int64
	lineTotal int64
	course    string
	notes     string
	modifiers []resolvedOption
}

func resolveOrderItems(ctx context.Context, q *sqlc.Queries, restID uuid.UUID, orderType string, inputs []orderItemInput) ([]pricedItem, error) {
	if len(inputs) == 0 {
		return nil, errUnprocessable("at least one item is required")
	}
	if len(inputs) > 100 {
		return nil, errUnprocessable("an order can contain at most 100 items")
	}
	rest, err := q.GetRestaurant(ctx, restID)
	if err != nil {
		return nil, errUnprocessable("restaurant not found")
	}
	return resolveOrderItemsForRestaurant(ctx, q, rest, orderType, inputs)
}

func resolveOrderItemsForRestaurant(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant, orderType string, inputs []orderItemInput) ([]pricedItem, error) {
	if len(inputs) == 0 {
		return nil, errUnprocessable("at least one item is required")
	}
	if len(inputs) > 100 {
		return nil, errUnprocessable("an order can contain at most 100 items")
	}
	restID := rest.ID
	loc := restaurantLocation(rest)
	now := time.Now()
	productIDs := make([]uuid.UUID, len(inputs))
	uniqueIDs := make([]uuid.UUID, 0, len(inputs))
	seenIDs := make(map[uuid.UUID]struct{}, len(inputs))
	for idx, in := range inputs {
		label := fmt.Sprintf("items[%d]", idx)
		productID, err := parseUUID(in.ProductID, label+".product_id")
		if err != nil {
			return nil, errUnprocessable(label + ".product_id must be a valid UUID")
		}
		if in.Quantity < 1 || in.Quantity > 99 {
			return nil, errUnprocessable(label + ".quantity must be between 1 and 99")
		}
		if len([]rune(trimmed(in.Notes))) > 500 {
			return nil, errUnprocessable(label + ".notes must be 500 characters or fewer")
		}
		productIDs[idx] = productID
		if _, ok := seenIDs[productID]; !ok {
			seenIDs[productID] = struct{}{}
			uniqueIDs = append(uniqueIDs, productID)
		}
	}
	// Lock product rows in a stable order so concurrent multi-item orders cannot deadlock.
	sort.Slice(uniqueIDs, func(i, j int) bool { return uniqueIDs[i].String() < uniqueIDs[j].String() })
	prelocked := make(map[uuid.UUID]sqlc.Product, len(uniqueIDs))
	lockErrs := make(map[uuid.UUID]error)
	lockedIDs := make([]uuid.UUID, 0, len(uniqueIDs))
	if len(uniqueIDs) > 0 {
		productRows, err := q.GetProductsForUpdateBatch(ctx, uniqueIDs)
		if err != nil {
			return nil, errInternal(err)
		}
		for _, p := range productRows {
			prelocked[p.ID] = p
		}
		for _, id := range uniqueIDs {
			if _, ok := prelocked[id]; !ok {
				lockErrs[id] = pgx.ErrNoRows
			} else {
				lockedIDs = append(lockedIDs, id)
			}
		}
	}
	assignedByProduct := make(map[uuid.UUID][]sqlc.ListModifierGroupsForProductRow, len(lockedIDs))
	if len(lockedIDs) > 0 {
		groupRows, err := q.ListModifierGroupsForProducts(ctx, lockedIDs)
		if err != nil {
			return nil, errInternal(err)
		}
		for _, g := range groupRows {
			assignedByProduct[g.ProductID] = append(assignedByProduct[g.ProductID], sqlc.ListModifierGroupsForProductRow{
				ID: g.ID, RestaurantID: g.RestaurantID, NamePt: g.NamePt, NameEn: g.NameEn,
				Required: g.Required, MinSelections: g.MinSelections, MaxSelections: g.MaxSelections,
				SortOrder: g.SortOrder, ArchivedAt: g.ArchivedAt, CreatedAt: g.CreatedAt, UpdatedAt: g.UpdatedAt,
			})
		}
	}
	menus := make(map[uuid.UUID]sqlc.Menu, 1)
	menuErrs := make(map[uuid.UUID]error, 1)
	allOptions := make(map[uuid.UUID]sqlc.GetModifierOptionWithGroupRow)
	var optionFetchErr error
	optionIDs := make([]uuid.UUID, 0)
	seenOptionIDs := make(map[uuid.UUID]struct{})
	for _, in := range inputs {
		for _, raw := range in.ModifierOptionIDs {
			optID, parseErr := uuid.Parse(strings.TrimSpace(raw))
			if parseErr != nil {
				continue
			}
			if _, ok := seenOptionIDs[optID]; ok {
				continue
			}
			seenOptionIDs[optID] = struct{}{}
			optionIDs = append(optionIDs, optID)
		}
	}
	if len(optionIDs) > 0 {
		rows, fetchErr := q.GetModifierOptionsWithGroup(ctx, optionIDs)
		if fetchErr != nil {
			optionFetchErr = fetchErr
		} else {
			for _, r := range rows {
				allOptions[r.ID] = sqlc.GetModifierOptionWithGroupRow{
					ID: r.ID, GroupID: r.GroupID, NamePt: r.NamePt, NameEn: r.NameEn,
					PriceAdjustmentCents: r.PriceAdjustmentCents, SortOrder: r.SortOrder,
					ArchivedAt: r.ArchivedAt, CreatedAt: r.CreatedAt,
					GroupNamePt: r.GroupNamePt, GroupNameEn: r.GroupNameEn,
					RestaurantID: r.RestaurantID, Required: r.Required,
					MinSelections: r.MinSelections, MaxSelections: r.MaxSelections,
				}
			}
		}
	}
	out := make([]pricedItem, 0, len(inputs))
	var err error
	for idx, in := range inputs {
		label := fmt.Sprintf("items[%d]", idx)
		productID := productIDs[idx]
		notes := trimmed(in.Notes)
		if _, failed := lockErrs[productID]; failed {
			return nil, errUnprocessable(label + ": product not found")
		}
		liveProduct := prelocked[productID]
		menu, menuCached := menus[liveProduct.MenuID]
		if !menuCached {
			if cachedErr, failed := menuErrs[liveProduct.MenuID]; failed {
				err = cachedErr
			} else {
				menu, err = q.GetMenu(ctx, liveProduct.MenuID)
				if err != nil {
					menuErrs[liveProduct.MenuID] = err
				} else {
					menus[liveProduct.MenuID] = menu
				}
			}
		}
		if err != nil || menu.RestaurantID != restID {
			return nil, errUnprocessable(label + ": product does not belong to this restaurant")
		}
		if menu.Type != orderType {
			return nil, errUnprocessable(label + ": product '" + liveProduct.NamePt + "' is not on the " + orderType + " menu")
		}
		if liveProduct.ArchivedAt.Valid {
			return nil, errUnprocessable(label + ": product '" + liveProduct.NamePt + "' is not available")
		}
		if !menuAvailableNow(menu, now, loc) {
			return nil, errUnprocessable(label + ": the " + orderType + " menu is not available now")
		}
		product := liveProduct
		if !product.Enabled {
			return nil, errUnprocessable(label + ": product '" + product.NamePt + "' is not available")
		}
		if !product.InStock {
			return nil, errUnprocessable(label + ": product '" + product.NamePt + "' is sold out")
		}
		if !productAvailableNow(product, now, loc) {
			return nil, errUnprocessable(label + ": product '" + product.NamePt + "' is not available now")
		}
		course := strings.ToLower(trimmed(in.Course))
		if course == "" {
			if product.Station == "bar" {
				course = "drink"
			} else {
				course = "main"
			}
		}
		switch course {
		case "starter", "main", "dessert", "drink":
		default:
			return nil, errUnprocessable(label + ".course must be starter, main, dessert or drink")
		}

		selected := map[string]bool{}
		perGroup := map[uuid.UUID]int{}
		resolved := make([]resolvedOption, 0, len(in.ModifierOptionIDs))
		assignedGroups := assignedByProduct[productID]
		assigned := map[uuid.UUID]sqlc.ListModifierGroupsForProductRow{}
		for _, g := range assignedGroups {
			assigned[g.ID] = g
		}
		for _, raw := range in.ModifierOptionIDs {
			optID, err := uuid.Parse(strings.TrimSpace(raw))
			if err != nil {
				return nil, errUnprocessable(label + ".modifier_option_ids contains an invalid UUID")
			}
			if selected[optID.String()] {
				return nil, errUnprocessable(label + ": modifier option selected more than once")
			}
			selected[optID.String()] = true
			row, ok := allOptions[optID]
			if optionFetchErr != nil || !ok {
				return nil, errUnprocessable(label + ": modifier option not found")
			}
			group, ok := assigned[row.GroupID]
			if !ok || row.RestaurantID != restID || row.ArchivedAt.Valid || group.ArchivedAt.Valid {
				return nil, errUnprocessable(label + ": modifier option is not available for '" + product.NamePt + "'")
			}
			perGroup[row.GroupID]++
			if perGroup[row.GroupID] > int(group.MaxSelections) {
				return nil, errUnprocessable(label + ": too many choices for modifier group '" + group.NamePt + "' (max " + fmt.Sprint(group.MaxSelections) + ")")
			}
			resolved = append(resolved, resolvedOption{row: row, persistedOptionID: pgtype.UUID{Bytes: row.ID, Valid: true}})
		}
		for _, g := range assignedGroups {
			count := perGroup[g.ID]
			if g.Required && count < int(g.MinSelections) {
				return nil, errUnprocessable(label + ": group '" + g.NamePt + "' requires at least " + fmt.Sprint(g.MinSelections) + " choice(s)")
			}
			if count > 0 && count < int(g.MinSelections) {
				return nil, errUnprocessable(label + ": group '" + g.NamePt + "' requires at least " + fmt.Sprint(g.MinSelections) + " choice(s)")
			}
		}
		unit := product.PriceCents
		for _, r := range resolved {
			unit += r.row.PriceAdjustmentCents
		}
		if unit < 0 {
			return nil, errUnprocessable(label + ": modifier adjustments cannot make the price negative")
		}
		out = append(out, pricedItem{
			input:     in,
			product:   product,
			unitPrice: unit,
			lineTotal: unit * int64(in.Quantity),
			course:    course,
			notes:     notes,
			modifiers: resolved,
		})
	}
	return out, nil
}

func modifiersText(mods []sqlc.OrderItemModifier) string {
	if len(mods) == 0 {
		return ""
	}
	parts := make([]string, 0, len(mods))
	for _, m := range mods {
		part := m.GroupNamePt + ": " + m.OptionNamePt
		if m.PriceAdjustmentCents != 0 {
			part += " (" + money.FormatEUR(m.PriceAdjustmentCents) + ")"
		}
		parts = append(parts, part)
	}
	return strings.Join(parts, "; ")
}

type orderItemBatchInput struct {
	ID             string   `json:"id"`
	OrderID        string   `json:"order_id"`
	ProductID      *string  `json:"product_id"`
	ProductNamePt  string   `json:"product_name_pt"`
	ProductNameEn  string   `json:"product_name_en"`
	UnitPriceCents int64    `json:"unit_price_cents"`
	VatRateBps     int32    `json:"vat_rate_bps"`
	Quantity       int32    `json:"quantity"`
	Course         string   `json:"course"`
	Station        string   `json:"station"`
	Allergens      []string `json:"allergens"`
	Dietary        []string `json:"dietary"`
	Notes          string   `json:"notes"`
	LineTotalCents int64    `json:"line_total_cents"`
	PrepMinutes    int32    `json:"prep_minutes"`
}

type orderModifierBatchInput struct {
	ID                   string  `json:"id"`
	OrderItemID          string  `json:"order_item_id"`
	ModifierOptionID     *string `json:"modifier_option_id"`
	GroupNamePt          string  `json:"group_name_pt"`
	GroupNameEn          string  `json:"group_name_en"`
	OptionNamePt         string  `json:"option_name_pt"`
	OptionNameEn         string  `json:"option_name_en"`
	PriceAdjustmentCents int64   `json:"price_adjustment_cents"`
}

type billItemBatchInput struct {
	BillID         string  `json:"bill_id"`
	OrderID        string  `json:"order_id"`
	OrderItemID    string  `json:"order_item_id"`
	ProductID      *string `json:"product_id"`
	NamePt         string  `json:"name_pt"`
	NameEn         string  `json:"name_en"`
	Quantity       int32   `json:"quantity"`
	UnitPriceCents int64   `json:"unit_price_cents"`
	LineTotalCents int64   `json:"line_total_cents"`
	VatRateBps     int32   `json:"vat_rate_bps"`
	VatCents       int64   `json:"vat_cents"`
	Station        string  `json:"station"`
	Course         string  `json:"course"`
	ModifiersText  string  `json:"modifiers_text"`
}

func insertPricedOrderItems(ctx context.Context, q *sqlc.Queries, orderID uuid.UUID, priced []pricedItem) ([]sqlc.OrderItem, []sqlc.OrderItemModifier, error) {
	if len(priced) == 0 {
		return []sqlc.OrderItem{}, []sqlc.OrderItemModifier{}, nil
	}
	itemRows := make([]orderItemBatchInput, 0, len(priced))
	itemIDs := make([]uuid.UUID, 0, len(priced))
	modRows := make([]orderModifierBatchInput, 0)
	modIDs := make([]uuid.UUID, 0)
	for _, p := range priced {
		itemID := uuid.New()
		itemIDs = append(itemIDs, itemID)
		allergens := p.product.Allergens
		if allergens == nil {
			allergens = []string{}
		}
		dietary := p.product.Dietary
		if dietary == nil {
			dietary = []string{}
		}
		itemRows = append(itemRows, orderItemBatchInput{
			ID: itemID.String(), OrderID: orderID.String(), ProductID: optionalUUIDPtr(pgtype.UUID{Bytes: p.product.ID, Valid: true}),
			ProductNamePt: p.product.NamePt, ProductNameEn: p.product.NameEn, UnitPriceCents: p.unitPrice,
			VatRateBps: p.product.VatRateBps, Quantity: int32(p.input.Quantity), Course: p.course,
			Station: p.product.Station, Allergens: allergens, Dietary: dietary, Notes: p.notes,
			LineTotalCents: p.lineTotal, PrepMinutes: p.product.PrepMinutes,
		})
		for _, m := range p.modifiers {
			modID := uuid.New()
			modIDs = append(modIDs, modID)
			modRows = append(modRows, orderModifierBatchInput{
				ID: modID.String(), OrderItemID: itemID.String(), ModifierOptionID: optionalUUIDPtr(m.persistedOptionID),
				GroupNamePt: m.row.GroupNamePt, GroupNameEn: m.row.GroupNameEn, OptionNamePt: m.row.NamePt,
				OptionNameEn: m.row.NameEn, PriceAdjustmentCents: m.row.PriceAdjustmentCents,
			})
		}
	}
	itemPayload, err := json.Marshal(itemRows)
	if err != nil {
		return nil, nil, err
	}
	insertedItems, err := q.InsertOrderItemsBatch(ctx, itemPayload)
	if err != nil {
		return nil, nil, err
	}
	if len(insertedItems) != len(itemRows) {
		return nil, nil, fmt.Errorf("inserted %d order items, expected %d", len(insertedItems), len(itemRows))
	}
	itemsByID := make(map[uuid.UUID]sqlc.OrderItem, len(insertedItems))
	for _, item := range insertedItems {
		itemsByID[item.ID] = item
	}
	orderedItems := make([]sqlc.OrderItem, 0, len(itemIDs))
	for _, id := range itemIDs {
		item, ok := itemsByID[id]
		if !ok {
			return nil, nil, fmt.Errorf("inserted order item %s missing from result", id)
		}
		orderedItems = append(orderedItems, item)
	}
	orderedMods := []sqlc.OrderItemModifier{}
	if len(modRows) > 0 {
		modPayload, err := json.Marshal(modRows)
		if err != nil {
			return nil, nil, err
		}
		insertedMods, err := q.InsertOrderItemModifiersBatch(ctx, modPayload)
		if err != nil {
			return nil, nil, err
		}
		if len(insertedMods) != len(modRows) {
			return nil, nil, fmt.Errorf("inserted %d order item modifiers, expected %d", len(insertedMods), len(modRows))
		}
		modsByID := make(map[uuid.UUID]sqlc.OrderItemModifier, len(insertedMods))
		for _, mod := range insertedMods {
			modsByID[mod.ID] = mod
		}
		for _, id := range modIDs {
			mod, ok := modsByID[id]
			if !ok {
				return nil, nil, fmt.Errorf("inserted order item modifier %s missing from result", id)
			}
			orderedMods = append(orderedMods, mod)
		}
	}
	return orderedItems, orderedMods, nil
}

func insertBillItemsBatch(ctx context.Context, q *sqlc.Queries, rows []billItemBatchInput) error {
	if len(rows) == 0 {
		return nil
	}
	payload, err := json.Marshal(rows)
	if err != nil {
		return err
	}
	return q.InsertBillItemsBatch(ctx, payload)
}

func (s *server) submitOrder(ctx context.Context, user *authContext, restID uuid.UUID, body orderBody) (orderDTO, []pendingEvent, error) {
	submissionID, err := uuid.Parse(strings.TrimSpace(body.SubmissionID))
	if err != nil {
		return orderDTO{}, nil, errUnprocessable("submission_id must be a valid UUID")
	}
	orderType := strings.ToLower(trimmed(body.Type))
	if orderType == "" {
		if strings.TrimSpace(body.SessionID) != "" {
			orderType = "dine_in"
		} else {
			orderType = "takeaway"
		}
	}
	if orderType != "dine_in" && orderType != "takeaway" {
		return orderDTO{}, nil, errUnprocessable("type must be 'dine_in' or 'takeaway'")
	}
	orderNotes := trimmed(body.Notes)
	if len([]rune(orderNotes)) > 500 {
		return orderDTO{}, nil, errUnprocessable("notes must be 500 characters or fewer")
	}

	if existing, err := s.q.GetOrderBySubmissionID(ctx, submissionID); err == nil {
		if existing.RestaurantID != restID {
			return orderDTO{}, nil, errConflict("submission_id was already used for another restaurant.")
		}
		dto, err := s.orderDTOFor(ctx, s.q, existing)
		if err != nil {
			return orderDTO{}, nil, errInternal(err)
		}
		return dto, nil, nil
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return orderDTO{}, nil, errInternal(err)
	}

	var session sqlc.TableSession
	if orderType == "dine_in" {
		if strings.TrimSpace(body.SessionID) == "" {
			return orderDTO{}, nil, errUnprocessable("session_id is required for dine-in orders")
		}
		sessionID, err := uuid.Parse(strings.TrimSpace(body.SessionID))
		if err != nil {
			return orderDTO{}, nil, errUnprocessable("session_id must be a valid UUID")
		}
		session, err = s.q.GetSession(ctx, sessionID)
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				return orderDTO{}, nil, errNotFound("session not found")
			}
			return orderDTO{}, nil, errInternal(err)
		}
		if session.RestaurantID != restID {
			return orderDTO{}, nil, errNotFound("session not found")
		}
		if session.Status != "open" && session.Status != "bill_requested" {
			return orderDTO{}, nil, errConflict("This table session is no longer open for new orders.")
		}
	}
	rest, err := s.q.GetRestaurant(ctx, restID)
	if err != nil {
		return orderDTO{}, nil, errInternal(err)
	}
	if orderType == "takeaway" && !rest.TakeawayEnabled {
		return orderDTO{}, nil, errUnprocessable("Takeaway is not enabled for this restaurant.")
	}

	var created sqlc.Order
	var createdItems []sqlc.OrderItem
	var createdMods []sqlc.OrderItemModifier
	var responseDTO *orderDTO
	var events []pendingEvent
	txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
		// Serialize duplicate submissions arriving concurrently.
		if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "order:"+submissionID.String()); err != nil {
			return err
		}
		if existing, err := q.GetOrderBySubmissionID(ctx, submissionID); err == nil {
			if existing.RestaurantID != restID {
				return errConflict("submission_id was already used for another restaurant.")
			}
			created = existing
			return nil
		} else if !errors.Is(err, pgx.ErrNoRows) {
			return err
		}
		var currentSession sqlc.TableSession
		var pickup *int32
		if orderType == "dine_in" {
			// Lock and re-read the session before touching products (global lock order: sessions -> products).
			if _, err := tx.Exec(ctx, "SELECT id FROM table_sessions WHERE id = $1 FOR UPDATE", session.ID); err != nil {
				return err
			}
			currentSession, err = q.GetSession(ctx, session.ID)
			if err != nil {
				return err
			}
			if currentSession.Status != "open" && currentSession.Status != "bill_requested" {
				return errConflict("This table session is no longer open for new orders.")
			}
			if currentSession.Status == "bill_requested" {
				if _, err := q.UpdateSessionStatus(ctx, sqlc.UpdateSessionStatusParams{ID: currentSession.ID, Status: "open"}); err != nil {
					return err
				}
			}
		} else {
			// Serialize pickup numbers without a restaurants row lock, which would
			// deadlock against order_events' foreign-key check under concurrency.
			if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "pickup-seq:"+restID.String()); err != nil {
				return err
			}
			next, err := q.NextPickupNumber(ctx, restID)
			if err != nil {
				return err
			}
			pickup = &next
		}
		priced, err := resolveOrderItemsForRestaurant(ctx, q, rest, orderType, body.Items)
		if err != nil {
			return err
		}
		round := int32(1)
		var tableID pgtype.UUID
		var sessionUUID pgtype.UUID
		tableLabel := ""
		if orderType == "dine_in" {
			count, err := q.CountOrdersBySessionWithMerged(ctx, currentSession.ID)
			if err != nil {
				return err
			}
			round = int32(count) + 1
			tableID = pgtype.UUID{Bytes: currentSession.TableID, Valid: true}
			sessionUUID = pgtype.UUID{Bytes: currentSession.ID, Valid: true}
			table, err := q.GetDiningTable(ctx, currentSession.TableID)
			if err != nil {
				return err
			}
			tableLabel = table.Label
		}
		order, err := q.CreateOrder(ctx, sqlc.CreateOrderParams{
			RestaurantID: restID,
			SessionID:    sessionUUID,
			TableID:      tableID,
			Type:         orderType,
			RoundNumber:  round,
			SubmissionID: submissionID,
			CreatedBy:    pgtype.UUID{Bytes: user.UserID, Valid: true},
			PickupNumber: pickup,
			Notes:        orderNotes,
		})
		if err != nil {
			return err
		}
		created = order

		var bill sqlc.Bill
		newBill := false
		if orderType == "dine_in" {
			bill, err = q.GetOpenBillBySession(ctx, sessionUUID)
			if errors.Is(err, pgx.ErrNoRows) {
				bill, err = q.CreateBill(ctx, sqlc.CreateBillParams{
					RestaurantID: restID, SessionID: sessionUUID, Type: "dine_in",
				})
				newBill = true
			}
			if err != nil {
				return err
			}
		} else {
			bill, err = q.CreateBill(ctx, sqlc.CreateBillParams{
				RestaurantID: restID, OrderID: pgtype.UUID{Bytes: order.ID, Valid: true}, Type: "takeaway",
			})
			if err != nil {
				return err
			}
			newBill = true
		}

		createdItems, createdMods, err = insertPricedOrderItems(ctx, q, order.ID, priced)
		if err != nil {
			return err
		}
		modsByItem := map[uuid.UUID][]sqlc.OrderItemModifier{}
		for _, m := range createdMods {
			modsByItem[m.OrderItemID] = append(modsByItem[m.OrderItemID], m)
		}
		stationItems := map[string][]printItemInput{}
		stationOrder := []string{}
		billItems := make([]billItemBatchInput, 0, len(priced))
		for i, p := range priced {
			item := createdItems[i]
			modRows := modsByItem[item.ID]
			billItems = append(billItems, billItemBatchInput{
				BillID: bill.ID.String(), OrderID: order.ID.String(), OrderItemID: item.ID.String(),
				ProductID: optionalUUIDPtr(pgtype.UUID{Bytes: p.product.ID, Valid: true}),
				NamePt:    p.product.NamePt, NameEn: p.product.NameEn, Quantity: int32(p.input.Quantity),
				UnitPriceCents: p.unitPrice, LineTotalCents: p.lineTotal, VatRateBps: p.product.VatRateBps,
				VatCents: money.VatIncluded(p.lineTotal, p.product.VatRateBps), Station: p.product.Station,
				Course: p.course, ModifiersText: modifiersText(modRows),
			})
			if _, ok := stationItems[p.product.Station]; !ok {
				stationOrder = append(stationOrder, p.product.Station)
			}
			modNames := make([]string, 0, len(modRows))
			for _, m := range modRows {
				line := m.OptionNamePt
				if m.PriceAdjustmentCents != 0 {
					line += " (" + money.FormatEUR(m.PriceAdjustmentCents) + ")"
				}
				modNames = append(modNames, line)
			}
			stationItems[p.product.Station] = append(stationItems[p.product.Station], printItemInput{
				Quantity:  p.input.Quantity,
				NamePt:    p.product.NamePt,
				Modifiers: modNames,
				Notes:     p.notes,
				Course:    p.course,
				Allergens: p.product.Allergens,
			})
		}
		if err := insertBillItemsBatch(ctx, q, billItems); err != nil {
			return err
		}
		if len(stationOrder) > 0 {
			stationSettings, err := loadStationSettingsMap(ctx, q, restID)
			if err != nil {
				return err
			}
			for _, station := range stationOrder {
				if _, err := createKdsTicketForStationWithSetting(ctx, q, restID, order.ID, station, stationSettings[station]); err != nil {
					return err
				}
			}
		}
		if newBill {
			var subtotal int64
			entries := make([]billItemLike, 0, len(priced))
			for _, p := range priced {
				subtotal += p.lineTotal
				entries = append(entries, billItemLike{rate: p.product.VatRateBps, line: p.lineTotal})
			}
			var vatTotal int64
			for _, line := range computeVatBreakdownFrom(entries, subtotal) {
				vatTotal += line.VatCents
			}
			bill, err = q.UpdateBillTotals(ctx, sqlc.UpdateBillTotalsParams{
				ID: bill.ID, SubtotalCents: subtotal, DiscountCents: 0,
				VatCents: vatTotal, TotalCents: subtotal, PaidCents: 0,
			})
			if err != nil {
				return err
			}
		} else if _, err := s.recomputeBill(ctx, q, bill.ID); err != nil {
			return err
		}
		if err := s.enqueueOrderPrintJobs(ctx, q, rest, order, tableLabel, stationOrder, stationItems, user.UserID); err != nil {
			return err
		}
		if err := s.emitEvent(ctx, q, &events, restID, "order.created", pgtype.UUID{Bytes: order.ID, Valid: true}, sessionUUID, map[string]any{
			"order_id":      order.ID.String(),
			"type":          order.Type,
			"round_number":  order.RoundNumber,
			"table_id":      optionalUUIDPtr(order.TableID),
			"table_label":   tableLabel,
			"pickup_number": order.PickupNumber,
			"stations":      stationOrder,
			"item_count":    len(priced),
		}); err != nil {
			return err
		}
		dto := orderDTOWithItems(order, createdItems, createdMods)
		billID := bill.ID.String()
		dto.BillID = &billID
		responseDTO = &dto
		return nil
	})
	if txErr != nil {
		var he huma.StatusError
		if errors.As(txErr, &he) {
			return orderDTO{}, nil, txErr
		}
		return orderDTO{}, nil, mapDBError(txErr, "")
	}
	if responseDTO != nil {
		return *responseDTO, events, nil
	}
	dto, err := s.orderDTOFor(ctx, s.q, created)
	if err != nil {
		return orderDTO{}, nil, errInternal(err)
	}
	return dto, events, nil
}

func (s *server) floorData(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant) (floorDTO, error) {
	restID := rest.ID
	zones, err := q.ListZonesByRestaurant(ctx, restID)
	if err != nil {
		return floorDTO{}, err
	}
	tables, err := q.ListTablesByRestaurant(ctx, restID)
	if err != nil {
		return floorDTO{}, err
	}
	sessions, err := q.ListActiveSessionsByRestaurant(ctx, restID)
	if err != nil {
		return floorDTO{}, err
	}
	sessionByTable := map[uuid.UUID]sqlc.ListActiveSessionsByRestaurantRow{}
	for _, sess := range sessions {
		sessionByTable[sess.TableID] = sess
	}
	mergedSessions, err := q.ListMergedSessionsByRestaurant(ctx, restID)
	if err != nil {
		return floorDTO{}, err
	}
	mergedByTable := map[uuid.UUID]sqlc.ListMergedSessionsByRestaurantRow{}
	for _, merged := range mergedSessions {
		mergedByTable[merged.TableID] = merged
	}
	billBySession := map[uuid.UUID]sqlc.Bill{}
	if len(sessions) > 0 {
		openBills, err := q.ListOpenBillsByRestaurantSessions(ctx, restID)
		if err != nil {
			return floorDTO{}, err
		}
		for _, bill := range openBills {
			if bill.SessionID.Valid {
				billBySession[uuid.UUID(bill.SessionID.Bytes)] = bill
			}
		}
	}
	baseURL := s.customerBaseURLFor(rest.Name)
	tablesByZone := map[uuid.UUID][]floorTableDTO{}
	for _, t := range tables {
		ft := floorTableDTO{tableDTO: s.toTableDTOWithBaseURL(t, baseURL), Status: "free"}
		if t.Disabled {
			ft.Status = "disabled"
		} else if sess, ok := sessionByTable[t.ID]; ok {
			ft.Status = sess.Status
			if sess.Status == "open" {
				ft.Status = "occupied"
			}
			id := sess.ID.String()
			ft.SessionID = &id
			ft.GuestCount = int(sess.GuestCount)
			opened := sess.OpenedAt
			ft.OpenedAt = &opened
			if bill, ok := billBySession[sess.ID]; ok {
				bid := bill.ID.String()
				ft.BillID = &bid
				ft.BillTotalCents = bill.TotalCents
				ft.BillPaidCents = bill.PaidCents
			}
		} else if merged, ok := mergedByTable[t.ID]; ok {
			ft.Status = "merged"
			ft.MergedIntoSessionID = optionalUUIDPtr(merged.MergedIntoSessionID)
			ft.MergedIntoTableLabel = merged.MergedIntoTableLabel
			ft.GuestCount = int(merged.GuestCount)
		}
		tablesByZone[t.ZoneID] = append(tablesByZone[t.ZoneID], ft)
	}
	out := floorDTO{
		RestaurantID: restID.String(),
		GeneratedAt:  time.Now().UTC(),
		Zones:        make([]floorZoneDTO, 0, len(zones)),
	}
	for _, z := range zones {
		list := tablesByZone[z.ID]
		if list == nil {
			list = []floorTableDTO{}
		}
		out.Zones = append(out.Zones, floorZoneDTO{
			ID: z.ID.String(), Name: z.Name, SortOrder: int(z.SortOrder), Tables: list,
		})
	}
	return out, nil
}

func (s *server) registerOrders(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID:   "submitOrder",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/orders",
		Summary:       "Submit a dine-in round or takeaway order (idempotent by submission_id)",
		Tags:          []string{"orders"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         orderBody
	}) (*struct{ Body orderDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID)
		if err != nil {
			return nil, err
		}
		if rest.ArchivedAt.Valid {
			return nil, errConflict("Archived restaurants cannot receive orders.")
		}
		dto, events, err := s.submitOrder(ctx, user, restID, input.Body)
		if err != nil {
			return nil, err
		}
		s.publishEvents(events)
		return &struct{ Body orderDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createTakeawayOrder",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/takeaway-orders",
		Summary:       "Submit a takeaway order with a pickup number",
		Tags:          []string{"orders"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         orderBody
	}) (*struct{ Body orderDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID)
		if err != nil {
			return nil, err
		}
		if rest.ArchivedAt.Valid {
			return nil, errConflict("Archived restaurants cannot receive orders.")
		}
		body := input.Body
		body.Type = "takeaway"
		body.SessionID = ""
		dto, events, err := s.submitOrder(ctx, user, restID, body)
		if err != nil {
			return nil, err
		}
		s.publishEvents(events)
		return &struct{ Body orderDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "cancelOrderItem",
		Method:      http.MethodPost,
		Path:        "/api/v1/order-items/{itemId}/cancel",
		Summary:     "Cancel a sent order item within 3 minutes using an administrator PIN",
		Tags:        []string{"orders"},
	}, func(ctx context.Context, input *struct {
		ItemID string `path:"itemId"`
		Body   struct {
			PIN string `json:"pin,omitempty"`
		}
	}) (*struct{ Body orderItemDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		itemID, err := parseUUID(input.ItemID, "itemId")
		if err != nil {
			return nil, err
		}
		item, err := s.q.GetOrderItem(ctx, itemID)
		if err != nil {
			return nil, mapDBError(err, "order item not found")
		}
		order, err := s.q.GetOrder(ctx, item.OrderID)
		if err != nil {
			return nil, mapDBError(err, "order not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, order.RestaurantID); err != nil {
			return nil, err
		}
		if item.Status == "cancelled" {
			mods, _ := s.q.ListOrderItemModifiersByOrder(ctx, order.ID)
			mine := []sqlc.OrderItemModifier{}
			for _, m := range mods {
				if m.OrderItemID == item.ID {
					mine = append(mine, m)
				}
			}
			return &struct{ Body orderItemDTO }{Body: itemDTO(item, mine)}, nil
		}
		if time.Now().After(order.CreatedAt.Add(3 * time.Minute)) {
			return nil, errConflict("The 3-minute window to cancel an order item sent to the kitchen/bar has expired.")
		}
		pin := strings.TrimSpace(input.Body.PIN)
		if pin == "" {
			return nil, errForbidden("Administrator PIN is required to cancel a sent order item.")
		}
		rest, err := s.q.GetRestaurant(ctx, order.RestaurantID)
		if err != nil {
			return nil, errInternal(err)
		}
		validPIN, err := s.verifyRestaurantAdminPIN(ctx, &rest, pin)
		if err != nil {
			return nil, errInternal(err)
		}
		if !validPIN {
			return nil, errForbidden("Invalid administrator PIN.")
		}
		var events []pendingEvent
		var updated sqlc.OrderItem
		var mods []sqlc.OrderItemModifier
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM orders WHERE id = $1 FOR UPDATE", order.ID); err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, "SELECT id FROM order_items WHERE id = $1 FOR UPDATE", item.ID); err != nil {
				return err
			}
			currentItem, err := q.GetOrderItem(ctx, item.ID)
			if err != nil {
				return err
			}
			allMods, err := q.ListOrderItemModifiersByOrder(ctx, order.ID)
			if err != nil {
				return err
			}
			for _, m := range allMods {
				if m.OrderItemID == currentItem.ID {
					mods = append(mods, m)
				}
			}
			if currentItem.Status == "cancelled" {
				updated = currentItem
				return nil
			}
			var bill sqlc.Bill
			hasBill := false
			bill, billErr := q.GetBillByOrderItem(ctx, pgtype.UUID{Bytes: currentItem.ID, Valid: true})
			if errors.Is(billErr, pgx.ErrNoRows) {
				if order.SessionID.Valid {
					bill, billErr = q.GetBillBySession(ctx, order.SessionID)
					if errors.Is(billErr, pgx.ErrNoRows) {
						if sess, err := q.GetSession(ctx, uuid.UUID(order.SessionID.Bytes)); err == nil && sess.MergedIntoSessionID.Valid {
							bill, billErr = q.GetOpenBillBySession(ctx, sess.MergedIntoSessionID)
						}
					}
				} else {
					bill, billErr = q.GetBillByOrder(ctx, pgtype.UUID{Bytes: order.ID, Valid: true})
				}
			}
			if billErr == nil {
				bill, err = q.GetBillForUpdate(ctx, bill.ID)
				if err != nil {
					return err
				}
				if bill.Status != "open" {
					return errConflict("Items on a closed bill cannot be cancelled.")
				}
				payments, err := q.ListPaymentsByBill(ctx, bill.ID)
				if err != nil {
					return err
				}
				if len(payments) > 0 || bill.PaidCents > 0 {
					return errConflict("Items cannot be cancelled after a payment has been recorded.")
				}
				hasBill = true
			} else if !errors.Is(billErr, pgx.ErrNoRows) {
				return billErr
			}
			updated, err = q.CancelOrderItem(ctx, currentItem.ID)
			if err != nil {
				return err
			}
			if hasBill {
				if err := q.DeleteBillItemByOrderItem(ctx, pgtype.UUID{Bytes: currentItem.ID, Valid: true}); err != nil {
					return err
				}
				if _, err := s.recomputeBill(ctx, q, bill.ID); err != nil {
					return err
				}
			}
			ticketStatus := ""
			changedWhilePreparing := false
			ticket, ticketErr := q.GetTicketByOrderStation(ctx, sqlc.GetTicketByOrderStationParams{OrderID: order.ID, Station: currentItem.Station})
			if ticketErr == nil && ticket.Status != "cancelled" {
				changedWhilePreparing = ticket.Status == "preparing" || ticket.Status == "ready"
				active, err := q.CountTicketItemsActive(ctx, sqlc.CountTicketItemsActiveParams{OrderID: order.ID, Station: currentItem.Station})
				if err != nil {
					return err
				}
				if active == 0 {
					t, err := q.CancelTicket(ctx, ticket.ID)
					if err != nil {
						return err
					}
					ticketStatus = t.Status
				} else {
					notReady, err := q.CountTicketItemsNotReady(ctx, sqlc.CountTicketItemsNotReadyParams{OrderID: order.ID, Station: currentItem.Station})
					if err != nil {
						return err
					}
					if notReady == 0 && ticket.Status != "completed" && ticket.Status != "ready" {
						t, err := q.SetTicketStatus(ctx, sqlc.SetTicketStatusParams{ID: ticket.ID, Status: "ready"})
						if err != nil {
							return err
						}
						ticketStatus = t.Status
					} else {
						ticketStatus = ticket.Status
					}
				}
			}
			return s.emitEvent(ctx, q, &events, order.RestaurantID, "order.item_cancelled", pgtype.UUID{Bytes: order.ID, Valid: true}, order.SessionID, map[string]any{
				"order_id":                order.ID.String(),
				"item_id":                 currentItem.ID.String(),
				"station":                 currentItem.Station,
				"name_pt":                 currentItem.ProductNamePt,
				"ticket_status":           ticketStatus,
				"changed_while_preparing": changedWhilePreparing,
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
		return &struct{ Body orderItemDTO }{Body: itemDTO(updated, mods)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getFloor",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/floor",
		Summary:     "Dining zones and tables with live table session status",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body floorDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, restID)
		if err != nil {
			return nil, err
		}
		out, err := s.floorData(ctx, s.q, *rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body floorDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "openTableSession",
		Method:        http.MethodPost,
		Path:          "/api/v1/tables/{tableId}/session",
		Summary:       "Open a table session",
		Tags:          []string{"tables"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		TableID string `path:"tableId"`
		Body    struct {
			GuestCount int `json:"guest_count"`
		}
	}) (*struct{ Body sessionDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		tableID, err := parseUUID(input.TableID, "tableId")
		if err != nil {
			return nil, err
		}
		table, err := s.q.GetDiningTable(ctx, tableID)
		if err != nil {
			return nil, mapDBError(err, "table not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, table.RestaurantID); err != nil {
			return nil, err
		}
		if table.Disabled {
			return nil, errConflict("This table is disabled.")
		}
		guests := input.Body.GuestCount
		if guests == 0 {
			guests = int(table.Capacity)
			if guests < 1 {
				guests = 1
			}
		}
		if guests < 1 || guests > 200 {
			return nil, errUnprocessable("guest_count must be between 1 and 200")
		}
		var created sqlc.TableSession
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM dining_tables WHERE id = $1 FOR UPDATE", tableID); err != nil {
				return err
			}
			if existing, err := q.GetActiveSessionByTable(ctx, tableID); err == nil {
				return errConflict("Table already has an open session (" + existing.ID.String() + ").")
			} else if !errors.Is(err, pgx.ErrNoRows) {
				return err
			}
			if _, err := q.GetMergedSessionByTable(ctx, tableID); err == nil {
				return errConflict("This table is merged into another table. Separate the tables before opening a new session.")
			} else if !errors.Is(err, pgx.ErrNoRows) {
				return err
			}
			sess, err := q.CreateTableSession(ctx, sqlc.CreateTableSessionParams{
				RestaurantID: table.RestaurantID,
				TableID:      tableID,
				GuestCount:   int32(guests),
				OpenedBy:     pgtype.UUID{Bytes: user.UserID, Valid: true},
			})
			if err != nil {
				return err
			}
			created = sess
			return s.emitEvent(ctx, q, &events, table.RestaurantID, "session.opened", pgtype.UUID{}, pgtype.UUID{Bytes: sess.ID, Valid: true}, map[string]any{
				"session_id":  sess.ID.String(),
				"table_id":    tableID.String(),
				"table_label": table.Label,
				"guest_count": sess.GuestCount,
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
		detail, err := s.sessionDetail(ctx, s.q, created)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body sessionDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getSession",
		Method:      http.MethodGet,
		Path:        "/api/v1/sessions/{sessionId}",
		Summary:     "Get a table session with rounds and current bill",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		SessionID string `path:"sessionId"`
	}) (*struct{ Body sessionDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		session, err := s.loadSessionForUser(ctx, user, input.SessionID)
		if err != nil {
			return nil, err
		}
		detail, err := s.sessionDetail(ctx, s.q, session)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body sessionDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateSessionGuests",
		Method:      http.MethodPut,
		Path:        "/api/v1/sessions/{sessionId}/guests",
		Summary:     "Update the guest count of an open session",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		SessionID string `path:"sessionId"`
		Body      struct {
			GuestCount int `json:"guest_count"`
		}
	}) (*struct{ Body sessionDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		session, err := s.loadSessionForUser(ctx, user, input.SessionID)
		if err != nil {
			return nil, err
		}
		if input.Body.GuestCount < 1 || input.Body.GuestCount > 200 {
			return nil, errUnprocessable("guest_count must be between 1 and 200")
		}
		var updated sqlc.TableSession
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM table_sessions WHERE id = $1 FOR UPDATE", session.ID); err != nil {
				return err
			}
			current, err := q.GetSession(ctx, session.ID)
			if err != nil {
				return mapDBError(err, "session not found")
			}
			if current.Status != "open" && current.Status != "bill_requested" {
				return errConflict("This session is no longer active.")
			}
			updated, err = q.UpdateSessionGuests(ctx, sqlc.UpdateSessionGuestsParams{ID: current.ID, GuestCount: int32(input.Body.GuestCount)})
			if err != nil {
				return mapDBError(err, "session not found")
			}
			return nil
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		detail, err := s.sessionDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body sessionDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "transferSession",
		Method:      http.MethodPost,
		Path:        "/api/v1/sessions/{sessionId}/transfer",
		Summary:     "Transfer an open session to another table",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		SessionID string `path:"sessionId"`
		Body      struct {
			TableID string `json:"table_id"`
		}
	}) (*struct{ Body sessionDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		session, err := s.loadSessionForUser(ctx, user, input.SessionID)
		if err != nil {
			return nil, err
		}
		if session.Status != "open" && session.Status != "bill_requested" {
			return nil, errConflict("This session is no longer active.")
		}
		targetID, err := parseUUID(input.Body.TableID, "table_id")
		if err != nil {
			return nil, err
		}
		target, err := s.q.GetDiningTable(ctx, targetID)
		if err != nil {
			return nil, mapDBError(err, "target table not found")
		}
		if target.RestaurantID != session.RestaurantID {
			return nil, errUnprocessable("target table belongs to another restaurant")
		}
		if target.Disabled {
			return nil, errConflict("The target table is disabled.")
		}
		if target.ID == session.TableID {
			return nil, errUnprocessable("session is already on this table")
		}
		oldTable, err := s.q.GetDiningTable(ctx, session.TableID)
		if err != nil {
			return nil, errInternal(err)
		}
		var updated sqlc.TableSession
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM table_sessions WHERE id = $1 FOR UPDATE", session.ID); err != nil {
				return err
			}
			current, err := q.GetSession(ctx, session.ID)
			if err != nil {
				return err
			}
			if current.Status != "open" && current.Status != "bill_requested" {
				return errConflict("This session is no longer active.")
			}
			if _, err := tx.Exec(ctx, "SELECT id FROM dining_tables WHERE id = ANY($1) ORDER BY id FOR UPDATE", []uuid.UUID{current.TableID, targetID}); err != nil {
				return err
			}
			if existing, err := q.GetActiveSessionByTable(ctx, targetID); err == nil {
				if existing.ID != session.ID {
					return errConflict("The target table already has an open session.")
				}
			} else if !errors.Is(err, pgx.ErrNoRows) {
				return err
			}
			if merged, err := q.GetMergedSessionByTable(ctx, targetID); err == nil {
				if merged.MergedIntoSessionID.Valid && optionalUUID(merged.MergedIntoSessionID) == session.ID {
					return errConflict("The target table is merged into this session.")
				}
				return errConflict("The target table is merged into another table.")
			} else if !errors.Is(err, pgx.ErrNoRows) {
				return err
			}
			updated, err = q.UpdateSessionTable(ctx, sqlc.UpdateSessionTableParams{ID: session.ID, TableID: targetID})
			if err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, "UPDATE orders SET table_id = $1 WHERE session_id = $2", targetID, session.ID); err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, session.RestaurantID, "table.transferred", pgtype.UUID{}, pgtype.UUID{Bytes: session.ID, Valid: true}, map[string]any{
				"session_id":    session.ID.String(),
				"from_table_id": oldTable.ID.String(),
				"from_label":    oldTable.Label,
				"to_table_id":   target.ID.String(),
				"to_label":      target.Label,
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
		detail, err := s.sessionDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body sessionDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "mergeSession",
		Method:      http.MethodPost,
		Path:        "/api/v1/sessions/{sessionId}/merge",
		Summary:     "Merge another open session into this one without modifying existing orders",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		SessionID string `path:"sessionId"`
		Body      struct {
			SourceSessionID string `json:"source_session_id"`
		}
	}) (*struct{ Body sessionDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		target, err := s.loadSessionForUser(ctx, user, input.SessionID)
		if err != nil {
			return nil, err
		}
		sourceID, err := parseUUID(input.Body.SourceSessionID, "source_session_id")
		if err != nil {
			return nil, err
		}
		source, err := s.q.GetSession(ctx, sourceID)
		if err != nil {
			return nil, mapDBError(err, "source session not found")
		}
		if source.RestaurantID != target.RestaurantID {
			return nil, errNotFound("source session not found")
		}
		if source.ID == target.ID {
			return nil, errUnprocessable("a session cannot be merged into itself")
		}
		if (target.Status != "open" && target.Status != "bill_requested") || (source.Status != "open" && source.Status != "bill_requested") {
			return nil, errConflict("Both sessions must be active to merge.")
		}
		targetTable, err := s.q.GetDiningTable(ctx, target.TableID)
		if err != nil {
			return nil, errInternal(err)
		}
		sourceTable, err := s.q.GetDiningTable(ctx, source.TableID)
		if err != nil {
			return nil, errInternal(err)
		}
		var updated sqlc.TableSession
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM table_sessions WHERE id = ANY($1) ORDER BY id FOR UPDATE", []uuid.UUID{target.ID, source.ID}); err != nil {
				return err
			}
			currentTarget, err := q.GetSession(ctx, target.ID)
			if err != nil {
				return err
			}
			currentSource, err := q.GetSession(ctx, source.ID)
			if err != nil {
				return err
			}
			if (currentTarget.Status != "open" && currentTarget.Status != "bill_requested") || (currentSource.Status != "open" && currentSource.Status != "bill_requested") {
				return errConflict("Both sessions must be active to merge.")
			}
			// Synchronize with item cancellation on any order in either bill.
			if _, err := tx.Exec(ctx, "SELECT o.id FROM orders o JOIN table_sessions s ON s.id = o.session_id WHERE s.id = ANY($1) OR s.merged_into_session_id = ANY($1) ORDER BY o.id FOR UPDATE OF o", []uuid.UUID{currentTarget.ID, currentSource.ID}); err != nil {
				return err
			}
			tSessionUUID := pgtype.UUID{Bytes: currentTarget.ID, Valid: true}
			sSessionUUID := pgtype.UUID{Bytes: currentSource.ID, Valid: true}
			tBillRow, tErr := q.GetOpenBillBySession(ctx, tSessionUUID)
			if tErr != nil && !errors.Is(tErr, pgx.ErrNoRows) {
				return tErr
			}
			sBillRow, sErr := q.GetOpenBillBySession(ctx, sSessionUUID)
			if sErr != nil && !errors.Is(sErr, pgx.ErrNoRows) {
				return sErr
			}
			var targetBill sqlc.Bill
			hasTargetBill := tErr == nil
			if hasTargetBill {
				targetBill, err = q.GetBillForUpdate(ctx, tBillRow.ID)
				if err != nil {
					return err
				}
				payments, err := q.ListPaymentsByBill(ctx, targetBill.ID)
				if err != nil {
					return err
				}
				if len(payments) > 0 || targetBill.PaidCents > 0 {
					return errConflict("Sessions with recorded payments cannot be merged.")
				}
				discounts, err := q.ListBillDiscountsByBill(ctx, targetBill.ID)
				if err != nil {
					return err
				}
				if len(discounts) > 0 {
					return errConflict("Remove bill discounts before merging tables.")
				}
			}
			var sourceBill sqlc.Bill
			hasSourceBill := sErr == nil
			if hasSourceBill {
				sourceBill, err = q.GetBillForUpdate(ctx, sBillRow.ID)
				if err != nil {
					return err
				}
				payments, err := q.ListPaymentsByBill(ctx, sourceBill.ID)
				if err != nil {
					return err
				}
				if len(payments) > 0 || sourceBill.PaidCents > 0 {
					return errConflict("Sessions with recorded payments cannot be merged.")
				}
				discounts, err := q.ListBillDiscountsByBill(ctx, sourceBill.ID)
				if err != nil {
					return err
				}
				if len(discounts) > 0 {
					return errConflict("Remove bill discounts before merging tables.")
				}
			}
			if !hasTargetBill {
				targetBill, err = q.CreateBill(ctx, sqlc.CreateBillParams{
					RestaurantID: currentTarget.RestaurantID, SessionID: tSessionUUID, Type: "dine_in",
				})
				if err != nil {
					return err
				}
			}
			if _, err := tx.Exec(ctx, "UPDATE table_sessions SET merged_into_session_id = $1, updated_at = now() WHERE merged_into_session_id = $2", currentTarget.ID, currentSource.ID); err != nil {
				return err
			}
			if hasSourceBill {
				if _, err := tx.Exec(ctx, "UPDATE bill_items SET bill_id = $1 WHERE bill_id = $2", targetBill.ID, sourceBill.ID); err != nil {
					return err
				}
				if _, err := tx.Exec(ctx, "DELETE FROM bills WHERE id = $1", sourceBill.ID); err != nil {
					return err
				}
			}
			if _, err := q.MarkSessionMerged(ctx, sqlc.MarkSessionMergedParams{ID: currentSource.ID, MergedIntoSessionID: tSessionUUID}); err != nil {
				return err
			}
			if currentSource.Status == "bill_requested" && currentTarget.Status == "open" {
				if _, err := q.UpdateSessionStatus(ctx, sqlc.UpdateSessionStatusParams{ID: currentTarget.ID, Status: "bill_requested"}); err != nil {
					return err
				}
			}
			if _, err := s.recomputeBill(ctx, q, targetBill.ID); err != nil {
				return err
			}
			updated, err = q.GetSession(ctx, currentTarget.ID)
			if err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, currentTarget.RestaurantID, "sessions.merged", pgtype.UUID{}, tSessionUUID, map[string]any{
				"target_session_id": currentTarget.ID.String(),
				"source_session_id": currentSource.ID.String(),
				"target_table_id":   targetTable.ID.String(),
				"target_label":      targetTable.Label,
				"source_table_id":   sourceTable.ID.String(),
				"source_label":      sourceTable.Label,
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
		detail, err := s.sessionDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body sessionDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "separateSession",
		Method:      http.MethodPost,
		Path:        "/api/v1/sessions/{sessionId}/separate",
		Summary:     "Separate a merged table back into its own session, moving selected bill items without modifying existing orders",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		SessionID string `path:"sessionId"`
		Body      struct {
			SourceSessionID string    `json:"source_session_id"`
			BillItemIDs     *[]string `json:"bill_item_ids,omitempty"`
		}
	}) (*struct{ Body sessionDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		target, err := s.loadSessionForUser(ctx, user, input.SessionID)
		if err != nil {
			return nil, err
		}
		if target.Status != "open" && target.Status != "bill_requested" {
			return nil, errConflict("This session is no longer active.")
		}
		sourceID, err := parseUUID(input.Body.SourceSessionID, "source_session_id")
		if err != nil {
			return nil, err
		}
		source, err := s.q.GetSession(ctx, sourceID)
		if err != nil {
			return nil, mapDBError(err, "source session not found")
		}
		if source.RestaurantID != target.RestaurantID {
			return nil, errNotFound("source session not found")
		}
		if source.Status != "merged" || !source.MergedIntoSessionID.Valid || uuid.UUID(source.MergedIntoSessionID.Bytes) != target.ID {
			return nil, errConflict("This table is not merged into the current session.")
		}
		targetTable, err := s.q.GetDiningTable(ctx, target.TableID)
		if err != nil {
			return nil, errInternal(err)
		}
		sourceTable, err := s.q.GetDiningTable(ctx, source.TableID)
		if err != nil {
			return nil, errInternal(err)
		}
		explicitSelection := input.Body.BillItemIDs != nil
		var selectedBillItemIDs []uuid.UUID
		if explicitSelection {
			seen := make(map[uuid.UUID]struct{}, len(*input.Body.BillItemIDs))
			for _, raw := range *input.Body.BillItemIDs {
				id, err := parseUUID(raw, "bill_item_ids")
				if err != nil {
					return nil, err
				}
				if _, ok := seen[id]; ok {
					continue
				}
				seen[id] = struct{}{}
				selectedBillItemIDs = append(selectedBillItemIDs, id)
			}
		}
		var updated sqlc.TableSession
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM table_sessions WHERE id = ANY($1) ORDER BY id FOR UPDATE", []uuid.UUID{target.ID, source.ID}); err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, "SELECT id FROM dining_tables WHERE id = ANY($1) ORDER BY id FOR UPDATE", []uuid.UUID{target.TableID, source.TableID}); err != nil {
				return err
			}
			currentTarget, err := q.GetSession(ctx, target.ID)
			if err != nil {
				return err
			}
			currentSource, err := q.GetSession(ctx, source.ID)
			if err != nil {
				return err
			}
			if currentTarget.Status != "open" && currentTarget.Status != "bill_requested" {
				return errConflict("This session is no longer active.")
			}
			if currentSource.Status != "merged" || !currentSource.MergedIntoSessionID.Valid || uuid.UUID(currentSource.MergedIntoSessionID.Bytes) != currentTarget.ID {
				return errConflict("This table is not merged into the current session.")
			}
			if existing, err := q.GetActiveSessionByTable(ctx, currentSource.TableID); err == nil && existing.ID != currentSource.ID {
				return errConflict("The table " + sourceTable.Label + " already has an open session.")
			} else if err != nil && !errors.Is(err, pgx.ErrNoRows) {
				return err
			}
			// Synchronize with item cancellation on any order in the combined bill.
			if _, err := tx.Exec(ctx, "SELECT o.id FROM orders o JOIN table_sessions s ON s.id = o.session_id WHERE s.id = ANY($1) OR s.merged_into_session_id = ANY($1) ORDER BY o.id FOR UPDATE OF o", []uuid.UUID{currentTarget.ID, currentSource.ID}); err != nil {
				return err
			}
			tSessionUUID := pgtype.UUID{Bytes: currentTarget.ID, Valid: true}
			sSessionUUID := pgtype.UUID{Bytes: currentSource.ID, Valid: true}
			tBillRow, tErr := q.GetOpenBillBySession(ctx, tSessionUUID)
			if tErr != nil && !errors.Is(tErr, pgx.ErrNoRows) {
				return tErr
			}
			var targetBill sqlc.Bill
			hasTargetBill := tErr == nil
			if hasTargetBill {
				targetBill, err = q.GetBillForUpdate(ctx, tBillRow.ID)
				if err != nil {
					return err
				}
				payments, err := q.ListPaymentsByBill(ctx, targetBill.ID)
				if err != nil {
					return err
				}
				if len(payments) > 0 || targetBill.PaidCents > 0 {
					return errConflict("Sessions with recorded payments cannot be separated.")
				}
			}
			var movedCount int64
			if explicitSelection && len(selectedBillItemIDs) > 0 {
				if !hasTargetBill {
					return errConflict("The selected items are no longer on the current bill. Refresh and try again.")
				}
				if err := tx.QueryRow(ctx, "SELECT count(*) FROM bill_items WHERE bill_id = $1 AND id = ANY($2)", targetBill.ID, selectedBillItemIDs).Scan(&movedCount); err != nil {
					return err
				}
				if movedCount != int64(len(selectedBillItemIDs)) {
					return errConflict("The selected items are no longer on the current bill. Refresh and try again.")
				}
			} else if !explicitSelection && hasTargetBill {
				if err := tx.QueryRow(ctx, "SELECT count(*) FROM bill_items bi JOIN orders o ON o.id = bi.order_id WHERE bi.bill_id = $1 AND o.session_id = $2", targetBill.ID, currentSource.ID).Scan(&movedCount); err != nil {
					return err
				}
			}
			var sourceBill sqlc.Bill
			if movedCount > 0 {
				discounts, err := q.ListBillDiscountsByBill(ctx, targetBill.ID)
				if err != nil {
					return err
				}
				if len(discounts) > 0 {
					return errConflict("Remove bill discounts before separating tables.")
				}
				sourceBillRow, sErr := q.GetOpenBillBySession(ctx, sSessionUUID)
				if errors.Is(sErr, pgx.ErrNoRows) {
					sourceBill, err = q.CreateBill(ctx, sqlc.CreateBillParams{RestaurantID: currentTarget.RestaurantID, SessionID: sSessionUUID, Type: "dine_in"})
				} else if sErr != nil {
					return sErr
				} else {
					sourceBill, err = q.GetBillForUpdate(ctx, sourceBillRow.ID)
					if err != nil {
						return err
					}
					payments, err := q.ListPaymentsByBill(ctx, sourceBill.ID)
					if err != nil {
						return err
					}
					if len(payments) > 0 || sourceBill.PaidCents > 0 {
						return errConflict("Sessions with recorded payments cannot be separated.")
					}
				}
				if err != nil {
					return err
				}
				if explicitSelection {
					if _, err := tx.Exec(ctx, "UPDATE bill_items SET bill_id = $1 WHERE bill_id = $2 AND id = ANY($3)", sourceBill.ID, targetBill.ID, selectedBillItemIDs); err != nil {
						return err
					}
				} else if _, err := tx.Exec(ctx, "UPDATE bill_items SET bill_id = $1 WHERE bill_id = $2 AND order_id IN (SELECT id FROM orders WHERE session_id = $3)", sourceBill.ID, targetBill.ID, currentSource.ID); err != nil {
					return err
				}
			}
			if _, err := q.ReactivateMergedSession(ctx, sqlc.ReactivateMergedSessionParams{ID: currentSource.ID, Status: currentTarget.Status}); err != nil {
				return err
			}
			if movedCount > 0 {
				if _, err := s.recomputeBill(ctx, q, sourceBill.ID); err != nil {
					return err
				}
				if _, err := s.recomputeBill(ctx, q, targetBill.ID); err != nil {
					return err
				}
			}
			updated, err = q.GetSession(ctx, currentTarget.ID)
			if err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, currentTarget.RestaurantID, "sessions.separated", pgtype.UUID{}, tSessionUUID, map[string]any{
				"target_session_id": currentTarget.ID.String(),
				"source_session_id": currentSource.ID.String(),
				"target_table_id":   targetTable.ID.String(),
				"target_label":      targetTable.Label,
				"source_table_id":   sourceTable.ID.String(),
				"source_label":      sourceTable.Label,
				"moved_item_count":  movedCount,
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
		detail, err := s.sessionDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body sessionDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "requestBill",
		Method:      http.MethodPost,
		Path:        "/api/v1/sessions/{sessionId}/request-bill",
		Summary:     "Mark a table session as bill requested",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		SessionID string `path:"sessionId"`
	}) (*struct{ Body sessionDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		session, err := s.loadSessionForUser(ctx, user, input.SessionID)
		if err != nil {
			return nil, err
		}
		if session.Status != "open" && session.Status != "bill_requested" {
			return nil, errConflict("This session is no longer active.")
		}
		var updated sqlc.TableSession
		var events []pendingEvent
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM table_sessions WHERE id = $1 FOR UPDATE", session.ID); err != nil {
				return err
			}
			current, err := q.GetSession(ctx, session.ID)
			if err != nil {
				return err
			}
			if current.Status != "open" && current.Status != "bill_requested" {
				return errConflict("This session is no longer active.")
			}
			sSessionUUID := pgtype.UUID{Bytes: current.ID, Valid: true}
			bill, err := q.GetOpenBillBySession(ctx, sSessionUUID)
			if errors.Is(err, pgx.ErrNoRows) {
				bill, err = q.CreateBill(ctx, sqlc.CreateBillParams{RestaurantID: current.RestaurantID, SessionID: sSessionUUID, Type: "dine_in"})
			}
			if err != nil {
				return err
			}
			if _, err := s.recomputeBill(ctx, q, bill.ID); err != nil {
				return err
			}
			updated = current
			if current.Status == "open" {
				updated, err = q.UpdateSessionStatus(ctx, sqlc.UpdateSessionStatusParams{ID: current.ID, Status: "bill_requested"})
				if err != nil {
					return err
				}
				return s.emitEvent(ctx, q, &events, current.RestaurantID, "bill.requested", pgtype.UUID{}, sSessionUUID, map[string]any{
					"session_id": current.ID.String(),
					"bill_id":    bill.ID.String(),
				})
			}
			return nil
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		detail, err := s.sessionDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body sessionDetailDTO }{Body: detail}, nil
	})
}
