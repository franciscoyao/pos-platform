package api

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"net/http"
	"strings"
	"time"

	"github.com/alexedwards/argon2id"
	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"pos-platform/backend/internal/database/sqlc"
)

const sessionTTL = 30 * 24 * time.Hour

type authContext struct {
	UserID         uuid.UUID
	OrganizationID uuid.UUID
	Name           string
	Email          string
	IsOwner        bool
	TokenHash      string
}

type authCtxKey struct{}

func withAuth(ctx context.Context, a *authContext) context.Context {
	return context.WithValue(ctx, authCtxKey{}, a)
}

func authFrom(ctx context.Context) *authContext {
	a, _ := ctx.Value(authCtxKey{}).(*authContext)
	return a
}

func bearerToken(r *http.Request) string {
	header := r.Header.Get("Authorization")
	if header == "" {
		return ""
	}
	parts := strings.SplitN(header, " ", 2)
	if len(parts) == 2 && strings.EqualFold(parts[0], "bearer") {
		return strings.TrimSpace(parts[1])
	}
	return ""
}

func hashToken(token string) string {
	sum := sha256.Sum256([]byte(token))
	return hex.EncodeToString(sum[:])
}

func isPublicRequest(r *http.Request) bool {
	path := r.URL.Path
	switch {
	case path == "/api/v1/health":
		return true
	case strings.HasPrefix(path, "/api/openapi"), strings.HasPrefix(path, "/api/docs"), strings.HasPrefix(path, "/api/schemas"):
		return true
	case strings.HasPrefix(path, "/api/v1/setup"):
		return true
	case path == "/api/v1/auth/login":
		return true
	case path == "/api/v1/ws", path == "/api/v1/ws/public":
		return true
	case strings.HasPrefix(path, "/api/v1/public/"):
		return true
	case r.Method == http.MethodGet && strings.HasSuffix(path, "/photo"):
		return true
	case r.Method == http.MethodGet && (strings.HasSuffix(path, "/qr.png") || strings.HasSuffix(path, "/qr.pdf") || strings.HasSuffix(path, "/qr-codes.pdf") || strings.HasSuffix(path, "/qr-codes.zip")):
		return true
	}
	return false
}

// authMiddleware authenticates bearer tokens for every non-public route and
// stores the caller in the request context. Handlers pick it up through
// requireAuth, which receives the same request context from Huma.
func authMiddleware(pool *pgxpool.Pool) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if pool == nil || isPublicRequest(r) {
				next.ServeHTTP(w, r)
				return
			}
			token := bearerToken(r)
			if token == "" {
				writeProblem(w, http.StatusUnauthorized, "Unauthorized", "Missing bearer token.")
				return
			}
			hash := hashToken(token)
			q := sqlc.New(pool)
			row, err := q.GetSessionUser(r.Context(), hash)
			if err != nil || !row.User.Active {
				writeProblem(w, http.StatusUnauthorized, "Unauthorized", "The session is invalid or has expired.")
				return
			}
			u := row.User
			ctx := withAuth(r.Context(), &authContext{
				UserID:         u.ID,
				OrganizationID: u.OrganizationID,
				Name:           u.Name,
				Email:          u.Email,
				IsOwner:        u.IsOwner,
				TokenHash:      hash,
			})
			next.ServeHTTP(w, r.WithContext(ctx))
		})
	}
}

func (s *server) requireAuth(ctx context.Context) (*authContext, error) {
	user := authFrom(ctx)
	if user == nil {
		return nil, errUnauthorized("Authentication is required.")
	}
	return user, nil
}

// authorizeRestaurant verifies that the caller may access the restaurant.
// Owners can access every restaurant in their organization; staff need a
// membership whose role is listed in allowedRoles (an empty list allows any
// role). A membership with the "owner" role grants full access.
func (s *server) authorizeRestaurant(ctx context.Context, user *authContext, restaurantID uuid.UUID, allowedRoles ...string) (*sqlc.Restaurant, error) {
	rest, err := s.q.GetRestaurant(ctx, restaurantID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, errNotFound("restaurant not found")
		}
		return nil, errInternal(err)
	}
	if rest.OrganizationID != user.OrganizationID {
		return nil, errNotFound("restaurant not found")
	}
	if user.IsOwner {
		return &rest, nil
	}
	membership, err := s.q.GetMembershipRole(ctx, sqlc.GetMembershipRoleParams{UserID: user.UserID, RestaurantID: restaurantID})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, errForbidden("You do not have access to this restaurant.")
		}
		return nil, errInternal(err)
	}
	if membership == "owner" || len(allowedRoles) == 0 {
		return &rest, nil
	}
	for _, role := range allowedRoles {
		if membership == role {
			return &rest, nil
		}
	}
	return nil, errForbidden("Your role does not allow this action.")
}

