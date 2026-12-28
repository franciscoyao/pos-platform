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
	"pos-platform/backend/internal/qr"
)

type tableDTO struct {
	ID           string    `json:"id"`
	RestaurantID string    `json:"restaurant_id"`
	ZoneID       string    `json:"zone_id"`
	Label        string    `json:"label"`
	Capacity     int       `json:"capacity"`
	PositionX    int       `json:"position_x"`
	PositionY    int       `json:"position_y"`
	Width        int       `json:"width"`
	Height       int       `json:"height"`
	Disabled     bool      `json:"disabled"`
	QrToken      string    `json:"qr_token"`
	QrPayload    string    `json:"qr_payload"`
	CreatedAt    time.Time `json:"created_at"`
	UpdatedAt    time.Time `json:"updated_at"`
}

type zoneDTO struct {
	ID           string     `json:"id"`
	RestaurantID string     `json:"restaurant_id"`
	Name         string     `json:"name"`
	SortOrder    int        `json:"sort_order"`
	Tables       []tableDTO `json:"tables"`
	CreatedAt    time.Time  `json:"created_at"`
	UpdatedAt    time.Time  `json:"updated_at"`
}

func (s *server) toTableDTOWithBaseURL(t sqlc.DiningTable, baseURL string) tableDTO {
	return tableDTO{
		ID:           t.ID.String(),
		RestaurantID: t.RestaurantID.String(),
		ZoneID:       t.ZoneID.String(),
		Label:        t.Label,
		Capacity:     int(t.Capacity),
		PositionX:    int(t.PositionX),
		PositionY:    int(t.PositionY),
		Width:        int(t.Width),
		Height:       int(t.Height),
		Disabled:     t.Disabled,
		QrToken:      t.QrToken.String(),
		QrPayload:    qr.Payload(baseURL, t.RestaurantID.String(), t.QrToken.String()),
		CreatedAt:    t.CreatedAt,
		UpdatedAt:    t.UpdatedAt,
	}
}

func (s *server) toTableDTOForRestaurant(t sqlc.DiningTable, rest sqlc.Restaurant) tableDTO {
	return s.toTableDTOWithBaseURL(t, s.customerBaseURLFor(rest.Name))
}

func (s *server) zonesWithTables(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant) ([]zoneDTO, error) {
	zones, err := q.ListZonesByRestaurant(ctx, rest.ID)
	if err != nil {
		return nil, err
	}
	allTables, err := q.ListTablesByRestaurant(ctx, rest.ID)
	if err != nil {
		return nil, err
	}
	baseURL := s.customerBaseURLFor(rest.Name)
	byZone := map[uuid.UUID][]tableDTO{}
	for _, t := range allTables {
		byZone[t.ZoneID] = append(byZone[t.ZoneID], s.toTableDTOWithBaseURL(t, baseURL))
	}
	out := make([]zoneDTO, 0, len(zones))
	for _, z := range zones {
		tables := byZone[z.ID]
		if tables == nil {
			tables = []tableDTO{}
		}
		out = append(out, zoneDTO{
			ID:           z.ID.String(),
			RestaurantID: z.RestaurantID.String(),
			Name:         z.Name,
			SortOrder:    int(z.SortOrder),
			Tables:       tables,
			CreatedAt:    z.CreatedAt,
			UpdatedAt:    z.UpdatedAt,
		})
	}
	return out, nil
}

func (s *server) zoneDTO(ctx context.Context, q *sqlc.Queries, z sqlc.DiningZone, rest sqlc.Restaurant) (zoneDTO, error) {
	tables, err := q.ListTablesByZone(ctx, z.ID)
	if err != nil {
		return zoneDTO{}, err
	}
	dto := zoneDTO{
		ID:           z.ID.String(),
		RestaurantID: z.RestaurantID.String(),
		Name:         z.Name,
		SortOrder:    int(z.SortOrder),
		Tables:       make([]tableDTO, 0, len(tables)),
		CreatedAt:    z.CreatedAt,
		UpdatedAt:    z.UpdatedAt,
	}
	for _, t := range tables {
		dto.Tables = append(dto.Tables, s.toTableDTOForRestaurant(t, rest))
	}
	return dto, nil
}

func (s *server) emitFloorUpdated(ctx context.Context, restaurantID uuid.UUID, action string, fields map[string]any) {
	payload := map[string]any{"action": action}
	for k, v := range fields {
		payload[k] = v
	}
	var events []pendingEvent
	if err := s.emitEvent(ctx, s.q, &events, restaurantID, "floor.updated", pgtype.UUID{}, pgtype.UUID{}, payload); err != nil {
		return
	}
	s.publishEvents(events)
}

