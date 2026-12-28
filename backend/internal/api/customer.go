package api

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"net/http"
	"sort"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
	"pos-platform/backend/internal/money"
)

// --- Public (customer-facing) DTOs -----------------------------------------

type publicRestaurantDTO struct {
	ID                            string             `json:"id"`
	Name                          string             `json:"name"`
	LogoURL                       string             `json:"logo_url"`
	Address                       string             `json:"address"`
	Phone                         string             `json:"phone"`
	Email                         string             `json:"email"`
	Currency                      string             `json:"currency"`
	Timezone                      string             `json:"timezone"`
	TakeawayEnabled               bool               `json:"takeaway_enabled"`
	ReservationsEnabled           bool               `json:"reservations_enabled"`
	QrOrderingEnabled             bool               `json:"qr_ordering_enabled"`
	OpenNow                       bool               `json:"open_now"`
	TakeawayOpen                  bool               `json:"takeaway_open"`
	TakeawayOpenStatus            string             `json:"takeaway_open_status"`
	EstimatedPrepMinutes          int                `json:"estimated_prep_minutes"`
	OpeningHours                  []openingHourDTO   `json:"opening_hours"`
	Closures                      []closureDTO       `json:"closures"`
	PickupLeadMinutes             int                `json:"pickup_lead_minutes"`
	PickupSlotMinutes             int                `json:"pickup_slot_minutes"`
	PickupMaxOrdersPerSlot        int                `json:"pickup_max_orders_per_slot"`
	PickupMaxAheadDays            int                `json:"pickup_max_ahead_days"`
	CustomerOrdersRequireApproval bool               `json:"customer_orders_require_approval"`
	QrOrdersRequireApproval       bool               `json:"qr_orders_require_approval"`
	ReservationDurationMinutes    int                `json:"reservation_duration_minutes"`
	ReservationBufferMinutes      int                `json:"reservation_buffer_minutes"`
	ReservationSlotMinutes        int                `json:"reservation_slot_minutes"`
	ReservationMaxAheadDays       int                `json:"reservation_max_ahead_days"`
	ReservationMinPartySize       int                `json:"reservation_min_party_size"`
	ReservationMaxPartySize       int                `json:"reservation_max_party_size"`
	ReservationsRequireApproval   bool               `json:"reservations_require_approval"`
	DescriptionPt                 string             `json:"description_pt"`
	DescriptionEn                 string             `json:"description_en"`
	AboutPt                       string             `json:"about_pt"`
	AboutEn                       string             `json:"about_en"`
	WebsiteURL                    string             `json:"website_url"`
	MapURL                        string             `json:"map_url"`
	HoursPending                  bool               `json:"hours_pending"`
	HoursNotePt                   string             `json:"hours_note_pt"`
	HoursNoteEn                   string             `json:"hours_note_en"`
	OpenStatus                    string             `json:"open_status"`
	DineInPaused                  bool               `json:"dine_in_paused"`
	TakeawayPaused                bool               `json:"takeaway_paused"`
	ReservationPaused             bool               `json:"reservation_paused"`
	ServicePauses                 []servicePauseDTO  `json:"service_pauses"`
	OpeningPeriods                []openingPeriodDTO `json:"opening_periods"`
	DateOverrides                 []dateOverrideDTO  `json:"date_overrides"`
	HasLogoImage                  bool               `json:"has_logo_image"`
	HasCoverImage                 bool               `json:"has_cover_image"`
	LogoImageURL                  string             `json:"logo_image_url"`
	CoverImageURL                 string             `json:"cover_image_url"`
}

type publicModifierOptionDTO struct {
	ID                   string `json:"id"`
	GroupID              string `json:"group_id"`
	NamePt               string `json:"name_pt"`
	NameEn               string `json:"name_en"`
	PriceAdjustmentCents int64  `json:"price_adjustment_cents"`
	SortOrder            int    `json:"sort_order"`
}

type publicModifierGroupDTO struct {
	ID            string                    `json:"id"`
	NamePt        string                    `json:"name_pt"`
	NameEn        string                    `json:"name_en"`
	Required      bool                      `json:"required"`
	MinSelections int                       `json:"min_selections"`
	MaxSelections int                       `json:"max_selections"`
	SortOrder     int                       `json:"sort_order"`
	Options       []publicModifierOptionDTO `json:"options"`
}

type publicProductDTO struct {
	ID             string                   `json:"id"`
	CategoryID     *string                  `json:"category_id"`
	NamePt         string                   `json:"name_pt"`
	NameEn         string                   `json:"name_en"`
	DescriptionPt  string                   `json:"description_pt"`
	DescriptionEn  string                   `json:"description_en"`
	PriceCents     int64                    `json:"price_cents"`
	VatRateBps     int32                    `json:"vat_rate_bps"`
	Allergens      []string                 `json:"allergens"`
	Dietary        []string                 `json:"dietary"`
	Station        string                   `json:"station"`
	InStock        bool                     `json:"in_stock"`
	Available      bool                     `json:"available"`
	SortOrder      int                      `json:"sort_order"`
	HasPhoto       bool                     `json:"has_photo"`
	PhotoUpdatedAt *time.Time               `json:"photo_updated_at"`
	DailySpecial   bool                     `json:"daily_special"`
	ModifierGroups []publicModifierGroupDTO `json:"modifier_groups"`
}

type publicMenuDTO struct {
	RestaurantID   string             `json:"restaurant_id"`
	Type           string             `json:"type"`
	Name           string             `json:"name"`
	Active         bool               `json:"active"`
	MenuAvailable  bool               `json:"menu_available"`
	AvailableFrom  *string            `json:"available_from"`
	AvailableUntil *string            `json:"available_until"`
	AvailableDays  []int              `json:"available_days"`
	Categories     []categoryDTO      `json:"categories"`
	Products       []publicProductDTO `json:"products"`
	GeneratedAt    time.Time          `json:"generated_at"`
}

type pickupSlotDTO struct {
	PickupAt  time.Time `json:"pickup_at"`
	Label     string    `json:"label"`
	Available bool      `json:"available"`
	Remaining int       `json:"remaining"`
}

type pickupSlotsDTO struct {
	Date     string          `json:"date"`
	Timezone string          `json:"timezone"`
	Slots    []pickupSlotDTO `json:"slots"`
}

type publicOrderItemDTO struct {
	ID             string             `json:"id"`
	ProductID      *string            `json:"product_id"`
	NamePt         string             `json:"name_pt"`
	NameEn         string             `json:"name_en"`
	Quantity       int                `json:"quantity"`
	UnitPriceCents int64              `json:"unit_price_cents"`
	LineTotalCents int64              `json:"line_total_cents"`
	Notes          string             `json:"notes"`
	Course         string             `json:"course"`
	Allergens      []string           `json:"allergens"`
	Modifiers      []orderModifierDTO `json:"modifiers"`
}

type publicOrderDTO struct {
	Reference          string               `json:"reference"`
	OrderID            string               `json:"order_id,omitempty"`
	RestaurantID       string               `json:"restaurant_id"`
	RestaurantName     string               `json:"restaurant_name"`
	RestaurantTimezone string               `json:"restaurant_timezone"`
	Channel            string               `json:"channel"`
	Type               string               `json:"type"`
	Status             string               `json:"status"`
	CustomerName       string               `json:"customer_name"`
	SessionID          *string              `json:"session_id"`
	TableLabel         string               `json:"table_label"`
	RoundNumber        int                  `json:"round_number"`
	PickupNumber       *int32               `json:"pickup_number"`
	PickupAt           *time.Time           `json:"pickup_at"`
	EstimatedPickupAt  *time.Time           `json:"estimated_pickup_at"`
	NoShow             bool                 `json:"no_show"`
	Notes              string               `json:"notes"`
	RejectionReason    string               `json:"rejection_reason"`
	Currency           string               `json:"currency"`
	SubtotalCents      int64                `json:"subtotal_cents"`
	TotalCents         int64                `json:"total_cents"`
	Items              []publicOrderItemDTO `json:"items"`
	CreatedAt          time.Time            `json:"created_at"`
	AcceptedAt         *time.Time           `json:"accepted_at"`
	CollectedAt        *time.Time           `json:"collected_at"`
}

type customerOrderDTO struct {
	ID                string         `json:"id"`
	RestaurantID      string         `json:"restaurant_id"`
	Reference         string         `json:"reference"`
	Channel           string         `json:"channel"`
	Status            string         `json:"status"`
	CustomerName      string         `json:"customer_name"`
	CustomerPhone     string         `json:"customer_phone"`
	CustomerEmail     string         `json:"customer_email"`
	CustomerNif       string         `json:"customer_nif"`
	SessionID         *string        `json:"session_id"`
	TableLabel        string         `json:"table_label"`
	RoundNumber       int            `json:"round_number"`
	PickupNumber      *int32         `json:"pickup_number"`
	PickupAt          *time.Time     `json:"pickup_at"`
	EstimatedPickupAt *time.Time     `json:"estimated_pickup_at"`
	NoShow            bool           `json:"no_show"`
	Notes             string         `json:"notes"`
	RejectionReason   string         `json:"rejection_reason"`
	TotalCents        int64          `json:"total_cents"`
	BillID            *string        `json:"bill_id"`
	BillTotalCents    int64          `json:"bill_total_cents"`
	BillPaidCents     int64          `json:"bill_paid_cents"`
	Items             []orderItemDTO `json:"items"`
	CreatedAt         time.Time      `json:"created_at"`
	UpdatedAt         time.Time      `json:"updated_at"`
	AcceptedAt        *time.Time     `json:"accepted_at"`
	CollectedAt       *time.Time     `json:"collected_at"`
}

type publicTakeawayBody struct {
	SubmissionID string           `json:"submission_id"`
	CustomerName string           `json:"customer_name"`
	Phone        string           `json:"customer_phone"`
	Email        string           `json:"customer_email,omitempty"`
	Nif          string           `json:"customer_nif,omitempty"`
	PickupAt     string           `json:"pickup_at"`
	Notes        string           `json:"notes"`
	Items        []orderItemInput `json:"items"`
}

// --- Opening-hours / pickup helpers ----------------------------------------

type timeInterval struct {
	start time.Time
	end   time.Time
}