func (s *server) requireOwner(ctx context.Context) (*authContext, error) {
	user, err := s.requireAuth(ctx)
	if err != nil {
		return nil, err
	}
	if !user.IsOwner {
		return nil, errForbidden("Only the business owner can perform this action.")
	}
	return user, nil
}

var adminRole = []string{"manager"}

func validatePIN(pin string) error {
	pin = strings.TrimSpace(pin)
	if len(pin) < 4 || len(pin) > 8 {
		return errors.New("PIN must be 4 to 8 digits")
	}
	for _, r := range pin {
		if r < '0' || r > '9' {
			return errors.New("PIN must contain digits only")
		}
	}
	return nil
}

func hashPIN(pin string) (string, error) {
	return argon2id.CreateHash(strings.TrimSpace(pin), argon2id.DefaultParams)
}

func (s *server) verifyRestaurantAdminPIN(ctx context.Context, rest *sqlc.Restaurant, rawPIN string) (bool, error) {
	pin := strings.TrimSpace(rawPIN)
	if pin == "" {
		return false, nil
	}
	memberships, err := s.q.ListMembershipsByRestaurant(ctx, rest.ID)
	if err != nil {
		return false, err
	}
	adminIDs := map[uuid.UUID]bool{}
	for _, m := range memberships {
		if m.Role == "owner" || m.Role == "manager" {
			adminIDs[m.UserID] = true
		}
	}
	users, err := s.q.ListUsersByOrganization(ctx, rest.OrganizationID)
	if err != nil {
		return false, err
	}
	for _, u := range users {
		if !u.Active {
			continue
		}
		if !u.IsOwner && !adminIDs[u.ID] {
			continue
		}
		if verifyPIN(pin, u.PinHash) {
			return true, nil
		}
	}
	return false, nil
}

func verifyPIN(pin, hash string) bool {
	match, err := argon2id.ComparePasswordAndHash(strings.TrimSpace(pin), hash)
	return err == nil && match
}

func (s *server) issueSession(ctx context.Context, q *sqlc.Queries, userID uuid.UUID) (string, time.Time, error) {
	raw := make([]byte, 32)
	if _, err := rand.Read(raw); err != nil {
		return "", time.Time{}, err
	}
	token := hex.EncodeToString(raw)
	expires := time.Now().UTC().Add(sessionTTL)
	if err := q.CreateSession(ctx, sqlc.CreateSessionParams{
		TokenHash: hashToken(token),
		UserID:    userID,
		ExpiresAt: expires,
	}); err != nil {
		return "", time.Time{}, err
	}
	return token, expires, nil
}

// --- DTOs -------------------------------------------------------------------

type membershipDTO struct {
	RestaurantID   string `json:"restaurant_id"`
	RestaurantName string `json:"restaurant_name"`
	Role           string `json:"role"`
	Archived       bool   `json:"archived"`
}

type userDTO struct {
	ID             string          `json:"id"`
	Name           string          `json:"name"`
	Email          string          `json:"email"`
	IsOwner        bool            `json:"is_owner"`
	Active         bool            `json:"active"`
	OrganizationID string          `json:"organization_id"`
	Memberships    []membershipDTO `json:"memberships"`
}

func (s *server) buildUserDTO(ctx context.Context, q *sqlc.Queries, u sqlc.User) (userDTO, error) {
	dto := userDTO{
		ID:             u.ID.String(),
		Name:           u.Name,
		Email:          u.Email,
		IsOwner:        u.IsOwner,
		Active:         u.Active,
		OrganizationID: u.OrganizationID.String(),
		Memberships:    []membershipDTO{},
	}
	if u.IsOwner {
		restaurants, err := q.ListRestaurantsByOrganization(ctx, u.OrganizationID)
		if err != nil {
			return dto, err
		}
		for _, r := range restaurants {
			dto.Memberships = append(dto.Memberships, membershipDTO{
				RestaurantID:   r.ID.String(),
				RestaurantName: r.Name,
				Role:           "owner",
				Archived:       r.ArchivedAt.Valid,
			})
		}
		return dto, nil
	}
	rows, err := q.ListMembershipsByUser(ctx, u.ID)
	if err != nil {
		return dto, err
	}
	for _, m := range rows {
		dto.Memberships = append(dto.Memberships, membershipDTO{
			RestaurantID:   m.RestaurantID.String(),
			RestaurantName: m.RestaurantName,
			Role:           m.Role,
			Archived:       m.ArchivedAt.Valid,
		})
	}
	return dto, nil
}

