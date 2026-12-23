package api

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
)

// --- Huma helpers -----------------------------------------------------------

func errBadRequest(detail string) error    { return huma.Error400BadRequest(detail) }
func errUnauthorized(detail string) error  { return huma.Error401Unauthorized(detail) }
func errForbidden(detail string) error     { return huma.Error403Forbidden(detail) }
func errNotFound(detail string) error      { return huma.Error404NotFound(detail) }
func errConflict(detail string) error      { return huma.Error409Conflict(detail) }
func errUnprocessable(detail string) error { return huma.Error422UnprocessableEntity(detail) }
func errInternal(err error) error          { return huma.Error500InternalServerError("internal error") }
func errServiceUnavailable(detail string) error {
	return huma.Error503ServiceUnavailable(detail)
}

// mapDBError translates common PostgreSQL errors into Huma errors.
func mapDBError(err error, notFoundMsg string) error {
	if err == nil {
		return nil
	}
	var he huma.StatusError
	if errors.As(err, &he) {
		return err
	}
	if errors.Is(err, pgx.ErrNoRows) {
		if notFoundMsg == "" {
			notFoundMsg = "resource not found"
		}
		return errNotFound(notFoundMsg)
	}
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) {
		switch pgErr.Code {
		case "23505":
			return errConflict("a record with the same unique value already exists")
		case "23503":
			return errUnprocessable("a referenced record does not exist")
		case "23514", "23502":
			return errUnprocessable("invalid value: " + pgErr.Message)
		case "22P02":
			return errBadRequest("invalid input format")
		}
	}
	return errInternal(err)
}

func parseUUID(raw, field string) (uuid.UUID, error) {
	id, err := uuid.Parse(strings.TrimSpace(raw))
	if err != nil {
		return uuid.Nil, errBadRequest(fmt.Sprintf("%s must be a valid UUID", field))
	}
	return id, nil
}

func optionalUUIDPtr(p pgtype.UUID) *string {
	if !p.Valid {
		return nil
	}
	id := uuid.UUID(p.Bytes).String()
	return &id
}

func optionalUUID(p pgtype.UUID) uuid.UUID {
	if !p.Valid {
		return uuid.Nil
	}
	return uuid.UUID(p.Bytes)
}

func uuidFromPtr(p *string) pgtype.UUID {
	if p == nil || strings.TrimSpace(*p) == "" {
		return pgtype.UUID{}
	}
	id, err := uuid.Parse(*p)
	if err != nil {
		return pgtype.UUID{}
	}
	return pgtype.UUID{Bytes: id, Valid: true}
}

func optionalTime(p pgtype.Timestamptz) *time.Time {
	if !p.Valid {
		return nil
	}
	t := p.Time.UTC()
	return &t
}

func (s *server) requireDB() error {
	if s.pool == nil || s.q == nil {
		return errServiceUnavailable("database is not configured")
	}
	return nil
}

// writeJSON encodes a JSON response for plain chi handlers.
func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(v)
}

// decodeJSON decodes a JSON request body for plain chi handlers.
func decodeJSON(r *http.Request, v any) error {
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()
	return dec.Decode(v)
}

func trimmed(s string) string { return strings.TrimSpace(s) }

// validateTimeHHMM validates "HH:MM" in 24h format and converts to pgtype.Time.
func validateTimeHHMM(raw string) (pgtype.Time, error) {
	var h, m int
	if _, err := fmt.Sscanf(strings.TrimSpace(raw), "%d:%d", &h, &m); err != nil {
		return pgtype.Time{}, fmt.Errorf("must use HH:MM")
	}
	if len(strings.TrimSpace(raw)) != 5 || h < 0 || h > 23 || m < 0 || m > 59 {
		return pgtype.Time{}, fmt.Errorf("must use HH:MM")
	}
	micros := int64(h)*3600*1_000_000 + int64(m)*60*1_000_000
	return pgtype.Time{Microseconds: micros, Valid: true}, nil
}

func formatTimeHHMM(t pgtype.Time) string {
	if !t.Valid {
		return "00:00"
	}
	totalMinutes := t.Microseconds / 60_000_000
	return fmt.Sprintf("%02d:%02d", totalMinutes/60, totalMinutes%60)
}

func newUUID() uuid.UUID { return uuid.New() }

func (s *server) tx(ctx context.Context, fn func(tx pgx.Tx, q *sqlc.Queries) error) error {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback(ctx) }()
	q := s.q.WithTx(tx)
	if err := fn(tx, q); err != nil {
		return err
	}
	return tx.Commit(ctx)
}
