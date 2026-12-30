// Package api wires the HTTP router, Huma operations, WebSocket hub and
// OpenAPI document.
package api

import (
	"context"
	"encoding/json"
	"log/slog"
	"net/http"
	"strings"
	"time"
	"unicode"

	"github.com/danielgtaylor/huma/v2"
	"github.com/danielgtaylor/huma/v2/adapters/humachi"
	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"pos-platform/backend/internal/database/sqlc"
)

const (
	// Title is the API title shown in the OpenAPI document.
	Title = "POS Platform API"
	// APIVersion is the version reported in the OpenAPI document.
	APIVersion = "0.2.0"
	// DefaultCustomerBaseURL is used for table QR codes when
	// CUSTOMER_BASE_URL is not configured.
	DefaultCustomerBaseURL = "http://localhost"
)

// DBPinger is the subset of the database pool needed by the health check.
type DBPinger interface {
	Ping(ctx context.Context) error
}

// Deps are the dependencies the HTTP API needs. Pool may be nil when only the
// OpenAPI document is being generated; handlers that need it are not called.
type Deps struct {
	DB               DBPinger
	Pool             *pgxpool.Pool
	Logger           *slog.Logger
	CustomerBaseURL  string
	CustomerBaseURLs map[string]string
}

// server carries the shared dependencies of every handler.
type server struct {
	pool             *pgxpool.Pool
	q                *sqlc.Queries
	logger           *slog.Logger
	customerBaseURL  string
	customerBaseURLs map[string]string
	hub              *hub
}

func slugifyRestaurantName(name string) string {
	var b strings.Builder
	lastDash := false
	for _, r := range strings.ToLower(strings.TrimSpace(name)) {
		if unicode.IsLetter(r) || unicode.IsDigit(r) {
			b.WriteRune(r)
			lastDash = false
			continue
		}
		if !lastDash && b.Len() > 0 {
			b.WriteByte('-')
			lastDash = true
		}
	}
	return strings.Trim(b.String(), "-")
}

func (s *server) customerBaseURLFor(restaurantName string) string {
	if base := strings.TrimSpace(s.customerBaseURLs[slugifyRestaurantName(restaurantName)]); base != "" {
		return strings.TrimRight(base, "/")
	}
	return strings.TrimRight(s.customerBaseURL, "/")
}

func (s *server) customerBaseURLForRestaurant(ctx context.Context, q *sqlc.Queries, restaurantID uuid.UUID) string {
	if rest, err := q.GetRestaurant(ctx, restaurantID); err == nil {
		return s.customerBaseURLFor(rest.Name)
	}
	return s.customerBaseURL
}

func humaConfig() huma.Config {
	cfg := huma.DefaultConfig(Title, APIVersion)
	cfg.Info.Description = "Multi-restaurant point of sale platform API. All payments are processed in-store; online payments are not implemented."
	cfg.OpenAPIPath = "/api/openapi"
	cfg.DocsPath = "/api/docs"
	cfg.SchemasPath = "/api/schemas"
	// Keep JSON payloads clean: no injected $schema property or Link header.
	cfg.CreateHooks = nil
	return cfg
}

// RegisterRoutes registers the OpenAPI document, docs UI and every API
// operation on router, returning the Huma API so callers can inspect the spec.
func RegisterRoutes(router chi.Router, deps Deps) huma.API {
	s := &server{
		pool:             deps.Pool,
		logger:           deps.Logger,
		customerBaseURL:  deps.CustomerBaseURL,
		customerBaseURLs: deps.CustomerBaseURLs,
		hub:              newHub(),
	}
	if s.logger == nil {
		s.logger = slog.Default()
	}
	if s.customerBaseURL == "" {
		s.customerBaseURL = DefaultCustomerBaseURL
	}
	if deps.Pool != nil {
		s.q = sqlc.New(deps.Pool)
	}

	h := humachi.New(router, humaConfig())
	registerHealth(h, deps.DB)
	s.registerSetupAndAuth(h)
	s.registerStaff(h)
	s.registerRestaurants(h)
	s.registerWebsiteContent(h)
	s.registerServicePauses(h)
	s.registerDashboard(h)
	s.registerMenus(h)
	s.registerModifiers(h)
	s.registerTables(h)
	s.registerOrders(h)
	s.registerKDS(h)
	s.registerBilling(h)
	s.registerShifts(h)
	s.registerPrinting(h)
	s.registerStationSettings(h)
	s.registerPublicCustomer(h)
	s.registerPublicQR(h)
	s.registerCustomerOrders(h)
	s.registerPublicReservations(h)
	s.registerReservations(h)
	s.registerReports(h)
	s.registerAnalytics(h)
	s.registerInventory(h)
	s.registerRecipes(h)
	s.registerPurchasing(h)
	s.registerAISync(h)
	s.registerBinaryRoutes(router)
	s.registerWebSocket(router)
	s.registerEvents(h)
	return h
}

// NewRouter builds the complete HTTP handler for the API server.
func NewRouter(deps Deps) http.Handler {
	if deps.Logger == nil {
		deps.Logger = slog.Default()
	}

	router := chi.NewMux()
	router.Use(middleware.RequestID)
	router.Use(middleware.RealIP)
	router.Use(requestLogger(deps.Logger))
	router.Use(middleware.Recoverer)
	router.Use(compressJSONResponses)
	router.Use(authMiddleware(deps.Pool))
	router.NotFound(func(w http.ResponseWriter, r *http.Request) {
		writeProblem(w, http.StatusNotFound, "Not Found", "No route matches "+r.Method+" "+r.URL.Path)
	})

	RegisterRoutes(router, deps)
	return router
}

func compressJSONResponses(next http.Handler) http.Handler {
	compressed := middleware.Compress(5, "application/json", "application/problem+json")(next)
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// Keep WebSocket upgrade requests out of the compression writer so the
		// handshake is served directly.
		if r.Header.Get("Upgrade") != "" {
			next.ServeHTTP(w, r)
			return
		}
		compressed.ServeHTTP(w, r)
	})
}

func requestLogger(logger *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			start := time.Now()
			ww := middleware.NewWrapResponseWriter(w, r.ProtoMajor)
			next.ServeHTTP(ww, r)

			status := ww.Status()
			if status == 0 {
				status = http.StatusOK
			}
			logger.Info("http request",
				"method", r.Method,
				"path", r.URL.Path,
				"status", status,
				"duration_ms", float64(time.Since(start).Microseconds())/1000,
				"request_id", middleware.GetReqID(r.Context()),
			)
		})
	}
}

func writeProblem(w http.ResponseWriter, status int, title, detail string) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(map[string]any{
		"title":  title,
		"status": status,
		"detail": detail,
	})
}