type loginResponse struct {
	Token     string    `json:"token"`
	ExpiresAt time.Time `json:"expires_at"`
	User      userDTO   `json:"user"`
}

// --- Setup ------------------------------------------------------------------

type setupOpeningHour struct {
	DayOfWeek int    `json:"day_of_week"`
	Service   string `json:"service"`
	OpensAt   string `json:"opens_at"`
	ClosesAt  string `json:"closes_at"`
	Closed    bool   `json:"closed"`
}

type setupRestaurantBody struct {
	Name                string             `json:"name"`
	Address             string             `json:"address"`
	Phone               string             `json:"phone"`
	Email               string             `json:"email"`
	Currency            string             `json:"currency"`
	Timezone            string             `json:"timezone"`
	TakeawayEnabled     bool               `json:"takeaway_enabled"`
	ReservationsEnabled bool               `json:"reservations_enabled"`
	QrOrderingEnabled   bool               `json:"qr_ordering_enabled"`
	OpeningHours        []setupOpeningHour `json:"opening_hours"`
}

type setupBody struct {
	OrganizationName string              `json:"organization_name"`
	OwnerName        string              `json:"owner_name"`
	OwnerEmail       string              `json:"owner_email"`
	OwnerPIN         string              `json:"owner_pin"`
	Restaurant       setupRestaurantBody `json:"restaurant"`
}

func validateOpeningHours(hours []setupOpeningHour) ([]sqlc.InsertOpeningHourParams, error) {
	seen := map[string]bool{}
	out := make([]sqlc.InsertOpeningHourParams, 0, len(hours))
	for _, h := range hours {
		if h.DayOfWeek < 0 || h.DayOfWeek > 6 {
			return nil, errors.New("day_of_week must be between 0 (Monday) and 6 (Sunday)")
		}
		if h.Service != "lunch" && h.Service != "dinner" {
			return nil, errors.New("service must be 'lunch' or 'dinner'")
		}
		key := strings.Join([]string{string(rune('0' + h.DayOfWeek)), h.Service}, ":")
		if seen[key] {
			return nil, errors.New("duplicate opening hour entry for the same day and service")
		}
		seen[key] = true
		opens, err := validateTimeHHMM(h.OpensAt)
		if err != nil {
			return nil, errors.New("opens_at: " + err.Error())
		}
		closes, err := validateTimeHHMM(h.ClosesAt)
		if err != nil {
			return nil, errors.New("closes_at: " + err.Error())
		}
		if !h.Closed && opens.Microseconds >= closes.Microseconds {
			return nil, errors.New("closes_at must be after opens_at")
		}
		out = append(out, sqlc.InsertOpeningHourParams{
			DayOfWeek: int16(h.DayOfWeek),
			Service:   h.Service,
			OpensAt:   opens,
			ClosesAt:  closes,
			Closed:    h.Closed,
		})
	}
	return out, nil
}