func restaurantLocation(rest sqlc.Restaurant) *time.Location {
	loc, err := time.LoadLocation(rest.Timezone)
	if err != nil {
		return time.UTC
	}
	return loc
}

func minutesOfDay(t pgtype.Time) int {
	if !t.Valid {
		return 0
	}
	return int(t.Microseconds / 60_000_000)
}

func pickupSlotRange(t time.Time, loc *time.Location, slotMinutes int) (time.Time, time.Time) {
	local := t.In(loc)
	dayStart := time.Date(local.Year(), local.Month(), local.Day(), 0, 0, 0, 0, loc)
	minute := local.Hour()*60 + local.Minute()
	slotStartMin := (minute / slotMinutes) * slotMinutes
	start := dayStart.Add(time.Duration(slotStartMin) * time.Minute)
	return start, start.Add(time.Duration(slotMinutes) * time.Minute)
}

func newReference(prefix string) (string, error) {
	buf := make([]byte, 6)
	if _, err := rand.Read(buf); err != nil {
		return "", err
	}
	return prefix + strings.ToUpper(hex.EncodeToString(buf)), nil
}

func newPublicReference() (string, error) { return newReference("TK-") }

// --- Public restaurant queries ---------------------------------------------

func openStatusFor(rest sqlc.Restaurant, openNow bool) string {
	if rest.HoursPending {
		return "unknown"
	}
	if openNow {
		return "open"
	}
	return "closed"
}

type publicRestaurantData struct {
	mediaKinds []sqlc.ListRestaurantMediaKindsForRestaurantsRow
	hours      []sqlc.RestaurantOpeningHour
	closures   []sqlc.RestaurantClosure
	periods    []sqlc.RestaurantOpeningPeriod
	overrides  []sqlc.RestaurantDateOverride
	pauses     []sqlc.RestaurantServicePause
}

func loadPublicRestaurantData(ctx context.Context, q *sqlc.Queries, ids []uuid.UUID) (map[uuid.UUID]*publicRestaurantData, error) {
	out := make(map[uuid.UUID]*publicRestaurantData, len(ids))
	unique := make([]uuid.UUID, 0, len(ids))
	for _, id := range ids {
		if _, ok := out[id]; ok {
			continue
		}
		out[id] = &publicRestaurantData{}
		unique = append(unique, id)
	}
	if len(unique) == 0 {
		return out, nil
	}
	kinds, err := q.ListRestaurantMediaKindsForRestaurants(ctx, unique)
	if err != nil {
		return nil, err
	}
	for _, row := range kinds {
		if data := out[row.RestaurantID]; data != nil {
			data.mediaKinds = append(data.mediaKinds, row)
		}
	}
	hours, err := q.ListOpeningHoursForRestaurants(ctx, unique)
	if err != nil {
		return nil, err
	}
	for _, row := range hours {
		if data := out[row.RestaurantID]; data != nil {
			data.hours = append(data.hours, row)
		}
	}
	closures, err := q.ListClosureDatesForRestaurants(ctx, unique)
	if err != nil {
		return nil, err
	}
	for _, row := range closures {
		if data := out[row.RestaurantID]; data != nil {
			data.closures = append(data.closures, row)
		}
	}
	periods, err := q.ListOpeningPeriodsForRestaurants(ctx, unique)
	if err != nil {
		return nil, err
	}
	for _, row := range periods {
		if data := out[row.RestaurantID]; data != nil {
			data.periods = append(data.periods, row)
		}
	}
	overrides, err := q.ListDateOverridesForRestaurants(ctx, unique)
	if err != nil {
		return nil, err
	}
	for _, row := range overrides {
		if data := out[row.RestaurantID]; data != nil {
			data.overrides = append(data.overrides, row)
		}
	}
	pauses, err := q.ListServicePausesForRestaurants(ctx, unique)
	if err != nil {
		return nil, err
	}
	for _, row := range pauses {
		if data := out[row.RestaurantID]; data != nil {
			data.pauses = append(data.pauses, row)
		}
	}
	return out, nil
}

func (s *server) publicRestaurantDetailFromData(rest sqlc.Restaurant, data *publicRestaurantData) publicRestaurantDTO {
	if data == nil {
		data = &publicRestaurantData{}
	}
	hasLogo, hasCover := false, false
	for _, k := range data.mediaKinds {
		if k.Kind == "logo" {
			hasLogo = true
		}
		if k.Kind == "cover" {
			hasCover = true
		}
	}
	detail := restaurantDetailDTO{
		restaurantDTO:  toRestaurantDTO(rest, hasLogo, hasCover),
		OpeningHours:   make([]openingHourDTO, 0, len(data.hours)),
		Closures:       make([]closureDTO, 0, len(data.closures)),
		OpeningPeriods: make([]openingPeriodDTO, 0, len(data.periods)),
		DateOverrides:  make([]dateOverrideDTO, 0, len(data.overrides)),
	}
	for _, h := range data.hours {
		detail.OpeningHours = append(detail.OpeningHours, toOpeningHourDTO(h))
	}
	for _, c := range data.closures {
		detail.Closures = append(detail.Closures, toClosureDTO(c))
	}
	for _, p := range data.periods {
		detail.OpeningPeriods = append(detail.OpeningPeriods, toOpeningPeriodDTO(p))
	}
	for _, o := range data.overrides {
		detail.DateOverrides = append(detail.DateOverrides, toDateOverrideDTO(o))
	}

	loc := restaurantLocation(rest)
	now := time.Now()
	pauses := data.pauses
	_, dineInPaused := activePauseAt(pauses, "dine_in", now)
	_, takeawayPaused := activePauseAt(pauses, "takeaway", now)
	_, reservationPaused := activePauseAt(pauses, "reservation", now)
	schedule := buildOpeningSchedule(rest.ID, "dine_in", data.periods, data.hours, data.overrides, data.closures)
	openNow := schedule.openAt(loc, now)
	openStatus := openStatusFor(rest, openNow)
	if dineInPaused {
		openNow = false
		openStatus = "paused"
	}
	takeawaySchedule := buildOpeningSchedule(rest.ID, "takeaway", data.periods, data.hours, data.overrides, data.closures)
	takeawayOpen := takeawaySchedule.openAt(loc, now)
	takeawayOpenStatus := openStatusFor(rest, takeawayOpen)
	if !rest.TakeawayEnabled {
		takeawayOpen = false
		takeawayOpenStatus = "disabled"
	} else if takeawayPaused {
		takeawayOpen = false
		takeawayOpenStatus = "paused"
	}
	activePauses := make([]servicePauseDTO, 0, len(pauses))
	for _, p := range pauses {
		if pauseCovers(p, "all", now) || pauseCovers(p, "dine_in", now) || pauseCovers(p, "takeaway", now) || pauseCovers(p, "reservation", now) {
			activePauses = append(activePauses, toServicePauseDTO(p, now))
		}
	}
	periods := detail.OpeningPeriods
	if len(periods) == 0 && len(schedule.periods) > 0 {
		periods = make([]openingPeriodDTO, 0, len(schedule.periods))
		for _, p := range schedule.periods {
			periods = append(periods, toOpeningPeriodDTO(p))
		}
	}
	return publicRestaurantDTO{
		ID:                            rest.ID.String(),
		Name:                          rest.Name,
		LogoURL:                       rest.LogoUrl,
		Address:                       rest.Address,
		Phone:                         rest.Phone,
		Email:                         rest.Email,
		Currency:                      rest.Currency,
		Timezone:                      rest.Timezone,
		TakeawayEnabled:               rest.TakeawayEnabled,
		ReservationsEnabled:           rest.ReservationsEnabled,
		QrOrderingEnabled:             rest.QrOrderingEnabled,
		OpenNow:                       openNow,
		OpenStatus:                    openStatus,
		DineInPaused:                  dineInPaused,
		TakeawayPaused:                takeawayPaused,
		ReservationPaused:             reservationPaused,
		ServicePauses:                 activePauses,
		TakeawayOpen:                  takeawayOpen,
		TakeawayOpenStatus:            takeawayOpenStatus,
		EstimatedPrepMinutes:          int(rest.EstimatedPrepMinutes),
		OpeningHours:                  detail.OpeningHours,
		Closures:                      detail.Closures,
		OpeningPeriods:                periods,
		DateOverrides:                 detail.DateOverrides,
		PickupLeadMinutes:             int(rest.PickupLeadMinutes),
		PickupSlotMinutes:             int(rest.PickupSlotMinutes),
		PickupMaxOrdersPerSlot:        int(rest.PickupMaxOrdersPerSlot),
		PickupMaxAheadDays:            int(rest.PickupMaxAheadDays),
		CustomerOrdersRequireApproval: rest.CustomerOrdersRequireApproval,
		QrOrdersRequireApproval:       rest.QrOrdersRequireApproval,
		ReservationDurationMinutes:    int(rest.ReservationDurationMinutes),
		ReservationBufferMinutes:      int(rest.ReservationBufferMinutes),
		ReservationSlotMinutes:        int(rest.ReservationSlotMinutes),
		ReservationMaxAheadDays:       int(rest.ReservationMaxAheadDays),
		ReservationMinPartySize:       int(rest.ReservationMinPartySize),
		ReservationMaxPartySize:       int(rest.ReservationMaxPartySize),
		ReservationsRequireApproval:   rest.ReservationsRequireApproval,
		DescriptionPt:                 rest.DescriptionPt,
		DescriptionEn:                 rest.DescriptionEn,
		AboutPt:                       rest.AboutPt,
		AboutEn:                       rest.AboutEn,
		WebsiteURL:                    rest.WebsiteUrl,
		MapURL:                        rest.MapUrl,
		HoursPending:                  rest.HoursPending,
		HoursNotePt:                   rest.HoursNotePt,
		HoursNoteEn:                   rest.HoursNoteEn,
		HasLogoImage:                  detail.HasLogoImage,
		HasCoverImage:                 detail.HasCoverImage,
		LogoImageURL:                  detail.LogoImageURL,
		CoverImageURL:                 detail.CoverImageURL,
	}
}

func (s *server) publicRestaurantDetail(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant) (publicRestaurantDTO, error) {
	data, err := loadPublicRestaurantData(ctx, q, []uuid.UUID{rest.ID})
	if err != nil {
		return publicRestaurantDTO{}, err
	}
	return s.publicRestaurantDetailFromData(rest, data[rest.ID]), nil
}

