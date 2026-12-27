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

type publicQRTableDTO struct {
	ID       string `json:"id"`
	Label    string `json:"label"`
	ZoneName string `json:"zone_name"`
	Capacity int    `json:"capacity"`
}

type publicQRBillDTO struct {
	ID             string `json:"id"`
	Status         string `json:"status"`
	SubtotalCents  int64  `json:"subtotal_cents"`
	DiscountCents  int64  `json:"discount_cents"`
	VatCents       int64  `json:"vat_cents"`
	TotalCents     int64  `json:"total_cents"`
	PaidCents      int64  `json:"paid_cents"`
	RemainingCents int64  `json:"remaining_cents"`
}

type publicQRSessionDTO struct {
	ID                 string           `json:"id"`
	RestaurantID       string           `json:"restaurant_id"`
	RestaurantName     string           `json:"restaurant_name"`
	RestaurantTimezone string           `json:"restaurant_timezone"`
	Currency           string           `json:"currency"`
	TableID            string           `json:"table_id"`
	TableLabel         string           `json:"table_label"`
	ZoneName           string           `json:"zone_name"`
	Status             string           `json:"status"`
	GuestCount         int              `json:"guest_count"`
	ApprovalRequired   bool             `json:"approval_required"`
	QROrderingEnabled  bool             `json:"qr_ordering_enabled"`
	Bill               *publicQRBillDTO `json:"bill"`
	Orders             []publicOrderDTO `json:"orders"`
	OpenedAt           time.Time        `json:"opened_at"`
	ClosedAt           *time.Time       `json:"closed_at"`
	UpdatedAt          time.Time        `json:"updated_at"`
}

type publicQRContextDTO struct {
	Restaurant        publicRestaurantDTO `json:"restaurant"`
	Table             publicQRTableDTO    `json:"table"`
	Session           *publicQRSessionDTO `json:"session"`
	RequiresStaffOpen bool                `json:"requires_staff_open"`
}

type publicQROrderBody struct {
	SubmissionID string           `json:"submission_id"`
	TableToken   string           `json:"table_token"`
	SessionID    string           `json:"session_id"`
	GuestName    string           `json:"guest_name"`
	Notes        string           `json:"notes"`
	Items        []orderItemInput `json:"items"`
}

func (s *server) resolvePublicQRTable(ctx context.Context, q *sqlc.Queries, rawRestaurantID, rawToken string) (sqlc.Restaurant, sqlc.DiningTable, error) {
	restID, err := parseUUID(rawRestaurantID, "restaurantId")
	if err != nil {
		return sqlc.Restaurant{}, sqlc.DiningTable{}, err
	}
	rest, err := q.GetRestaurant(ctx, restID)
	if err != nil || rest.ArchivedAt.Valid {
		return sqlc.Restaurant{}, sqlc.DiningTable{}, errNotFound("restaurant not found")
	}
	tokenRaw := strings.TrimSpace(rawToken)
	if tokenRaw == "" {
		return sqlc.Restaurant{}, sqlc.DiningTable{}, errUnprocessable("table token is required")
	}
	token, err := uuid.Parse(tokenRaw)
	if err != nil {
		return sqlc.Restaurant{}, sqlc.DiningTable{}, errNotFound("table not found")
	}
	table, err := q.GetDiningTableByQRToken(ctx, token)
	if err != nil || table.RestaurantID != rest.ID || table.Disabled {
		return sqlc.Restaurant{}, sqlc.DiningTable{}, errNotFound("table not found")
	}
	if !rest.QrOrderingEnabled {
		return sqlc.Restaurant{}, sqlc.DiningTable{}, errUnprocessable("QR ordering is not enabled for this restaurant.")
	}
	return rest, table, nil
}