func (s *server) registerSetupAndAuth(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "setupStatus",
		Method:      http.MethodGet,
		Path:        "/api/v1/setup/status",
		Summary:     "Check whether first-time setup is required",
		Tags:        []string{"setup"},
	}, func(ctx context.Context, _ *struct{}) (*struct {
		Body struct {
			NeedsSetup       bool   `json:"needs_setup"`
			OrganizationName string `json:"organization_name,omitempty"`
		}
	}, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		count, err := s.q.CountOrganizations(ctx)
		if err != nil {
			return nil, errInternal(err)
		}
		out := &struct {
			Body struct {
				NeedsSetup       bool   `json:"needs_setup"`
				OrganizationName string `json:"organization_name,omitempty"`
			}
		}{}
		out.Body.NeedsSetup = count == 0
		if count > 0 {
			orgs, err := s.q.ListOrganizations(ctx)
			if err == nil && len(orgs) > 0 {
				out.Body.OrganizationName = orgs[0].Name
			}
		}
		return out, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "setup",
		Method:        http.MethodPost,
		Path:          "/api/v1/setup",
		Summary:       "Create the organization, first owner account and first restaurant",
		Tags:          []string{"setup"},
		Errors:        []int{http.StatusConflict, http.StatusUnprocessableEntity},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		Body setupBody
	}) (*struct{ Body loginResponse }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		body := input.Body
		orgName := trimmed(body.OrganizationName)
		ownerName := trimmed(body.OwnerName)
		ownerEmail := strings.ToLower(trimmed(body.OwnerEmail))
		restName := trimmed(body.Restaurant.Name)
		if orgName == "" {
			return nil, errUnprocessable("organization_name is required")
		}
		if ownerName == "" {
			return nil, errUnprocessable("owner_name is required")
		}
		if ownerEmail == "" || !strings.Contains(ownerEmail, "@") {
			return nil, errUnprocessable("owner_email must be a valid email address")
		}
		if err := validatePIN(body.OwnerPIN); err != nil {
			return nil, errUnprocessable("owner_pin: " + err.Error())
		}
		if restName == "" {
			return nil, errUnprocessable("restaurant.name is required")
		}
		currency := strings.ToUpper(trimmed(body.Restaurant.Currency))
		if currency == "" {
			currency = "EUR"
		}
		if len(currency) != 3 {
			return nil, errUnprocessable("restaurant.currency must be a 3-letter code such as EUR")
		}
		timezone := trimmed(body.Restaurant.Timezone)
		if timezone == "" {
			timezone = "Europe/Lisbon"
		}
		hours, err := validateOpeningHours(body.Restaurant.OpeningHours)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		pinHash, err := hashPIN(body.OwnerPIN)
		if err != nil {
			return nil, errInternal(err)
		}

		var resp loginResponse
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			// Serialize setup attempts so two first-run requests cannot both win.
			if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(7742001)"); err != nil {
				return err
			}
			count, err := q.CountOrganizations(ctx)
			if err != nil {
				return err
			}
			if count > 0 {
				return errConflict("Setup has already been completed.")
			}
			org, err := q.CreateOrganization(ctx, orgName)
			if err != nil {
				return err
			}
			owner, err := q.CreateUser(ctx, sqlc.CreateUserParams{
				OrganizationID: org.ID,
				Name:           ownerName,
				Email:          ownerEmail,
				PinHash:        pinHash,
				IsOwner:        true,
			})
			if err != nil {
				return err
			}
			defaults := defaultOrderingSettings()
			resDefaults := defaultReservationSettings()
			rest, err := q.CreateRestaurant(ctx, sqlc.CreateRestaurantParams{
				OrganizationID:                org.ID,
				Name:                          restName,
				Address:                       trimmed(body.Restaurant.Address),
				Phone:                         trimmed(body.Restaurant.Phone),
				Email:                         strings.ToLower(trimmed(body.Restaurant.Email)),
				Currency:                      currency,
				Timezone:                      timezone,
				TakeawayEnabled:               body.Restaurant.TakeawayEnabled,
				ReservationsEnabled:           body.Restaurant.ReservationsEnabled,
				QrOrderingEnabled:             body.Restaurant.QrOrderingEnabled,
				PickupLeadMinutes:             int32(defaults.PickupLeadMinutes),
				PickupSlotMinutes:             int32(defaults.PickupSlotMinutes),
				PickupMaxOrdersPerSlot:        int32(defaults.PickupMaxOrdersPerSlot),
				PickupMaxAheadDays:            int32(defaults.PickupMaxAheadDays),
				CustomerOrdersRequireApproval: defaults.CustomerOrdersRequireApproval,
				QrOrdersRequireApproval:       defaults.QrOrdersRequireApproval,
				ReservationDurationMinutes:    int32(resDefaults.DurationMinutes),
				ReservationBufferMinutes:      int32(resDefaults.BufferMinutes),
				ReservationSlotMinutes:        int32(resDefaults.SlotMinutes),
				ReservationMaxAheadDays:       int32(resDefaults.MaxAheadDays),
				ReservationMinPartySize:       int32(resDefaults.MinPartySize),
				ReservationMaxPartySize:       int32(resDefaults.MaxPartySize),
				ReservationsRequireApproval:   resDefaults.RequireApproval,
			})
			if err != nil {
				return err
			}
			for _, hr := range hours {
				hr.RestaurantID = rest.ID
				if err := q.InsertOpeningHour(ctx, hr); err != nil {
					return err
				}
			}
			if err := replacePeriodsFromLegacyRows(ctx, q, rest.ID, hours); err != nil {
				return err
			}
			token, expires, err := s.issueSession(ctx, q, owner.ID)
			if err != nil {
				return err
			}
			dto, err := s.buildUserDTO(ctx, q, owner)
			if err != nil {
				return err
			}
			resp = loginResponse{Token: token, ExpiresAt: expires, User: dto}
			return nil
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body loginResponse }{Body: resp}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "login",
		Method:      http.MethodPost,
		Path:        "/api/v1/auth/login",
		Summary:     "Log in with email and PIN",
		Tags:        []string{"auth"},
		Errors:      []int{http.StatusUnauthorized, http.StatusForbidden},
	}, func(ctx context.Context, input *struct {
		Body struct {
			Email string `json:"email"`
			PIN   string `json:"pin"`
		}
	}) (*struct{ Body loginResponse }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		email := strings.ToLower(trimmed(input.Body.Email))
		if email == "" || input.Body.PIN == "" {
			return nil, errBadRequest("email and pin are required")
		}
		user, err := s.q.GetUserByEmail(ctx, email)
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				return nil, errUnauthorized("Invalid email or PIN.")
			}
			return nil, errInternal(err)
		}
		if !verifyPIN(input.Body.PIN, user.PinHash) {
			return nil, errUnauthorized("Invalid email or PIN.")
		}
		if !user.Active {
			return nil, errForbidden("This account has been deactivated.")
		}
		token, expires, err := s.issueSession(ctx, s.q, user.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		dto, err := s.buildUserDTO(ctx, s.q, user)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body loginResponse }{Body: loginResponse{Token: token, ExpiresAt: expires, User: dto}}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "logout",
		Method:      http.MethodPost,
		Path:        "/api/v1/auth/logout",
		Summary:     "Log out and invalidate the current session",
		Tags:        []string{"auth"},
	}, func(ctx context.Context, _ *struct{}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		if err := s.q.DeleteSession(ctx, user.TokenHash); err != nil {
			return nil, errInternal(err)
		}
		return &struct{}{}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "me",
		Method:      http.MethodGet,
		Path:        "/api/v1/auth/me",
		Summary:     "Current authenticated user and restaurant assignments",
		Tags:        []string{"auth"},
	}, func(ctx context.Context, _ *struct{}) (*struct{ Body userDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		dbUser, err := s.q.GetUser(ctx, user.UserID)
		if err != nil {
			return nil, mapDBError(err, "user not found")
		}
		dto, err := s.buildUserDTO(ctx, s.q, dbUser)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body userDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "verifyAdminPin",
		Method:      http.MethodPost,
		Path:        "/api/v1/restaurants/{restaurantId}/verify-admin-pin",
		Summary:     "Verify an owner or manager PIN for the restaurant",
		Tags:        []string{"auth"},
		Errors:      []int{http.StatusForbidden, http.StatusUnprocessableEntity},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			PIN string `json:"pin"`
		}
	}) (*struct{ Body adminPinResult }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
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
		pin := strings.TrimSpace(input.Body.PIN)
		if pin == "" {
			return nil, errUnprocessable("pin is required")
		}
		valid, err := s.verifyRestaurantAdminPIN(ctx, rest, pin)
		if err != nil {
			return nil, errInternal(err)
		}
		if !valid {
			return nil, errForbidden("Invalid administrator PIN.")
		}
		return &struct{ Body adminPinResult }{Body: adminPinResult{Valid: true}}, nil
	})
}