func (s *server) publicMenu(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant, menuType string) (publicMenuDTO, error) {
	restID := rest.ID
	menu, err := q.GetMenuByRestaurantType(ctx, sqlc.GetMenuByRestaurantTypeParams{RestaurantID: restID, Type: menuType})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return publicMenuDTO{
				RestaurantID: restID.String(), Type: menuType, Name: "", Active: false, MenuAvailable: false,
				AvailableDays: []int{}, Categories: []categoryDTO{},
				Products: []publicProductDTO{}, GeneratedAt: time.Now().UTC(),
			}, nil
		}
		return publicMenuDTO{}, err
	}
	loc := restaurantLocation(rest)
	now := time.Now()
	menuAvailable := menuAvailableNow(menu, now, loc)
	out := publicMenuDTO{
		RestaurantID: restID.String(), Type: menu.Type, Name: menu.Name,
		Active: menu.Active, MenuAvailable: menuAvailable,
		AvailableFrom: formatOptionalDate(menu.AvailableFrom), AvailableUntil: formatOptionalDate(menu.AvailableUntil),
		AvailableDays: nonNilInts(daysToInts(menu.AvailableDays)),
		Categories:    []categoryDTO{},
		Products:      []publicProductDTO{},
		GeneratedAt:   time.Now().UTC(),
	}
	cats, err := q.ListCategoriesByMenu(ctx, menu.ID)
	if err != nil {
		return publicMenuDTO{}, err
	}
	activeCats := make(map[uuid.UUID]sqlc.MenuCategory, len(cats))
	for _, c := range cats {
		activeCats[c.ID] = c
	}
	out.Categories = make([]categoryDTO, 0, len(cats))
	for _, c := range cats {
		var parentID *string
		if c.ParentID.Valid {
			pid := uuid.UUID(c.ParentID.Bytes)
			if parent, ok := activeCats[pid]; ok && pid != c.ID && !parent.ParentID.Valid {
				id := pid.String()
				parentID = &id
			}
		}
		out.Categories = append(out.Categories, categoryDTO{
			ID: c.ID.String(), MenuID: menu.ID.String(), ParentID: parentID,
			NamePt: c.NamePt, NameEn: c.NameEn, SortOrder: int(c.SortOrder),
		})
	}
	products, err := q.ListProductsByMenu(ctx, menu.ID)
	if err != nil {
		return publicMenuDTO{}, err
	}
	out.Products = make([]publicProductDTO, 0, len(products))
	productIndex := make(map[uuid.UUID]int, len(products))
	for _, p := range products {
		if !p.Enabled || !menuAvailable {
			continue
		}
		row := sqlc.Product{
			AvailableFrom: p.AvailableFrom, AvailableUntil: p.AvailableUntil,
			AvailableDays: p.AvailableDays, AvailableStartTime: p.AvailableStartTime,
			AvailableEndTime: p.AvailableEndTime,
		}
		availableNow := p.InStock && productAvailableNow(row, now, loc)
		allergens := p.Allergens
		if allergens == nil {
			allergens = []string{}
		}
		dietary := p.Dietary
		if dietary == nil {
			dietary = []string{}
		}
		var photoUpdatedAt *time.Time
		if p.HasPhoto {
			t := p.UpdatedAt
			photoUpdatedAt = &t
		}
		dto := publicProductDTO{
			ID: p.ID.String(), CategoryID: optionalUUIDPtr(p.CategoryID),
			NamePt: p.NamePt, NameEn: p.NameEn,
			DescriptionPt: p.DescriptionPt, DescriptionEn: p.DescriptionEn,
			PriceCents: p.PriceCents, VatRateBps: p.VatRateBps,
			Allergens: allergens, Dietary: dietary, Station: p.Station,
			InStock: p.InStock, Available: availableNow, SortOrder: int(p.SortOrder),
			HasPhoto: p.HasPhoto, DailySpecial: p.DailySpecial,
			PhotoUpdatedAt: photoUpdatedAt,
			ModifierGroups: []publicModifierGroupDTO{},
		}
		productIndex[p.ID] = len(out.Products)
		out.Products = append(out.Products, dto)
	}
	if len(out.Products) > 0 {
		groupRows, err := q.ListModifierGroupsForMenu(ctx, sqlc.ListModifierGroupsForMenuParams{MenuID: menu.ID, RestaurantID: restID})
		if err != nil {
			return publicMenuDTO{}, err
		}
		groupsByProduct := make(map[uuid.UUID][]sqlc.ListModifierGroupsForMenuRow, len(out.Products))
		groupIDs := make([]uuid.UUID, 0, len(groupRows))
		seenGroup := make(map[uuid.UUID]bool, len(groupRows))
		for _, g := range groupRows {
			if g.ArchivedAt.Valid || g.RestaurantID != restID {
				continue
			}
			if _, ok := productIndex[g.ProductID]; !ok {
				continue
			}
			groupsByProduct[g.ProductID] = append(groupsByProduct[g.ProductID], g)
			if !seenGroup[g.ID] {
				seenGroup[g.ID] = true
				groupIDs = append(groupIDs, g.ID)
			}
		}
		if len(groupIDs) > 0 {
			options, err := q.ListModifierOptionsForMenu(ctx, sqlc.ListModifierOptionsForMenuParams{MenuID: menu.ID, RestaurantID: restID})
			if err != nil {
				return publicMenuDTO{}, err
			}
			optionsByGroup := make(map[uuid.UUID][]sqlc.ModifierOption, len(groupIDs))
			for _, o := range options {
				if o.ArchivedAt.Valid {
					continue
				}
				if seenGroup[o.GroupID] {
					optionsByGroup[o.GroupID] = append(optionsByGroup[o.GroupID], o)
				}
			}
			for pid, groups := range groupsByProduct {
				idx, ok := productIndex[pid]
				if !ok {
					continue
				}
				for _, g := range groups {
					groupOptions := optionsByGroup[g.ID]
					pg := publicModifierGroupDTO{
						ID: g.ID.String(), NamePt: g.NamePt, NameEn: g.NameEn, Required: g.Required,
						MinSelections: int(g.MinSelections), MaxSelections: int(g.MaxSelections),
						SortOrder: int(g.SortOrder), Options: make([]publicModifierOptionDTO, 0, len(groupOptions)),
					}
					for _, o := range groupOptions {
						pg.Options = append(pg.Options, publicModifierOptionDTO{
							ID: o.ID.String(), GroupID: o.GroupID.String(), NamePt: o.NamePt, NameEn: o.NameEn,
							PriceAdjustmentCents: o.PriceAdjustmentCents, SortOrder: int(o.SortOrder),
						})
					}
					out.Products[idx].ModifierGroups = append(out.Products[idx].ModifierGroups, pg)
				}
			}
		}
	}
	return out, nil
}
func nonNilInts(v []int) []int {
	if v == nil {
		return []int{}
	}
	return v
}

// pickupSlots computes bookable pickup slots for a local date and counts active
// pickup orders in each slot so capacity can be enforced.
func (s *server) pickupSlots(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant, dateRaw string) (pickupSlotsDTO, error) {
	loc := restaurantLocation(rest)
	now := time.Now()
	var day time.Time
	if strings.TrimSpace(dateRaw) == "" {
		local := now.In(loc)
		day = time.Date(local.Year(), local.Month(), local.Day(), 0, 0, 0, 0, loc)
	} else {
		parsed, err := time.ParseInLocation("2006-01-02", strings.TrimSpace(dateRaw), loc)
		if err != nil {
			return pickupSlotsDTO{}, errUnprocessable("date must use YYYY-MM-DD")
		}
		day = parsed
	}
	schedule := loadOpeningSchedule(ctx, q, rest.ID, "takeaway")
	slotMinutes := int(rest.PickupSlotMinutes)
	if slotMinutes <= 0 {
		slotMinutes = 15
	}
	lead := now.Add(time.Duration(rest.PickupLeadMinutes) * time.Minute)
	maxAhead := now.AddDate(0, 0, int(rest.PickupMaxAheadDays))
	out := pickupSlotsDTO{Date: day.Format("2006-01-02"), Timezone: rest.Timezone, Slots: []pickupSlotDTO{}}
	pauses, err := q.ListServicePauses(ctx, rest.ID)
	if err != nil {
		return pickupSlotsDTO{}, err
	}
	for _, iv := range schedule.slotsForDay(loc, day, slotMinutes) {
		if iv.start.Before(lead) || iv.start.After(maxAhead) {
			continue
		}
		if _, paused := activePauseAt(pauses, "takeaway", iv.start); paused {
			continue
		}
		count, err := q.CountActiveTakeawayOrdersInWindow(ctx, sqlc.CountActiveTakeawayOrdersInWindowParams{
			RestaurantID: rest.ID, PickupAt: pgtype.Timestamptz{Time: iv.start, Valid: true}, PickupAt_2: pgtype.Timestamptz{Time: iv.end, Valid: true},
		})
		if err != nil {
			return pickupSlotsDTO{}, err
		}
		remaining := int(rest.PickupMaxOrdersPerSlot) - int(count)
		if remaining < 0 {
			remaining = 0
		}
		out.Slots = append(out.Slots, pickupSlotDTO{
			PickupAt: iv.start.UTC(), Label: iv.start.In(loc).Format("15:04"), Available: remaining > 0, Remaining: remaining,
		})
	}
	return out, nil
}

// --- Public order DTO helpers ----------------------------------------------

