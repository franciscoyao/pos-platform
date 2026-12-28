package api

import (
	"context"
	"net/http"
	"reflect"
	"testing"

	"github.com/google/uuid"

	"pos-platform/backend/internal/database/sqlc"
)

func TestLoadOrderDTOsBatchMatchesLegacyAndReducesQueries(t *testing.T) {
	env := newIntegrationEnv(t)
	s := &server{}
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
		t.Fatalf("expected 3 orders across merged session, got %d", len(orders))
	}

	legacyCounter := &countingDBTX{db: env.pool}
	legacyQ := sqlc.New(legacyCounter)
	legacy := make([]orderDTO, 0, len(orders))
	for _, o := range orders {
		dto, err := s.orderDTOFor(ctx, legacyQ, o)
		if err != nil {
			t.Fatalf("legacy order DTO: %v", err)
		}
		legacy = append(legacy, dto)
	}

	optimizedCounter := &countingDBTX{db: env.pool}
	optimized, err := loadOrderDTOs(ctx, sqlc.New(optimizedCounter), orders)
	if err != nil {
		t.Fatalf("batched order DTOs: %v", err)
	}

	if !reflect.DeepEqual(optimized, legacy) {
		t.Fatalf("batched order DTOs differ from legacy:\nbatched=%+v\nlegacy=%+v", optimized, legacy)
	}
	if legacyCounter.count != 11 {
		t.Fatalf("legacy query count = %d, want 11 (2 target orders * 3 + merged order * 5)", legacyCounter.count)
	}
	if optimizedCounter.count != 4 {
		t.Fatalf("batched query count = %d, want 4", optimizedCounter.count)
	}
	for _, dto := range optimized {
		if dto.BillID == nil {
			t.Fatalf("order %s missing bill id", dto.ID)
		}
	}
}