type adminPinResult struct {
	Valid bool `json:"valid"`
}

// --- Staff management -------------------------------------------------------

type staffAssignmentDTO struct {
	RestaurantID   string `json:"restaurant_id"`
	RestaurantName string `json:"restaurant_name"`
	Role           string `json:"role"`
}

type staffDTO struct {
	ID          string               `json:"id"`
	Name        string               `json:"name"`
	Email       string               `json:"email"`
	Active      bool                 `json:"active"`
	IsOwner     bool                 `json:"is_owner"`
	CreatedAt   time.Time            `json:"created_at"`
	Assignments []staffAssignmentDTO `json:"assignments"`
}

type staffAssignmentInput struct {
	RestaurantID string `json:"restaurant_id"`
	Role         string `json:"role"`
}

type staffBody struct {
	Name        string                 `json:"name"`
	Email       string                 `json:"email"`
	PIN         string                 `json:"pin"`
	Active      *bool                  `json:"active"`
	Assignments []staffAssignmentInput `json:"assignments"`
}

var validRoles = map[string]bool{
	"owner": true, "manager": true, "waiter": true, "cashier": true, "kitchen": true, "bar": true, "kiosk": true,
}

func (s *server) listStaffDTOs(ctx context.Context, orgID uuid.UUID) ([]staffDTO, error) {
	users, err := s.q.ListUsersByOrganization(ctx, orgID)
	if err != nil {
		return nil, err
	}
	restaurants, err := s.q.ListRestaurantsByOrganization(ctx, orgID)
	if err != nil {
		return nil, err
	}
	restNames := make(map[uuid.UUID]string, len(restaurants))
	for _, r := range restaurants {
		restNames[r.ID] = r.Name
	}
	membershipRows, err := s.q.ListMembershipsByOrganization(ctx, orgID)
	if err != nil {
		return nil, err
	}
	byUser := map[uuid.UUID][]staffAssignmentDTO{}
	for _, m := range membershipRows {
		byUser[m.UserID] = append(byUser[m.UserID], staffAssignmentDTO{
			RestaurantID:   m.RestaurantID.String(),
			RestaurantName: restNames[m.RestaurantID],
			Role:           m.Role,
		})
	}
	out := make([]staffDTO, 0, len(users))
	for _, u := range users {
		dto := staffDTO{
			ID:          u.ID.String(),
			Name:        u.Name,
			Email:       u.Email,
			Active:      u.Active,
			IsOwner:     u.IsOwner,
			CreatedAt:   u.CreatedAt,
			Assignments: []staffAssignmentDTO{},
		}
		if u.IsOwner {
			for _, r := range restaurants {
				dto.Assignments = append(dto.Assignments, staffAssignmentDTO{
					RestaurantID:   r.ID.String(),
					RestaurantName: r.Name,
					Role:           "owner",
				})
			}
		} else if a := byUser[u.ID]; len(a) > 0 {
			dto.Assignments = a
		}
		out = append(out, dto)
	}
	return out, nil
}