func buildPublicOrderDTO(order sqlc.Order, items []sqlc.OrderItem, mods []sqlc.OrderItemModifier, tableLabel string, rest sqlc.Restaurant) publicOrderDTO {
	modsByItem := map[uuid.UUID][]sqlc.OrderItemModifier{}
	for _, m := range mods {
		modsByItem[m.OrderItemID] = append(modsByItem[m.OrderItemID], m)
	}
	ref := ""
	if order.PublicRef != nil {
		ref = *order.PublicRef
	}
	estimatedPickupAt := optionalTime(order.PickupAt)
	if estimatedPickupAt == nil {
		base := order.CreatedAt
		if order.AcceptedAt.Valid {
			base = order.AcceptedAt.Time
		}
		if rest.EstimatedPrepMinutes > 0 {
			eta := base.Add(time.Duration(rest.EstimatedPrepMinutes) * time.Minute)
			estimatedPickupAt = &eta
		}
	}
	out := publicOrderDTO{
		Reference: ref, RestaurantID: order.RestaurantID.String(), RestaurantName: rest.Name,
		RestaurantTimezone: rest.Timezone,
		Channel:            order.Channel, Type: order.Type, Status: order.Status,
		CustomerName: order.CustomerName, SessionID: optionalUUIDPtr(order.SessionID),
		RoundNumber: int(order.RoundNumber), PickupNumber: order.PickupNumber, PickupAt: optionalTime(order.PickupAt),
		EstimatedPickupAt: estimatedPickupAt, NoShow: order.Status == "no_show",
		Notes: order.Notes, RejectionReason: order.RejectionReason, Currency: rest.Currency,
		TableLabel: tableLabel,
		Items:      make([]publicOrderItemDTO, 0, len(items)),
		CreatedAt:  order.CreatedAt, AcceptedAt: optionalTime(order.AcceptedAt), CollectedAt: optionalTime(order.CollectedAt),
	}
	for _, it := range items {
		if it.Status == "cancelled" {
			continue
		}
		allergens := it.Allergens
		if allergens == nil {
			allergens = []string{}
		}
		out.Items = append(out.Items, publicOrderItemDTO{
			ID: it.ID.String(), ProductID: optionalUUIDPtr(it.ProductID), NamePt: it.ProductNamePt, NameEn: it.ProductNameEn,
			Quantity: int(it.Quantity), UnitPriceCents: it.UnitPriceCents, LineTotalCents: it.LineTotalCents,
			Notes: it.Notes, Course: it.Course, Allergens: allergens, Modifiers: itemModifierDTOs(modsByItem[it.ID]),
		})
		out.SubtotalCents += it.LineTotalCents
	}
	out.TotalCents = out.SubtotalCents
	return out
}

func publicOrderDTOFor(ctx context.Context, q *sqlc.Queries, order sqlc.Order, rest sqlc.Restaurant) (publicOrderDTO, error) {
	items, err := q.ListOrderItemsByOrder(ctx, order.ID)
	if err != nil {
		return publicOrderDTO{}, err
	}
	mods, err := q.ListOrderItemModifiersByOrder(ctx, order.ID)
	if err != nil {
		return publicOrderDTO{}, err
	}
	tableLabel := ""
	if order.TableID.Valid {
		if table, err := q.GetDiningTable(ctx, optionalUUID(order.TableID)); err == nil {
			tableLabel = table.Label
		}
	}
	return buildPublicOrderDTO(order, items, mods, tableLabel, rest), nil
}

func publicOrderDTOsForOrders(ctx context.Context, q *sqlc.Queries, orders []sqlc.Order, rest sqlc.Restaurant) ([]publicOrderDTO, error) {
	if len(orders) == 0 {
		return []publicOrderDTO{}, nil
	}
	orderIDs := make([]uuid.UUID, 0, len(orders))
	tableIDs := make([]uuid.UUID, 0, len(orders))
	seenTables := map[uuid.UUID]bool{}
	for _, o := range orders {
		orderIDs = append(orderIDs, o.ID)
		if o.TableID.Valid {
			tid := uuid.UUID(o.TableID.Bytes)
			if !seenTables[tid] {
				seenTables[tid] = true
				tableIDs = append(tableIDs, tid)
			}
		}
	}
	itemsByOrder, modsByOrder, err := loadOrderItemsAndModifiers(ctx, q, orderIDs)
	if err != nil {
		return nil, err
	}
	tableLabels := map[uuid.UUID]string{}
	if len(tableIDs) > 0 {
		if tables, err := q.ListDiningTablesByIDs(ctx, tableIDs); err == nil {
			for _, table := range tables {
				tableLabels[table.ID] = table.Label
			}
		}
	}
	out := make([]publicOrderDTO, 0, len(orders))
	for _, order := range orders {
		tableLabel := ""
		if order.TableID.Valid {
			tableLabel = tableLabels[uuid.UUID(order.TableID.Bytes)]
		}
		out = append(out, buildPublicOrderDTO(order, itemsByOrder[order.ID], modsByOrder[order.ID], tableLabel, rest))
	}
	return out, nil
}

func buildCustomerOrderDTO(order sqlc.Order, items []sqlc.OrderItem, mods []sqlc.OrderItemModifier, tableLabel string, prepMinutes int, bill *orderBillInfo) customerOrderDTO {
	modsByItem := map[uuid.UUID][]sqlc.OrderItemModifier{}
	for _, m := range mods {
		modsByItem[m.OrderItemID] = append(modsByItem[m.OrderItemID], m)
	}
	ref := ""
	if order.PublicRef != nil {
		ref = *order.PublicRef
	}
	estimatedPickupAt := optionalTime(order.PickupAt)
	if estimatedPickupAt == nil {
		base := order.CreatedAt
		if order.AcceptedAt.Valid {
			base = order.AcceptedAt.Time
		}
		if prepMinutes > 0 {
			eta := base.Add(time.Duration(prepMinutes) * time.Minute)
			estimatedPickupAt = &eta
		}
	}
	out := customerOrderDTO{
		ID: order.ID.String(), RestaurantID: order.RestaurantID.String(), Reference: ref,
		Channel: order.Channel, Status: order.Status, CustomerName: order.CustomerName,
		CustomerPhone: order.CustomerPhone, CustomerEmail: order.CustomerEmail, CustomerNif: order.CustomerNif,
		SessionID:   optionalUUIDPtr(order.SessionID),
		TableLabel:  tableLabel,
		RoundNumber: int(order.RoundNumber), PickupNumber: order.PickupNumber, PickupAt: optionalTime(order.PickupAt),
		EstimatedPickupAt: estimatedPickupAt, NoShow: order.Status == "no_show",
		Notes: order.Notes, RejectionReason: order.RejectionReason, Items: make([]orderItemDTO, 0, len(items)),
		CreatedAt: order.CreatedAt, UpdatedAt: order.UpdatedAt, AcceptedAt: optionalTime(order.AcceptedAt),
		CollectedAt: optionalTime(order.CollectedAt),
	}
	for _, it := range items {
		out.Items = append(out.Items, itemDTO(it, modsByItem[it.ID]))
		out.TotalCents += it.LineTotalCents
	}
	if bill != nil {
		id := bill.ID.String()
		out.BillID = &id
		out.BillTotalCents = bill.TotalCents
		out.BillPaidCents = bill.PaidCents
	}
	return out
}

func (s *server) customerOrderDetail(ctx context.Context, q *sqlc.Queries, order sqlc.Order) (customerOrderDTO, error) {
	items, err := q.ListOrderItemsByOrder(ctx, order.ID)
	if err != nil {
		return customerOrderDTO{}, err
	}
	mods, err := q.ListOrderItemModifiersByOrder(ctx, order.ID)
	if err != nil {
		return customerOrderDTO{}, err
	}
	prepMinutes := 0
	if rest, err := q.GetRestaurant(ctx, order.RestaurantID); err == nil {
		prepMinutes = int(rest.EstimatedPrepMinutes)
	}
	tableLabel := ""
	if order.TableID.Valid {
		if table, err := q.GetDiningTable(ctx, optionalUUID(order.TableID)); err == nil {
			tableLabel = table.Label
		}
	}
	var (
		bill     sqlc.Bill
		billErr  error
		billInfo *orderBillInfo
	)
	if order.SessionID.Valid {
		bill, billErr = q.GetOpenBillBySession(ctx, order.SessionID)
		if errors.Is(billErr, pgx.ErrNoRows) {
			if sess, err := q.GetSession(ctx, uuid.UUID(order.SessionID.Bytes)); err == nil && sess.MergedIntoSessionID.Valid {
				bill, billErr = q.GetOpenBillBySession(ctx, sess.MergedIntoSessionID)
			}
		}
		if errors.Is(billErr, pgx.ErrNoRows) {
			bill, billErr = q.GetBillBySession(ctx, order.SessionID)
		}
		if errors.Is(billErr, pgx.ErrNoRows) {
			bill, billErr = q.GetBillContainingOrder(ctx, pgtype.UUID{Bytes: order.ID, Valid: true})
		}
	} else {
		bill, billErr = q.GetBillByOrder(ctx, pgtype.UUID{Bytes: order.ID, Valid: true})
	}
	if billErr == nil {
		billInfo = &orderBillInfo{ID: bill.ID, TotalCents: bill.TotalCents, PaidCents: bill.PaidCents}
	}
	return buildCustomerOrderDTO(order, items, mods, tableLabel, prepMinutes, billInfo), nil
}

