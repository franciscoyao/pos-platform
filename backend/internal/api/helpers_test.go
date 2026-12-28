package api

import (
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
)

func pgtypeTimeZero() pgtype.Time { return pgtype.Time{} }
func pgtypeUUIDZero() pgtype.UUID { return pgtype.UUID{} }
func pgtypeDateZero() pgtype.Date { return pgtype.Date{} }
func zeroUUID() uuid.UUID         { return uuid.Nil }
func ptr(s string) *string        { return &s }
func newJSONRequest(body string) *http.Request {
	return httptest.NewRequest(http.MethodPost, "/", strings.NewReader(body))
}

func statusOf(t *testing.T, err error) int {
	t.Helper()
	var se huma.StatusError
	if !errors.As(err, &se) {
		t.Fatalf("expected huma.StatusError, got %T (%v)", err, err)
	}
	return se.GetStatus()
}

func TestValidateTimeHHMM(t *testing.T) {
	valid := map[string]int64{
		"00:00": 0,
		"11:30": (11*3600 + 30*60) * 1_000_000,
		"23:59": (23*3600 + 59*60) * 1_000_000,
	}
	for raw, micros := range valid {
		got, err := validateTimeHHMM(raw)
		if err != nil {
			t.Errorf("validateTimeHHMM(%q) error: %v", raw, err)
			continue
		}
		if !got.Valid || got.Microseconds != micros {
			t.Errorf("validateTimeHHMM(%q) = %+v, want %d", raw, got, micros)
		}
		if formatted := formatTimeHHMM(got); formatted != raw {
			t.Errorf("formatTimeHHMM(validateTimeHHMM(%q)) = %q", raw, formatted)
		}
	}
	for _, raw := range []string{"", "9:00", "24:00", "12:60", "12:0", "ab:cd", "12:00:00"} {
		if _, err := validateTimeHHMM(raw); err == nil {
			t.Errorf("validateTimeHHMM(%q) should fail", raw)
		}
	}
	if got := formatTimeHHMM(pgtypeTimeZero()); got != "00:00" {
		t.Errorf("invalid time should format as 00:00, got %q", got)
	}
}

func TestParseUUID(t *testing.T) {
	id, err := parseUUID("  123e4567-e89b-12d3-a456-426614174000 ", "restaurantId")
	if err != nil || id.String() != "123e4567-e89b-12d3-a456-426614174000" {
		t.Fatalf("parseUUID valid = %v, %v", id, err)
	}
	_, err = parseUUID("not-a-uuid", "restaurantId")
	if err == nil || statusOf(t, err) != 400 || !strings.Contains(err.Error(), "restaurantId") {
		t.Fatalf("parseUUID invalid = %v", err)
	}
}

func TestOptionalUUIDHelpers(t *testing.T) {
	if optionalUUIDPtr(pgtypeUUIDZero()) != nil {
		t.Fatal("invalid optional UUID should return nil")
	}
	if optionalUUID(pgtypeUUIDZero()) != zeroUUID() {
		t.Fatal("invalid optional UUID should map to uuid.Nil")
	}
	if uuidFromPtr(nil).Valid || uuidFromPtr(ptr("")).Valid || uuidFromPtr(ptr("bad")).Valid {
		t.Fatal("invalid UUID pointers should produce an invalid pgtype.UUID")
	}
	p := "123e4567-e89b-12d3-a456-426614174000"
	converted := uuidFromPtr(&p)
	if !converted.Valid || *optionalUUIDPtr(converted) != p {
		t.Fatal("valid UUID pointer should round-trip")
	}
}

func TestMapDBError(t *testing.T) {
	if mapDBError(nil, "") != nil {
		t.Fatal("nil error must map to nil")
	}
	if got := statusOf(t, mapDBError(pgx.ErrNoRows, "Order not found")); got != 404 {
		t.Errorf("ErrNoRows -> %d, want 404", got)
	}
	if got := statusOf(t, mapDBError(pgx.ErrNoRows, "")); got != 404 {
		t.Errorf("ErrNoRows default -> %d, want 404", got)
	}
	cases := map[string]int{
		"23505": 409,
		"23503": 422,
		"23514": 422,
		"23502": 422,
		"22P02": 400,
		"08006": 500,
	}
	for code, want := range cases {
		err := mapDBError(&pgconn.PgError{Code: code, Message: "db detail"}, "")
		if got := statusOf(t, err); got != want {
			t.Errorf("PgError %s -> %d, want %d", code, got, want)
		}
	}
	// Huma status errors pass through unchanged.
	original := errConflict("already exists")
	if got := statusOf(t, mapDBError(original, "")); got != 409 {
		t.Errorf("huma error pass-through -> %d, want 409", got)
	}
	// Unknown errors become a generic 500 without leaking internals.
	internal := mapDBError(errors.New("secret connection string"), "")
	if statusOf(t, internal) != 500 || strings.Contains(internal.Error(), "secret") {
		t.Errorf("unknown error must be redacted internal error, got %v", internal)
	}
}

func TestDecodeJSONRejectsUnknownFields(t *testing.T) {
	type payload struct {
		Name string `json:"name"`
	}
	var out payload
	if err := decodeJSON(newJSONRequest(`{"name":"ok"}`), &out); err != nil {
		t.Fatalf("valid JSON failed: %v", err)
	}
	if out.Name != "ok" {
		t.Fatalf("decoded Name = %q", out.Name)
	}
	if err := decodeJSON(newJSONRequest(`{"name":"ok","extra":true}`), &out); err == nil {
		t.Fatal("unknown field must be rejected")
	}
	if err := decodeJSON(newJSONRequest(`{`), &out); err == nil {
		t.Fatal("malformed JSON must fail")
	}
}

func TestTrimmed(t *testing.T) {
	if got := trimmed("  hello \n"); got != "hello" {
		t.Fatalf("trimmed = %q", got)
	}
}

func TestTimeIntervalHelpers(t *testing.T) {
	if got := formatOptionalTimeOfDay(pgtypeTimeZero()); got != "" {
		t.Fatalf("invalid time should format empty, got %q", got)
	}
	if got := formatOptionalTimeOfDay(timeValue(11, 30)); got != "11:30" {
		t.Fatalf("formatOptionalTimeOfDay = %q", got)
	}
	tm, err := parseOptionalTimeOfDay(" 08:05 ", "opens_at")
	if err != nil || formatOptionalTimeOfDay(tm) != "08:05" {
		t.Fatalf("parseOptionalTimeOfDay = %+v, %v", tm, err)
	}
	if _, err := parseOptionalTimeOfDay("8:05", "opens_at"); err == nil {
		t.Fatal("invalid time should error")
	}
	if _, err := parseOptionalDate("26-12-2026", "date"); err == nil {
		t.Fatal("invalid date should error")
	}
	d, err := parseOptionalDate("2026-12-26", "date")
	if err != nil || formatOptionalDate(d) == nil || *formatOptionalDate(d) != "2026-12-26" {
		t.Fatalf("parseOptionalDate = %+v, %v", d, err)
	}
	if got := formatOptionalDate(pgtypeDateZero()); got != nil {
		t.Fatalf("invalid date should format as nil, got %q", *got)
	}
	_ = time.Now
}
