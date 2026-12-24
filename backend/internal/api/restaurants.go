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

type restaurantDTO struct {
	ID                            string     `json:"id"`
	OrganizationID                string     `json:"organization_id"`
	Name                          string     `json:"name"`
	Address                       string     `json:"address"`
	Phone                         string     `json:"phone"`
	Email                         string     `json:"email"`
	Currency                      string     `json:"currency"`
	Timezone                      string     `json:"timezone"`
	TakeawayEnabled               bool       `json:"takeaway_enabled"`
	ReservationsEnabled           bool       `json:"reservations_enabled"`
	QrOrderingEnabled             bool       `json:"qr_ordering_enabled"`
	LogoURL                       string     `json:"logo_url"`
	PickupLeadMinutes             int        `json:"pickup_lead_minutes"`
	PickupSlotMinutes             int        `json:"pickup_slot_minutes"`
	PickupMaxOrdersPerSlot        int        `json:"pickup_max_orders_per_slot"`
	PickupMaxAheadDays            int        `json:"pickup_max_ahead_days"`
	CustomerOrdersRequireApproval bool       `json:"customer_orders_require_approval"`
	QrOrdersRequireApproval       bool       `json:"qr_orders_require_approval"`
	ReservationDurationMinutes    int        `json:"reservation_duration_minutes"`
	ReservationBufferMinutes      int        `json:"reservation_buffer_minutes"`
	ReservationSlotMinutes        int        `json:"reservation_slot_minutes"`
	ReservationMaxAheadDays       int        `json:"reservation_max_ahead_days"`
	ReservationMinPartySize       int        `json:"reservation_min_party_size"`
	ReservationMaxPartySize       int        `json:"reservation_max_party_size"`
	ReservationsRequireApproval   bool       `json:"reservations_require_approval"`
	EstimatedPrepMinutes          int        `json:"estimated_prep_minutes"`
	DescriptionPt                 string     `json:"description_pt"`
	DescriptionEn                 string     `json:"description_en"`
	AboutPt                       string     `json:"about_pt"`
	AboutEn                       string     `json:"about_en"`
	WebsiteURL                    string     `json:"website_url"`
	MapURL                        string     `json:"map_url"`
	HoursPending                  bool       `json:"hours_pending"`
	HoursNotePt                   string     `json:"hours_note_pt"`
	HoursNoteEn                   string     `json:"hours_note_en"`
	WebsitePublished              bool       `json:"website_published"`
	HasLogoImage                  bool       `json:"has_logo_image"`
	HasCoverImage                 bool       `json:"has_cover_image"`
	LogoImageURL                  string     `json:"logo_image_url"`
	CoverImageURL                 string     `json:"cover_image_url"`
	Archived                      bool       `json:"archived"`
	ArchivedAt                    *time.Time `json:"archived_at"`
	CreatedAt                     time.Time  `json:"created_at"`
	UpdatedAt                     time.Time  `json:"updated_at"`
}

type openingHourDTO struct {
	DayOfWeek int    `json:"day_of_week"`
	Service   string `json:"service"`
	OpensAt   string `json:"opens_at"`
	ClosesAt  string `json:"closes_at"`
	Closed    bool   `json:"closed"`
}

type closureDTO struct {
	ID          string    `json:"id"`
	ClosureDate string    `json:"closure_date"`
	Reason      string    `json:"reason"`
	CreatedAt   time.Time `json:"created_at"`
}

type openingPeriodDTO struct {
	ID        string `json:"id"`
	DayOfWeek int    `json:"day_of_week"`
	OpensAt   string `json:"opens_at"`
	ClosesAt  string `json:"closes_at"`
	SortOrder int    `json:"sort_order"`
	Service   string `json:"service"`
}

type dateOverrideDTO struct {
	ID        string `json:"id"`
	Date      string `json:"date"`
	Closed    bool   `json:"closed"`
	OpensAt   string `json:"opens_at"`
	ClosesAt  string `json:"closes_at"`
	Reason    string `json:"reason"`
	SortOrder int    `json:"sort_order"`
	Service   string `json:"service"`
}

type restaurantDetailDTO struct {
	restaurantDTO
	OpeningHours   []openingHourDTO   `json:"opening_hours"`
	Closures       []closureDTO       `json:"closures"`
	OpeningPeriods []openingPeriodDTO `json:"opening_periods"`
	DateOverrides  []dateOverrideDTO  `json:"date_overrides"`
}

