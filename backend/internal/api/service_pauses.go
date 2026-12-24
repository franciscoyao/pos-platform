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

type servicePauseDTO struct {
	ID           string     `json:"id"`
	RestaurantID string     `json:"restaurant_id"`
	Service      string     `json:"service"`
	ReasonPt     string     `json:"reason_pt"`
	ReasonEn     string     `json:"reason_en"`
	StartsAt     time.Time  `json:"starts_at"`
	EndsAt       time.Time  `json:"ends_at"`
	EndedAt      *time.Time `json:"ended_at"`
	CreatedAt    time.Time  `json:"created_at"`
	Active       bool       `json:"active"`
}

func toServicePauseDTO(p sqlc.RestaurantServicePause, at time.Time) servicePauseDTO {
	active := !p.EndedAt.Valid && !at.Before(p.StartsAt) && at.Before(p.EndsAt)
	return servicePauseDTO{
		ID: p.ID.String(), RestaurantID: p.RestaurantID.String(), Service: p.Service,
		ReasonPt: p.ReasonPt, ReasonEn: p.ReasonEn,
		StartsAt: p.StartsAt.UTC(), EndsAt: p.EndsAt.UTC(),
		EndedAt: optionalTime(p.EndedAt), CreatedAt: p.CreatedAt, Active: active,
	}
}

func pauseCovers(p sqlc.RestaurantServicePause, service string, at time.Time) bool {
	if p.EndedAt.Valid {
		return false
	}
	if p.Service != "all" && p.Service != service {
		return false
	}
	return !at.Before(p.StartsAt) && at.Before(p.EndsAt)
}

func activePauseAt(pauses []sqlc.RestaurantServicePause, service string, at time.Time) (sqlc.RestaurantServicePause, bool) {
	for _, p := range pauses {
		if pauseCovers(p, service, at) {
			return p, true
		}
	}
	return sqlc.RestaurantServicePause{}, false
}

func pauseReason(p sqlc.RestaurantServicePause) string {
	if trimmed(p.ReasonPt) != "" {
		return trimmed(p.ReasonPt)
	}
	return trimmed(p.ReasonEn)
}

func (s *server) loadServicePauses(ctx context.Context, q *sqlc.Queries, restID uuid.UUID) ([]sqlc.RestaurantServicePause, error) {
	return q.ListServicePauses(ctx, restID)
}

func (s *server) registerServicePauses(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listServicePauses",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/service-pauses",
		Summary:     "List temporary service pauses and their status",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []servicePauseDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, id); err != nil {
			return nil, err
		}
		rows, err := s.q.ListServicePauses(ctx, id)
		if err != nil {
			return nil, errInternal(err)
		}
		now := time.Now()
		out := make([]servicePauseDTO, 0, len(rows))
		for _, row := range rows {
			out = append(out, toServicePauseDTO(row, now))
		}
		return &struct{ Body []servicePauseDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createServicePause",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/service-pauses",
		Summary:       "Temporarily pause a service until an expiry time",
		Tags:          []string{"restaurants"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Service  string `json:"service"`
			ReasonPt string `json:"reason_pt,omitempty"`
			ReasonEn string `json:"reason_en,omitempty"`
			StartsAt string `json:"starts_at,omitempty"`
			EndsAt   string `json:"ends_at"`
		}
	}) (*struct{ Body servicePauseDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, id, adminRole...)
		if err != nil {
			return nil, err
		}
		if rest.ArchivedAt.Valid {
			return nil, errConflict("Archived restaurants cannot be edited.")
		}
		if trimmed(input.Body.Service) == "" {
			return nil, errUnprocessable("service is required")
		}
		service, err := normalizeScheduleService(input.Body.Service)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		reasonPt := trimmed(input.Body.ReasonPt)
		reasonEn := trimmed(input.Body.ReasonEn)
		if len([]rune(reasonPt)) > 200 || len([]rune(reasonEn)) > 200 {
			return nil, errUnprocessable("reasons must be 200 characters or fewer")
		}
		now := time.Now()
		startsAt := now
		if strings.TrimSpace(input.Body.StartsAt) != "" {
			parsed, err := time.Parse(time.RFC3339, strings.TrimSpace(input.Body.StartsAt))
			if err != nil {
				return nil, errUnprocessable("starts_at must be an RFC3339 timestamp")
			}
			startsAt = parsed
		}
		if strings.TrimSpace(input.Body.EndsAt) == "" {
			return nil, errUnprocessable("ends_at is required")
		}
		endsAt, err := time.Parse(time.RFC3339, strings.TrimSpace(input.Body.EndsAt))
		if err != nil {
			return nil, errUnprocessable("ends_at must be an RFC3339 timestamp")
		}
		if !endsAt.After(startsAt) {
			return nil, errUnprocessable("ends_at must be after starts_at")
		}
		if !endsAt.After(now) {
			return nil, errUnprocessable("ends_at must be in the future")
		}
		if endsAt.After(now.AddDate(0, 0, 31)) {
			return nil, errUnprocessable("a pause cannot extend more than 31 days")
		}
		existing, err := s.q.ListServicePauses(ctx, id)
		if err != nil {
			return nil, errInternal(err)
		}
		for _, p := range existing {
			if p.EndedAt.Valid || p.Service != service {
				continue
			}
			if startsAt.Before(p.EndsAt) && p.StartsAt.Before(endsAt) {
				return nil, errConflict("An overlapping pause already exists for this service.")
			}
		}
		pause, err := s.q.CreateServicePause(ctx, sqlc.CreateServicePauseParams{
			RestaurantID: id, Service: service, ReasonPt: reasonPt, ReasonEn: reasonEn,
			StartsAt: startsAt, EndsAt: endsAt, CreatedBy: pgtype.UUID{Bytes: user.UserID, Valid: true},
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body servicePauseDTO }{Body: toServicePauseDTO(pause, time.Now())}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "endServicePause",
		Method:      http.MethodPost,
		Path:        "/api/v1/restaurants/{restaurantId}/service-pauses/{pauseId}/end",
		Summary:     "End an active or scheduled service pause early",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		PauseID      string `path:"pauseId"`
	}) (*struct{ Body servicePauseDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		pauseID, err := parseUUID(input.PauseID, "pauseId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, adminRole...); err != nil {
			return nil, err
		}
		pause, err := s.q.EndServicePause(ctx, sqlc.EndServicePauseParams{ID: pauseID, RestaurantID: restID})
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				return nil, errConflict("Pause is already ended or does not exist.")
			}
			return nil, mapDBError(err, "")
		}
		return &struct{ Body servicePauseDTO }{Body: toServicePauseDTO(pause, time.Now())}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "deleteServicePause",
		Method:      http.MethodDelete,
		Path:        "/api/v1/restaurants/{restaurantId}/service-pauses/{pauseId}",
		Summary:     "Permanently delete a temporary service pause",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		PauseID      string `path:"pauseId"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		pauseID, err := parseUUID(input.PauseID, "pauseId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, adminRole...); err != nil {
			return nil, err
		}
		rows, err := s.q.DeleteServicePause(ctx, sqlc.DeleteServicePauseParams{ID: pauseID, RestaurantID: restID})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		if rows == 0 {
			return nil, errNotFound("service pause not found")
		}
		return &struct{}{}, nil
	})
}
