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

	"pos-platform/backend/internal/database/sqlc"
)

type stationSettingDTO struct {
	RestaurantID      string    `json:"restaurant_id"`
	Station           string    `json:"station"`
	AutoReceive       bool      `json:"auto_receive"`
	AutoAccept        bool      `json:"auto_accept"`
	AutoPrint         bool      `json:"auto_print"`
	NotificationSound string    `json:"notification_sound"`
	WarningMinutes    int       `json:"warning_minutes"`
	CriticalMinutes   int       `json:"critical_minutes"`
	UpdatedAt         time.Time `json:"updated_at"`
}

var stationKeys = []string{"kitchen", "bar", "cashier"}

func validStationSettingKey(station string) bool {
	return station == "kitchen" || station == "bar" || station == "cashier"
}

func defaultStationSetting(restID uuid.UUID, station string) sqlc.StationSetting {
	return sqlc.StationSetting{
		RestaurantID:      restID,
		Station:           station,
		AutoReceive:       true,
		AutoAccept:        false,
		AutoPrint:         true,
		NotificationSound: "alert",
		WarningMinutes:    10,
		CriticalMinutes:   20,
	}
}

func toStationSettingDTO(s sqlc.StationSetting) stationSettingDTO {
	return stationSettingDTO{
		RestaurantID:      s.RestaurantID.String(),
		Station:           s.Station,
		AutoReceive:       s.AutoReceive,
		AutoAccept:        s.AutoAccept,
		AutoPrint:         s.AutoPrint,
		NotificationSound: s.NotificationSound,
		WarningMinutes:    int(s.WarningMinutes),
		CriticalMinutes:   int(s.CriticalMinutes),
		UpdatedAt:         s.UpdatedAt,
	}
}

// loadStationSetting returns the persisted station settings or the safe
// defaults when a restaurant has never saved the station yet.
func loadStationSetting(ctx context.Context, q *sqlc.Queries, restID uuid.UUID, station string) (sqlc.StationSetting, error) {
	row, err := q.GetStationSetting(ctx, sqlc.GetStationSettingParams{RestaurantID: restID, Station: station})
	if errors.Is(err, pgx.ErrNoRows) {
		return defaultStationSetting(restID, station), nil
	}
	if err != nil {
		return sqlc.StationSetting{}, err
	}
	return row, nil
}

func loadStationSettingsMap(ctx context.Context, q *sqlc.Queries, restID uuid.UUID) (map[string]sqlc.StationSetting, error) {
	rows, err := q.ListStationSettings(ctx, restID)
	if err != nil {
		return nil, err
	}
	out := make(map[string]sqlc.StationSetting, len(stationKeys)+len(rows))
	for _, key := range stationKeys {
		out[key] = defaultStationSetting(restID, key)
	}
	for _, row := range rows {
		out[row.Station] = row
	}
	return out, nil
}

func validateStationSetting(body stationSettingInput) error {
	if !validStationSettingKey(body.Station) {
		return errors.New("station must be 'kitchen', 'bar' or 'cashier'")
	}
	if body.NotificationSound != "alert" && body.NotificationSound != "chime" && body.NotificationSound != "none" {
		return errors.New("notification_sound must be 'alert', 'chime' or 'none'")
	}
	if body.WarningMinutes < 1 || body.WarningMinutes > 240 {
		return errors.New("warning_minutes must be between 1 and 240")
	}
	if body.CriticalMinutes < 5 || body.CriticalMinutes > 480 {
		return errors.New("critical_minutes must be between 5 and 480")
	}
	if body.CriticalMinutes < body.WarningMinutes {
		return errors.New("critical_minutes must be greater than or equal to warning_minutes")
	}
	return nil
}

// createKdsTicketForStation creates a station ticket and holds it when the
// station has automatic receiving disabled, so staff release it explicitly.
func createKdsTicketForStation(ctx context.Context, q *sqlc.Queries, restID, orderID uuid.UUID, station string) (sqlc.KdsTicket, error) {
	setting, err := loadStationSetting(ctx, q, restID, station)
	if err != nil {
		return sqlc.KdsTicket{}, err
	}
	return createKdsTicketForStationWithSetting(ctx, q, restID, orderID, station, setting)
}

