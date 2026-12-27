package api

import (
	"context"
	"errors"
	"net/http"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

var kdsRoles = []string{"kitchen", "bar", "manager"}

type kdsTicketDTO struct {
	ID             string         `json:"id"`
	RestaurantID   string         `json:"restaurant_id"`
	OrderID        string         `json:"order_id"`
	Station        string         `json:"station"`
	Status         string         `json:"status"`
	AcknowledgedAt *time.Time     `json:"acknowledged_at"`
	StartedAt      *time.Time     `json:"started_at"`
	ReadyAt        *time.Time     `json:"ready_at"`
	CompletedAt    *time.Time     `json:"completed_at"`
	Held           bool           `json:"held"`
	HeldAt         *time.Time     `json:"held_at"`
	CreatedAt      time.Time      `json:"created_at"`
	UpdatedAt      time.Time      `json:"updated_at"`
	RoundNumber    int            `json:"round_number"`
	OrderType      string         `json:"order_type"`
	PickupNumber   *int32         `json:"pickup_number"`
	OrderNotes     string         `json:"order_notes"`
	OrderCreatedAt time.Time      `json:"order_created_at"`
	SessionID      *string        `json:"session_id"`
	TableID        *string        `json:"table_id"`
	TableLabel     string         `json:"table_label"`
	GuestCount     int            `json:"guest_count"`
	Items          []orderItemDTO `json:"items"`
}

type kdsSnapshotDTO struct {
	RestaurantID      string             `json:"restaurant_id"`
	Station           string             `json:"station"`
	ServerTime        time.Time          `json:"server_time"`
	LatestEventID     int64              `json:"latest_event_id"`
	AutoReceive       bool               `json:"auto_receive"`
	AutoAccept        bool               `json:"auto_accept"`
	AutoPrint         bool               `json:"auto_print"`
	NotificationSound string             `json:"notification_sound"`
	WarningMinutes    int                `json:"warning_minutes"`
	CriticalMinutes   int                `json:"critical_minutes"`
	Tickets           []kdsTicketDTO     `json:"tickets"`
	PendingOrders     []customerOrderDTO `json:"pending_orders"`
}

func (s *server) kdsTicketFromRow(ctx context.Context, q *sqlc.Queries, row sqlc.ListTicketsByRestaurantRow, itemsByOrder map[uuid.UUID][]orderItemDTO) kdsTicketDTO {
	dto := kdsTicketDTO{
		ID:             row.ID.String(),
		RestaurantID:   row.RestaurantID.String(),
		OrderID:        row.OrderID.String(),
		Station:        row.Station,
		Status:         row.Status,
		AcknowledgedAt: optionalTime(row.AcknowledgedAt),
		StartedAt:      optionalTime(row.StartedAt),
		ReadyAt:        optionalTime(row.ReadyAt),
		CompletedAt:    optionalTime(row.CompletedAt),
		Held:           row.Held,
		HeldAt:         optionalTime(row.HeldAt),
		CreatedAt:      row.CreatedAt,
		UpdatedAt:      row.UpdatedAt,
		RoundNumber:    int(row.RoundNumber),
		OrderType:      row.OrderType,
		PickupNumber:   row.PickupNumber,
		OrderNotes:     row.OrderNotes,
		OrderCreatedAt: row.OrderCreatedAt,
		SessionID:      optionalUUIDPtr(row.SessionID),
		TableID:        optionalUUIDPtr(row.TableID),
		Items:          itemsByOrder[row.OrderID],
	}
	if dto.Items == nil {
		dto.Items = []orderItemDTO{}
	}
	if row.TableLabel != nil {
		dto.TableLabel = *row.TableLabel
	}
	if row.GuestCount != nil {
		dto.GuestCount = int(*row.GuestCount)
	}
	return dto
}

func (s *server) kdsSnapshot(ctx context.Context, q *sqlc.Queries, restID uuid.UUID, station string) (kdsSnapshotDTO, error) {
	rows, err := q.ListTicketsByRestaurant(ctx, sqlc.ListTicketsByRestaurantParams{RestaurantID: restID, Station: station})
	if err != nil {
		return kdsSnapshotDTO{}, err
	}
	items, err := q.ListOrderItemsByStation(ctx, sqlc.ListOrderItemsByStationParams{RestaurantID: restID, Station: station})
	if err != nil {
		return kdsSnapshotDTO{}, err
	}
	mods, err := q.ListOrderItemModifiersByStation(ctx, sqlc.ListOrderItemModifiersByStationParams{RestaurantID: restID, Station: station})
	if err != nil {
		return kdsSnapshotDTO{}, err
	}
	modsByItem := map[uuid.UUID][]sqlc.OrderItemModifier{}
	for _, m := range mods {
		modsByItem[m.OrderItemID] = append(modsByItem[m.OrderItemID], m)
	}
	itemsByOrder := map[uuid.UUID][]orderItemDTO{}
	for _, it := range items {
		itemsByOrder[it.OrderID] = append(itemsByOrder[it.OrderID], itemDTO(it, modsByItem[it.ID]))
	}
	latest, err := q.GetLatestEventID(ctx, restID)
	if err != nil {
		return kdsSnapshotDTO{}, err
	}
	setting, err := loadStationSetting(ctx, q, restID, station)
	if err != nil {
		return kdsSnapshotDTO{}, err
	}
	snap := kdsSnapshotDTO{
		RestaurantID:      restID.String(),
		Station:           station,
		ServerTime:        time.Now().UTC(),
		LatestEventID:     latest,
		AutoReceive:       setting.AutoReceive,
		AutoAccept:        setting.AutoAccept,
		AutoPrint:         setting.AutoPrint,
		NotificationSound: setting.NotificationSound,
		WarningMinutes:    int(setting.WarningMinutes),
		CriticalMinutes:   int(setting.CriticalMinutes),
		Tickets:           make([]kdsTicketDTO, 0, len(rows)),
		PendingOrders:     []customerOrderDTO{},
	}
	for _, row := range rows {
		snap.Tickets = append(snap.Tickets, s.kdsTicketFromRow(ctx, q, row, itemsByOrder))
	}
	pendingStatus := "received"
	pending, err := s.customerOrdersForRestaurant(ctx, q, restID, &pendingStatus)
	if err == nil {
		for _, co := range pending {
			for _, it := range co.Items {
				if it.Station == station {
					snap.PendingOrders = append(snap.PendingOrders, co)
					break
				}
			}
		}
	}
	return snap, nil
}

func (s *server) kdsTicket(ctx context.Context, q *sqlc.Queries, ticketID uuid.UUID) (kdsTicketDTO, error) {
	ticket, err := q.GetTicket(ctx, ticketID)
	if err != nil {
		return kdsTicketDTO{}, err
	}
	rows, err := q.ListTicketsByRestaurant(ctx, sqlc.ListTicketsByRestaurantParams{RestaurantID: ticket.RestaurantID, Station: ticket.Station})
	if err != nil {
		return kdsTicketDTO{}, err
	}
	items, err := q.ListOrderItemsByOrder(ctx, ticket.OrderID)
	if err != nil {
		return kdsTicketDTO{}, err
	}
	mods, err := q.ListOrderItemModifiersByOrder(ctx, ticket.OrderID)
	if err != nil {
		return kdsTicketDTO{}, err
	}
	modsByItem := map[uuid.UUID][]sqlc.OrderItemModifier{}
	for _, m := range mods {
		modsByItem[m.OrderItemID] = append(modsByItem[m.OrderItemID], m)
	}
	itemsByOrder := map[uuid.UUID][]orderItemDTO{}
	for _, it := range items {
		if it.Station != ticket.Station {
			continue
		}
		itemsByOrder[ticket.OrderID] = append(itemsByOrder[ticket.OrderID], itemDTO(it, modsByItem[it.ID]))
	}
	for _, row := range rows {
		if row.ID == ticketID {
			return s.kdsTicketFromRow(ctx, q, row, itemsByOrder), nil
		}
	}
	return kdsTicketDTO{}, errNotFound("ticket not found")
}

func validStation(raw string) bool {
	return raw == "kitchen" || raw == "bar"
}

func (s *server) loadTicketForUser(ctx context.Context, user *authContext, raw string, roles ...string) (sqlc.KdsTicket, error) {
	ticketID, err := parseUUID(raw, "ticketId")
	if err != nil {
		return sqlc.KdsTicket{}, err
	}
	ticket, err := s.q.GetTicket(ctx, ticketID)
	if err != nil {
		return sqlc.KdsTicket{}, mapDBError(err, "ticket not found")
	}
	if _, err := s.authorizeRestaurant(ctx, user, ticket.RestaurantID, roles...); err != nil {
		return sqlc.KdsTicket{}, err
	}
	return ticket, nil
}

func releaseTicketPrintItems(ctx context.Context, q *sqlc.Queries, orderID uuid.UUID, station string) ([]printItemInput, error) {
	items, err := q.ListOrderItemsByOrder(ctx, orderID)
	if err != nil {
		return nil, err
	}
	mods, err := q.ListOrderItemModifiersByOrder(ctx, orderID)
	if err != nil {
		return nil, err
	}
	modsByItem := map[uuid.UUID][]sqlc.OrderItemModifier{}
	for _, m := range mods {
		modsByItem[m.OrderItemID] = append(modsByItem[m.OrderItemID], m)
	}
	out := make([]printItemInput, 0, len(items))
	for _, it := range items {
		if it.Station != station || it.Status == "cancelled" {
			continue
		}
		modNames := make([]string, 0, len(modsByItem[it.ID]))
		for _, m := range modsByItem[it.ID] {
			modNames = append(modNames, m.OptionNamePt)
		}
		out = append(out, printItemInput{
			Quantity: int(it.Quantity), NamePt: it.ProductNamePt, Modifiers: modNames,
			Notes: it.Notes, Course: it.Course, Allergens: it.Allergens,
		})
	}
	return out, nil
}

func (s *server) registerKDS(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "getKdsSnapshot",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/kds",
		Summary:     "Full KDS state (tickets, items, modifiers) for a station",
		Tags:        []string{"kds"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Station      string `query:"station"`
	}) (*struct{ Body kdsSnapshotDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		station := strings.ToLower(strings.TrimSpace(input.Station))
		if station == "" {
			station = "kitchen"
		}
		if !validStation(station) {
			return nil, errUnprocessable("station must be 'kitchen' or 'bar'")
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, kdsRoles...); err != nil {
			return nil, err
		}
		snap, err := s.kdsSnapshot(ctx, s.q, restID, station)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body kdsSnapshotDTO }{Body: snap}, nil
	})

	type ticketAction struct {
		op      string
		summary string
	}
	actions := []ticketAction{
		{"acknowledge", "Acknowledge a KDS ticket"},
		{"start", "Start preparing a KDS ticket"},
		{"ready", "Mark an entire ticket ready"},
		{"complete", "Complete a ready ticket"},
		{"recall", "Recall a recently completed ticket"},
		{"hold", "Hold a ticket (course hold)"},
		{"release", "Release a held ticket"},
	}
	for _, action := range actions {
		action := action
		huma.Register(h, huma.Operation{
			OperationID: action.op + "Ticket",
			Method:      http.MethodPost,
			Path:        "/api/v1/kds/tickets/{ticketId}/" + action.op,
			Summary:     action.summary,
			Tags:        []string{"kds"},
		}, func(ctx context.Context, input *struct {
			TicketID string `path:"ticketId"`
		}) (*struct{ Body kdsTicketDTO }, error) {
			user, err := s.requireAuth(ctx)
			if err != nil {
				return nil, err
			}
			ticket, err := s.loadTicketForUser(ctx, user, input.TicketID, kdsRoles...)
			if err != nil {
				return nil, err
			}
			var events []pendingEvent
			var result sqlc.KdsTicket
			txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
				if _, err := tx.Exec(ctx, "SELECT id FROM kds_tickets WHERE id = $1 FOR UPDATE", ticket.ID); err != nil {
					return err
				}
				t, err := q.GetTicket(ctx, ticket.ID)
				if err != nil {
					return err
				}
				order, err := q.GetOrder(ctx, t.OrderID)
				if err != nil {
					return err
				}
				orderUUID := pgtype.UUID{Bytes: order.ID, Valid: true}
				emit := func(eventType string, extra map[string]any) error {
					customerStatus, err := s.syncOrderFulfillmentStatus(ctx, q, order.ID)
					if err != nil {
						return err
					}
					status := t.Status
					if result.ID != uuid.Nil {
						status = result.Status
					}
					payload := map[string]any{
						"ticket_id":       t.ID.String(),
						"order_id":        order.ID.String(),
						"station":         t.Station,
						"status":          status,
						"customer_status": customerStatus,
					}
					for k, v := range extra {
						payload[k] = v
					}
					return s.emitEvent(ctx, q, &events, t.RestaurantID, eventType, orderUUID, order.SessionID, payload)
				}
				if t.Held && action.op != "hold" && action.op != "release" {
					return errConflict("Held tickets must be released before changes.")
				}
				switch action.op {
				case "acknowledge":
					if t.Status == "completed" || t.Status == "cancelled" {
						return errConflict("Completed or cancelled tickets cannot be acknowledged.")
					}
					if t.Status == "incoming" {
						result, err = q.SetTicketStatus(ctx, sqlc.SetTicketStatusParams{ID: t.ID, Status: "acknowledged"})
						if err != nil {
							return err
						}
						return emit("ticket.acknowledged", nil)
					}
					result = t
					return nil
				case "start":
					if t.Status == "completed" || t.Status == "cancelled" {
						return errConflict("Completed or cancelled tickets cannot be started.")
					}
					if t.Status != "preparing" {
						result, err = q.SetTicketStatus(ctx, sqlc.SetTicketStatusParams{ID: t.ID, Status: "preparing"})
						if err != nil {
							return err
						}
						if err := q.SetTicketItemsStatus(ctx, sqlc.SetTicketItemsStatusParams{OrderID: t.OrderID, Status: "preparing", Station: t.Station}); err != nil {
							return err
						}
						return emit("ticket.preparing", nil)
					}
					result = t
					return nil
				case "ready":
					if t.Status == "completed" || t.Status == "cancelled" {
						return errConflict("Completed or cancelled tickets cannot be marked ready.")
					}
					if err := q.SetTicketItemsReady(ctx, sqlc.SetTicketItemsReadyParams{OrderID: t.OrderID, Station: t.Station}); err != nil {
						return err
					}
					result, err = q.SetTicketStatus(ctx, sqlc.SetTicketStatusParams{ID: t.ID, Status: "ready"})
					if err != nil {
						return err
					}
					return emit("ticket.ready", nil)
				case "complete":
					if t.Status == "cancelled" {
						return errConflict("Cancelled tickets cannot be completed.")
					}
					if t.Status == "completed" {
						result = t
						return nil
					}
					if t.Status != "ready" {
						return errConflict("Only ready tickets can be completed.")
					}
					if err := q.SetTicketItemsReady(ctx, sqlc.SetTicketItemsReadyParams{OrderID: t.OrderID, Station: t.Station}); err != nil {
						return err
					}
					result, err = q.SetTicketStatus(ctx, sqlc.SetTicketStatusParams{ID: t.ID, Status: "completed"})
					if err != nil {
						return err
					}
					return emit("ticket.completed", nil)
				case "recall":
					if t.Status != "completed" {
						return errConflict("Only completed tickets can be recalled.")
					}
					result, err = q.RecallTicket(ctx, t.ID)
					if err != nil {
						return err
					}
					return emit("ticket.recalled", nil)
				case "hold":
					if t.Status == "completed" || t.Status == "cancelled" {
						return errConflict("Completed or cancelled tickets cannot be held.")
					}
					if t.Held {
						result = t
						return nil
					}
					if err := q.SetTicketItemsHeld(ctx, sqlc.SetTicketItemsHeldParams{OrderID: t.OrderID, Station: t.Station, Held: true}); err != nil {
						return err
					}
					result, err = q.SetTicketHeld(ctx, sqlc.SetTicketHeldParams{ID: t.ID, Held: true})
					if err != nil {
						return err
					}
					return emit("ticket.held", nil)
				case "release":
					if t.Status == "completed" || t.Status == "cancelled" {
						return errConflict("Completed or cancelled tickets cannot be released.")
					}
					if !t.Held {
						result = t
						return nil
					}
					if err := q.SetTicketItemsHeld(ctx, sqlc.SetTicketItemsHeldParams{OrderID: t.OrderID, Station: t.Station, Held: false}); err != nil {
						return err
					}
					result, err = q.SetTicketHeld(ctx, sqlc.SetTicketHeldParams{ID: t.ID, Held: false})
					if err != nil {
						return err
					}
					printItems, err := releaseTicketPrintItems(ctx, q, t.OrderID, t.Station)
					if err != nil {
						return err
					}
					if len(printItems) > 0 {
						rest, err := q.GetRestaurant(ctx, t.RestaurantID)
						if err != nil {
							return err
						}
						tableLabel := ""
						if order.TableID.Valid {
							if table, terr := q.GetDiningTable(ctx, optionalUUID(order.TableID)); terr == nil {
								tableLabel = table.Label
							}
						}
						if err := s.enqueueOrderPrintJobsOnRelease(ctx, q, rest, order, tableLabel, t.Station, printItems, user.UserID); err != nil {
							return err
						}
					}
					return emit("ticket.released", nil)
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
			dto, err := s.kdsTicket(ctx, s.q, result.ID)
			if err != nil {
				return nil, errInternal(err)
			}
			return &struct{ Body kdsTicketDTO }{Body: dto}, nil
		})
	}

	huma.Register(h, huma.Operation{
		OperationID: "setOrderItemStatus",
		Method:      http.MethodPut,
		Path:        "/api/v1/order-items/{itemId}/status",
		Summary:     "Mark an individual KDS item preparing or ready",
		Tags:        []string{"kds"},
	}, func(ctx context.Context, input *struct {
		ItemID string `path:"itemId"`
		Body   struct {
			Status string `json:"status"`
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
		status := strings.ToLower(strings.TrimSpace(input.Body.Status))
		if status != "preparing" && status != "ready" {
			return nil, errUnprocessable("status must be 'preparing' or 'ready'")
		}
		item, err := s.q.GetOrderItem(ctx, itemID)
		if err != nil {
			return nil, mapDBError(err, "order item not found")
		}
		order, err := s.q.GetOrder(ctx, item.OrderID)
		if err != nil {
			return nil, mapDBError(err, "order not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, order.RestaurantID, kdsRoles...); err != nil {
			return nil, err
		}
		if item.Status == "cancelled" {
			return nil, errConflict("Cancelled items cannot change status.")
		}
		if item.Held {
			return nil, errConflict("Held items must be released before changing status.")
		}
		var events []pendingEvent
		var updated sqlc.OrderItem
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM orders WHERE id = $1 FOR UPDATE", order.ID); err != nil {
				return err
			}
			ticket, err := q.GetTicketByOrderStation(ctx, sqlc.GetTicketByOrderStationParams{OrderID: order.ID, Station: item.Station})
			if err != nil {
				if errors.Is(err, pgx.ErrNoRows) {
					return errNotFound("ticket not found")
				}
				return err
			}
			if ticket.Status == "completed" || ticket.Status == "cancelled" {
				return errConflict("Completed or cancelled tickets cannot be modified.")
			}
			if ticket.Held {
				return errConflict("Held tickets must be released before changing items.")
			}
			updated, err = q.SetOrderItemStatus(ctx, sqlc.SetOrderItemStatusParams{ID: item.ID, Status: status})
			if err != nil {
				return err
			}
			ticketStatus := ticket.Status
			if status == "ready" {
				notReady, err := q.CountTicketItemsNotReady(ctx, sqlc.CountTicketItemsNotReadyParams{OrderID: order.ID, Station: item.Station})
				if err != nil {
					return err
				}
				if notReady == 0 && ticketStatus != "ready" {
					t, err := q.SetTicketStatus(ctx, sqlc.SetTicketStatusParams{ID: ticket.ID, Status: "ready"})
					if err != nil {
						return err
					}
					ticketStatus = t.Status
				} else if notReady > 0 && (ticketStatus == "incoming" || ticketStatus == "acknowledged") {
					t, err := q.SetTicketStatus(ctx, sqlc.SetTicketStatusParams{ID: ticket.ID, Status: "preparing"})
					if err != nil {
						return err
					}
					ticketStatus = t.Status
				}
			} else if ticketStatus == "incoming" || ticketStatus == "acknowledged" {
				t, err := q.SetTicketStatus(ctx, sqlc.SetTicketStatusParams{ID: ticket.ID, Status: "preparing"})
				if err != nil {
					return err
				}
				ticketStatus = t.Status
			}
			if _, err := s.syncOrderFulfillmentStatus(ctx, q, order.ID); err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, order.RestaurantID, "ticket.item_status_changed", pgtype.UUID{Bytes: order.ID, Valid: true}, order.SessionID, map[string]any{
				"ticket_id":     ticket.ID.String(),
				"order_id":      order.ID.String(),
				"item_id":       item.ID.String(),
				"station":       item.Station,
				"item_status":   status,
				"ticket_status": ticketStatus,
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
		mods, err := s.q.ListOrderItemModifiersByOrder(ctx, order.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		mine := []sqlc.OrderItemModifier{}
		for _, m := range mods {
			if m.OrderItemID == item.ID {
				mine = append(mine, m)
			}
		}
		return &struct{ Body orderItemDTO }{Body: itemDTO(updated, mine)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setOrderItemHeld",
		Method:      http.MethodPut,
		Path:        "/api/v1/order-items/{itemId}/hold",
		Summary:     "Hold or release an individual KDS item (course hold)",
		Tags:        []string{"kds"},
	}, func(ctx context.Context, input *struct {
		ItemID string `path:"itemId"`
		Body   struct {
			Held bool `json:"held"`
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
		if item.Status == "cancelled" {
			return nil, errConflict("Cancelled items cannot be held.")
		}
		order, err := s.q.GetOrder(ctx, item.OrderID)
		if err != nil {
			return nil, mapDBError(err, "order not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, order.RestaurantID, kdsRoles...); err != nil {
			return nil, err
		}
		var events []pendingEvent
		var updated sqlc.OrderItem
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM orders WHERE id = $1 FOR UPDATE", order.ID); err != nil {
				return err
			}
			ticket, err := q.GetTicketByOrderStation(ctx, sqlc.GetTicketByOrderStationParams{OrderID: order.ID, Station: item.Station})
			if err != nil {
				if errors.Is(err, pgx.ErrNoRows) {
					return errNotFound("ticket not found")
				}
				return err
			}
			if ticket.Status == "completed" || ticket.Status == "cancelled" {
				return errConflict("Completed or cancelled tickets cannot be modified.")
			}
			updated, err = q.SetOrderItemHeld(ctx, sqlc.SetOrderItemHeldParams{ID: item.ID, Held: input.Body.Held})
			if err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, order.RestaurantID, "ticket.item_hold_changed", pgtype.UUID{Bytes: order.ID, Valid: true}, order.SessionID, map[string]any{
				"ticket_id": ticket.ID.String(),
				"order_id":  order.ID.String(),
				"item_id":   item.ID.String(),
				"station":   item.Station,
				"held":      input.Body.Held,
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
		mods, err := s.q.ListOrderItemModifiersByOrder(ctx, order.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		mine := []sqlc.OrderItemModifier{}
		for _, m := range mods {
			if m.OrderItemID == item.ID {
				mine = append(mine, m)
			}
		}
		return &struct{ Body orderItemDTO }{Body: itemDTO(updated, mine)}, nil
	})
}