func toRestaurantDTO(r sqlc.Restaurant, hasLogo, hasCover bool) restaurantDTO {
	return restaurantDTO{
		ID:                            r.ID.String(),
		OrganizationID:                r.OrganizationID.String(),
		Name:                          r.Name,
		Address:                       r.Address,
		Phone:                         r.Phone,
		Email:                         r.Email,
		Currency:                      r.Currency,
		Timezone:                      r.Timezone,
		TakeawayEnabled:               r.TakeawayEnabled,
		ReservationsEnabled:           r.ReservationsEnabled,
		QrOrderingEnabled:             r.QrOrderingEnabled,
		LogoURL:                       r.LogoUrl,
		PickupLeadMinutes:             int(r.PickupLeadMinutes),
		PickupSlotMinutes:             int(r.PickupSlotMinutes),
		PickupMaxOrdersPerSlot:        int(r.PickupMaxOrdersPerSlot),
		PickupMaxAheadDays:            int(r.PickupMaxAheadDays),
		CustomerOrdersRequireApproval: r.CustomerOrdersRequireApproval,
		QrOrdersRequireApproval:       r.QrOrdersRequireApproval,
		ReservationDurationMinutes:    int(r.ReservationDurationMinutes),
		ReservationBufferMinutes:      int(r.ReservationBufferMinutes),
		ReservationSlotMinutes:        int(r.ReservationSlotMinutes),
		ReservationMaxAheadDays:       int(r.ReservationMaxAheadDays),
		ReservationMinPartySize:       int(r.ReservationMinPartySize),
		ReservationMaxPartySize:       int(r.ReservationMaxPartySize),
		ReservationsRequireApproval:   r.ReservationsRequireApproval,
		EstimatedPrepMinutes:          int(r.EstimatedPrepMinutes),
		DescriptionPt:                 r.DescriptionPt,
		DescriptionEn:                 r.DescriptionEn,
		AboutPt:                       r.AboutPt,
		AboutEn:                       r.AboutEn,
		WebsiteURL:                    r.WebsiteUrl,
		MapURL:                        r.MapUrl,
		HoursPending:                  r.HoursPending,
		HoursNotePt:                   r.HoursNotePt,
		HoursNoteEn:                   r.HoursNoteEn,
		WebsitePublished:              r.WebsitePublished,
		HasLogoImage:                  hasLogo,
		HasCoverImage:                 hasCover,
		LogoImageURL:                  restaurantMediaURL(r.ID.String(), "logo", hasLogo, "full"),
		CoverImageURL:                 restaurantMediaURL(r.ID.String(), "cover", hasCover, "full"),
		Archived:                      r.ArchivedAt.Valid,
		ArchivedAt:                    optionalTime(r.ArchivedAt),
		CreatedAt:                     r.CreatedAt,
		UpdatedAt:                     r.UpdatedAt,
	}
}

func toOpeningHourDTO(h sqlc.RestaurantOpeningHour) openingHourDTO {
	return openingHourDTO{
		DayOfWeek: int(h.DayOfWeek),
		Service:   h.Service,
		OpensAt:   formatTimeHHMM(h.OpensAt),
		ClosesAt:  formatTimeHHMM(h.ClosesAt),
		Closed:    h.Closed,
	}
}

func toClosureDTO(c sqlc.RestaurantClosure) closureDTO {
	date := ""
	if c.ClosureDate.Valid {
		date = c.ClosureDate.Time.Format("2006-01-02")
	}
	return closureDTO{ID: c.ID.String(), ClosureDate: date, Reason: c.Reason, CreatedAt: c.CreatedAt}
}

func (s *server) restaurantDTOFor(ctx context.Context, q *sqlc.Queries, r sqlc.Restaurant) (restaurantDTO, error) {
	kinds, err := q.ListRestaurantMediaKinds(ctx, r.ID)
	if err != nil {
		return restaurantDTO{}, err
	}
	hasLogo, hasCover := false, false
	for _, k := range kinds {
		if k.Kind == "logo" {
			hasLogo = true
		}
		if k.Kind == "cover" {
			hasCover = true
		}
	}
	return toRestaurantDTO(r, hasLogo, hasCover), nil
}

func (s *server) restaurantDetail(ctx context.Context, q *sqlc.Queries, r sqlc.Restaurant) (restaurantDetailDTO, error) {
	dto, err := s.restaurantDTOFor(ctx, q, r)
	if err != nil {
		return restaurantDetailDTO{}, err
	}
	hours, err := q.ListOpeningHours(ctx, r.ID)
	if err != nil {
		return restaurantDetailDTO{}, err
	}
	closures, err := q.ListClosureDates(ctx, r.ID)
	if err != nil {
		return restaurantDetailDTO{}, err
	}
	periods, err := q.ListOpeningPeriods(ctx, r.ID)
	if err != nil {
		return restaurantDetailDTO{}, err
	}
	overrides, err := q.ListDateOverrides(ctx, r.ID)
	if err != nil {
		return restaurantDetailDTO{}, err
	}
	detail := restaurantDetailDTO{
		restaurantDTO:  dto,
		OpeningHours:   make([]openingHourDTO, 0, len(hours)),
		Closures:       make([]closureDTO, 0, len(closures)),
		OpeningPeriods: make([]openingPeriodDTO, 0, len(periods)),
		DateOverrides:  make([]dateOverrideDTO, 0, len(overrides)),
	}
	for _, h := range hours {
		detail.OpeningHours = append(detail.OpeningHours, toOpeningHourDTO(h))
	}
	for _, c := range closures {
		detail.Closures = append(detail.Closures, toClosureDTO(c))
	}
	for _, p := range periods {
		detail.OpeningPeriods = append(detail.OpeningPeriods, toOpeningPeriodDTO(p))
	}
	for _, o := range overrides {
		detail.DateOverrides = append(detail.DateOverrides, toDateOverrideDTO(o))
	}
	return detail, nil
}