func loadCustomerOrderBillInfos(ctx context.Context, q *sqlc.Queries, orders []sqlc.Order) (map[uuid.UUID]orderBillInfo, error) {
	result := make(map[uuid.UUID]orderBillInfo, len(orders))
	if len(orders) == 0 {
		return result, nil
	}
	var nonSessionOrderIDs []uuid.UUID
	sessionIDs := make([]uuid.UUID, 0, len(orders))
	seenSessions := map[uuid.UUID]bool{}
	for _, o := range orders {
		if o.SessionID.Valid {
			sid := uuid.UUID(o.SessionID.Bytes)
			if !seenSessions[sid] {
				seenSessions[sid] = true
				sessionIDs = append(sessionIDs, sid)
			}
		} else {
			nonSessionOrderIDs = append(nonSessionOrderIDs, o.ID)
		}
	}
	openBySession := map[uuid.UUID]orderBillInfo{}
	if len(sessionIDs) > 0 {
		rows, err := q.ListOpenBillIDsBySessions(ctx, sessionIDs)
		if err != nil {
			return nil, err
		}
		for _, row := range rows {
			if row.SessionID.Valid {
				sid := uuid.UUID(row.SessionID.Bytes)
				if _, exists := openBySession[sid]; !exists {
					openBySession[sid] = orderBillInfo{ID: row.BillID, TotalCents: row.TotalCents, PaidCents: row.PaidCents}
				}
			}
		}
	}
	var unresolvedSessions []uuid.UUID
	for _, sid := range sessionIDs {
		if _, ok := openBySession[sid]; !ok {
			unresolvedSessions = append(unresolvedSessions, sid)
		}
	}
	sessionTargets := map[uuid.UUID]uuid.UUID{}
	if len(unresolvedSessions) > 0 {
		rows, err := q.ListMergedSessionTargets(ctx, unresolvedSessions)
		if err != nil {
			return nil, err
		}
		targetIDs := make([]uuid.UUID, 0, len(rows))
		seenTargets := map[uuid.UUID]bool{}
		for _, row := range rows {
			if row.MergedIntoSessionID.Valid {
				target := uuid.UUID(row.MergedIntoSessionID.Bytes)
				sessionTargets[row.ID] = target
				if !seenTargets[target] {
					if _, ok := openBySession[target]; !ok {
						seenTargets[target] = true
						targetIDs = append(targetIDs, target)
					}
				}
			}
		}
		if len(targetIDs) > 0 {
			targetRows, err := q.ListOpenBillIDsBySessions(ctx, targetIDs)
			if err != nil {
				return nil, err
			}
			for _, row := range targetRows {
				if row.SessionID.Valid {
					sid := uuid.UUID(row.SessionID.Bytes)
					if _, exists := openBySession[sid]; !exists {
						openBySession[sid] = orderBillInfo{ID: row.BillID, TotalCents: row.TotalCents, PaidCents: row.PaidCents}
					}
				}
			}
		}
	}
	var latestSessionIDs []uuid.UUID
	seenLatest := map[uuid.UUID]bool{}
	for _, o := range orders {
		if !o.SessionID.Valid {
			continue
		}
		sid := uuid.UUID(o.SessionID.Bytes)
		if info, ok := openBySession[sid]; ok {
			result[o.ID] = info
			continue
		}
		if target, ok := sessionTargets[sid]; ok {
			if info, ok := openBySession[target]; ok {
				result[o.ID] = info
				continue
			}
		}
		if !seenLatest[sid] {
			seenLatest[sid] = true
			latestSessionIDs = append(latestSessionIDs, sid)
		}
	}
	latestBySession := map[uuid.UUID]orderBillInfo{}
	if len(latestSessionIDs) > 0 {
		rows, err := q.ListLatestBillsBySessions(ctx, latestSessionIDs)
		if err != nil {
			return nil, err
		}
		for _, row := range rows {
			if row.SessionID.Valid {
				latestBySession[uuid.UUID(row.SessionID.Bytes)] = orderBillInfo{ID: row.BillID, TotalCents: row.TotalCents, PaidCents: row.PaidCents}
			}
		}
	}
	var containingOrderIDs []uuid.UUID
	for _, o := range orders {
		if !o.SessionID.Valid {
			continue
		}
		if _, ok := result[o.ID]; ok {
			continue
		}
		sid := uuid.UUID(o.SessionID.Bytes)
		if info, ok := latestBySession[sid]; ok {
			result[o.ID] = info
			continue
		}
		containingOrderIDs = append(containingOrderIDs, o.ID)
	}
	if len(containingOrderIDs) > 0 {
		rows, err := q.ListOrderBillsContainingOrders(ctx, containingOrderIDs)
		if err != nil {
			return nil, err
		}
		for _, row := range rows {
			if row.OrderID.Valid {
				result[uuid.UUID(row.OrderID.Bytes)] = orderBillInfo{ID: row.BillID, TotalCents: row.TotalCents, PaidCents: row.PaidCents}
			}
		}
	}
	if len(nonSessionOrderIDs) > 0 {
		rows, err := q.ListLatestBillsByOrders(ctx, nonSessionOrderIDs)
		if err != nil {
			return nil, err
		}
		for _, row := range rows {
			if row.OrderID.Valid {
				result[uuid.UUID(row.OrderID.Bytes)] = orderBillInfo{ID: row.BillID, TotalCents: row.TotalCents, PaidCents: row.PaidCents}
			}
		}
	}
	return result, nil
}

// --- Order item persistence + activation -----------------------------------

type createdOrderItems struct {
	stationOrder []string
	stationItems map[string][]printItemInput
}

func (s *server) createOrderItemsFromPriced(ctx context.Context, q *sqlc.Queries, order sqlc.Order, priced []pricedItem) (createdOrderItems, error) {
	out := createdOrderItems{stationOrder: []string{}, stationItems: map[string][]printItemInput{}}
	if len(priced) == 0 {
		return out, nil
	}
	items, mods, err := insertPricedOrderItems(ctx, q, order.ID, priced)
	if err != nil {
		return out, err
	}
	modsByItem := map[uuid.UUID][]sqlc.OrderItemModifier{}
	for _, m := range mods {
		modsByItem[m.OrderItemID] = append(modsByItem[m.OrderItemID], m)
	}
	for i, p := range priced {
		item := items[i]
		modNames := make([]string, 0, len(p.modifiers))
		for _, m := range modsByItem[item.ID] {
			line := m.OptionNamePt
			if m.PriceAdjustmentCents != 0 {
				line += " (" + money.FormatEUR(m.PriceAdjustmentCents) + ")"
			}
			modNames = append(modNames, line)
		}
		if _, ok := out.stationItems[p.product.Station]; !ok {
			out.stationOrder = append(out.stationOrder, p.product.Station)
		}
		out.stationItems[p.product.Station] = append(out.stationItems[p.product.Station], printItemInput{
			Quantity: p.input.Quantity, NamePt: p.product.NamePt, Modifiers: modNames,
			Notes: p.notes, Course: p.course, Allergens: p.product.Allergens,
		})
	}
	return out, nil
}

// activateOrder materializes the bill, KDS tickets and print jobs for a
// customer order that was accepted (or auto-accepted). It is idempotent for
// retries: existing bills/tickets/print jobs are reused.
func (s *server) activateOrder(ctx context.Context, q *sqlc.Queries, rest sqlc.Restaurant, order sqlc.Order, actor pgtype.UUID) error {
	items, err := q.ListOrderItemsByOrder(ctx, order.ID)
	if err != nil {
		return err
	}
	mods, err := q.ListOrderItemModifiersByOrder(ctx, order.ID)
	if err != nil {
		return err
	}
	modsByItem := map[uuid.UUID][]sqlc.OrderItemModifier{}
	for _, m := range mods {
		modsByItem[m.OrderItemID] = append(modsByItem[m.OrderItemID], m)
	}
	orderUUID := pgtype.UUID{Bytes: order.ID, Valid: true}
	var bill sqlc.Bill
	if order.SessionID.Valid {
		sess, err := q.GetSession(ctx, optionalUUID(order.SessionID))
		if err != nil {
			return err
		}
		if sess.Status == "merged" && sess.MergedIntoSessionID.Valid {
			sess, err = q.GetSession(ctx, optionalUUID(sess.MergedIntoSessionID))
			if err != nil {
				return err
			}
		}
		if sess.Status != "open" && sess.Status != "bill_requested" {
			return errConflict("This table session is no longer active.")
		}
		sessUUID := pgtype.UUID{Bytes: sess.ID, Valid: true}
		bill, err = q.GetOpenBillBySession(ctx, sessUUID)
		if errors.Is(err, pgx.ErrNoRows) {
			if _, berr := q.GetBillBySession(ctx, sessUUID); berr == nil {
				return errConflict("The bill for this table is no longer open.")
			} else if !errors.Is(berr, pgx.ErrNoRows) {
				return berr
			}
			bill, err = q.CreateBill(ctx, sqlc.CreateBillParams{
				RestaurantID: rest.ID, SessionID: sessUUID, Type: "dine_in",
			})
		}
		if err != nil {
			return err
		}
	} else {
		bill, err = q.GetBillByOrder(ctx, orderUUID)
		if errors.Is(err, pgx.ErrNoRows) {
			bill, err = q.CreateBill(ctx, sqlc.CreateBillParams{
				RestaurantID: rest.ID, OrderID: orderUUID, Type: order.Type,
			})
		}
	}
	if err != nil {
		return err
	}
	existingItems, err := q.ListBillItemsByBill(ctx, bill.ID)
	if err != nil {
		return err
	}
	existingOrderItems := map[string]bool{}
	for _, bi := range existingItems {
		if bi.OrderItemID.Valid {
			existingOrderItems[optionalUUID(bi.OrderItemID).String()] = true
		}
	}
	existingTickets, err := q.ListTicketsByOrder(ctx, order.ID)
	if err != nil {
		return err
	}
	ticketStations := map[string]bool{}
	for _, t := range existingTickets {
		ticketStations[t.Station] = true
	}
	stationItems := map[string][]printItemInput{}
	var stationOrder []string
	billItems := make([]billItemBatchInput, 0, len(items))
	for _, it := range items {
		if it.Status == "cancelled" {
			continue
		}
		itemMods := modsByItem[it.ID]
		if !existingOrderItems[it.ID.String()] {
			billItems = append(billItems, billItemBatchInput{
				BillID: bill.ID.String(), OrderID: order.ID.String(), OrderItemID: it.ID.String(),
				ProductID: optionalUUIDPtr(it.ProductID), NamePt: it.ProductNamePt, NameEn: it.ProductNameEn,
				Quantity: it.Quantity, UnitPriceCents: it.UnitPriceCents, LineTotalCents: it.LineTotalCents,
				VatRateBps: it.VatRateBps, VatCents: money.VatIncluded(it.LineTotalCents, it.VatRateBps),
				Station: it.Station, Course: it.Course, ModifiersText: modifiersText(itemMods),
			})
		}
		if _, ok := stationItems[it.Station]; !ok {
			stationOrder = append(stationOrder, it.Station)
		}
		modNames := make([]string, 0, len(itemMods))
		for _, m := range itemMods {
			line := m.OptionNamePt
			if m.PriceAdjustmentCents != 0 {
				line += " (" + money.FormatEUR(m.PriceAdjustmentCents) + ")"
			}
			modNames = append(modNames, line)
		}
		stationItems[it.Station] = append(stationItems[it.Station], printItemInput{
			Quantity: int(it.Quantity), NamePt: it.ProductNamePt, Modifiers: modNames,
			Notes: it.Notes, Course: it.Course, Allergens: it.Allergens,
		})
	}
	if err := insertBillItemsBatch(ctx, q, billItems); err != nil {
		return err
	}
	missingStations := make([]string, 0, len(stationOrder))
	for _, station := range stationOrder {
		if !ticketStations[station] {
			missingStations = append(missingStations, station)
		}
	}
	if len(missingStations) > 0 {
		stationSettings, err := loadStationSettingsMap(ctx, q, rest.ID)
		if err != nil {
			return err
		}
		for _, station := range missingStations {
			if _, err := createKdsTicketForStationWithSetting(ctx, q, rest.ID, order.ID, station, stationSettings[station]); err != nil {
				return err
			}
		}
	}
	if _, err := s.recomputeBill(ctx, q, bill.ID); err != nil {
		return err
	}
	tableLabel := ""
	if order.TableID.Valid {
		if table, err := q.GetDiningTable(ctx, optionalUUID(order.TableID)); err == nil {
			tableLabel = table.Label
		}
	}
	return s.enqueueOrderPrintJobs(ctx, q, rest, order, tableLabel, stationOrder, stationItems, uuidFromPg(actor))
}

