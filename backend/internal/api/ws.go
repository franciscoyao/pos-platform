package api

import (
	"context"
	"encoding/json"
	"net/http"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/go-chi/chi/v5"
	"github.com/google/uuid"
	"github.com/gorilla/websocket"

	"pos-platform/backend/internal/database/sqlc"
)

type wsMessage struct {
	Type          string          `json:"type"`
	ID            int64           `json:"id,omitempty"`
	Event         string          `json:"event,omitempty"`
	OrderID       *string         `json:"order_id,omitempty"`
	SessionID     *string         `json:"session_id,omitempty"`
	Payload       json.RawMessage `json:"payload,omitempty"`
	CreatedAt     time.Time       `json:"created_at,omitempty"`
	LatestEventID int64           `json:"latest_event_id,omitempty"`
	Detail        string          `json:"detail,omitempty"`
}

type wsClient struct {
	ch        chan wsMessage
	sessionID *uuid.UUID
}

func (c *wsClient) accepts(msg wsMessage) bool {
	if c.sessionID == nil {
		return true
	}
	return msg.SessionID != nil && *msg.SessionID == c.sessionID.String()
}

type hub struct {
	mu    sync.Mutex
	rooms map[uuid.UUID]map[*wsClient]struct{}
}

func newHub() *hub {
	return &hub{rooms: map[uuid.UUID]map[*wsClient]struct{}{}}
}

func (h *hub) subscribe(restaurantID uuid.UUID, sessionID *uuid.UUID) *wsClient {
	c := &wsClient{ch: make(chan wsMessage, 128), sessionID: sessionID}
	h.mu.Lock()
	defer h.mu.Unlock()
	room := h.rooms[restaurantID]
	if room == nil {
		room = map[*wsClient]struct{}{}
		h.rooms[restaurantID] = room
	}
	room[c] = struct{}{}
	return c
}

func (h *hub) unsubscribe(restaurantID uuid.UUID, c *wsClient) {
	h.mu.Lock()
	defer h.mu.Unlock()
	room := h.rooms[restaurantID]
	if room == nil {
		return
	}
	if _, ok := room[c]; ok {
		delete(room, c)
		close(c.ch)
	}
	if len(room) == 0 {
		delete(h.rooms, restaurantID)
	}
}

// publish fans the message out to every subscriber of the restaurant. Slow
// subscribers that cannot keep up are disconnected so they reconnect and
// recover full state from the persisted event log/snapshot.
func (h *hub) publish(restaurantID uuid.UUID, msg wsMessage) {
	h.mu.Lock()
	defer h.mu.Unlock()
	room := h.rooms[restaurantID]
	for c := range room {
		if !c.accepts(msg) {
			continue
		}
		select {
		case c.ch <- msg:
		default:
			delete(room, c)
			close(c.ch)
		}
	}
}

func eventToWSMessage(row sqlc.OrderEvent) wsMessage {
	return wsMessage{
		Type:      "event",
		ID:        row.ID,
		Event:     row.Type,
		OrderID:   optionalUUIDPtr(row.OrderID),
		SessionID: optionalUUIDPtr(row.SessionID),
		Payload:   json.RawMessage(row.Payload),
		CreatedAt: row.CreatedAt,
	}
}

var wsUpgrader = websocket.Upgrader{
	ReadBufferSize:  1024,
	WriteBufferSize: 4096,
	CheckOrigin:     func(r *http.Request) bool { return true },
}

func (s *server) userCanAccessRestaurant(ctx context.Context, q *sqlc.Queries, user sqlc.User, restID uuid.UUID) bool {
	rest, err := q.GetRestaurant(ctx, restID)
	if err != nil || rest.OrganizationID != user.OrganizationID {
		return false
	}
	if user.IsOwner {
		return true
	}
	_, err = q.GetMembershipRole(ctx, sqlc.GetMembershipRoleParams{UserID: user.ID, RestaurantID: restID})
	return err == nil
}

func (s *server) registerWebSocket(router chi.Router) {
	router.Get("/api/v1/ws", s.handleWebSocket)
	router.Get("/api/v1/ws/public", s.handlePublicWebSocket)
}

