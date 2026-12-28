package api

import (
	"context"
	"net/http"
	"reflect"
	"testing"
	"time"

	"github.com/google/uuid"

	"pos-platform/backend/internal/database/sqlc"
)

func TestCustomerOrdersBatchMatchesLegacyAndReducesQueries(t *testing.T) {
	env := newIntegrationEnv(t)
	_, bitoqueID := env.createTakeawayMenu()

	now := time.Now().UTC().AddDate(0, 0, 2)
	pickup := time.Date(now.Year(), now.Month(), now.Day(), 19, 0, 0, 0, time.UTC)
	for i := 0; i < 2; i++ {
		env.request(http.MethodPost, "/api/v1/public/restaurants/"+env.restaurantID+"/takeaway-orders", map[string]any{
			"submission_id":  uuid.NewString(),
			"customer_name":  "Ana Test",
			"customer_phone": "+351 912 345 676",
			"customer_email": "ana@example.test",
			"customer_nif":   "123456789",
			"pickup_at":      pickup.Format(time.RFC3339),
			"notes":          "Sem talheres",
			"items": []map[string]any{
				{"product_id": bitoqueID, "quantity": 1, "course": "main", "notes": "sem molho", "modifier_option_ids": []string{}},
			},
		}, false, http.StatusCreated)
	}

	target := env.openSession(env.table2ID, 3)
	env.submitDineInOrder(target.ID, env.picanhaID, 1)
	env.submitDineInOrder(target.ID, env.aguaID, 2)
	table4ID := env.createTable(env.zoneID, "4", 2, 580, 10)
	source := env.openSession(table4ID, 2)
	env.submitDineInOrder(source.ID, env.aguaID, 1)
	env.request(http.MethodPost, "/api/v1/sessions/"+target.ID+"/merge", map[string]any{"source_session_id": source.ID}, true, http.StatusOK)

	ctx := context.Background()
	if _, err := env.pool.Exec(ctx, `UPDATE orders SET channel = 'qr' WHERE session_id = ANY($1::uuid[])`, []string{target.ID, source.ID}); err != nil {
		t.Fatalf("mark session orders as qr channel: %v", err)
	}

	s := &server{}
	restID := uuid.MustParse(env.restaurantID)

	legacyCounter := &countingDBTX{db: env.pool}
	legacyQ := sqlc.New(legacyCounter)
	rows, err := legacyQ.ListCustomerOrdersByRestaurant(ctx, sqlc.ListCustomerOrdersByRestaurantParams{RestaurantID: restID})
	if err != nil {
		t.Fatalf("list customer orders: %v", err)
	}
	if len(rows) != 5 {
		t.Fatalf("expected 5 customer orders, got %d", len(rows))
	}
	legacy := make([]customerOrderDTO, 0, len(rows))
	for _, r := range rows {
		order := sqlc.Order{
			ID: r.ID, RestaurantID: r.RestaurantID, SessionID: r.SessionID, TableID: r.TableID,
			Type: r.Type, RoundNumber: r.RoundNumber, SubmissionID: r.SubmissionID, CreatedBy: r.CreatedBy,
			PickupNumber: r.PickupNumber, Notes: r.Notes, CreatedAt: r.CreatedAt, UpdatedAt: r.UpdatedAt,
			Channel: r.Channel, CustomerName: r.CustomerName, CustomerPhone: r.CustomerPhone, CustomerEmail: r.CustomerEmail, CustomerNif: r.CustomerNif,
			PickupAt: r.PickupAt, PublicRef: r.PublicRef, Status: r.Status, RejectionReason: r.RejectionReason,
			AcceptedAt: r.AcceptedAt, CollectedAt: r.CollectedAt,
		}
		dto, err := s.customerOrderDetail(ctx, legacyQ, order)
		if err != nil {
			t.Fatalf("legacy customer order detail: %v", err)
		}
		if r.BillID.Valid {
			id := optionalUUID(r.BillID).String()
			dto.BillID = &id
			if r.BillTotalCents != nil {
				dto.BillTotalCents = *r.BillTotalCents
			}
			if r.BillPaidCents != nil {
				dto.BillPaidCents = *r.BillPaidCents
			}
		}
		legacy = append(legacy, dto)
	}

	optimizedCounter := &countingDBTX{db: env.pool}
	optimized, err := s.customerOrdersForRestaurant(ctx, sqlc.New(optimizedCounter), restID, nil)
	if err != nil {
		t.Fatalf("batched customer orders: %v", err)
	}
	if !reflect.DeepEqual(optimized, legacy) {
		t.Fatalf("batched customer orders differ from legacy:\nbatched=%+v\nlegacy=%+v", optimized, legacy)
	}
	if optimizedCounter.count != 8 {
		t.Fatalf("batched customer orders query count = %d, want 8", optimizedCounter.count)
	}
	if legacyCounter.count <= optimizedCounter.count {
		t.Fatalf("expected legacy query count (%d) to exceed batched count (%d)", legacyCounter.count, optimizedCounter.count)
	}
	sessionOrders := 0
	for _, dto := range optimized {
		if dto.SessionID != nil {
			sessionOrders++
			if dto.BillID == nil {
				t.Fatalf("session customer order %s missing bill id", dto.ID)
			}
		}
	}
	if sessionOrders != 3 {
		t.Fatalf("expected 3 session customer orders, got %d", sessionOrders)
	}
}