// validateAssignments checks roles and that every restaurant belongs to the
// organization. It returns deduplicated restaurant/role pairs.
func (s *server) validateAssignments(ctx context.Context, q *sqlc.Queries, orgID uuid.UUID, input []staffAssignmentInput) (map[uuid.UUID]string, error) {
	result := map[uuid.UUID]string{}
	for _, a := range input {
		restID, err := uuid.Parse(trimmed(a.RestaurantID))
		if err != nil {
			return nil, errUnprocessable("assignments contain an invalid restaurant_id")
		}
		role := strings.ToLower(trimmed(a.Role))
		if !validRoles[role] {
			return nil, errUnprocessable("invalid role: " + a.Role)
		}
		rest, err := q.GetRestaurant(ctx, restID)
		if err != nil || rest.OrganizationID != orgID {
			return nil, errUnprocessable("restaurant not found in this organization")
		}
		if rest.ArchivedAt.Valid {
			return nil, errUnprocessable("restaurant '" + rest.Name + "' is archived")
		}
		if existing, ok := result[restID]; ok && existing != role {
			return nil, errUnprocessable("each restaurant can only have one role per staff member")
		}
		result[restID] = role
	}
	return result, nil
}

func (s *server) replaceAssignments(ctx context.Context, q *sqlc.Queries, userID uuid.UUID, assignments map[uuid.UUID]string) error {
	if err := q.DeleteMembershipsForUser(ctx, userID); err != nil {
		return err
	}
	for restID, role := range assignments {
		if err := q.CreateMembership(ctx, sqlc.CreateMembershipParams{
			UserID:       userID,
			RestaurantID: restID,
			Role:         role,
		}); err != nil {
			return err
		}
	}
	return nil
}