type restaurantBody struct {
	Name                          string             `json:"name"`
	LogoURL                       string             `json:"logo_url,omitempty"`
	Address                       string             `json:"address"`
	Phone                         string             `json:"phone"`
	Email                         string             `json:"email"`
	Currency                      string             `json:"currency"`
	Timezone                      string             `json:"timezone"`
	TakeawayEnabled               bool               `json:"takeaway_enabled"`
	ReservationsEnabled           bool               `json:"reservations_enabled"`
	QrOrderingEnabled             bool               `json:"qr_ordering_enabled"`
	PickupLeadMinutes             *int               `json:"pickup_lead_minutes,omitempty"`
	PickupSlotMinutes             *int               `json:"pickup_slot_minutes,omitempty"`
	PickupMaxOrdersPerSlot        *int               `json:"pickup_max_orders_per_slot,omitempty"`
	PickupMaxAheadDays            *int               `json:"pickup_max_ahead_days,omitempty"`
	CustomerOrdersRequireApproval *bool              `json:"customer_orders_require_approval,omitempty"`
	QrOrdersRequireApproval       *bool              `json:"qr_orders_require_approval,omitempty"`
	ReservationDurationMinutes    *int               `json:"reservation_duration_minutes,omitempty"`
	ReservationBufferMinutes      *int               `json:"reservation_buffer_minutes,omitempty"`
	ReservationSlotMinutes        *int               `json:"reservation_slot_minutes,omitempty"`
	ReservationMaxAheadDays       *int               `json:"reservation_max_ahead_days,omitempty"`
	ReservationMinPartySize       *int               `json:"reservation_min_party_size,omitempty"`
	ReservationMaxPartySize       *int               `json:"reservation_max_party_size,omitempty"`
	ReservationsRequireApproval   *bool              `json:"reservations_require_approval,omitempty"`
	EstimatedPrepMinutes          *int               `json:"estimated_prep_minutes,omitempty"`
	OpeningHours                  []setupOpeningHour `json:"opening_hours,omitempty"`
	DescriptionPt                 string             `json:"description_pt,omitempty"`
	DescriptionEn                 string             `json:"description_en,omitempty"`
	AboutPt                       string             `json:"about_pt,omitempty"`
	AboutEn                       string             `json:"about_en,omitempty"`
	WebsiteURL                    string             `json:"website_url,omitempty"`
	MapURL                        string             `json:"map_url,omitempty"`
	HoursPending                  *bool              `json:"hours_pending,omitempty"`
	HoursNotePt                   string             `json:"hours_note_pt,omitempty"`
	HoursNoteEn                   string             `json:"hours_note_en,omitempty"`
	WebsitePublished              *bool              `json:"website_published,omitempty"`
}

type orderingSettings struct {
	PickupLeadMinutes             int
	PickupSlotMinutes             int
	PickupMaxOrdersPerSlot        int
	PickupMaxAheadDays            int
	CustomerOrdersRequireApproval bool
	QrOrdersRequireApproval       bool
}

func defaultOrderingSettings() orderingSettings {
	return orderingSettings{
		PickupLeadMinutes:             15,
		PickupSlotMinutes:             15,
		PickupMaxOrdersPerSlot:        5,
		PickupMaxAheadDays:            7,
		CustomerOrdersRequireApproval: true,
		QrOrdersRequireApproval:       false,
	}
}

func resolveOrderingSettings(body restaurantBody, base orderingSettings) (orderingSettings, error) {
	out := base
	if body.PickupLeadMinutes != nil {
		out.PickupLeadMinutes = *body.PickupLeadMinutes
	}
	if body.PickupSlotMinutes != nil {
		out.PickupSlotMinutes = *body.PickupSlotMinutes
	}
	if body.PickupMaxOrdersPerSlot != nil {
		out.PickupMaxOrdersPerSlot = *body.PickupMaxOrdersPerSlot
	}
	if body.PickupMaxAheadDays != nil {
		out.PickupMaxAheadDays = *body.PickupMaxAheadDays
	}
	if body.CustomerOrdersRequireApproval != nil {
		out.CustomerOrdersRequireApproval = *body.CustomerOrdersRequireApproval
	}
	if body.QrOrdersRequireApproval != nil {
		out.QrOrdersRequireApproval = *body.QrOrdersRequireApproval
	}
	if out.PickupLeadMinutes < 0 || out.PickupLeadMinutes > 240 {
		return orderingSettings{}, errors.New("pickup_lead_minutes must be between 0 and 240")
	}
	if out.PickupSlotMinutes < 5 || out.PickupSlotMinutes > 120 {
		return orderingSettings{}, errors.New("pickup_slot_minutes must be between 5 and 120")
	}
	if out.PickupMaxOrdersPerSlot < 1 || out.PickupMaxOrdersPerSlot > 100 {
		return orderingSettings{}, errors.New("pickup_max_orders_per_slot must be between 1 and 100")
	}
	if out.PickupMaxAheadDays < 1 || out.PickupMaxAheadDays > 60 {
		return orderingSettings{}, errors.New("pickup_max_ahead_days must be between 1 and 60")
	}
	return out, nil
}