func createKdsTicketForStationWithSetting(ctx context.Context, q *sqlc.Queries, restID, orderID uuid.UUID, station string, setting sqlc.StationSetting) (sqlc.KdsTicket, error) {
	ticket, err := q.CreateKdsTicket(ctx, sqlc.CreateKdsTicketParams{
		RestaurantID: restID, OrderID: orderID, Station: station,
	})
	if err != nil {
		return sqlc.KdsTicket{}, err
	}
	if !setting.AutoReceive {
		if err := q.SetTicketItemsHeld(ctx, sqlc.SetTicketItemsHeldParams{
			OrderID: orderID, Station: station, Held: true,
		}); err != nil {
			return sqlc.KdsTicket{}, err
		}
		return q.SetTicketHeld(ctx, sqlc.SetTicketHeldParams{ID: ticket.ID, Held: true})
	}
	if setting.AutoAccept {
		return q.SetTicketStatus(ctx, sqlc.SetTicketStatusParams{ID: ticket.ID, Status: "acknowledged"})
	}
	return ticket, nil
}

type stationSettingInput struct {
	Station           string `json:"station"`
	AutoReceive       bool   `json:"auto_receive"`
	AutoAccept        bool   `json:"auto_accept"`
	AutoPrint         bool   `json:"auto_print"`
	NotificationSound string `json:"notification_sound"`
	WarningMinutes    int    `json:"warning_minutes"`
	CriticalMinutes   int    `json:"critical_minutes"`
}

func stationManageRoles(station string) []string {
	switch station {
	case "kitchen":
		return []string{"kitchen", "manager"}
	case "bar":
		return []string{"bar", "manager"}
	default:
		return adminRole
	}
}

func (s *server) registerStationSettings(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listStationSettings",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/station-settings",
		Summary:     "List Kitchen, Bar and Cashier receiving/printing settings",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []stationSettingDTO }, error) {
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
		rows, err := s.q.ListStationSettings(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		byStation := map[string]sqlc.StationSetting{}
		for _, row := range rows {
			byStation[row.Station] = row
		}
		out := make([]stationSettingDTO, 0, len(stationKeys))
		for _, key := range stationKeys {
			row, ok := byStation[key]
			if !ok {
				row = defaultStationSetting(restID, key)
			}
			out = append(out, toStationSettingDTO(row))
		}
		return &struct{ Body []stationSettingDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateStationSetting",
		Method:      http.MethodPut,
		Path:        "/api/v1/restaurants/{restaurantId}/station-settings/{station}",
		Summary:     "Update Kitchen, Bar or Cashier receiving/printing settings",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Station      string `path:"station"`
		Body         struct {
			AutoReceive       bool   `json:"auto_receive"`
			AutoAccept        bool   `json:"auto_accept"`
			AutoPrint         bool   `json:"auto_print"`
			NotificationSound string `json:"notification_sound"`
			WarningMinutes    int    `json:"warning_minutes"`
			CriticalMinutes   int    `json:"critical_minutes"`
		}
	}) (*struct{ Body stationSettingDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		stationKey := strings.ToLower(strings.TrimSpace(input.Station))
		body := stationSettingInput{
			Station:           stationKey,
			AutoReceive:       input.Body.AutoReceive,
			AutoAccept:        input.Body.AutoAccept,
			AutoPrint:         input.Body.AutoPrint,
			NotificationSound: strings.ToLower(strings.TrimSpace(input.Body.NotificationSound)),
			WarningMinutes:    input.Body.WarningMinutes,
			CriticalMinutes:   input.Body.CriticalMinutes,
		}
		if body.NotificationSound == "" {
			body.NotificationSound = "alert"
		}
		if err := validateStationSetting(body); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, stationManageRoles(stationKey)...); err != nil {
			return nil, err
		}
		row, err := s.q.UpsertStationSetting(ctx, sqlc.UpsertStationSettingParams{
			RestaurantID:      restID,
			Station:           body.Station,
			AutoReceive:       body.AutoReceive,
			AutoAccept:        body.AutoAccept,
			AutoPrint:         body.AutoPrint,
			NotificationSound: body.NotificationSound,
			WarningMinutes:    int32(body.WarningMinutes),
			CriticalMinutes:   int32(body.CriticalMinutes),
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body stationSettingDTO }{Body: toStationSettingDTO(row)}, nil
	})
}
