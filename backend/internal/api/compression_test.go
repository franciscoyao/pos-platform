package api

import (
	"compress/gzip"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestCompressJSONResponses(t *testing.T) {
	handler := compressJSONResponses(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"message":"hello"}`))
	}))

	req := httptest.NewRequest(http.MethodGet, "/example", nil)
	req.Header.Set("Accept-Encoding", "gzip")
	rec := httptest.NewRecorder()
	handler.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusOK)
	}
	if got := rec.Header().Get("Content-Encoding"); got != "gzip" {
		t.Fatalf("Content-Encoding = %q, want gzip", got)
	}
	if !strings.Contains(rec.Header().Get("Vary"), "Accept-Encoding") {
		t.Fatalf("Vary = %q, want Accept-Encoding", rec.Header().Get("Vary"))
	}
	gz, err := gzip.NewReader(rec.Body)
	if err != nil {
		t.Fatalf("open gzip response: %v", err)
	}
	body, err := io.ReadAll(gz)
	if err != nil {
		t.Fatalf("read gzip response: %v", err)
	}
	if err := gz.Close(); err != nil {
		t.Fatalf("close gzip response: %v", err)
	}
	if string(body) != `{"message":"hello"}` {
		t.Fatalf("body = %q, want %q", body, `{"message":"hello"}`)
	}

	upgradeReq := httptest.NewRequest(http.MethodGet, "/ws", nil)
	upgradeReq.Header.Set("Accept-Encoding", "gzip")
	upgradeReq.Header.Set("Upgrade", "websocket")
	upgradeRec := httptest.NewRecorder()
	handler.ServeHTTP(upgradeRec, upgradeReq)
	if got := upgradeRec.Header().Get("Content-Encoding"); got != "" {
		t.Fatalf("upgrade request must bypass compression, got Content-Encoding %q", got)
	}
	if upgradeRec.Body.String() != `{"message":"hello"}` {
		t.Fatalf("upgrade response body = %q", upgradeRec.Body.String())
	}

	plainReq := httptest.NewRequest(http.MethodGet, "/example", nil)
	plainRec := httptest.NewRecorder()
	handler.ServeHTTP(plainRec, plainReq)
	if got := plainRec.Header().Get("Content-Encoding"); got != "" {
		t.Fatalf("identity request must not be compressed, got Content-Encoding %q", got)
	}
	if plainRec.Body.String() != `{"message":"hello"}` {
		t.Fatalf("plain response body = %q", plainRec.Body.String())
	}
}