func uuidFromPg(p pgtype.UUID) uuid.UUID {
	if !p.Valid {
		return uuid.Nil
	}
	return uuid.UUID(p.Bytes)
}

// syncOrderFulfillmentStatus keeps the customer-visible order status in step
// with KDS ticket progress. Staff-created orders are ignored.
func (s *server) syncOrderFulfillmentStatus(ctx context.Context, q *sqlc.Queries, orderID uuid.UUID) (string, error) {
	order, err := q.GetOrder(ctx, orderID)
	if err != nil {
		return "", err
	}
	if order.Channel == "staff" {
		return order.Status, nil
	}
	switch order.Status {
	case "received", "rejected", "cancelled", "collected", "no_show":
		return order.Status, nil
	}
	tickets, err := q.ListTicketsByOrder(ctx, orderID)
	if err != nil {
		return order.Status, err
	}
	active := make([]sqlc.KdsTicket, 0, len(tickets))
	for _, t := range tickets {
		if t.Status != "cancelled" {
			active = append(active, t)
		}
	}
	if len(active) == 0 {
		return order.Status, nil
	}
	anyPreparing := false
	allReady := true
	allCompleted := true
	for _, t := range active {
		if t.Status == "preparing" {
			anyPreparing = true
		}
		if t.Status != "ready" && t.Status != "completed" {
			allReady = false
		}
		if t.Status != "completed" {
			allCompleted = false
		}
	}
	next := "accepted"
	if allReady {
		next = "ready"
	} else if anyPreparing {
		next = "preparing"
	}
	if allCompleted && order.Channel == "qr" {
		next = "collected"
	}
	if next == order.Status {
		return order.Status, nil
	}
	updated, err := q.SetOrderStatus(ctx, sqlc.SetOrderStatusParams{ID: orderID, Status: next})
	if err != nil {
		return order.Status, err
	}
	return updated.Status, nil
}

// --- Public order submission -----------------------------------------------

type submittedPublicOrder struct {
	order  sqlc.Order
	events []pendingEvent
}

func validNif(value string) bool {
	if len(value) != 9 {
		return false
	}
	for _, ch := range value {
		if ch < '0' || ch > '9' {
			return false
		}
	}
	return true
}

func validEmailAddress(value string) bool {
	at := strings.IndexByte(value, '@')
	if at <= 0 || at != strings.LastIndexByte(value, '@') || at == len(value)-1 {
		return false
	}
	if strings.ContainsAny(value, " \t\r\n") {
		return false
	}
	domain := value[at+1:]
	return strings.Contains(domain, ".") && !strings.HasPrefix(domain, ".") && !strings.HasSuffix(domain, ".")
}

func (s *server) submitPublicTakeawayOrder(ctx context.Context, rest sqlc.Restaurant, body publicTakeawayBody) (submittedPublicOrder, error) {
	submissionID, err := uuid.Parse(strings.TrimSpace(body.SubmissionID))
	if err != nil {
		return submittedPublicOrder{}, errUnprocessable("submission_id must be a valid UUID")
	}
	if existing, err := s.q.GetOrderBySubmissionID(ctx, submissionID); err == nil {
		if existing.RestaurantID != rest.ID {
			return submittedPublicOrder{}, errConflict("submission_id was already used for another restaurant.")
		}
		return submittedPublicOrder{order: existing}, nil
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return submittedPublicOrder{}, errInternal(err)
	}
	if !rest.TakeawayEnabled {
		return submittedPublicOrder{}, errUnprocessable("Takeaway is not currently available for this restaurant.")
	}
	name := trimmed(body.CustomerName)
	if name == "" {
		return submittedPublicOrder{}, errUnprocessable("customer_name is required")
	}
	if len([]rune(name)) > 120 {
		return submittedPublicOrder{}, errUnprocessable("customer_name must be 120 characters or fewer")
	}
	phone := trimmed(body.Phone)
	if len(phone) < 5 || len(phone) > 30 {
		return submittedPublicOrder{}, errUnprocessable("customer_phone must be between 5 and 30 characters")
	}
	for _, r := range phone {
		if !(r >= '0' && r <= '9') && r != ' ' && r != '+' && r != '-' && r != '(' && r != ')' && r != '.' {
			return submittedPublicOrder{}, errUnprocessable("customer_phone contains invalid characters")
		}
	}
	email := strings.ToLower(trimmed(body.Email))
	if email != "" {
		if len([]rune(email)) > 254 || !validEmailAddress(email) {
			return submittedPublicOrder{}, errUnprocessable("customer_email must be a valid email address")
		}
	}
	nif := strings.ToUpper(trimmed(body.Nif))
	if nif != "" && !validNif(nif) {
		return submittedPublicOrder{}, errUnprocessable("customer_nif must be a valid 9-digit NIF")
	}
	notes := trimmed(body.Notes)
	if len([]rune(notes)) > 500 {
		return submittedPublicOrder{}, errUnprocessable("notes must be 500 characters or fewer")
	}
	if strings.TrimSpace(body.PickupAt) == "" {
		return submittedPublicOrder{}, errUnprocessable("pickup_at is required")
	}
	pickupAt, err := time.Parse(time.RFC3339, strings.TrimSpace(body.PickupAt))
	if err != nil {
		return submittedPublicOrder{}, errUnprocessable("pickup_at must be an RFC3339 timestamp")
	}
	now := time.Now()
	loc := restaurantLocation(rest)
	if !pickupAt.After(now.Add(time.Duration(rest.PickupLeadMinutes)*time.Minute - time.Second)) {
		return submittedPublicOrder{}, errUnprocessable("pickup_at must be at least " + fmt.Sprint(rest.PickupLeadMinutes) + " minutes from now")
	}
	if pickupAt.After(now.AddDate(0, 0, int(rest.PickupMaxAheadDays))) {
		return submittedPublicOrder{}, errUnprocessable("pickup_at is too far in advance")
	}
	slotStart, slotEnd := pickupSlotRange(pickupAt, loc, int(rest.PickupSlotMinutes))
	slotLabel := slotStart.In(loc).Format("2006-01-02 15:04")

	var created sqlc.Order
	var events []pendingEvent
	txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
		if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "order:"+submissionID.String()); err != nil {
			return err
		}
		if existing, err := q.GetOrderBySubmissionID(ctx, submissionID); err == nil {
			if existing.RestaurantID != rest.ID {
				return errConflict("submission_id was already used for another restaurant.")
			}
			created = existing
			return nil
		} else if !errors.Is(err, pgx.ErrNoRows) {
			return err
		}
		if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "pickup:"+rest.ID.String()+":"+slotStart.UTC().Format(time.RFC3339)); err != nil {
			return err
		}
		currentRest, err := q.GetRestaurant(ctx, rest.ID)
		if err != nil {
			return err
		}
		if currentRest.ArchivedAt.Valid || !currentRest.WebsitePublished {
			return errNotFound("restaurant not found")
		}
		if !currentRest.TakeawayEnabled {
			return errUnprocessable("Takeaway is not currently available for this restaurant.")
		}
		currentPauses, err := q.ListServicePauses(ctx, rest.ID)
		if err != nil {
			return err
		}
		if pause, paused := activePauseAt(currentPauses, "takeaway", pickupAt); paused {
			msg := "Takeaway is temporarily paused at the selected pickup time."
			if reason := pauseReason(pause); reason != "" {
				msg = "Takeaway is temporarily paused at the selected pickup time: " + reason
			}
			return errUnprocessable(msg)
		}
		if !loadOpeningSchedule(ctx, q, rest.ID, "takeaway").openAt(loc, pickupAt) {
			return errUnprocessable("The restaurant is closed at the selected pickup time.")
		}
		count, err := q.CountActiveTakeawayOrdersInWindow(ctx, sqlc.CountActiveTakeawayOrdersInWindowParams{
			RestaurantID: rest.ID,
			PickupAt:     pgtype.Timestamptz{Time: slotStart, Valid: true},
			PickupAt_2:   pgtype.Timestamptz{Time: slotEnd, Valid: true},
		})
		if err != nil {
			return err
		}
		if count >= int64(currentRest.PickupMaxOrdersPerSlot) {
			return errConflict("The selected pickup slot is full. Please choose another time.")
		}
		if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "pickup-seq:"+rest.ID.String()); err != nil {
			return err
		}
		priced, err := resolveOrderItemsForRestaurant(ctx, q, currentRest, "takeaway", body.Items)
		if err != nil {
			return err
		}
		ref, err := newPublicReference()
		if err != nil {
			return err
		}
		next, err := q.NextPickupNumber(ctx, rest.ID)
		if err != nil {
			return err
		}
		status := "received"
		if !currentRest.CustomerOrdersRequireApproval {
			status = "accepted"
		}
		created, err = q.CreateCustomerOrder(ctx, sqlc.CreateCustomerOrderParams{
			RestaurantID: rest.ID, Type: "takeaway", RoundNumber: 1, SubmissionID: submissionID,
			PickupNumber: &next, Notes: notes, Channel: "customer_web", CustomerName: name,
			CustomerPhone: phone, CustomerEmail: email, CustomerNif: nif, PickupAt: pgtype.Timestamptz{Time: pickupAt, Valid: true},
			PublicRef: &ref, Status: status,
		})
		if err != nil {
			return err
		}
		if _, err := s.createOrderItemsFromPriced(ctx, q, created, priced); err != nil {
			return err
		}
		if status == "accepted" {
			if err := s.activateOrder(ctx, q, currentRest, created, pgtype.UUID{}); err != nil {
				return err
			}
		}
		eventType := "order.received"
		if status == "accepted" {
			eventType = "order.accepted"
		}
		return s.emitEvent(ctx, q, &events, rest.ID, eventType, pgtype.UUID{Bytes: created.ID, Valid: true}, pgtype.UUID{}, map[string]any{
			"order_id": created.ID.String(), "reference": ref, "channel": "customer_web",
			"status": status, "pickup_number": next, "pickup_at": pickupAt.UTC(),
			"slot": slotLabel, "pickup_slot_full": false,
		})
	})
	if txErr != nil {
		var he huma.StatusError
		if errors.As(txErr, &he) {
			return submittedPublicOrder{}, txErr
		}
		return submittedPublicOrder{}, mapDBError(txErr, "")
	}
	return submittedPublicOrder{order: created, events: events}, nil
}