func (s *server) registerStaff(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listStaff",
		Method:      http.MethodGet,
		Path:        "/api/v1/staff",
		Summary:     "List staff accounts and restaurant assignments",
		Tags:        []string{"staff"},
	}, func(ctx context.Context, _ *struct{}) (*struct{ Body []staffDTO }, error) {
		user, err := s.requireOwner(ctx)
		if err != nil {
			return nil, err
		}
		staff, err := s.listStaffDTOs(ctx, user.OrganizationID)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body []staffDTO }{Body: staff}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createStaff",
		Method:        http.MethodPost,
		Path:          "/api/v1/staff",
		Summary:       "Create a staff account with restaurant role assignments",
		Tags:          []string{"staff"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct{ Body staffBody }) (*struct{ Body staffDTO }, error) {
		user, err := s.requireOwner(ctx)
		if err != nil {
			return nil, err
		}
		body := input.Body
		name := trimmed(body.Name)
		email := strings.ToLower(trimmed(body.Email))
		if name == "" {
			return nil, errUnprocessable("name is required")
		}
		if email == "" || !strings.Contains(email, "@") {
			return nil, errUnprocessable("a valid email is required")
		}
		if err := validatePIN(body.PIN); err != nil {
			return nil, errUnprocessable("pin: " + err.Error())
		}
		pinHash, err := hashPIN(body.PIN)
		if err != nil {
			return nil, errInternal(err)
		}
		active := true
		if body.Active != nil {
			active = *body.Active
		}
		assignments, err := s.validateAssignments(ctx, s.q, user.OrganizationID, body.Assignments)
		if err != nil {
			return nil, err
		}
		if _, err := s.q.GetUserByEmail(ctx, email); err == nil {
			return nil, errConflict("A staff account with this email already exists.")
		}

		var dto staffDTO
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			created, err := q.CreateUser(ctx, sqlc.CreateUserParams{
				OrganizationID: user.OrganizationID,
				Name:           name,
				Email:          email,
				PinHash:        pinHash,
				IsOwner:        false,
			})
			if err != nil {
				return err
			}
			if !active {
				if _, err := q.SetUserActive(ctx, sqlc.SetUserActiveParams{ID: created.ID, Active: false}); err != nil {
					return err
				}
			}
			if err := s.replaceAssignments(ctx, q, created.ID, assignments); err != nil {
				return err
			}
			dto, err = s.staffDTO(ctx, q, user.OrganizationID, created.ID)
			return err
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body staffDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateStaff",
		Method:      http.MethodPut,
		Path:        "/api/v1/staff/{staffId}",
		Summary:     "Edit a staff account, PIN and restaurant assignments",
		Tags:        []string{"staff"},
	}, func(ctx context.Context, input *struct {
		StaffID string `path:"staffId"`
		Body    staffBody
	}) (*struct{ Body staffDTO }, error) {
		user, err := s.requireOwner(ctx)
		if err != nil {
			return nil, err
		}
		staffID, err := parseUUID(input.StaffID, "staffId")
		if err != nil {
			return nil, err
		}
		target, err := s.q.GetUser(ctx, staffID)
		if err != nil {
			return nil, mapDBError(err, "staff member not found")
		}
		if target.OrganizationID != user.OrganizationID {
			return nil, errNotFound("staff member not found")
		}
		if target.IsOwner {
			return nil, errBadRequest("The owner account cannot be edited here.")
		}
		body := input.Body
		name := trimmed(body.Name)
		email := strings.ToLower(trimmed(body.Email))
		if name == "" || email == "" || !strings.Contains(email, "@") {
			return nil, errUnprocessable("name and a valid email are required")
		}
		if existing, err := s.q.GetUserByEmail(ctx, email); err == nil && existing.ID != staffID {
			return nil, errConflict("A staff account with this email already exists.")
		}
		assignments, err := s.validateAssignments(ctx, s.q, user.OrganizationID, body.Assignments)
		if err != nil {
			return nil, err
		}
		var pinHash string
		if strings.TrimSpace(body.PIN) != "" {
			if err := validatePIN(body.PIN); err != nil {
				return nil, errUnprocessable("pin: " + err.Error())
			}
			pinHash, err = hashPIN(body.PIN)
			if err != nil {
				return nil, errInternal(err)
			}
		}
		active := target.Active
		if body.Active != nil {
			active = *body.Active
		}
		if staffID == user.UserID && !active {
			return nil, errUnprocessable("You cannot deactivate your own account.")
		}

		var dto staffDTO
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := q.UpdateUser(ctx, sqlc.UpdateUserParams{ID: staffID, Name: name, Email: email}); err != nil {
				return err
			}
			if pinHash != "" {
				if _, err := q.UpdateUserPIN(ctx, sqlc.UpdateUserPINParams{ID: staffID, PinHash: pinHash}); err != nil {
					return err
				}
			}
			if _, err := q.SetUserActive(ctx, sqlc.SetUserActiveParams{ID: staffID, Active: active}); err != nil {
				return err
			}
			if err := s.replaceAssignments(ctx, q, staffID, assignments); err != nil {
				return err
			}
			if !active {
				// Deactivating a staff member also invalidates their sessions.
				if _, err := tx.Exec(ctx, "DELETE FROM sessions WHERE user_id = $1", staffID); err != nil {
					return err
				}
			}
			dto, err = s.staffDTO(ctx, q, user.OrganizationID, staffID)
			return err
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body staffDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setStaffActive",
		Method:      http.MethodPut,
		Path:        "/api/v1/staff/{staffId}/active",
		Summary:     "Activate or deactivate a staff account",
		Tags:        []string{"staff"},
	}, func(ctx context.Context, input *struct {
		StaffID string `path:"staffId"`
		Body    struct {
			Active bool `json:"active"`
		}
	}) (*struct{ Body staffDTO }, error) {
		user, err := s.requireOwner(ctx)
		if err != nil {
			return nil, err
		}
		staffID, err := parseUUID(input.StaffID, "staffId")
		if err != nil {
			return nil, err
		}
		target, err := s.q.GetUser(ctx, staffID)
		if err != nil {
			return nil, mapDBError(err, "staff member not found")
		}
		if target.OrganizationID != user.OrganizationID {
			return nil, errNotFound("staff member not found")
		}
		if target.IsOwner {
			return nil, errBadRequest("The owner account cannot be deactivated.")
		}
		if staffID == user.UserID && !input.Body.Active {
			return nil, errUnprocessable("You cannot deactivate your own account.")
		}
		if _, err := s.q.SetUserActive(ctx, sqlc.SetUserActiveParams{ID: staffID, Active: input.Body.Active}); err != nil {
			return nil, mapDBError(err, "")
		}
		if !input.Body.Active {
			if _, err := s.pool.Exec(ctx, "DELETE FROM sessions WHERE user_id = $1", staffID); err != nil {
				return nil, errInternal(err)
			}
		}
		dto, err := s.staffDTO(ctx, s.q, user.OrganizationID, staffID)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body staffDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "deleteStaff",
		Method:        http.MethodDelete,
		Path:          "/api/v1/staff/{staffId}",
		Summary:       "Delete a staff account",
		Tags:          []string{"staff"},
		DefaultStatus: http.StatusNoContent,
	}, func(ctx context.Context, input *struct {
		StaffID string `path:"staffId"`
	}) (*struct{}, error) {
		user, err := s.requireOwner(ctx)
		if err != nil {
			return nil, err
		}
		staffID, err := parseUUID(input.StaffID, "staffId")
		if err != nil {
			return nil, err
		}
		target, err := s.q.GetUser(ctx, staffID)
		if err != nil {
			return nil, mapDBError(err, "staff member not found")
		}
		if target.OrganizationID != user.OrganizationID {
			return nil, errNotFound("staff member not found")
		}
		if target.IsOwner {
			return nil, errBadRequest("The owner account cannot be deleted.")
		}
		if err := s.q.DeleteStaffUser(ctx, sqlc.DeleteStaffUserParams{ID: staffID, OrganizationID: user.OrganizationID}); err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{}{}, nil
	})
}

