package api

import (
	"context"
	"net/http"
	"time"

	"github.com/danielgtaylor/huma/v2"

	"pos-platform/backend/internal/buildinfo"
)

// HealthBody is the response returned by GET /api/v1/health.
type HealthBody struct {
	Status   string    `json:"status" doc:"Overall API status" example:"ok"`
	Database string    `json:"database" doc:"PostgreSQL connectivity" example:"ok"`
	Version  string    `json:"version" doc:"API build version" example:"dev"`
	Time     time.Time `json:"time" doc:"Server time in UTC" example:"2026-01-01T00:00:00Z"`
}

// HealthOutput wraps the health response body.
type HealthOutput struct {
	Body HealthBody
}

func registerHealth(h huma.API, db DBPinger) {
	huma.Register(h, huma.Operation{
		OperationID: "health",
		Method:      http.MethodGet,
		Path:        "/api/v1/health",
		Summary:     "Health check",
		Description: "Reports whether the API process is running and can reach PostgreSQL.",
		Tags:        []string{"system"},
		Errors:      []int{http.StatusServiceUnavailable},
	}, func(ctx context.Context, _ *struct{}) (*HealthOutput, error) {
		pingCtx, cancel := context.WithTimeout(ctx, 2*time.Second)
		defer cancel()

		if db == nil || db.Ping(pingCtx) != nil {
			return nil, huma.Error503ServiceUnavailable("database is not reachable")
		}

		return &HealthOutput{Body: HealthBody{
			Status:   "ok",
			Database: "ok",
			Version:  buildinfo.Version,
			Time:     time.Now().UTC(),
		}}, nil
	})
}