func (s *server) handleWebSocket(w http.ResponseWriter, r *http.Request) {
	if s.pool == nil || s.q == nil {
		writeProblem(w, http.StatusServiceUnavailable, "Service Unavailable", "database is not configured")
		return
	}
	token := strings.TrimSpace(r.URL.Query().Get("token"))
	if token == "" {
		token = bearerToken(r)
	}
	if token == "" {
		writeProblem(w, http.StatusUnauthorized, "Unauthorized", "Missing token.")
		return
	}
	restID, err := uuid.Parse(strings.TrimSpace(r.URL.Query().Get("restaurant_id")))
	if err != nil {
		writeProblem(w, http.StatusBadRequest, "Bad Request", "restaurant_id must be a valid UUID.")
		return
	}
	q := sqlc.New(s.pool)
	row, err := q.GetSessionUser(r.Context(), hashToken(token))
	if err != nil || !row.User.Active {
		writeProblem(w, http.StatusUnauthorized, "Unauthorized", "The session is invalid or has expired.")
		return
	}
	if !s.userCanAccessRestaurant(r.Context(), q, row.User, restID) {
		writeProblem(w, http.StatusForbidden, "Forbidden", "You do not have access to this restaurant.")
		return
	}
	afterParam := strings.TrimSpace(r.URL.Query().Get("after"))
	var replayAfter int64 = -1
	if afterParam != "" {
		if parsed, err := strconv.ParseInt(afterParam, 10, 64); err == nil && parsed >= 0 {
			replayAfter = parsed
		}
	}

	conn, err := wsUpgrader.Upgrade(w, r, nil)
	if err != nil {
		return
	}
	client := s.hub.subscribe(restID, nil)
	defer func() {
		s.hub.unsubscribe(restID, client)
		_ = conn.Close()
	}()

	latest, err := q.GetLatestEventID(r.Context(), restID)
	if err != nil {
		latest = 0
	}
	writeMsg := func(msg wsMessage) error {
		_ = conn.SetWriteDeadline(time.Now().Add(10 * time.Second))
		return conn.WriteJSON(msg)
	}
	if err := writeMsg(wsMessage{Type: "connected", LatestEventID: latest}); err != nil {
		return
	}
	if replayAfter >= 0 {
		events, err := q.ListEventsAfter(r.Context(), sqlc.ListEventsAfterParams{RestaurantID: restID, ID: replayAfter})
		if err == nil {
			for _, ev := range events {
				if err := writeMsg(eventToWSMessage(ev)); err != nil {
					return
				}
			}
		}
	}

	// Reader goroutine handles control frames and detects disconnects.
	done := make(chan struct{})
	go func() {
		defer close(done)
		conn.SetReadLimit(4096)
		_ = conn.SetReadDeadline(time.Now().Add(90 * time.Second))
		conn.SetPongHandler(func(string) error {
			return conn.SetReadDeadline(time.Now().Add(90 * time.Second))
		})
		for {
			if _, _, err := conn.ReadMessage(); err != nil {
				return
			}
		}
	}()

	ticker := time.NewTicker(25 * time.Second)
	defer ticker.Stop()
	for {
		select {
		case <-done:
			return
		case msg, ok := <-client.ch:
			if !ok {
				_ = writeMsg(wsMessage{Type: "resync", Detail: "Too many pending events; reconnect and reload state."})
				return
			}
			if err := writeMsg(msg); err != nil {
				return
			}
		case <-ticker.C:
			_ = conn.SetWriteDeadline(time.Now().Add(10 * time.Second))
			if err := conn.WriteMessage(websocket.PingMessage, nil); err != nil {
				return
			}
		}
	}
}