func (s *server) publicQRSessionSnapshot(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant, session sqlc.TableSession) (publicQRSessionDTO, error) {
	table, err := q.GetDiningTable(ctx, session.TableID)
	if err != nil {
		return publicQRSessionDTO{}, err
	}
	zone, err := q.GetZone(ctx, table.ZoneID)
	if err != nil {
		return publicQRSessionDTO{}, err
	}
	orders, err := q.ListOrdersBySessionWithMerged(ctx, pgtype.UUID{Bytes: session.ID, Valid: true})
	if err != nil {
		return publicQRSessionDTO{}, err
	}
	out := publicQRSessionDTO{
		ID:                 session.ID.String(),
		RestaurantID:       rest.ID.String(),
		RestaurantName:     rest.Name,
		RestaurantTimezone: rest.Timezone,
		Currency:           rest.Currency,
		TableID:            table.ID.String(),
		TableLabel:         table.Label,
		ZoneName:           zone.Name,
		Status:             session.Status,
		GuestCount:         int(session.GuestCount),
		ApprovalRequired:   rest.QrOrdersRequireApproval,
		QROrderingEnabled:  rest.QrOrderingEnabled,
		Orders:             make([]publicOrderDTO, 0, len(orders)),
		OpenedAt:           session.OpenedAt,
		ClosedAt:           optionalTime(session.ClosedAt),
		UpdatedAt:          session.UpdatedAt,
	}
	for _, o := range orders {
		dto, err := publicOrderDTOFor(ctx, q, o, rest)
		if err != nil {
			return publicQRSessionDTO{}, err
		}
		out.Orders = append(out.Orders, dto)
	}
	var bill sqlc.Bill
	bill, err = q.GetOpenBillBySession(ctx, pgtype.UUID{Bytes: session.ID, Valid: true})
	if errors.Is(err, pgx.ErrNoRows) {
		bill, err = q.GetBillBySession(ctx, pgtype.UUID{Bytes: session.ID, Valid: true})
	}
	if err == nil {
		remaining := bill.TotalCents - bill.PaidCents
		if remaining < 0 {
			remaining = 0
		}
		out.Bill = &publicQRBillDTO{
			ID:             bill.ID.String(),
			Status:         bill.Status,
			SubtotalCents:  bill.SubtotalCents,
			DiscountCents:  bill.DiscountCents,
			VatCents:       bill.VatCents,
			TotalCents:     bill.TotalCents,
			PaidCents:      bill.PaidCents,
			RemainingCents: remaining,
		}
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return publicQRSessionDTO{}, err
	}
	return out, nil
}