func TestPublicOrderDTOsBatchMatchesLegacyAndReducesQueries(t *testing.T) {
	env := newIntegrationEnv(t)
	ctx := context.Background()
	q := sqlc.New(env.pool)

	target := env.openSession(env.table2ID, 3)
	env.submitDineInOrder(target.ID, env.picanhaID, 1)
	env.submitDineInOrder(target.ID, env.aguaID, 2)
	table4ID := env.createTable(env.zoneID, "4", 2, 580, 10)
	source := env.openSession(table4ID, 2)
	env.submitDineInOrder(source.ID, env.aguaID, 1)
	env.request(http.MethodPost, "/api/v1/sessions/"+target.ID+"/merge", map[string]any{"source_session_id": source.ID}, true, http.StatusOK)

	targetUUID := uuid.MustParse(target.ID)
	orders, err := q.ListOrdersBySessionWithMerged(ctx, targetUUID)
	if err != nil {
		t.Fatalf("list session orders: %v", err)
	}
	if len(orders) != 3 {
		t.Fatalf("expected 3 orders, got %d", len(orders))
	}
	rest, err := q.GetRestaurant(ctx, uuid.MustParse(env.restaurantID))
	if err != nil {
		t.Fatalf("get restaurant: %v", err)
	}

	legacyCounter := &countingDBTX{db: env.pool}
	legacyQ := sqlc.New(legacyCounter)
	legacy := make([]publicOrderDTO, 0, len(orders))
	for _, o := range orders {
		dto, err := publicOrderDTOFor(ctx, legacyQ, o, rest)
		if err != nil {
			t.Fatalf("legacy public order DTO: %v", err)
		}
		legacy = append(legacy, dto)
	}

	optimizedCounter := &countingDBTX{db: env.pool}
	optimized, err := publicOrderDTOsForOrders(ctx, sqlc.New(optimizedCounter), orders, rest)
	if err != nil {
		t.Fatalf("batched public order DTOs: %v", err)
	}
	if !reflect.DeepEqual(optimized, legacy) {
		t.Fatalf("batched public order DTOs differ from legacy:\nbatched=%+v\nlegacy=%+v", optimized, legacy)
	}
	if legacyCounter.count != 9 {
		t.Fatalf("legacy public order query count = %d, want 9", legacyCounter.count)
	}
	if optimizedCounter.count != 3 {
		t.Fatalf("batched public order query count = %d, want 3", optimizedCounter.count)
	}
	for _, dto := range optimized {
		if dto.TableLabel == "" {
			t.Fatalf("public order %s missing table label", dto.Reference)
		}
	}
}