func (s *server) staffDTO(ctx context.Context, q *sqlc.Queries, orgID, userID uuid.UUID) (staffDTO, error) {
	users, err := q.ListUsersByOrganization(ctx, orgID)
	if err != nil {
		return staffDTO{}, err
	}
	restaurants, err := q.ListRestaurantsByOrganization(ctx, orgID)
	if err != nil {
		return staffDTO{}, err
	}
	restNames := map[uuid.UUID]string{}
	for _, r := range restaurants {
		restNames[r.ID] = r.Name
	}
	memberships, err := q.ListMembershipsByOrganization(ctx, orgID)
	if err != nil {
		return staffDTO{}, err
	}
	for _, u := range users {
		if u.ID != userID {
			continue
		}
		dto := staffDTO{
			ID:          u.ID.String(),
			Name:        u.Name,
			Email:       u.Email,
			Active:      u.Active,
			IsOwner:     u.IsOwner,
			CreatedAt:   u.CreatedAt,
			Assignments: []staffAssignmentDTO{},
		}
		for _, m := range memberships {
			if m.UserID == u.ID {
				dto.Assignments = append(dto.Assignments, staffAssignmentDTO{
					RestaurantID:   m.RestaurantID.String(),
					RestaurantName: restNames[m.RestaurantID],
					Role:           m.Role,
				})
			}
		}
		return dto, nil
	}
	return staffDTO{}, errNotFound("staff member not found")
}