func (s *server) registerPublicQR(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "resolvePublicQRTable",
		Method:      http.MethodGet,
		Path:        "/api/v1/public/qr/{restaurantId}",
		Summary:     "Resolve a table QR code to its restaurant, table and active session",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Table        string `query:"table"`
	}) (*struct{ Body publicQRContextDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		rest, table, err := s.resolvePublicQRTable(ctx, s.q, input.RestaurantID, input.Table)
		if err != nil {
			return nil, err
		}
		zoneName := ""
		if zone, err := s.q.GetZone(ctx, table.ZoneID); err == nil {
			zoneName = zone.Name
		}
		restDTO, err := s.publicRestaurantDetail(ctx, s.q, rest)
		if err != nil {
			return nil, errInternal(err)
		}
		out := publicQRContextDTO{
			Restaurant: restDTO,
			Table: publicQRTableDTO{
				ID: table.ID.String(), Label: table.Label, ZoneName: zoneName, Capacity: int(table.Capacity),
			},
		}
		session, err := s.q.GetActiveSessionByTable(ctx, table.ID)
		if errors.Is(err, pgx.ErrNoRows) {
			// Guests seated at a table merged into another still order into the target session.
			merged, merr := s.q.GetMergedSessionByTable(ctx, table.ID)
			if merr == nil && merged.MergedIntoSessionID.Valid {
				target, terr := s.q.GetSession(ctx, optionalUUID(merged.MergedIntoSessionID))
				if terr == nil && target.RestaurantID == rest.ID && (target.Status == "open" || target.Status == "bill_requested") {
					session = target
					err = nil
				}
			} else if merr != nil && !errors.Is(merr, pgx.ErrNoRows) {
				return nil, errInternal(merr)
			}
		}
		if errors.Is(err, pgx.ErrNoRows) {
			out.RequiresStaffOpen = true
		} else if err != nil {
			return nil, errInternal(err)
		} else {
			snapshot, err := s.publicQRSessionSnapshot(ctx, s.q, rest, session)
			if err != nil {
				return nil, errInternal(err)
			}
			out.Session = &snapshot
		}
		return &struct{ Body publicQRContextDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "submitPublicQROrder",
		Method:        http.MethodPost,
		Path:          "/api/v1/public/qr/{restaurantId}/orders",
		Summary:       "Add a customer round to an open table session (no online payment)",
		Tags:          []string{"public"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         publicQROrderBody
	}) (*struct{ Body publicOrderDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		rest, table, err := s.resolvePublicQRTable(ctx, s.q, input.RestaurantID, input.Body.TableToken)
		if err != nil {
			return nil, err
		}
		result, err := s.submitPublicQROrder(ctx, rest, table, input.Body)
		if err != nil {
			return nil, err
		}
		s.publishEvents(result.events)
		dto, err := publicOrderDTOFor(ctx, s.q, result.order, rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body publicOrderDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getPublicQRSession",
		Method:      http.MethodGet,
		Path:        "/api/v1/public/qr/sessions/{sessionId}",
		Summary:     "Live shared bill and order status for a QR table session",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		SessionID string `path:"sessionId"`
	}) (*struct{ Body publicQRSessionDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		sessionID, err := parseUUID(input.SessionID, "sessionId")
		if err != nil {
			return nil, err
		}
		session, err := s.q.GetSession(ctx, sessionID)
		if err != nil {
			return nil, errNotFound("session not found")
		}
		rest, err := s.q.GetRestaurant(ctx, session.RestaurantID)
		if err != nil || rest.ArchivedAt.Valid {
			return nil, errNotFound("session not found")
		}
		snapshot, err := s.publicQRSessionSnapshot(ctx, s.q, rest, session)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body publicQRSessionDTO }{Body: snapshot}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "requestPublicQRBill",
		Method:      http.MethodPost,
		Path:        "/api/v1/public/qr/sessions/{sessionId}/request-bill",
		Summary:     "Request the bill from a table via QR ordering",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		SessionID string `path:"sessionId"`
	}) (*struct{ Body publicQRSessionDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		sessionID, err := parseUUID(input.SessionID, "sessionId")
		if err != nil {
			return nil, err
		}
		session, err := s.q.GetSession(ctx, sessionID)
		if err != nil {
			return nil, errNotFound("session not found")
		}
		rest, err := s.q.GetRestaurant(ctx, session.RestaurantID)
		if err != nil || rest.ArchivedAt.Valid {
			return nil, errNotFound("session not found")
		}
		if !rest.QrOrderingEnabled {
			return nil, errUnprocessable("QR ordering is not enabled for this restaurant.")
		}
		if session.Status == "closed" || session.Status == "merged" {
			return nil, errConflict("This table session is closed.")
		}
		if session.Status == "bill_requested" {
			snapshot, err := s.publicQRSessionSnapshot(ctx, s.q, rest, session)
			if err != nil {
				return nil, errInternal(err)
			}
			return &struct{ Body publicQRSessionDTO }{Body: snapshot}, nil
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
			if current.Status == "closed" || current.Status == "merged" {
				return errConflict("This table session is closed.")
			}
			if current.Status == "bill_requested" {
				updated = current
				return nil
			}
			table, err := q.GetDiningTable(ctx, current.TableID)
			if err != nil {
				return err
			}
			sessionUUID := pgtype.UUID{Bytes: current.ID, Valid: true}
			var bill sqlc.Bill
			bill, err = q.GetOpenBillBySession(ctx, sessionUUID)
			if errors.Is(err, pgx.ErrNoRows) {
				bill, err = q.CreateBill(ctx, sqlc.CreateBillParams{
					RestaurantID: current.RestaurantID, SessionID: sessionUUID, Type: "dine_in",
				})
			}
			if err != nil {
				return err
			}
			if _, err := s.recomputeBill(ctx, q, bill.ID); err != nil {
				return err
			}
			updated, err = q.UpdateSessionStatus(ctx, sqlc.UpdateSessionStatusParams{ID: current.ID, Status: "bill_requested"})
			if err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, current.RestaurantID, "bill.requested", pgtype.UUID{}, sessionUUID, map[string]any{
				"session_id": current.ID.String(), "bill_id": bill.ID.String(), "table_label": table.Label,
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
		snapshot, err := s.publicQRSessionSnapshot(ctx, s.q, rest, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body publicQRSessionDTO }{Body: snapshot}, nil
	})
}

func qrSessionMatchesTable(ctx context.Context, q *sqlc.Queries, session sqlc.TableSession, restID, tableID uuid.UUID) (bool, error) {
	if session.RestaurantID != restID {
		return false, nil
	}
	if session.TableID == tableID {
		return true, nil
	}
	merged, err := q.GetMergedSessionByTable(ctx, tableID)
	if errors.Is(err, pgx.ErrNoRows) {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	return merged.MergedIntoSessionID.Valid && optionalUUID(merged.MergedIntoSessionID) == session.ID, nil
}

func (s *server) submitPublicQROrder(ctx context.Context, rest sqlc.Restaurant, table sqlc.DiningTable, body publicQROrderBody) (submittedPublicOrder, error) {
	submissionID, err := uuid.Parse(strings.TrimSpace(body.SubmissionID))
	if err != nil {
		return submittedPublicOrder{}, errUnprocessable("submission_id must be a valid UUID")
	}
	if existing, err := s.q.GetOrderBySubmissionID(ctx, submissionID); err == nil {
		if existing.RestaurantID != rest.ID {
			return submittedPublicOrder{}, errConflict("submission_id was already used for another restaurant.")
		}
		return submittedPublicOrder{order: existing}, nil
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return submittedPublicOrder{}, errInternal(err)
	}
	sessionID, err := parseUUID(body.SessionID, "session_id")
	if err != nil {
		return submittedPublicOrder{}, err
	}
	session, err := s.q.GetSession(ctx, sessionID)
	if err != nil {
		return submittedPublicOrder{}, errNotFound("session not found")
	}
	matches, err := qrSessionMatchesTable(ctx, s.q, session, rest.ID, table.ID)
	if err != nil {
		return submittedPublicOrder{}, errInternal(err)
	}
	if !matches {
		return submittedPublicOrder{}, errNotFound("session not found")
	}
	if session.Status == "bill_requested" {
		return submittedPublicOrder{}, errConflict("The bill has already been requested for this table. Ask staff before ordering more.")
	}
	if session.Status != "open" {
		return submittedPublicOrder{}, errConflict("This table session is not open for new orders. Ask staff to open the table.")
	}
	pauses, err := s.q.ListServicePauses(ctx, rest.ID)
	if err != nil {
		return submittedPublicOrder{}, errInternal(err)
	}
	if pause, paused := activePauseAt(pauses, "dine_in", time.Now()); paused {
		msg := "Dine-in service is temporarily paused."
		if reason := pauseReason(pause); reason != "" {
			msg = "Dine-in service is temporarily paused: " + reason
		}
		return submittedPublicOrder{}, errUnprocessable(msg)
	}
	guestName := trimmed(body.GuestName)
	if len([]rune(guestName)) > 120 {
		return submittedPublicOrder{}, errUnprocessable("guest_name must be 120 characters or fewer")
	}
	if guestName == "" {
		guestName = "Hóspede"
	}
	notes := trimmed(body.Notes)
	if len([]rune(notes)) > 500 {
		return submittedPublicOrder{}, errUnprocessable("notes must be 500 characters or fewer")
	}

	var created sqlc.Order
	var events []pendingEvent
	txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
		if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "order:"+submissionID.String()); err != nil {
			return err
		}
		if existing, err := q.GetOrderBySubmissionID(ctx, submissionID); err == nil {
			if existing.RestaurantID != rest.ID {
				return errConflict("submission_id was already used for another restaurant.")
			}
			created = existing
			return nil
		} else if !errors.Is(err, pgx.ErrNoRows) {
			return err
		}
		if _, err := tx.Exec(ctx, "SELECT id FROM table_sessions WHERE id = $1 FOR UPDATE", session.ID); err != nil {
			return err
		}
		current, err := q.GetSession(ctx, session.ID)
		if err != nil {
			return err
		}
		matches, err := qrSessionMatchesTable(ctx, q, current, rest.ID, table.ID)
		if err != nil {
			return err
		}
		if !matches {
			return errNotFound("session not found")
		}
		if current.Status == "bill_requested" {
			return errConflict("The bill has already been requested for this table. Ask staff before ordering more.")
		}
		if current.Status != "open" {
			return errConflict("This table session is not open for new orders. Ask staff to open the table.")
		}
		currentRest, err := q.GetRestaurant(ctx, rest.ID)
		if err != nil {
			return err
		}
		if currentRest.ArchivedAt.Valid || !currentRest.QrOrderingEnabled {
			return errUnprocessable("QR ordering is not enabled for this restaurant.")
		}
		pauses, err := q.ListServicePauses(ctx, rest.ID)
		if err != nil {
			return err
		}
		if pause, paused := activePauseAt(pauses, "dine_in", time.Now()); paused {
			msg := "Dine-in service is temporarily paused."
			if reason := pauseReason(pause); reason != "" {
				msg = "Dine-in service is temporarily paused: " + reason
			}
			return errUnprocessable(msg)
		}
		priced, err := resolveOrderItems(ctx, q, rest.ID, "dine_in", body.Items)
		if err != nil {
			return err
		}
		count, err := q.CountOrdersBySessionWithMerged(ctx, pgtype.UUID{Bytes: current.ID, Valid: true})
		if err != nil {
			return err
		}
		ref, err := newReference("QR-")
		if err != nil {
			return err
		}
		status := "received"
		if !currentRest.QrOrdersRequireApproval {
			status = "accepted"
		}
		created, err = q.CreateCustomerOrder(ctx, sqlc.CreateCustomerOrderParams{
			RestaurantID: rest.ID,
			SessionID:    pgtype.UUID{Bytes: current.ID, Valid: true},
			TableID:      pgtype.UUID{Bytes: table.ID, Valid: true},
			Type:         "dine_in",
			RoundNumber:  int32(count) + 1,
			SubmissionID: submissionID,
			Notes:        notes,
			Channel:      "qr",
			CustomerName: guestName,
			PublicRef:    &ref,
			Status:       status,
		})
		if err != nil {
			return err
		}
		if _, err := s.createOrderItemsFromPriced(ctx, q, created, priced); err != nil {
			return err
		}
		if status == "accepted" {
			if err := s.activateOrder(ctx, q, currentRest, created, pgtype.UUID{}); err != nil {
				return err
			}
		}
		eventType := "order.received"
		if status == "accepted" {
			eventType = "order.accepted"
		}
		return s.emitEvent(ctx, q, &events, rest.ID, eventType, pgtype.UUID{Bytes: created.ID, Valid: true}, pgtype.UUID{Bytes: current.ID, Valid: true}, map[string]any{
			"order_id": created.ID.String(), "reference": ref, "channel": "qr", "status": status,
			"session_id": current.ID.String(), "table_label": table.Label, "guest_name": guestName,
			"round_number": created.RoundNumber,
		})
	})
	if txErr != nil {
		var he huma.StatusError
		if errors.As(txErr, &he) {
			return submittedPublicOrder{}, txErr
		}
		return submittedPublicOrder{}, mapDBError(txErr, "")
	}
	return submittedPublicOrder{order: created, events: events}, nil
}