// --- Staff-facing acceptance/collection ------------------------------------

type customerOrderActionBody struct {
	Reason string `json:"reason"`
}

func (s *server) loadCustomerOrderForUser(ctx context.Context, user *authContext, raw string) (sqlc.Order, sqlc.Restaurant, error) {
	orderID, err := parseUUID(raw, "orderId")
	if err != nil {
		return sqlc.Order{}, sqlc.Restaurant{}, err
	}
	order, err := s.q.GetOrder(ctx, orderID)
	if err != nil {
		return sqlc.Order{}, sqlc.Restaurant{}, mapDBError(err, "order not found")
	}
	rest, err := s.authorizeRestaurant(ctx, user, order.RestaurantID)
	if err != nil {
		return sqlc.Order{}, sqlc.Restaurant{}, err
	}
	if order.Channel == "staff" {
		return sqlc.Order{}, sqlc.Restaurant{}, errNotFound("customer order not found")
	}
	return order, *rest, nil
}

// --- Route registration -----------------------------------------------------

func (s *server) registerPublicCustomer(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listPublicRestaurants",
		Method:      http.MethodGet,
		Path:        "/api/v1/public/restaurants",
		Summary:     "List public restaurants with opening status",
		Tags:        []string{"public"},
	}, func(ctx context.Context, _ *struct{}) (*struct{ Body []publicRestaurantDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		rows, err := s.q.ListPublicRestaurants(ctx)
		if err != nil {
			return nil, errInternal(err)
		}
		ids := make([]uuid.UUID, 0, len(rows))
		for _, r := range rows {
			ids = append(ids, r.ID)
		}
		data, err := loadPublicRestaurantData(ctx, s.q, ids)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]publicRestaurantDTO, 0, len(rows))
		for _, r := range rows {
			out = append(out, s.publicRestaurantDetailFromData(r, data[r.ID]))
		}
		return &struct{ Body []publicRestaurantDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getPublicRestaurant",
		Method:      http.MethodGet,
		Path:        "/api/v1/public/restaurants/{restaurantId}",
		Summary:     "Get public restaurant details, hours and pickup settings",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body publicRestaurantDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, id)
		if err != nil || rest.ArchivedAt.Valid || !rest.WebsitePublished {
			return nil, errNotFound("restaurant not found")
		}
		dto, err := s.publicRestaurantDetail(ctx, s.q, rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body publicRestaurantDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getPublicMenu",
		Method:      http.MethodGet,
		Path:        "/api/v1/public/restaurants/{restaurantId}/menu",
		Summary:     "Get the public takeaway or dine-in menu with modifiers",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Type         string `query:"type"`
	}) (*struct{ Body publicMenuDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, id)
		if err != nil || rest.ArchivedAt.Valid || !rest.WebsitePublished {
			return nil, errNotFound("restaurant not found")
		}
		menuType := strings.ToLower(trimmed(input.Type))
		if menuType == "" {
			menuType = "takeaway"
		}
		if menuType != "takeaway" && menuType != "dine_in" {
			return nil, errUnprocessable("type must be takeaway or dine_in")
		}
		menu, err := s.publicMenu(ctx, s.q, rest, menuType)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body publicMenuDTO }{Body: menu}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getPublicPickupSlots",
		Method:      http.MethodGet,
		Path:        "/api/v1/public/restaurants/{restaurantId}/pickup-slots",
		Summary:     "Available takeaway pickup slots for a date",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Date         string `query:"date"`
	}) (*struct{ Body pickupSlotsDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, id)
		if err != nil || rest.ArchivedAt.Valid || !rest.WebsitePublished {
			return nil, errNotFound("restaurant not found")
		}
		slots, err := s.pickupSlots(ctx, s.q, rest, input.Date)
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body pickupSlotsDTO }{Body: slots}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "submitPublicTakeawayOrder",
		Method:        http.MethodPost,
		Path:          "/api/v1/public/restaurants/{restaurantId}/takeaway-orders",
		Summary:       "Submit a customer takeaway order with pickup time (no online payment)",
		Tags:          []string{"public"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         publicTakeawayBody
	}) (*struct{ Body publicOrderDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		id, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, id)
		if err != nil || rest.ArchivedAt.Valid || !rest.WebsitePublished {
			return nil, errNotFound("restaurant not found")
		}
		result, err := s.submitPublicTakeawayOrder(ctx, rest, input.Body)
		if err != nil {
			return nil, err
		}
		s.publishEvents(result.events)
		dto, err := publicOrderDTOFor(ctx, s.q, result.order, rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body publicOrderDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "getPublicOrder",
		Method:      http.MethodGet,
		Path:        "/api/v1/public/orders/{reference}",
		Summary:     "Track a customer order by its public reference",
		Tags:        []string{"public"},
	}, func(ctx context.Context, input *struct {
		Reference string `path:"reference"`
	}) (*struct{ Body publicOrderDTO }, error) {
		if err := s.requireDB(); err != nil {
			return nil, err
		}
		ref := strings.TrimSpace(input.Reference)
		order, err := s.q.GetOrderByPublicRef(ctx, &ref)
		if err != nil {
			return nil, errNotFound("order not found")
		}
		rest, err := s.q.GetRestaurant(ctx, order.RestaurantID)
		if err != nil {
			return nil, errInternal(err)
		}
		dto, err := publicOrderDTOFor(ctx, s.q, order, rest)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body publicOrderDTO }{Body: dto}, nil
	})
}