type reservationSettings struct {
	DurationMinutes int
	BufferMinutes   int
	SlotMinutes     int
	MaxAheadDays    int
	MinPartySize    int
	MaxPartySize    int
	RequireApproval bool
}

func defaultReservationSettings() reservationSettings {
	return reservationSettings{
		DurationMinutes: 90,
		BufferMinutes:   15,
		SlotMinutes:     30,
		MaxAheadDays:    30,
		MinPartySize:    1,
		MaxPartySize:    20,
		RequireApproval: false,
	}
}

func reservationSettingsFor(rest sqlc.Restaurant) reservationSettings {
	return reservationSettings{
		DurationMinutes: int(rest.ReservationDurationMinutes),
		BufferMinutes:   int(rest.ReservationBufferMinutes),
		SlotMinutes:     int(rest.ReservationSlotMinutes),
		MaxAheadDays:    int(rest.ReservationMaxAheadDays),
		MinPartySize:    int(rest.ReservationMinPartySize),
		MaxPartySize:    int(rest.ReservationMaxPartySize),
		RequireApproval: rest.ReservationsRequireApproval,
	}
}

func resolveReservationSettings(body restaurantBody, base reservationSettings) (reservationSettings, error) {
	out := base
	if body.ReservationDurationMinutes != nil {
		out.DurationMinutes = *body.ReservationDurationMinutes
	}
	if body.ReservationBufferMinutes != nil {
		out.BufferMinutes = *body.ReservationBufferMinutes
	}
	if body.ReservationSlotMinutes != nil {
		out.SlotMinutes = *body.ReservationSlotMinutes
	}
	if body.ReservationMaxAheadDays != nil {
		out.MaxAheadDays = *body.ReservationMaxAheadDays
	}
	if body.ReservationMinPartySize != nil {
		out.MinPartySize = *body.ReservationMinPartySize
	}
	if body.ReservationMaxPartySize != nil {
		out.MaxPartySize = *body.ReservationMaxPartySize
	}
	if body.ReservationsRequireApproval != nil {
		out.RequireApproval = *body.ReservationsRequireApproval
	}
	if out.DurationMinutes < 15 || out.DurationMinutes > 600 {
		return reservationSettings{}, errors.New("reservation_duration_minutes must be between 15 and 600")
	}
	if out.BufferMinutes < 0 || out.BufferMinutes > 180 {
		return reservationSettings{}, errors.New("reservation_buffer_minutes must be between 0 and 180")
	}
	if out.SlotMinutes < 5 || out.SlotMinutes > 180 {
		return reservationSettings{}, errors.New("reservation_slot_minutes must be between 5 and 180")
	}
	if out.MaxAheadDays < 1 || out.MaxAheadDays > 365 {
		return reservationSettings{}, errors.New("reservation_max_ahead_days must be between 1 and 365")
	}
	if out.MinPartySize < 1 || out.MinPartySize > 100 {
		return reservationSettings{}, errors.New("reservation_min_party_size must be between 1 and 100")
	}
	if out.MaxPartySize < out.MinPartySize || out.MaxPartySize > 500 {
		return reservationSettings{}, errors.New("reservation_max_party_size must be at least the minimum party size and at most 500")
	}
	return out, nil
}

func normalizeRestaurantBody(body *restaurantBody) error {
	body.Name = trimmed(body.Name)
	body.LogoURL = trimmed(body.LogoURL)
	if body.LogoURL != "" && !strings.HasPrefix(body.LogoURL, "https://") && !strings.HasPrefix(body.LogoURL, "http://") && !strings.HasPrefix(body.LogoURL, "/") {
		return errors.New("logo_url must start with http://, https:// or /")
	}
	body.Address = trimmed(body.Address)
	body.DescriptionPt = trimmed(body.DescriptionPt)
	body.DescriptionEn = trimmed(body.DescriptionEn)
	body.AboutPt = trimmed(body.AboutPt)
	body.AboutEn = trimmed(body.AboutEn)
	body.WebsiteURL = trimmed(body.WebsiteURL)
	body.MapURL = trimmed(body.MapURL)
	body.HoursNotePt = trimmed(body.HoursNotePt)
	body.HoursNoteEn = trimmed(body.HoursNoteEn)
	for _, pair := range []struct {
		name  string
		value string
	}{{"website_url", body.WebsiteURL}, {"map_url", body.MapURL}} {
		if pair.value != "" && !strings.HasPrefix(pair.value, "https://") && !strings.HasPrefix(pair.value, "http://") {
			return errors.New(pair.name + " must start with http:// or https://")
		}
	}
	if len([]rune(body.DescriptionPt)) > 2000 || len([]rune(body.DescriptionEn)) > 2000 {
		return errors.New("restaurant descriptions must be 2000 characters or fewer")
	}
	if len([]rune(body.AboutPt)) > 6000 || len([]rune(body.AboutEn)) > 6000 {
		return errors.New("about sections must be 6000 characters or fewer")
	}
	if len([]rune(body.HoursNotePt)) > 500 || len([]rune(body.HoursNoteEn)) > 500 {
		return errors.New("hours notes must be 500 characters or fewer")
	}
	body.Phone = trimmed(body.Phone)
	body.Email = strings.ToLower(trimmed(body.Email))
	body.Currency = strings.ToUpper(trimmed(body.Currency))
	if body.Currency == "" {
		body.Currency = "EUR"
	}
	body.Timezone = trimmed(body.Timezone)
	if body.Timezone == "" {
		body.Timezone = "Europe/Lisbon"
	}
	if body.Name == "" {
		return errors.New("name is required")
	}
	if len(body.Currency) != 3 {
		return errors.New("currency must be a 3-letter code such as EUR")
	}
	if body.Email != "" && !strings.Contains(body.Email, "@") {
		return errors.New("email must be a valid email address")
	}
	return nil
}