// handlePublicWebSocket gives a QR table session a capability-scoped live
// stream. Only persisted events linked to the session UUID are delivered, so
// other tables and staff-only events in the restaurant room are never exposed.
func (s *server) handlePublicWebSocket(w http.ResponseWriter, r *http.Request) {
	if s.pool == nil || s.q == nil {
		writeProblem(w, http.StatusServiceUnavailable, "Service Unavailable", "database is not configured")
		return
	}
	sessionID, err := uuid.Parse(strings.TrimSpace(r.URL.Query().Get("session_id")))
	if err != nil {
		writeProblem(w, http.StatusBadRequest, "Bad Request", "session_id must be a valid UUID.")
		return
	}
	session, err := s.q.GetSession(r.Context(), sessionID)
	if err != nil {
		writeProblem(w, http.StatusNotFound, "Not Found", "session not found")
		return
	}
	afterParam := strings.TrimSpace(r.URL.Query().Get("after"))
	var replayAfter int64 = -1
	if afterParam != "" {
		if parsed, err := strconv.ParseInt(afterParam, 10, 64); err == nil && parsed >= 0 {
			replayAfter = parsed
		}
	}

	conn, err := wsUpgrader.Upgrade(w, r, nil)
	if err != nil {
		return
	}
	client := s.hub.subscribe(session.RestaurantID, &session.ID)
	defer func() {
		s.hub.unsubscribe(session.RestaurantID, client)
		_ = conn.Close()
	}()

	latest, err := s.q.GetLatestEventID(r.Context(), session.RestaurantID)
	if err != nil {
		latest = 0
	}
	writeMsg := func(msg wsMessage) error {
		_ = conn.SetWriteDeadline(time.Now().Add(10 * time.Second))
		return conn.WriteJSON(msg)
	}
	if err := writeMsg(wsMessage{Type: "connected", LatestEventID: latest}); err != nil {
		return
	}
	if replayAfter >= 0 {
		events, err := s.q.ListEventsAfter(r.Context(), sqlc.ListEventsAfterParams{RestaurantID: session.RestaurantID, ID: replayAfter})
		if err == nil {
			for _, ev := range events {
				msg := eventToWSMessage(ev)
				if !client.accepts(msg) {
					continue
				}
				if err := writeMsg(msg); err != nil {
					return
				}
			}
		}
	}

	done := make(chan struct{})
	go func() {
		defer close(done)
		conn.SetReadLimit(4096)
		_ = conn.SetReadDeadline(time.Now().Add(90 * time.Second))
		conn.SetPongHandler(func(string) error {
			return conn.SetReadDeadline(time.Now().Add(90 * time.Second))
		})
		for {
			if _, _, err := conn.ReadMessage(); err != nil {
				return
			}
		}
	}()

	ticker := time.NewTicker(25 * time.Second)
	defer ticker.Stop()
	for {
		select {
		case <-done:
			return
		case msg, ok := <-client.ch:
			if !ok {
				_ = writeMsg(wsMessage{Type: "resync", Detail: "Too many pending events; reconnect and reload state."})
				return
			}
			if err := writeMsg(msg); err != nil {
				return
			}
		case <-ticker.C:
			_ = conn.SetWriteDeadline(time.Now().Add(10 * time.Second))
			if err := conn.WriteMessage(websocket.PingMessage, nil); err != nil {
				return
			}
		}
	}
}

// eventDTO is the HTTP polling representation of persisted order events.
type eventDTO struct {
	ID        int64           `json:"id"`
	Type      string          `json:"type"`
	OrderID   *string         `json:"order_id"`
	SessionID *string         `json:"session_id"`
	Payload   json.RawMessage `json:"payload"`
	CreatedAt time.Time       `json:"created_at"`
}

func (s *server) registerEvents(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listEvents",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/events",
		Summary:     "Persisted order events after a given event id (polling fallback for WebSocket)",
		Tags:        []string{"events"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		After        int64  `query:"after"`
	}) (*struct {
		Body struct {
			LatestEventID int64      `json:"latest_event_id"`
			Events        []eventDTO `json:"events"`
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
		after := input.After
		if after < 0 {
			after = 0
		}
		rows, err := s.q.ListEventsAfter(ctx, sqlc.ListEventsAfterParams{RestaurantID: restID, ID: after})
		if err != nil {
			return nil, errInternal(err)
		}
		latest, err := s.q.GetLatestEventID(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := &struct {
			Body struct {
				LatestEventID int64      `json:"latest_event_id"`
				Events        []eventDTO `json:"events"`
			}
		}{}
		out.Body.LatestEventID = latest
		out.Body.Events = make([]eventDTO, 0, len(rows))
		for _, r := range rows {
			out.Body.Events = append(out.Body.Events, eventDTO{
				ID:        r.ID,
				Type:      r.Type,
				OrderID:   optionalUUIDPtr(r.OrderID),
				SessionID: optionalUUIDPtr(r.SessionID),
				Payload:   json.RawMessage(r.Payload),
				CreatedAt: r.CreatedAt,
			})
		}
		return out, nil
	})
}