func (s *server) registerCustomerOrders(h huma.API) {
	staffRoles := []string{"manager", "cashier", "waiter", "kitchen", "bar"}

	huma.Register(h, huma.Operation{
		OperationID: "listCustomerOrders",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/customer-orders",
		Summary:     "List customer website and QR orders for staff",
		Tags:        []string{"orders"},
	}, func(ctx context.Context, input *struct {
		PathID string `path:"restaurantId"`
		Status string `query:"status"`
	}) (*struct{ Body []customerOrderDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.PathID, "restaurantId")
		if err != nil {
			return nil, err
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, staffRoles...); err != nil {
			return nil, err
		}
		var statusFilter *string
		if st := strings.ToLower(trimmed(input.Status)); st != "" && st != "all" {
			statusFilter = &st
		}
		orders, err := s.customerOrdersForRestaurant(ctx, s.q, restID, statusFilter)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body []customerOrderDTO }{Body: orders}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "acceptCustomerOrder",
		Method:      http.MethodPost,
		Path:        "/api/v1/customer-orders/{orderId}/accept",
		Summary:     "Accept a customer order, creating its bill, KDS tickets and print jobs",
		Tags:        []string{"orders"},
	}, func(ctx context.Context, input *struct {
		OrderID string `path:"orderId"`
	}) (*struct{ Body customerOrderDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		order, rest, err := s.loadCustomerOrderForUser(ctx, user, input.OrderID)
		if err != nil {
			return nil, err
		}
		var events []pendingEvent
		var updated sqlc.Order
		var txErr error
		layoutChanged := errors.New("table layout changed")
		// Lock sessions before the order (same global order as merge/separate)
		// and include the merged target session if the source table was merged.
		// Retry if the table layout changed between pre-read and locking.
		for attempt := 0; attempt < 4; attempt++ {
			events = nil
			updated = sqlc.Order{}
			sessionIDs := []uuid.UUID{}
			if order.SessionID.Valid {
				sid := optionalUUID(order.SessionID)
				sessionIDs = append(sessionIDs, sid)
				if pre, perr := s.q.GetSession(ctx, sid); perr == nil && pre.Status == "merged" && pre.MergedIntoSessionID.Valid {
					if tid := optionalUUID(pre.MergedIntoSessionID); tid != sid {
						sessionIDs = append(sessionIDs, tid)
					}
				}
			}
			sort.Slice(sessionIDs, func(i, j int) bool { return sessionIDs[i].String() < sessionIDs[j].String() })
			txErr = s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
				if len(sessionIDs) > 0 {
					if _, err := tx.Exec(ctx, "SELECT id FROM table_sessions WHERE id = ANY($1) ORDER BY id FOR UPDATE", sessionIDs); err != nil {
						return err
					}
				}
				if _, err := tx.Exec(ctx, "SELECT id FROM orders WHERE id = $1 FOR UPDATE", order.ID); err != nil {
					return err
				}
				current, err := q.GetOrder(ctx, order.ID)
				if err != nil {
					return err
				}
				if current.Status == "accepted" || current.Status == "preparing" || current.Status == "ready" {
					updated = current
					return nil
				}
				if current.Status != "received" {
					return errConflict("This order can no longer be accepted (status: " + current.Status + ").")
				}
				eventSession := current.SessionID
				if current.SessionID.Valid {
					sess, err := q.GetSession(ctx, optionalUUID(current.SessionID))
					if err != nil {
						return err
					}
					if sess.Status == "merged" && sess.MergedIntoSessionID.Valid {
						targetID := optionalUUID(sess.MergedIntoSessionID)
						locked := false
						for _, id := range sessionIDs {
							if id == targetID {
								locked = true
								break
							}
						}
						if !locked {
							return layoutChanged
						}
						sess, err = q.GetSession(ctx, targetID)
						if err != nil {
							return err
						}
						eventSession = pgtype.UUID{Bytes: targetID, Valid: true}
					}
					if sess.Status != "open" && sess.Status != "bill_requested" {
						return errConflict("This table session is no longer active.")
					}
				}
				updated, err = q.SetOrderStatus(ctx, sqlc.SetOrderStatusParams{ID: order.ID, Status: "accepted"})
				if err != nil {
					return err
				}
				if err := s.activateOrder(ctx, q, rest, updated, pgtype.UUID{Bytes: user.UserID, Valid: true}); err != nil {
					return err
				}
				return s.emitEvent(ctx, q, &events, rest.ID, "order.accepted", pgtype.UUID{Bytes: order.ID, Valid: true}, eventSession, map[string]any{
					"order_id": order.ID.String(), "reference": stringValue(order.PublicRef), "status": "accepted",
					"pickup_number": order.PickupNumber, "channel": order.Channel, "session_id": optionalUUIDPtr(eventSession),
				})
			})
			if errors.Is(txErr, layoutChanged) && attempt < 3 {
				continue
			}
			break
		}
		if txErr != nil {
			if errors.Is(txErr, layoutChanged) {
				return nil, errConflict("The table layout changed while accepting this order. Please refresh and try again.")
			}
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.customerOrderDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body customerOrderDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "rejectCustomerOrder",
		Method:      http.MethodPost,
		Path:        "/api/v1/customer-orders/{orderId}/reject",
		Summary:     "Reject a customer order before it is accepted",
		Tags:        []string{"orders"},
	}, func(ctx context.Context, input *struct {
		OrderID string `path:"orderId"`
		Body    customerOrderActionBody
	}) (*struct{ Body customerOrderDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		order, rest, err := s.loadCustomerOrderForUser(ctx, user, input.OrderID)
		if err != nil {
			return nil, err
		}
		reason := trimmed(input.Body.Reason)
		if len([]rune(reason)) > 300 {
			return nil, errUnprocessable("reason must be 300 characters or fewer")
		}
		if reason == "" {
			reason = "Rejeitado pelo restaurante"
		}
		var events []pendingEvent
		var updated sqlc.Order
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM orders WHERE id = $1 FOR UPDATE", order.ID); err != nil {
				return err
			}
			current, err := q.GetOrder(ctx, order.ID)
			if err != nil {
				return err
			}
			if current.Status == "rejected" {
				updated = current
				return nil
			}
			if current.Status != "received" {
				return errConflict("Only orders awaiting acceptance can be rejected (status: " + current.Status + ").")
			}
			updated, err = q.SetOrderStatus(ctx, sqlc.SetOrderStatusParams{ID: order.ID, Status: "rejected", RejectionReason: reason})
			if err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, rest.ID, "order.rejected", pgtype.UUID{Bytes: order.ID, Valid: true}, order.SessionID, map[string]any{
				"order_id": order.ID.String(), "reference": stringValue(order.PublicRef), "status": "rejected", "reason": reason,
			})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.customerOrderDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body customerOrderDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "collectCustomerOrder",
		Method:      http.MethodPost,
		Path:        "/api/v1/customer-orders/{orderId}/collected",
		Summary:     "Mark a paid takeaway customer order as collected",
		Tags:        []string{"orders"},
	}, func(ctx context.Context, input *struct {
		OrderID string `path:"orderId"`
	}) (*struct{ Body customerOrderDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		order, rest, err := s.loadCustomerOrderForUser(ctx, user, input.OrderID)
		if err != nil {
			return nil, err
		}
		if order.Type != "takeaway" {
			return nil, errUnprocessable("Only takeaway orders can be marked collected.")
		}
		var events []pendingEvent
		var updated sqlc.Order
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM orders WHERE id = $1 FOR UPDATE", order.ID); err != nil {
				return err
			}
			current, err := q.GetOrder(ctx, order.ID)
			if err != nil {
				return err
			}
			if current.Status == "collected" {
				updated = current
				return nil
			}
			if current.Status != "accepted" && current.Status != "preparing" && current.Status != "ready" {
				return errConflict("Only accepted, preparing or ready orders can be marked collected (status: " + current.Status + ").")
			}
			bill, err := q.GetBillByOrder(ctx, pgtype.UUID{Bytes: order.ID, Valid: true})
			if err != nil {
				return errConflict("The order has no bill yet.")
			}
			if bill.Status != "closed" && bill.PaidCents < bill.TotalCents {
				return errConflict("Record full in-store payment before marking the order collected.")
			}
			updated, err = q.SetOrderStatus(ctx, sqlc.SetOrderStatusParams{ID: order.ID, Status: "collected"})
			if err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, rest.ID, "order.collected", pgtype.UUID{Bytes: order.ID, Valid: true}, order.SessionID, map[string]any{
				"order_id": order.ID.String(), "reference": stringValue(order.PublicRef), "status": "collected",
			})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.customerOrderDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body customerOrderDTO }{Body: dto}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "noShowCustomerOrder",
		Method:      http.MethodPost,
		Path:        "/api/v1/customer-orders/{orderId}/no-show",
		Summary:     "Mark a takeaway customer order as no-show after the pickup window",
		Tags:        []string{"orders"},
	}, func(ctx context.Context, input *struct {
		OrderID string `path:"orderId"`
	}) (*struct{ Body customerOrderDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		order, _, err := s.loadCustomerOrderForUser(ctx, user, input.OrderID)
		if err != nil {
			return nil, err
		}
		if order.Type != "takeaway" {
			return nil, errUnprocessable("Only takeaway orders can be marked no-show.")
		}
		var events []pendingEvent
		var updated sqlc.Order
		txErr := s.tx(ctx, func(tx pgx.Tx, q *sqlc.Queries) error {
			if _, err := tx.Exec(ctx, "SELECT id FROM orders WHERE id = $1 FOR UPDATE", order.ID); err != nil {
				return err
			}
			current, err := q.GetOrder(ctx, order.ID)
			if err != nil {
				return err
			}
			if current.Status == "no_show" {
				updated = current
				return nil
			}
			if current.Status != "accepted" && current.Status != "preparing" && current.Status != "ready" {
				return errConflict("Only accepted, preparing or ready takeaway orders can be marked no-show (status: " + current.Status + ").")
			}
			updated, err = q.SetOrderStatus(ctx, sqlc.SetOrderStatusParams{ID: order.ID, Status: "no_show"})
			if err != nil {
				return err
			}
			return s.emitEvent(ctx, q, &events, current.RestaurantID, "order.no_show", pgtype.UUID{Bytes: order.ID, Valid: true}, order.SessionID, map[string]any{
				"order_id": order.ID.String(), "reference": stringValue(order.PublicRef), "status": "no_show",
			})
		})
		if txErr != nil {
			var he huma.StatusError
			if errors.As(txErr, &he) {
				return nil, txErr
			}
			return nil, mapDBError(txErr, "")
		}
		s.publishEvents(events)
		dto, err := s.customerOrderDetail(ctx, s.q, updated)
		if err != nil {
			return nil, errInternal(err)
		}
		return &struct{ Body customerOrderDTO }{Body: dto}, nil
	})
}

func stringValue(p *string) string {
	if p == nil {
		return ""
	}
	return *p
}

func (s *server) customerOrdersForRestaurant(ctx context.Context, q *sqlc.Queries, restID uuid.UUID, status *string) ([]customerOrderDTO, error) {
	rows, err := q.ListCustomerOrdersByRestaurant(ctx, sqlc.ListCustomerOrdersByRestaurantParams{RestaurantID: restID, Status: status})
	if err != nil {
		return nil, err
	}
	out := make([]customerOrderDTO, 0, len(rows))
	if len(rows) == 0 {
		return out, nil
	}
	orders := make([]sqlc.Order, 0, len(rows))
	orderIDs := make([]uuid.UUID, 0, len(rows))
	tableIDs := make([]uuid.UUID, 0, len(rows))
	seenTables := map[uuid.UUID]bool{}
	for _, r := range rows {
		order := sqlc.Order{
			ID: r.ID, RestaurantID: r.RestaurantID, SessionID: r.SessionID, TableID: r.TableID,
			Type: r.Type, RoundNumber: r.RoundNumber, SubmissionID: r.SubmissionID, CreatedBy: r.CreatedBy,
			PickupNumber: r.PickupNumber, Notes: r.Notes, CreatedAt: r.CreatedAt, UpdatedAt: r.UpdatedAt,
			Channel: r.Channel, CustomerName: r.CustomerName, CustomerPhone: r.CustomerPhone, CustomerEmail: r.CustomerEmail, CustomerNif: r.CustomerNif,
			PickupAt: r.PickupAt, PublicRef: r.PublicRef, Status: r.Status, RejectionReason: r.RejectionReason,
			AcceptedAt: r.AcceptedAt, CollectedAt: r.CollectedAt,
		}
		orders = append(orders, order)
		orderIDs = append(orderIDs, order.ID)
		if order.TableID.Valid {
			tid := uuid.UUID(order.TableID.Bytes)
			if !seenTables[tid] {
				seenTables[tid] = true
				tableIDs = append(tableIDs, tid)
			}
		}
	}
	itemsByOrder, modsByOrder, err := loadOrderItemsAndModifiers(ctx, q, orderIDs)
	if err != nil {
		return nil, err
	}
	tableLabels := map[uuid.UUID]string{}
	if len(tableIDs) > 0 {
		if tables, err := q.ListDiningTablesByIDs(ctx, tableIDs); err == nil {
			for _, table := range tables {
				tableLabels[table.ID] = table.Label
			}
		}
	}
	prepMinutes := 0
	if rest, err := q.GetRestaurant(ctx, restID); err == nil {
		prepMinutes = int(rest.EstimatedPrepMinutes)
	}
	billInfos, err := loadCustomerOrderBillInfos(ctx, q, orders)
	if err != nil {
		return nil, err
	}
	for i, r := range rows {
		order := orders[i]
		tableLabel := ""
		if order.TableID.Valid {
			tableLabel = tableLabels[uuid.UUID(order.TableID.Bytes)]
		}
		var billInfo *orderBillInfo
		if info, ok := billInfos[order.ID]; ok {
			billInfo = &info
		}
		dto := buildCustomerOrderDTO(order, itemsByOrder[order.ID], modsByOrder[order.ID], tableLabel, prepMinutes, billInfo)
		if r.BillID.Valid {
			id := optionalUUID(r.BillID).String()
			dto.BillID = &id
			if r.BillTotalCents != nil {
				dto.BillTotalCents = *r.BillTotalCents
			}
			if r.BillPaidCents != nil {
				dto.BillPaidCents = *r.BillPaidCents
			}
		}
		out = append(out, dto)
	}
	return out, nil
}