func (s *server) registerRestaurants(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listRestaurants",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants",
		Summary:     "List restaurants the caller can access",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, _ *struct{}) (*struct{ Body []restaurantDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		rows, err := s.q.ListRestaurantsByOrganization(ctx, user.OrganizationID)
		if err != nil {
			return nil, errInternal(err)
		}
		allowed := map[uuid.UUID]bool{}
		if !user.IsOwner {
			memberships, err := s.q.ListMembershipsByUser(ctx, user.UserID)
			if err != nil {
				return nil, errInternal(err)
			}
			for _, m := range memberships {
				allowed[m.RestaurantID] = true
			}
		}
		out := make([]restaurantDTO, 0, len(rows))
		for _, r := range rows {
			if !user.IsOwner && (!allowed[r.ID] || r.ArchivedAt.Valid) {
				continue
			}
			dto, err := s.restaurantDTOFor(ctx, s.q, r)
			if err != nil {
				return nil, errInternal(err)
			}
			out = append(out, dto)
		}
		return &struct{ Body []restaurantDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createRestaurant",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants",
		Summary:       "Create a restaurant",
		Tags:          []string{"restaurants"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct{ Body restaurantBody }) (*struct{ Body restaurantDetailDTO }, error) {
		if _, err := s.requireOwner(ctx); err != nil {
			return nil, err
		}
		user := authFrom(ctx)
		body := input.Body
		if err := normalizeRestaurantBody(&body); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		hours, err := validateOpeningHours(body.OpeningHours)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		settings, err := resolveOrderingSettings(body, defaultOrderingSettings())
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		resSettings, err := resolveReservationSettings(body, defaultReservationSettings())
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		published := true
		if body.WebsitePublished != nil {
			published = *body.WebsitePublished
		}
		hoursPending := false
		if body.HoursPending != nil {
			hoursPending = *body.HoursPending
		}
		prep := 20
		if body.EstimatedPrepMinutes != nil {
			prep = *body.EstimatedPrepMinutes
		}
		if prep < 0 || prep > 240 {
			return nil, errUnprocessable("estimated_prep_minutes must be between 0 and 240")
		}
		var detail restaurantDetailDTO
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			rest, err := q.CreateRestaurant(ctx, sqlc.CreateRestaurantParams{
				OrganizationID:                user.OrganizationID,
				Name:                          body.Name,
				Address:                       body.Address,
				Phone:                         body.Phone,
				Email:                         body.Email,
				Currency:                      body.Currency,
				Timezone:                      body.Timezone,
				TakeawayEnabled:               body.TakeawayEnabled,
				ReservationsEnabled:           body.ReservationsEnabled,
				QrOrderingEnabled:             body.QrOrderingEnabled,
				LogoUrl:                       body.LogoURL,
				PickupLeadMinutes:             int32(settings.PickupLeadMinutes),
				PickupSlotMinutes:             int32(settings.PickupSlotMinutes),
				PickupMaxOrdersPerSlot:        int32(settings.PickupMaxOrdersPerSlot),
				PickupMaxAheadDays:            int32(settings.PickupMaxAheadDays),
				CustomerOrdersRequireApproval: settings.CustomerOrdersRequireApproval,
				QrOrdersRequireApproval:       settings.QrOrdersRequireApproval,
				ReservationDurationMinutes:    int32(resSettings.DurationMinutes),
				ReservationBufferMinutes:      int32(resSettings.BufferMinutes),
				ReservationSlotMinutes:        int32(resSettings.SlotMinutes),
				ReservationMaxAheadDays:       int32(resSettings.MaxAheadDays),
				ReservationMinPartySize:       int32(resSettings.MinPartySize),
				ReservationMaxPartySize:       int32(resSettings.MaxPartySize),
				ReservationsRequireApproval:   resSettings.RequireApproval,
				EstimatedPrepMinutes:          int32(prep),
			})
			if err != nil {
				return err
			}
			rest, err = q.UpdateRestaurantContent(ctx, sqlc.UpdateRestaurantContentParams{
				ID: rest.ID, DescriptionPt: body.DescriptionPt, DescriptionEn: body.DescriptionEn,
				AboutPt: body.AboutPt, AboutEn: body.AboutEn, WebsiteUrl: body.WebsiteURL,
				MapUrl: body.MapURL, HoursPending: hoursPending, HoursNotePt: body.HoursNotePt,
				HoursNoteEn: body.HoursNoteEn, WebsitePublished: published,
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
			detail, err = s.restaurantDetail(ctx, q, rest)
			return err
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body restaurantDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getRestaurant",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}",
		Summary:     "Get a restaurant with opening hours and closure dates",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body restaurantDetailDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.authorizeRestaurant(ctx, user, id)
		if err != nil {
			return nil, err
		}
		detail, err := s.restaurantDetail(ctx, s.q, *rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body restaurantDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updateRestaurant",
		Method:      http.MethodPut,
		Path:        "/api/v1/restaurants/{restaurantId}",
		Summary:     "Edit restaurant details and feature switches",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         restaurantBody
	}) (*struct{ Body restaurantDetailDTO }, error) {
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
		body := input.Body
		if err := normalizeRestaurantBody(&body); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		base := orderingSettings{
			PickupLeadMinutes: int(rest.PickupLeadMinutes), PickupSlotMinutes: int(rest.PickupSlotMinutes),
			PickupMaxOrdersPerSlot: int(rest.PickupMaxOrdersPerSlot), PickupMaxAheadDays: int(rest.PickupMaxAheadDays),
			CustomerOrdersRequireApproval: rest.CustomerOrdersRequireApproval, QrOrdersRequireApproval: rest.QrOrdersRequireApproval,
		}
		settings, err := resolveOrderingSettings(body, base)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		resSettings, err := resolveReservationSettings(body, reservationSettingsFor(*rest))
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		prep := int(rest.EstimatedPrepMinutes)
		if body.EstimatedPrepMinutes != nil {
			prep = *body.EstimatedPrepMinutes
		}
		if prep < 0 || prep > 240 {
			return nil, errUnprocessable("estimated_prep_minutes must be between 0 and 240")
		}
		updated, err := s.q.UpdateRestaurant(ctx, sqlc.UpdateRestaurantParams{
			ID:                            id,
			Name:                          body.Name,
			Address:                       body.Address,
			Phone:                         body.Phone,
			Email:                         body.Email,
			Currency:                      body.Currency,
			Timezone:                      body.Timezone,
			TakeawayEnabled:               body.TakeawayEnabled,
			ReservationsEnabled:           body.ReservationsEnabled,
			QrOrderingEnabled:             body.QrOrderingEnabled,
			LogoUrl:                       body.LogoURL,
			PickupLeadMinutes:             int32(settings.PickupLeadMinutes),
			PickupSlotMinutes:             int32(settings.PickupSlotMinutes),
			PickupMaxOrdersPerSlot:        int32(settings.PickupMaxOrdersPerSlot),
			PickupMaxAheadDays:            int32(settings.PickupMaxAheadDays),
			CustomerOrdersRequireApproval: settings.CustomerOrdersRequireApproval,
			QrOrdersRequireApproval:       settings.QrOrdersRequireApproval,
			ReservationDurationMinutes:    int32(resSettings.DurationMinutes),
			ReservationBufferMinutes:      int32(resSettings.BufferMinutes),
			ReservationSlotMinutes:        int32(resSettings.SlotMinutes),
			ReservationMaxAheadDays:       int32(resSettings.MaxAheadDays),
			ReservationMinPartySize:       int32(resSettings.MinPartySize),
			ReservationMaxPartySize:       int32(resSettings.MaxPartySize),
			ReservationsRequireApproval:   resSettings.RequireApproval,
			EstimatedPrepMinutes:          int32(prep),
		})
		if err != nil {
			return nil, mapDBError(err, "restaurant not found")
		}
		published := rest.WebsitePublished
		if body.WebsitePublished != nil {
			published = *body.WebsitePublished
		}
		hoursPending := rest.HoursPending
		if body.HoursPending != nil {
			hoursPending = *body.HoursPending
		}
		updated, err = s.q.UpdateRestaurantContent(ctx, sqlc.UpdateRestaurantContentParams{
			ID: id, DescriptionPt: body.DescriptionPt, DescriptionEn: body.DescriptionEn,
			AboutPt: body.AboutPt, AboutEn: body.AboutEn, WebsiteUrl: body.WebsiteURL,
			MapUrl: body.MapURL, HoursPending: hoursPending, HoursNotePt: body.HoursNotePt,
			HoursNoteEn: body.HoursNoteEn, WebsitePublished: published,
		})
		if err != nil {
			return nil, mapDBError(err, "restaurant not found")
		}
		detail, err := s.restaurantDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body restaurantDetailDTO }{Body: detail}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "archiveRestaurant",
		Method:      http.MethodPost,
		Path:        "/api/v1/restaurants/{restaurantId}/archive",
		Summary:     "Archive a restaurant",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body restaurantDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, id, adminRole...); err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, id)
		if err != nil {
			return nil, mapDBError(err, "restaurant not found")
		}
		if !rest.ArchivedAt.Valid {
			rest, err = s.q.ArchiveRestaurant(ctx, id)
			if err != nil {
				return nil, mapDBError(err, "restaurant not found")
			}
		}
		dto, err := s.restaurantDTOFor(ctx, s.q, rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body restaurantDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "restoreRestaurant",
		Method:      http.MethodPost,
		Path:        "/api/v1/restaurants/{restaurantId}/restore",
		Summary:     "Restore an archived restaurant",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body restaurantDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, id, adminRole...); err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, id)
		if err != nil {
			return nil, mapDBError(err, "restaurant not found")
		}
		if rest.ArchivedAt.Valid {
			rest, err = s.q.RestoreRestaurant(ctx, id)
			if err != nil {
				return nil, mapDBError(err, "restaurant not found")
			}
		}
		dto, err := s.restaurantDTOFor(ctx, s.q, rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body restaurantDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setOpeningHours",
		Method:      http.MethodPut,
		Path:        "/api/v1/restaurants/{restaurantId}/hours",
		Summary:     "Replace the lunch and dinner opening hours of a restaurant",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Hours []setupOpeningHour `json:"hours"`
		}
	}) (*struct{ Body []openingHourDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, id, adminRole...); err != nil {
			return nil, err
		}
		hours, err := validateOpeningHours(input.Body.Hours)
		if err != nil {
			return nil, errUnprocessable(err.Error())
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := q.DeleteOpeningHours(ctx, id); err != nil {
				return err
			}
			for _, hr := range hours {
				hr.RestaurantID = id
				if err := q.InsertOpeningHour(ctx, hr); err != nil {
					return err
				}
			}
			return replacePeriodsFromLegacyRows(ctx, q, id, hours)
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		rows, err := s.q.ListOpeningHours(ctx, id)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]openingHourDTO, 0, len(rows))
		for _, hr := range rows {
			out = append(out, toOpeningHourDTO(hr))
		}
		return &struct{ Body []openingHourDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "setClosureDate",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/closures",
		Summary:       "Add or update a restaurant closure date",
		Tags:          []string{"restaurants"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			ClosureDate string `json:"closure_date"`
			Reason      string `json:"reason"`
		}
	}) (*struct{ Body closureDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, id, adminRole...); err != nil {
			return nil, err
		}
		date, err := time.Parse("2006-01-02", strings.TrimSpace(input.Body.ClosureDate))
		if err != nil {
			return nil, errUnprocessable("closure_date must use YYYY-MM-DD")
		}
		reason := trimmed(input.Body.Reason)
		if len([]rune(reason)) > 200 {
			return nil, errUnprocessable("reason must be 200 characters or fewer")
		}
		var row sqlc.RestaurantClosure
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			var err error
			row, err = q.UpsertClosureDate(ctx, sqlc.UpsertClosureDateParams{
				RestaurantID: id,
				ClosureDate:  pgtype.Date{Time: date, Valid: true},
				Reason:       reason,
			})
			if err != nil {
				return err
			}
			if err := q.DeleteDateOverridesForDate(ctx, sqlc.DeleteDateOverridesForDateParams{
				RestaurantID: id, OverrideDate: pgtype.Date{Time: date, Valid: true},
			}); err != nil {
				return err
			}
			_, err = q.InsertDateOverride(ctx, sqlc.InsertDateOverrideParams{
				RestaurantID: id, OverrideDate: pgtype.Date{Time: date, Valid: true},
				Closed: true, Reason: reason, SortOrder: 0, Service: "all",
			})
			return err
		})
		if txErr != nil {
			return nil, mapDBError(txErr, "")
		}
		return &struct{ Body closureDTO }{Body: toClosureDTO(row)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "deleteClosureDate",
		Method:      http.MethodDelete,
		Path:        "/api/v1/restaurants/{restaurantId}/closures/{closureId}",
		Summary:     "Remove a restaurant closure date",
		Tags:        []string{"restaurants"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		ClosureID    string `path:"closureId"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		closureID, err := parseUUID(input.ClosureID, "closureId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, id, adminRole...); err != nil {
			return nil, err
		}
		closure, err := s.q.GetClosureDate(ctx, sqlc.GetClosureDateParams{ID: closureID, RestaurantID: id})
		if err != nil {
			return nil, mapDBError(err, "closure not found")
		}
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if err := q.DeleteClosureDate(ctx, sqlc.DeleteClosureDateParams{ID: closureID, RestaurantID: id}); err != nil {
				return err
			}
			if closure.ClosureDate.Valid {
				return q.DeleteDateOverridesForDate(ctx, sqlc.DeleteDateOverridesForDateParams{
					RestaurantID: id, OverrideDate: closure.ClosureDate,
				})
			}
			return nil
		})
		if txErr != nil {
			return nil, errInternal(txErr)
		}
		return &struct{}{}, nil
	})
}

// --- Dashboard --------------------------------------------------------------

type dashboardSalesDTO struct {
	TotalCents    int64 `json:"total_cents"`
	VatCents      int64 `json:"vat_cents"`
	PaymentsCents int64 `json:"payments_cents"`
	RefundsCents  int64 `json:"refunds_cents"`
	PaidBills     int64 `json:"paid_bills"`
}

type dashboardDTO struct {
	RestaurantID            *string           `json:"restaurant_id"`
	RestaurantCount         int64             `json:"restaurant_count"`
	ActiveStaffCount        int64             `json:"active_staff_count"`
	Sales                   dashboardSalesDTO `json:"sales"`
	ActiveOrders            int64             `json:"active_orders"`
	UpcomingReservations    int64             `json:"upcoming_reservations"`
	TotalTables             int64             `json:"total_tables"`
	OccupiedTables          int64             `json:"occupied_tables"`
	KitchenActiveTickets    int64             `json:"kitchen_active_tickets"`
	KitchenDelayedTickets   int64             `json:"kitchen_delayed_tickets"`
	KitchenOldestMinutes    int64             `json:"kitchen_oldest_minutes"`
	OpenCashShifts          int64             `json:"open_cash_shifts"`
	OpenShiftFloatCents     int64             `json:"open_shift_float_cents"`
	OpenShiftCashSalesCents int64             `json:"open_shift_cash_sales_cents"`
	PendingCustomerOrders   int64             `json:"pending_customer_orders"`
	ReadyTakeawayOrders     int64             `json:"ready_takeaway_orders"`
	GeneratedAt             time.Time         `json:"generated_at"`
}

func (s *server) registerDashboard(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "getDashboard",
		Method:      http.MethodGet,
		Path:        "/api/v1/dashboard",
		Summary:     "Dashboard counts and sales summary from live database data",
		Tags:        []string{"dashboard"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `query:"restaurantId"`
	}) (*struct{ Body dashboardDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		var restFilter pgtype.UUID
		var restIDPtr *string
		if strings.TrimSpace(input.RestaurantID) != "" {
			id, err := parseUUID(input.RestaurantID, "restaurantId")
			if err != nil {
				return nil, err
			}
			if _, err := s.authorizeRestaurant(ctx, user, id); err != nil {
				return nil, err
			}
			restFilter = pgtype.UUID{Bytes: id, Valid: true}
			sid := id.String()
			restIDPtr = &sid
		}
		count, err := s.q.CountRestaurantsByOrganization(ctx, user.OrganizationID)
		if err != nil {
			return nil, errInternal(err)
		}
		staff, err := s.q.CountActiveStaff(ctx, sqlc.CountActiveStaffParams{OrganizationID: user.OrganizationID, RestaurantID: restFilter})
		if err != nil {
			return nil, errInternal(err)
		}
		sales, err := s.q.DashboardSales(ctx, sqlc.DashboardSalesParams{OrganizationID: user.OrganizationID, RestaurantID: restFilter})
		if err != nil {
			return nil, errInternal(err)
		}
		orders, err := s.q.CountActiveOrders(ctx, sqlc.CountActiveOrdersParams{OrganizationID: user.OrganizationID, RestaurantID: restFilter})
		if err != nil {
			return nil, errInternal(err)
		}
		reservations, err := s.q.CountUpcomingReservations(ctx, restFilter)
		if err != nil {
			return nil, errInternal(err)
		}
		ops, err := s.q.DashboardOperations(ctx, sqlc.DashboardOperationsParams{OrganizationID: user.OrganizationID, RestaurantID: restFilter})
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body dashboardDTO }{Body: dashboardDTO{
			RestaurantID:     restIDPtr,
			RestaurantCount:  count,
			ActiveStaffCount: staff,
			Sales: dashboardSalesDTO{
				TotalCents:    sales.TotalCents,
				VatCents:      sales.VatCents,
				PaymentsCents: sales.PaymentsCents,
				RefundsCents:  sales.RefundsCents,
				PaidBills:     sales.PaidBills,
			},
			ActiveOrders:            orders,
			UpcomingReservations:    reservations,
			TotalTables:             ops.TotalTables,
			OccupiedTables:          ops.OccupiedTables,
			KitchenActiveTickets:    ops.KitchenActiveTickets,
			KitchenDelayedTickets:   ops.KitchenDelayedTickets,
			KitchenOldestMinutes:    ops.KitchenOldestMinutes,
			OpenCashShifts:          ops.OpenCashShifts,
			OpenShiftFloatCents:     ops.OpenShiftFloatCents,
			OpenShiftCashSalesCents: ops.OpenShiftCashSalesCents,
			PendingCustomerOrders:   ops.PendingCustomerOrders,
			ReadyTakeawayOrders:     ops.ReadyTakeawayOrders,
			GeneratedAt:             time.Now().UTC(),
		}}, nil
	})
}