func validateTableGeometry(label string, capacity, width, height int) error {
	if strings.TrimSpace(label) == "" {
		return errors.New("label is required")
	}
	if len([]rune(label)) > 30 {
		return errors.New("label must be 30 characters or fewer")
	}
	if capacity < 1 || capacity > 200 {
		return errors.New("capacity must be between 1 and 200")
	}
	if width != 0 && (width < 60 || width > 400) {
		return errors.New("width must be between 60 and 400")
	}
	if height != 0 && (height < 40 || height > 300) {
		return errors.New("height must be between 40 and 300")
	}
	return nil
}

func validatePosition(x, y int) error {
	if x < 0 || x > 4000 || y < 0 || y > 4000 {
		return errors.New("positions must be between 0 and 4000")
	}
	return nil
}

func (s *server) registerTables(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listZones",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/zones",
		Summary:     "List dining zones with their tables",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []zoneDTO }, error) {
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
		zones, err := s.zonesWithTables(ctx, s.q, *rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body []zoneDTO }{Body: zones}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createZone",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/zones",
		Summary:       "Create a dining zone",
		Tags:          []string{"tables"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Name string `json:"name"`
		}
	}) (*struct{ Body zoneDTO }, error) {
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
		name := trimmed(input.Body.Name)
		if name == "" {
			return nil, errUnprocessable("name is required")
		}
		zone, err := s.q.CreateZone(ctx, sqlc.CreateZoneParams{RestaurantID: restID, Name: name})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		s.emitFloorUpdated(ctx, restID, "zone.created", map[string]any{"zone_id": zone.ID.String()})
		dto, err := s.zoneDTO(ctx, s.q, zone, *rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body zoneDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateZone",
		Method:      http.MethodPut,
		Path:        "/api/v1/zones/{zoneId}",
		Summary:     "Rename a dining zone",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		ZoneID string `path:"zoneId"`
		Body   struct {
			Name string `json:"name"`
		}
	}) (*struct{ Body zoneDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		zoneID, err := parseUUID(input.ZoneID, "zoneId")
		if err != nil {
			return nil, err
		}
		zone, err := s.q.GetZone(ctx, zoneID)
		if err != nil {
			return nil, mapDBError(err, "zone not found")
		}
		rest, err := s.authorizeRestaurant(ctx, user, zone.RestaurantID, adminRole...)
		if err != nil {
			return nil, err
		}
		name := trimmed(input.Body.Name)
		if name == "" {
			return nil, errUnprocessable("name is required")
		}
		updated, err := s.q.UpdateZone(ctx, sqlc.UpdateZoneParams{ID: zoneID, Name: name})
		if err != nil {
			return nil, mapDBError(err, "zone not found")
		}
		s.emitFloorUpdated(ctx, zone.RestaurantID, "zone.updated", map[string]any{"zone_id": zoneID.String()})
		dto, err := s.zoneDTO(ctx, s.q, updated, *rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body zoneDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "archiveZone",
		Method:      http.MethodDelete,
		Path:        "/api/v1/zones/{zoneId}",
		Summary:     "Archive an empty dining zone",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		ZoneID string `path:"zoneId"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		zoneID, err := parseUUID(input.ZoneID, "zoneId")
		if err != nil {
			return nil, err
		}
		zone, err := s.q.GetZone(ctx, zoneID)
		if err != nil {
			return nil, mapDBError(err, "zone not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, zone.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		count, err := s.q.CountTablesByZone(ctx, zoneID)
		if err != nil {
			return nil, errInternal(err)
		}
		if count > 0 {
			return nil, errConflict("Remove the tables from this zone before archiving it.")
		}
		if _, err := s.q.ArchiveZone(ctx, zoneID); err != nil {
			if !errors.Is(err, pgx.ErrNoRows) {
				return nil, mapDBError(err, "")
			}
		} else {
			s.emitFloorUpdated(ctx, zone.RestaurantID, "zone.archived", map[string]any{"zone_id": zoneID.String()})
		}
		return &struct{}{}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createTable",
		Method:        http.MethodPost,
		Path:          "/api/v1/zones/{zoneId}/tables",
		Summary:       "Create a dining table with a unique QR token",
		Tags:          []string{"tables"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		ZoneID string `path:"zoneId"`
		Body   struct {
			Label     string `json:"label"`
			Capacity  int    `json:"capacity"`
			PositionX int    `json:"position_x"`
			PositionY int    `json:"position_y"`
			Width     int    `json:"width"`
			Height    int    `json:"height"`
		}
	}) (*struct{ Body tableDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		zoneID, err := parseUUID(input.ZoneID, "zoneId")
		if err != nil {
			return nil, err
		}
		zone, err := s.q.GetZone(ctx, zoneID)
		if err != nil {
			return nil, mapDBError(err, "zone not found")
		}
		rest, err := s.authorizeRestaurant(ctx, user, zone.RestaurantID, adminRole...)
		if err != nil {
			return nil, err
		}
		if zone.ArchivedAt.Valid {
			return nil, errConflict("Archived zones cannot receive tables.")
		}
		body := input.Body
		body.Label = trimmed(body.Label)
		if err := validateTableGeometry(body.Label, body.Capacity, body.Width, body.Height); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		if err := validatePosition(body.PositionX, body.PositionY); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		width, height := int32(body.Width), int32(body.Height)
		if width == 0 {
			width = 140
		}
		if height == 0 {
			height = 90
		}
		table, err := s.q.CreateDiningTable(ctx, sqlc.CreateDiningTableParams{
			RestaurantID: zone.RestaurantID,
			ZoneID:       zoneID,
			Label:        body.Label,
			Capacity:     int32(body.Capacity),
			PositionX:    int32(body.PositionX),
			PositionY:    int32(body.PositionY),
			Width:        width,
			Height:       height,
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		s.emitFloorUpdated(ctx, rest.ID, "table.created", map[string]any{
			"zone_id": zoneID.String(), "table_id": table.ID.String(),
		})
		return &struct{ Body tableDTO }{Body: s.toTableDTOForRestaurant(table, *rest)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateTable",
		Method:      http.MethodPut,
		Path:        "/api/v1/tables/{tableId}",
		Summary:     "Edit a table label, capacity, size or zone",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		TableID string `path:"tableId"`
		Body    struct {
			ZoneID   string `json:"zone_id"`
			Label    string `json:"label"`
			Capacity int    `json:"capacity"`
			Width    int    `json:"width"`
			Height   int    `json:"height"`
		}
	}) (*struct{ Body tableDTO }, error) {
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
		rest, err := s.authorizeRestaurant(ctx, user, table.RestaurantID, adminRole...)
		if err != nil {
			return nil, err
		}
		body := input.Body
		body.Label = trimmed(body.Label)
		width, height := body.Width, body.Height
		if width == 0 {
			width = int(table.Width)
		}
		if height == 0 {
			height = int(table.Height)
		}
		if err := validateTableGeometry(body.Label, body.Capacity, width, height); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		zoneID := table.ZoneID
		if strings.TrimSpace(body.ZoneID) != "" {
			parsed, err := parseUUID(body.ZoneID, "zone_id")
			if err != nil {
				return nil, err
			}
			zone, err := s.q.GetZone(ctx, parsed)
			if err != nil || zone.RestaurantID != table.RestaurantID || zone.ArchivedAt.Valid {
				return nil, errUnprocessable("zone not found for this restaurant")
			}
			zoneID = parsed
		}
		updated, err := s.q.UpdateDiningTable(ctx, sqlc.UpdateDiningTableParams{
			ID:       tableID,
			ZoneID:   zoneID,
			Label:    body.Label,
			Capacity: int32(body.Capacity),
			Width:    int32(width),
			Height:   int32(height),
		})
		if err != nil {
			return nil, mapDBError(err, "table not found")
		}
		s.emitFloorUpdated(ctx, rest.ID, "table.updated", map[string]any{
			"zone_id": zoneID.String(), "table_id": tableID.String(),
		})
		return &struct{ Body tableDTO }{Body: s.toTableDTOForRestaurant(updated, *rest)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "moveTable",
		Method:      http.MethodPut,
		Path:        "/api/v1/tables/{tableId}/position",
		Summary:     "Move a table on the floor plan",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		TableID string `path:"tableId"`
		Body    struct {
			PositionX int `json:"position_x"`
			PositionY int `json:"position_y"`
		}
	}) (*struct{ Body tableDTO }, error) {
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
		rest, err := s.authorizeRestaurant(ctx, user, table.RestaurantID, adminRole...)
		if err != nil {
			return nil, err
		}
		if err := validatePosition(input.Body.PositionX, input.Body.PositionY); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		updated, err := s.q.SetTablePosition(ctx, sqlc.SetTablePositionParams{
			ID: tableID, PositionX: int32(input.Body.PositionX), PositionY: int32(input.Body.PositionY),
		})
		if err != nil {
			return nil, mapDBError(err, "table not found")
		}
		s.emitFloorUpdated(ctx, rest.ID, "table.moved", map[string]any{"table_id": tableID.String()})
		return &struct{ Body tableDTO }{Body: s.toTableDTOForRestaurant(updated, *rest)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setTableDisabled",
		Method:      http.MethodPut,
		Path:        "/api/v1/tables/{tableId}/disabled",
		Summary:     "Enable or disable a table",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		TableID string `path:"tableId"`
		Body    struct {
			Disabled bool `json:"disabled"`
		}
	}) (*struct{ Body tableDTO }, error) {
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
		rest, err := s.authorizeRestaurant(ctx, user, table.RestaurantID, adminRole...)
		if err != nil {
			return nil, err
		}
		if input.Body.Disabled {
			if _, err := s.q.GetActiveSessionByTable(ctx, tableID); err == nil {
				return nil, errConflict("Tables with an open session cannot be disabled.")
			}
		}
		updated, err := s.q.SetTableDisabled(ctx, sqlc.SetTableDisabledParams{ID: tableID, Disabled: input.Body.Disabled})
		if err != nil {
			return nil, mapDBError(err, "table not found")
		}
		s.emitFloorUpdated(ctx, rest.ID, "table.disabled_changed", map[string]any{
			"table_id": tableID.String(), "disabled": input.Body.Disabled,
		})
		return &struct{ Body tableDTO }{Body: s.toTableDTOForRestaurant(updated, *rest)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "deleteTable",
		Method:      http.MethodDelete,
		Path:        "/api/v1/tables/{tableId}",
		Summary:     "Delete a table that has no history",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		TableID string `path:"tableId"`
	}) (*struct{}, error) {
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
		if _, err := s.authorizeRestaurant(ctx, user, table.RestaurantID, adminRole...); err != nil {
			return nil, err
		}
		if _, err := s.q.GetActiveSessionByTable(ctx, tableID); err == nil {
			return nil, errConflict("Tables with an open session cannot be deleted.")
		}
		if err := s.q.DeleteDiningTable(ctx, tableID); err != nil {
			var pgErr interface{ SQLState() string }
			if errors.As(err, &pgErr) && pgErr.SQLState() == "23503" {
				return nil, errConflict("This table has order history. Disable it instead of deleting it.")
			}
			return nil, errInternal(err)
		}
		s.emitFloorUpdated(ctx, table.RestaurantID, "table.deleted", map[string]any{"table_id": tableID.String()})
		return &struct{}{}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "saveFloorLayout",
		Method:      http.MethodPut,
		Path:        "/api/v1/restaurants/{restaurantId}/layout",
		Summary:     "Persist table positions on the floor plan",
		Tags:        []string{"tables"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Positions []struct {
				TableID   string `json:"table_id"`
				PositionX int    `json:"position_x"`
				PositionY int    `json:"position_y"`
			} `json:"positions"`
		}
	}) (*struct{ Body []zoneDTO }, error) {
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
		existing, err := s.q.ListTablesByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		belongs := map[uuid.UUID]bool{}
		for _, t := range existing {
			belongs[t.ID] = true
		}
		type pos struct {
			id   uuid.UUID
			x, y int32
		}
		positions := make([]pos, 0, len(input.Body.Positions))
		for _, p := range input.Body.Positions {
			id, err := uuid.Parse(strings.TrimSpace(p.TableID))
			if err != nil || !belongs[id] {
				return nil, errUnprocessable("positions must reference tables of this restaurant")
			}
			if err := validatePosition(p.PositionX, p.PositionY); err != nil {
				return nil, errUnprocessable(err.Error())
			}
			positions = append(positions, pos{id: id, x: int32(p.PositionX), y: int32(p.PositionY)})
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			for _, p := range positions {
				if _, err := q.SetTablePosition(ctx, sqlc.SetTablePositionParams{ID: p.id, PositionX: p.x, PositionY: p.y}); err != nil {
					return err
				}
			}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		s.emitFloorUpdated(ctx, restID, "layout.saved", nil)
		zones, err := s.zonesWithTables(ctx, s.q, *rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body []zoneDTO }{Body: zones}, nil
	})
}
