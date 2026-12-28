package api

import (
	"encoding/json"
	"net/http"
	"testing"
)

type eventsResponse struct {
	LatestEventID int64 `json:"latest_event_id"`
	Events        []struct {
		ID      int64           `json:"id"`
		Type    string          `json:"type"`
		Payload json.RawMessage `json:"payload"`
	} `json:"events"`
}

func (e *testEnv) listEvents() eventsResponse {
	e.t.Helper()
	raw := e.request(http.MethodGet, "/api/v1/restaurants/"+e.restaurantID+"/events?after=0", nil, true, http.StatusOK)
	var out eventsResponse
	if err := json.Unmarshal(raw, &out); err != nil {
		e.t.Fatalf("decode events: %v", err)
	}
	return out
}

func floorEventActions(events eventsResponse, afterID int64) []string {
	actions := []string{}
	for _, ev := range events.Events {
		if ev.Type != "floor.updated" || ev.ID <= afterID {
			continue
		}
		var payload struct {
			Action string `json:"action"`
		}
		if err := json.Unmarshal(ev.Payload, &payload); err == nil {
			actions = append(actions, payload.Action)
		}
	}
	return actions
}

func TestIntegrationFloorEventsCoverLayoutMutations(t *testing.T) {
	env := newIntegrationEnv(t)

	// Floor reads must stay event-free.
	before := env.listEvents()
	env.request(http.MethodGet, "/api/v1/restaurants/"+env.restaurantID+"/floor", nil, true, http.StatusOK)
	env.request(http.MethodGet, "/api/v1/restaurants/"+env.restaurantID+"/zones", nil, true, http.StatusOK)
	afterRead := env.listEvents()
	if afterRead.LatestEventID != before.LatestEventID {
		t.Fatalf("floor reads emitted events: latest %d -> %d", before.LatestEventID, afterRead.LatestEventID)
	}

	baseEventID := afterRead.LatestEventID
	zoneID := env.createZone("Esplanada")
	tableID := env.createTable(zoneID, "T1", 4, 10, 20)
	env.request(http.MethodPut, "/api/v1/zones/"+zoneID, map[string]any{"name": "Esplanada 2"}, true, http.StatusOK)
	env.request(http.MethodPut, "/api/v1/tables/"+tableID, map[string]any{
		"label": "T1", "capacity": 6, "zone_id": zoneID, "width": 140, "height": 90,
	}, true, http.StatusOK)
	env.request(http.MethodPut, "/api/v1/tables/"+tableID+"/position", map[string]any{
		"position_x": 120, "position_y": 240,
	}, true, http.StatusOK)
	env.request(http.MethodPut, "/api/v1/tables/"+tableID+"/disabled", map[string]any{"disabled": true}, true, http.StatusOK)
	env.request(http.MethodPut, "/api/v1/restaurants/"+env.restaurantID+"/layout", map[string]any{
		"positions": []map[string]any{{"table_id": tableID, "position_x": 300, "position_y": 310}},
	}, true, http.StatusOK)
	env.request(http.MethodDelete, "/api/v1/tables/"+tableID, nil, true, http.StatusNoContent)
	env.request(http.MethodDelete, "/api/v1/zones/"+zoneID, nil, true, http.StatusNoContent)

	events := env.listEvents()
	actions := floorEventActions(events, baseEventID)
	want := []string{
		"zone.created", "table.created", "zone.updated", "table.updated",
		"table.moved", "table.disabled_changed", "layout.saved",
		"table.deleted", "zone.archived",
	}
	if len(actions) != len(want) {
		t.Fatalf("floor.updated actions = %v, want %v", actions, want)
	}
	for i := range want {
		if actions[i] != want[i] {
			t.Fatalf("floor.updated actions = %v, want %v", actions, want)
		}
	}
	last := events.Events[len(events.Events)-1]
	if last.Type != "floor.updated" || last.ID != events.LatestEventID {
		t.Fatalf("expected last event floor.updated id %d, got %+v", events.LatestEventID, last)
	}
}
