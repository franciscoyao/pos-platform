package api

import (
	"context"
	"encoding/base64"
	"errors"
	"fmt"
	"net"
	"net/http"
	"regexp"
	"strings"
	"time"

	"github.com/danielgtaylor/huma/v2"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"pos-platform/backend/internal/database/sqlc"
	"pos-platform/backend/internal/printing"
)

type printerDTO struct {
	ID             string    `json:"id"`
	RestaurantID   string    `json:"restaurant_id"`
	Name           string    `json:"name"`
	ConnectionType string    `json:"connection_type"`
	IpAddress      string    `json:"ip_address"`
	Port           int       `json:"port"`
	DeviceAddress  string    `json:"device_address"`
	DeviceName     string    `json:"device_name"`
	Station        string    `json:"station"`
	PaperWidthMm   int       `json:"paper_width_mm"`
	Enabled        bool      `json:"enabled"`
	CreatedAt      time.Time `json:"created_at"`
	UpdatedAt      time.Time `json:"updated_at"`
}

type printJobDTO struct {
	ID             string     `json:"id"`
	RestaurantID   string     `json:"restaurant_id"`
	PrinterID      *string    `json:"printer_id"`
	Station        string     `json:"station"`
	JobType        string     `json:"job_type"`
	ReferenceID    *string    `json:"reference_id"`
	ReferenceLabel string     `json:"reference_label"`
	ContentText    string     `json:"content_text"`
	Status         string     `json:"status"`
	Attempts       int        `json:"attempts"`
	LastError      string     `json:"last_error"`
	LeaseExpiresAt *time.Time `json:"lease_expires_at"`
	PrintedAt      *time.Time `json:"printed_at"`
	CreatedBy      *string    `json:"created_by"`
	CreatedAt      time.Time  `json:"created_at"`
	UpdatedAt      time.Time  `json:"updated_at"`
}

type claimedPrintJobDTO struct {
	printJobDTO
	PayloadBase64         string `json:"payload_base64"`
	PrinterConnectionType string `json:"printer_connection_type"`
	PrinterIP             string `json:"printer_ip"`
	PrinterPort           int    `json:"printer_port"`
	PrinterDeviceAddress  string `json:"printer_device_address"`
	PrinterDeviceName     string `json:"printer_device_name"`
	PaperWidthMm          int    `json:"paper_width_mm"`
	PrinterName           string `json:"printer_name"`
}

func toPrinterDTO(p sqlc.Printer) printerDTO {
	connType := strings.ToLower(strings.TrimSpace(p.ConnectionType))
	if connType == "" {
		connType = "lan"
	}
	return printerDTO{
		ID:             p.ID.String(),
		RestaurantID:   p.RestaurantID.String(),
		Name:           p.Name,
		ConnectionType: connType,
		IpAddress:      p.IpAddress,
		Port:           int(p.Port),
		DeviceAddress:  p.DeviceAddress,
		DeviceName:     p.DeviceName,
		Station:        p.Station,
		PaperWidthMm:   int(p.PaperWidthMm),
		Enabled:        p.Enabled,
		CreatedAt:      p.CreatedAt,
		UpdatedAt:      p.UpdatedAt,
	}
}

func toPrintJobDTO(j sqlc.PrintJob) printJobDTO {
	return printJobDTO{
		ID:             j.ID.String(),
		RestaurantID:   j.RestaurantID.String(),
		PrinterID:      optionalUUIDPtr(j.PrinterID),
		Station:        j.Station,
		JobType:        j.JobType,
		ReferenceID:    optionalUUIDPtr(j.ReferenceID),
		ReferenceLabel: j.ReferenceLabel,
		ContentText:    j.ContentText,
		Status:         j.Status,
		Attempts:       int(j.Attempts),
		LastError:      j.LastError,
		LeaseExpiresAt: optionalTime(j.LeaseExpiresAt),
		PrintedAt:      optionalTime(j.PrintedAt),
		CreatedBy:      optionalUUIDPtr(j.CreatedBy),
		CreatedAt:      j.CreatedAt,
		UpdatedAt:      j.UpdatedAt,
	}
}

// createPrintJobIdempotent creates a print job, returning the existing job when
// the idempotency key was already used. Safe across retries and reconnects.
func (s *server) createPrintJobIdempotent(ctx context.Context, q *sqlc.Queries, params sqlc.CreatePrintJobParams) (sqlc.PrintJob, error) {
	if strings.TrimSpace(params.IdempotencyKey) == "" {
		return q.CreatePrintJob(ctx, params)
	}
	row, err := q.CreatePrintJobIdempotent(ctx, sqlc.CreatePrintJobIdempotentParams{
		RestaurantID: params.RestaurantID, PrinterID: params.PrinterID, Station: params.Station,
		JobType: params.JobType, ReferenceID: params.ReferenceID, ReferenceLabel: params.ReferenceLabel,
		ContentText: params.ContentText, Payload: params.Payload, IdempotencyKey: params.IdempotencyKey,
		CreatedBy: params.CreatedBy,
	})
	if err != nil {
		return sqlc.PrintJob{}, err
	}
	if row.RestaurantID != params.RestaurantID {
		return sqlc.PrintJob{}, errConflict("idempotency_key was already used for another restaurant.")
	}
	return sqlc.PrintJob{
		ID: row.ID, RestaurantID: row.RestaurantID, PrinterID: row.PrinterID, Station: row.Station,
		JobType: row.JobType, ReferenceID: row.ReferenceID, ReferenceLabel: row.ReferenceLabel,
		ContentText: row.ContentText, Payload: row.Payload, Status: row.Status, Attempts: row.Attempts,
		LastError: row.LastError, LeaseExpiresAt: row.LeaseExpiresAt, PrintedAt: row.PrintedAt,
		IdempotencyKey: row.IdempotencyKey, CreatedBy: row.CreatedBy, CreatedAt: row.CreatedAt, UpdatedAt: row.UpdatedAt,
	}, nil
}

type printItemInput struct {
	Quantity  int
	NamePt    string
	Modifiers []string
	Notes     string
	Course    string
	Allergens []string
}

func ticketJobType(station string) string {
	if station == "bar" {
		return "bar_ticket"
	}
	return "kitchen_ticket"
}

func ticketStationLabel(station string) string {
	switch station {
	case "kitchen":
		return "Cozinha"
	case "bar":
		return "Bar"
	case "cashier":
		return "Caixa"
	default:
		return station
	}
}

func ticketReferenceLabel(prefix, tableLabel string, pickup *int32, round int) string {
	label := prefix
	if tableLabel != "" {
		label += " - Mesa " + tableLabel
	}
	if pickup != nil {
		label += fmt.Sprintf(" - Takeaway #%d", *pickup)
	}
	if round > 0 {
		label += fmt.Sprintf(" - Rodada %d", round)
	}
	return label
}

// enqueueOrderPrintJobs creates print jobs for every enabled printer of the
// stations in an order plus a takeaway pickup slip for cashier printers. The
// jobs are persisted inside the order transaction; local devices claim and
// print them, so no printer needs to be reachable from the server.
func (s *server) enqueueOrderPrintJobs(
	ctx context.Context,
	q *sqlc.Queries,
	rest sqlc.Restaurant,
	order sqlc.Order,
	tableLabel string,
	stationOrder []string,
	stationItems map[string][]printItemInput,
	createdBy uuid.UUID,
) error {
	return s.enqueueOrderPrintJobsWithPolicy(ctx, q, rest, order, tableLabel, stationOrder, stationItems, createdBy, false)
}

// enqueueOrderPrintJobsOnRelease prints a station ticket that was held by
// automatic receiving disabled. Idempotency keys prevent a second automatic
// copy when the ticket was already printed before being held.
func (s *server) enqueueOrderPrintJobsOnRelease(
	ctx context.Context,
	q *sqlc.Queries,
	rest sqlc.Restaurant,
	order sqlc.Order,
	tableLabel string,
	station string,
	items []printItemInput,
	createdBy uuid.UUID,
) error {
	return s.enqueueOrderPrintJobsWithPolicy(ctx, q, rest, order, tableLabel, []string{station}, map[string][]printItemInput{station: items}, createdBy, true)
}

func (s *server) enqueueOrderPrintJobsWithPolicy(
	ctx context.Context,
	q *sqlc.Queries,
	rest sqlc.Restaurant,
	order sqlc.Order,
	tableLabel string,
	stationOrder []string,
	stationItems map[string][]printItemInput,
	createdBy uuid.UUID,
	allowHeld bool,
) error {
	created := pgtype.UUID{Bytes: createdBy, Valid: createdBy != uuid.Nil}
	orderRef := pgtype.UUID{Bytes: order.ID, Valid: true}
	settings, err := loadStationSettingsMap(ctx, q, rest.ID)
	if err != nil {
		return err
	}
	eligible := make([]string, 0, len(stationOrder)+1)
	eligibleSet := make(map[string]bool, len(stationOrder)+1)
	addEligible := func(station string) {
		if eligibleSet[station] {
			return
		}
		setting := settings[station]
		if !setting.AutoPrint || (!setting.AutoReceive && !allowHeld) {
			return
		}
		eligibleSet[station] = true
		eligible = append(eligible, station)
	}
	for _, station := range stationOrder {
		addEligible(station)
	}
	if order.Type == "takeaway" {
		addEligible("cashier")
	}
	if len(eligible) == 0 {
		return nil
	}
	printers, err := q.ListEnabledPrintersForStations(ctx, sqlc.ListEnabledPrintersForStationsParams{
		RestaurantID: rest.ID, Stations: eligible,
	})
	if err != nil {
		return err
	}
	printersByStation := make(map[string][]sqlc.Printer, len(eligible))
	for _, printer := range printers {
		printersByStation[printer.Station] = append(printersByStation[printer.Station], printer)
	}
	for _, station := range stationOrder {
		if !eligibleSet[station] {
			continue
		}
		items := stationItems[station]
		for _, printer := range printersByStation[station] {
			ticket := printing.TicketPrint{
				RestaurantName: rest.Name,
				Station:        station,
				TicketKind:     ticketJobType(station),
				OrderRef:       order.ID.String(),
				TableLabel:     tableLabel,
				PickupNumber:   order.PickupNumber,
				RoundNumber:    order.RoundNumber,
				CreatedAt:      order.CreatedAt,
				PaperWidthMM:   int(printer.PaperWidthMm),
			}
			for _, it := range items {
				ticket.Items = append(ticket.Items, printing.TicketLine{
					Quantity:  int32(it.Quantity),
					Name:      it.NamePt,
					Modifiers: it.Modifiers,
					Notes:     it.Notes,
					Course:    it.Course,
					Allergens: it.Allergens,
				})
			}
			payload := printing.FormatTicket(ticket)
			label := ticketReferenceLabel(ticketStationLabel(station), tableLabel, order.PickupNumber, int(order.RoundNumber))
			if _, err := s.createPrintJobIdempotent(ctx, q, sqlc.CreatePrintJobParams{
				RestaurantID:   rest.ID,
				PrinterID:      pgtype.UUID{Bytes: printer.ID, Valid: true},
				Station:        station,
				JobType:        ticketJobType(station),
				ReferenceID:    orderRef,
				ReferenceLabel: label,
				ContentText:    label,
				Payload:        payload,
				IdempotencyKey: fmt.Sprintf("order:%s:%s:%s", order.ID, station, printer.ID),
				CreatedBy:      created,
			}); err != nil {
				return err
			}
		}
	}
	if order.Type != "takeaway" || !eligibleSet["cashier"] {
		return nil
	}
	cashiers := printersByStation["cashier"]
	if len(cashiers) == 0 {
		return nil
	}
	var allItems []printing.TicketLine
	seen := map[string]bool{}
	for _, station := range stationOrder {
		if seen[station] {
			continue
		}
		seen[station] = true
		for _, it := range stationItems[station] {
			allItems = append(allItems, printing.TicketLine{
				Quantity:  int32(it.Quantity),
				Name:      it.NamePt,
				Modifiers: it.Modifiers,
				Notes:     it.Notes,
				Course:    it.Course,
				Allergens: it.Allergens,
			})
		}
	}
	for _, printer := range cashiers {
		ticket := printing.TicketPrint{
			RestaurantName: rest.Name,
			Station:        "cashier",
			TicketKind:     "takeaway_ticket",
			OrderRef:       order.ID.String(),
			PickupNumber:   order.PickupNumber,
			RoundNumber:    order.RoundNumber,
			CreatedAt:      order.CreatedAt,
			Items:          allItems,
			PaperWidthMM:   int(printer.PaperWidthMm),
		}
		payload := printing.FormatTicket(ticket)
		label := ticketReferenceLabel("Takeaway", "", order.PickupNumber, int(order.RoundNumber))
		if _, err := s.createPrintJobIdempotent(ctx, q, sqlc.CreatePrintJobParams{
			RestaurantID:   rest.ID,
			PrinterID:      pgtype.UUID{Bytes: printer.ID, Valid: true},
			Station:        "cashier",
			JobType:        "takeaway_ticket",
			ReferenceID:    orderRef,
			ReferenceLabel: label,
			ContentText:    label,
			Payload:        payload,
			IdempotencyKey: fmt.Sprintf("order:%s:takeaway:%s", order.ID, printer.ID),
			CreatedBy:      created,
		}); err != nil {
			return err
		}
	}
	return nil
}

var hostnamePattern = regexp.MustCompile(`^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?)*$`)

func printerTargetDescription(p sqlc.Printer) string {
	switch strings.ToLower(strings.TrimSpace(p.ConnectionType)) {
	case "wifi":
		return fmt.Sprintf("Wi-Fi %s:%d", p.IpAddress, p.Port)
	case "bluetooth":
		if strings.TrimSpace(p.DeviceName) != "" {
			return "Bluetooth " + p.DeviceName
		}
		return "Bluetooth " + p.DeviceAddress
	case "usb":
		return "USB " + p.DeviceName
	default:
		return fmt.Sprintf("LAN %s:%d", p.IpAddress, p.Port)
	}
}

func normalizePrinterConnectionType(raw string) string {
	ct := strings.ToLower(strings.TrimSpace(raw))
	if ct == "" {
		return "lan"
	}
	return ct
}

func validatePrinterFields(name, connectionType, ipAddress string, port int, deviceAddress, deviceName, station string, paperWidth int) error {
	if strings.TrimSpace(name) == "" {
		return errors.New("name is required")
	}
	if len([]rune(name)) > 80 {
		return errors.New("name must be 80 characters or fewer")
	}
	switch connectionType {
	case "lan", "wifi":
		if net.ParseIP(ipAddress) == nil && !hostnamePattern.MatchString(ipAddress) {
			return errors.New("ip_address must be a valid IPv4/IPv6 address or hostname")
		}
		if port < 1 || port > 65535 {
			return errors.New("port must be between 1 and 65535")
		}
	case "bluetooth":
		if strings.TrimSpace(deviceAddress) == "" {
			return errors.New("device_address is required for bluetooth printers")
		}
		if port < 0 || port > 65535 {
			return errors.New("port must be between 1 and 65535")
		}
	case "usb":
		if strings.TrimSpace(deviceName) == "" {
			return errors.New("device_name is required for usb printers")
		}
		if port < 0 || port > 65535 {
			return errors.New("port must be between 1 and 65535")
		}
	default:
		return errors.New("connection_type must be 'lan', 'wifi', 'bluetooth' or 'usb'")
	}
	if station != "kitchen" && station != "bar" && station != "cashier" {
		return errors.New("station must be 'kitchen', 'bar' or 'cashier'")
	}
	if paperWidth != 58 && paperWidth != 80 {
		return errors.New("paper_width_mm must be 58 or 80")
	}
	return nil
}

func (s *server) registerPrinting(h huma.API) {
	huma.Register(h, huma.Operation{
		OperationID: "listPrinters",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/printers",
		Summary:     "List configured printers for a restaurant",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []printerDTO }, error) {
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
		rows, err := s.q.ListPrintersByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]printerDTO, 0, len(rows))
		for _, p := range rows {
			out = append(out, toPrinterDTO(p))
		}
		return &struct{ Body []printerDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "createPrinter",
		Method:        http.MethodPost,
		Path:          "/api/v1/restaurants/{restaurantId}/printers",
		Summary:       "Configure an ESC/POS printer (LAN, Wi-Fi, Bluetooth or USB)",
		Tags:          []string{"printing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			Name           string `json:"name"`
			ConnectionType string `json:"connection_type"`
			IpAddress      string `json:"ip_address"`
			Port           int    `json:"port"`
			DeviceAddress  string `json:"device_address"`
			DeviceName     string `json:"device_name"`
			Station        string `json:"station"`
			PaperWidthMm   int    `json:"paper_width_mm"`
			Enabled        *bool  `json:"enabled"`
		}
	}) (*struct{ Body printerDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		restID, err := parseUUID(input.RestaurantID, "restaurantId")
		if err != nil {
			return nil, err
		}
		body := input.Body
		body.Name = trimmed(body.Name)
		body.ConnectionType = normalizePrinterConnectionType(body.ConnectionType)
		body.IpAddress = trimmed(body.IpAddress)
		body.DeviceAddress = trimmed(body.DeviceAddress)
		body.DeviceName = trimmed(body.DeviceName)
		body.Station = strings.ToLower(trimmed(body.Station))
		if body.Port == 0 {
			body.Port = 9100
		}
		if body.PaperWidthMm == 0 {
			body.PaperWidthMm = 80
		}
		if err := validatePrinterFields(body.Name, body.ConnectionType, body.IpAddress, body.Port, body.DeviceAddress, body.DeviceName, body.Station, body.PaperWidthMm); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		if _, err := s.authorizeRestaurant(ctx, user, restID, stationManageRoles(body.Station)...); err != nil {
			return nil, err
		}
		enabled := true
		if body.Enabled != nil {
			enabled = *body.Enabled
		}
		printer, err := s.q.CreatePrinter(ctx, sqlc.CreatePrinterParams{
			RestaurantID:   restID,
			Name:           body.Name,
			ConnectionType: body.ConnectionType,
			IpAddress:      body.IpAddress,
			Port:           int32(body.Port),
			DeviceAddress:  body.DeviceAddress,
			DeviceName:     body.DeviceName,
			Station:        body.Station,
			PaperWidthMm:   int32(body.PaperWidthMm),
			Enabled:        enabled,
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body printerDTO }{Body: toPrinterDTO(printer)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "updatePrinter",
		Method:      http.MethodPut,
		Path:        "/api/v1/printers/{printerId}",
		Summary:     "Update a printer configuration",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		PrinterID string `path:"printerId"`
		Body      struct {
			Name           string `json:"name"`
			ConnectionType string `json:"connection_type"`
			IpAddress      string `json:"ip_address"`
			Port           int    `json:"port"`
			DeviceAddress  string `json:"device_address"`
			DeviceName     string `json:"device_name"`
			Station        string `json:"station"`
			PaperWidthMm   int    `json:"paper_width_mm"`
			Enabled        *bool  `json:"enabled"`
		}
	}) (*struct{ Body printerDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		printerID, err := parseUUID(input.PrinterID, "printerId")
		if err != nil {
			return nil, err
		}
		existing, err := s.q.GetPrinter(ctx, printerID)
		if err != nil {
			return nil, mapDBError(err, "printer not found")
		}
		body := input.Body
		body.Name = trimmed(body.Name)
		if strings.TrimSpace(body.ConnectionType) == "" {
			body.ConnectionType = normalizePrinterConnectionType(existing.ConnectionType)
		} else {
			body.ConnectionType = normalizePrinterConnectionType(body.ConnectionType)
		}
		body.IpAddress = trimmed(body.IpAddress)
		body.DeviceAddress = trimmed(body.DeviceAddress)
		body.DeviceName = trimmed(body.DeviceName)
		body.Station = strings.ToLower(trimmed(body.Station))
		if body.Port == 0 {
			body.Port = 9100
		}
		if body.PaperWidthMm == 0 {
			body.PaperWidthMm = int(existing.PaperWidthMm)
		}
		if err := validatePrinterFields(body.Name, body.ConnectionType, body.IpAddress, body.Port, body.DeviceAddress, body.DeviceName, body.Station, body.PaperWidthMm); err != nil {
			return nil, errUnprocessable(err.Error())
		}
		if _, err := s.authorizeRestaurant(ctx, user, existing.RestaurantID, stationManageRoles(existing.Station)...); err != nil {
			return nil, err
		}
		if body.Station != existing.Station {
			if _, err := s.authorizeRestaurant(ctx, user, existing.RestaurantID, stationManageRoles(body.Station)...); err != nil {
				return nil, err
			}
		}
		enabled := existing.Enabled
		if body.Enabled != nil {
			enabled = *body.Enabled
		}
		updated, err := s.q.UpdatePrinter(ctx, sqlc.UpdatePrinterParams{
			ID:             printerID,
			Name:           body.Name,
			ConnectionType: body.ConnectionType,
			IpAddress:      body.IpAddress,
			Port:           int32(body.Port),
			DeviceAddress:  body.DeviceAddress,
			DeviceName:     body.DeviceName,
			Station:        body.Station,
			PaperWidthMm:   int32(body.PaperWidthMm),
			Enabled:        enabled,
		})
		if err != nil {
			return nil, mapDBError(err, "printer not found")
		}
		return &struct{ Body printerDTO }{Body: toPrinterDTO(updated)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "setPrinterEnabled",
		Method:      http.MethodPut,
		Path:        "/api/v1/printers/{printerId}/enabled",
		Summary:     "Enable or disable a printer",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		PrinterID string `path:"printerId"`
		Body      struct {
			Enabled bool `json:"enabled"`
		}
	}) (*struct{ Body printerDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		printerID, err := parseUUID(input.PrinterID, "printerId")
		if err != nil {
			return nil, err
		}
		existing, err := s.q.GetPrinter(ctx, printerID)
		if err != nil {
			return nil, mapDBError(err, "printer not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, existing.RestaurantID, stationManageRoles(existing.Station)...); err != nil {
			return nil, err
		}
		updated, err := s.q.SetPrinterEnabled(ctx, sqlc.SetPrinterEnabledParams{ID: printerID, Enabled: input.Body.Enabled})
		if err != nil {
			return nil, mapDBError(err, "printer not found")
		}
		return &struct{ Body printerDTO }{Body: toPrinterDTO(updated)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "deletePrinter",
		Method:      http.MethodDelete,
		Path:        "/api/v1/printers/{printerId}",
		Summary:     "Remove a printer configuration",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		PrinterID string `path:"printerId"`
	}) (*struct{}, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		printerID, err := parseUUID(input.PrinterID, "printerId")
		if err != nil {
			return nil, err
		}
		existing, err := s.q.GetPrinter(ctx, printerID)
		if err != nil {
			return nil, mapDBError(err, "printer not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, existing.RestaurantID, stationManageRoles(existing.Station)...); err != nil {
			return nil, err
		}
		if err := s.q.DeletePrinter(ctx, printerID); err != nil {
			return nil, errInternal(err)
		}
		return &struct{}{}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "printTestPage",
		Method:        http.MethodPost,
		Path:          "/api/v1/printers/{printerId}/test",
		Summary:       "Queue a test page for a printer (printed by the local print worker)",
		Tags:          []string{"printing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		PrinterID string `path:"printerId"`
		Body      struct {
			IdempotencyKey string `json:"idempotency_key"`
		}
	}) (*struct{ Body printJobDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		printerID, err := parseUUID(input.PrinterID, "printerId")
		if err != nil {
			return nil, err
		}
		printer, err := s.q.GetPrinter(ctx, printerID)
		if err != nil {
			return nil, mapDBError(err, "printer not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, printer.RestaurantID, stationManageRoles(printer.Station)...); err != nil {
			return nil, err
		}
		rest, err := s.q.GetRestaurant(ctx, printer.RestaurantID)
		if err != nil {
			return nil, mapDBError(err, "restaurant not found")
		}
		payload := printing.FormatTestPage(printer.Name, rest.Name, int(printer.PaperWidthMm))
		key := trimmed(input.Body.IdempotencyKey)
		if key == "" {
			key = "test:" + printer.ID.String() + ":" + uuid.NewString()
		}
		job, err := s.createPrintJobIdempotent(ctx, s.q, sqlc.CreatePrintJobParams{
			RestaurantID:   printer.RestaurantID,
			PrinterID:      pgtype.UUID{Bytes: printer.ID, Valid: true},
			Station:        printer.Station,
			JobType:        "test",
			ReferenceLabel: "Página de teste - " + printer.Name,
			ContentText:    "Página de teste para " + printer.Name + " (" + printerTargetDescription(printer) + ")",
			Payload:        payload,
			IdempotencyKey: key,
			CreatedBy:      pgtype.UUID{Bytes: user.UserID, Valid: true},
		})
		if err != nil {
			return nil, mapDBError(err, "")
		}
		return &struct{ Body printJobDTO }{Body: toPrintJobDTO(job)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "listPrintJobs",
		Method:      http.MethodGet,
		Path:        "/api/v1/restaurants/{restaurantId}/print-jobs",
		Summary:     "List recent print jobs and their status",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
	}) (*struct{ Body []printJobDTO }, error) {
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
		if err := s.q.ExpireStalePrintJobs(ctx); err != nil {
			return nil, errInternal(err)
		}
		rows, err := s.q.ListPrintJobsByRestaurant(ctx, restID)
		if err != nil {
			return nil, errInternal(err)
		}
		out := make([]printJobDTO, 0, len(rows))
		for _, j := range rows {
			out = append(out, toPrintJobDTO(j))
		}
		return &struct{ Body []printJobDTO }{Body: out}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "claimPrintJob",
		Method:      http.MethodPost,
		Path:        "/api/v1/restaurants/{restaurantId}/print-jobs/claim",
		Summary:     "Atomically claim the next pending print job for a local print worker",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		RestaurantID string `path:"restaurantId"`
		Body         struct {
			PrinterID string `json:"printer_id"`
			Station   string `json:"station"`
		}
	}) (*struct {
		Body struct {
			Job *claimedPrintJobDTO `json:"job"`
		}
	}, error) {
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
		params := sqlc.ClaimNextPrintJobParams{RestaurantID: restID}
		if trimmed(input.Body.PrinterID) != "" {
			printerID, err := parseUUID(input.Body.PrinterID, "printer_id")
			if err != nil {
				return nil, err
			}
			printer, err := s.q.GetPrinter(ctx, printerID)
			if err != nil || printer.RestaurantID != restID {
				return nil, errUnprocessable("printer_id does not belong to this restaurant")
			}
			params.PrinterID = pgtype.UUID{Bytes: printerID, Valid: true}
		}
		if station := strings.ToLower(trimmed(input.Body.Station)); station != "" {
			if station != "kitchen" && station != "bar" && station != "cashier" {
				return nil, errUnprocessable("station must be 'kitchen', 'bar' or 'cashier'")
			}
			params.Station = &station
		}
		if err := s.q.ExpireStalePrintJobs(ctx); err != nil {
			return nil, errInternal(err)
		}
		out := &struct {
			Body struct {
				Job *claimedPrintJobDTO `json:"job"`
			}
		}{}
		job, err := s.q.ClaimNextPrintJob(ctx, params)
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				return out, nil
			}
			return nil, errInternal(err)
		}
		claimed := &claimedPrintJobDTO{
			printJobDTO:   toPrintJobDTO(job),
			PayloadBase64: base64.StdEncoding.EncodeToString(job.Payload),
		}
		if job.PrinterID.Valid {
			if printer, err := s.q.GetPrinter(ctx, uuid.UUID(job.PrinterID.Bytes)); err == nil {
				claimed.PrinterConnectionType = normalizePrinterConnectionType(printer.ConnectionType)
				claimed.PrinterIP = printer.IpAddress
				claimed.PrinterPort = int(printer.Port)
				claimed.PrinterDeviceAddress = printer.DeviceAddress
				claimed.PrinterDeviceName = printer.DeviceName
				claimed.PaperWidthMm = int(printer.PaperWidthMm)
				claimed.PrinterName = printer.Name
			}
		}
		out.Body.Job = claimed
		return out, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "completePrintJob",
		Method:      http.MethodPost,
		Path:        "/api/v1/print-jobs/{jobId}/complete",
		Summary:     "Report the outcome of a claimed print job",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		JobID string `path:"jobId"`
		Body  struct {
			Status string `json:"status"`
			Error  string `json:"error"`
		}
	}) (*struct{ Body printJobDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		jobID, err := parseUUID(input.JobID, "jobId")
		if err != nil {
			return nil, err
		}
		job, err := s.q.GetPrintJob(ctx, jobID)
		if err != nil {
			return nil, mapDBError(err, "print job not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, job.RestaurantID); err != nil {
			return nil, err
		}
		status := strings.ToLower(trimmed(input.Body.Status))
		if status != "printed" && status != "failed" && status != "needs_review" {
			return nil, errUnprocessable("status must be 'printed', 'failed' or 'needs_review'")
		}
		lastError := trimmed(input.Body.Error)
		if status == "printed" {
			lastError = ""
		}
		if status == "failed" && lastError == "" {
			lastError = "Printer reported a failure"
		}
		if status == "needs_review" && lastError == "" {
			lastError = "Print result could not be confirmed; inspect the printer before retrying"
		}
		updated, err := s.q.CompletePrintJob(ctx, sqlc.CompletePrintJobParams{ID: jobID, Status: status, LastError: lastError})
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				return nil, errConflict("Only processing print jobs can be completed.")
			}
			return nil, errInternal(err)
		}
		return &struct{ Body printJobDTO }{Body: toPrintJobDTO(updated)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "retryPrintJob",
		Method:      http.MethodPost,
		Path:        "/api/v1/print-jobs/{jobId}/retry",
		Summary:     "Manually re-queue a failed or needs-review print job",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		JobID string `path:"jobId"`
	}) (*struct{ Body printJobDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		jobID, err := parseUUID(input.JobID, "jobId")
		if err != nil {
			return nil, err
		}
		job, err := s.q.GetPrintJob(ctx, jobID)
		if err != nil {
			return nil, mapDBError(err, "print job not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, job.RestaurantID); err != nil {
			return nil, err
		}
		if job.Status == "pending" {
			return &struct{ Body printJobDTO }{Body: toPrintJobDTO(job)}, nil
		}
		if job.Status == "processing" {
			return nil, errConflict("This print job is currently being processed by a device.")
		}
		updated, err := s.q.RetryPrintJob(ctx, jobID)
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				return nil, errConflict("Only failed or needs-review jobs can be retried.")
			}
			return nil, errInternal(err)
		}
		return &struct{ Body printJobDTO }{Body: toPrintJobDTO(updated)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID: "resolvePrintJob",
		Method:      http.MethodPost,
		Path:        "/api/v1/print-jobs/{jobId}/resolve",
		Summary:     "Record staff review of an uncertain or failed print job",
		Tags:        []string{"printing"},
	}, func(ctx context.Context, input *struct {
		JobID string `path:"jobId"`
		Body  struct {
			Status string `json:"status"`
			Note   string `json:"note"`
		}
	}) (*struct{ Body printJobDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		jobID, err := parseUUID(input.JobID, "jobId")
		if err != nil {
			return nil, err
		}
		job, err := s.q.GetPrintJob(ctx, jobID)
		if err != nil {
			return nil, mapDBError(err, "print job not found")
		}
		if _, err := s.authorizeRestaurant(ctx, user, job.RestaurantID, kdsRoles...); err != nil {
			return nil, err
		}
		status := strings.ToLower(trimmed(input.Body.Status))
		if status != "printed" && status != "failed" {
			return nil, errUnprocessable("status must be 'printed' or 'failed'")
		}
		note := trimmed(input.Body.Note)
		if status == "printed" {
			note = ""
		} else if note == "" {
			note = "Staff reviewed the job and confirmed it did not print"
		}
		updated, err := s.q.ResolvePrintJob(ctx, sqlc.ResolvePrintJobParams{ID: jobID, Status: status, LastError: note})
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				return nil, errConflict("Only failed or needs-review jobs can be resolved.")
			}
			return nil, errInternal(err)
		}
		return &struct{ Body printJobDTO }{Body: toPrintJobDTO(updated)}, nil
	})

	huma.Register(h, huma.Operation{
		OperationID:   "reprintTicket",
		Method:        http.MethodPost,
		Path:          "/api/v1/kds/tickets/{ticketId}/reprint",
		Summary:       "Queue a reprint of a KDS ticket to its station printer",
		Tags:          []string{"printing"},
		DefaultStatus: http.StatusCreated,
	}, func(ctx context.Context, input *struct {
		TicketID string `path:"ticketId"`
		Body     struct {
			IdempotencyKey string `json:"idempotency_key"`
		}
	}) (*struct{ Body []printJobDTO }, error) {
		user, err := s.requireAuth(ctx)
		if err != nil {
			return nil, err
		}
		ticket, err := s.loadTicketForUser(ctx, user, input.TicketID, kdsRoles...)
		if err != nil {
			return nil, err
		}
		dto, err := s.kdsTicket(ctx, s.q, ticket.ID)
		if err != nil {
			return nil, errInternal(err)
		}
		rest, err := s.q.GetRestaurant(ctx, ticket.RestaurantID)
		if err != nil {
			return nil, mapDBError(err, "restaurant not found")
		}
		printers, err := s.q.ListEnabledPrintersForStation(ctx, sqlc.ListEnabledPrintersForStationParams{
			RestaurantID: ticket.RestaurantID, Station: ticket.Station,
		})
		if err != nil {
			return nil, errInternal(err)
		}
		if len(printers) == 0 {
			return nil, errUnprocessable("No enabled printer is configured for the " + ticket.Station + " station.")
		}
		key := trimmed(input.Body.IdempotencyKey)
		suffix := key
		if suffix == "" {
			suffix = uuid.NewString()
		}
		out := make([]printJobDTO, 0, len(printers))
		for _, printer := range printers {
			tp := printing.TicketPrint{
				RestaurantName: rest.Name,
				Station:        dto.Station,
				TicketKind:     ticketJobType(dto.Station),
				OrderRef:       dto.OrderID,
				TableLabel:     dto.TableLabel,
				PickupNumber:   dto.PickupNumber,
				RoundNumber:    int32(dto.RoundNumber),
				CreatedAt:      dto.OrderCreatedAt,
				PaperWidthMM:   int(printer.PaperWidthMm),
				Reprint:        true,
			}
			for _, it := range dto.Items {
				line := printing.TicketLine{
					Quantity:  int32(it.Quantity),
					Name:      it.NamePt,
					Notes:     it.Notes,
					Course:    it.Course,
					Allergens: it.Allergens,
				}
				for _, m := range it.Modifiers {
					text := m.OptionNamePt
					if m.PriceAdjustmentCents != 0 {
						text = m.GroupNamePt + ": " + m.OptionNamePt
					}
					line.Modifiers = append(line.Modifiers, text)
				}
				tp.Items = append(tp.Items, line)
			}
			label := ticketReferenceLabel(ticketStationLabel(dto.Station), dto.TableLabel, dto.PickupNumber, dto.RoundNumber) + " - Reimpressão"
			job, err := s.createPrintJobIdempotent(ctx, s.q, sqlc.CreatePrintJobParams{
				RestaurantID:   ticket.RestaurantID,
				PrinterID:      pgtype.UUID{Bytes: printer.ID, Valid: true},
				Station:        dto.Station,
				JobType:        ticketJobType(dto.Station),
				ReferenceID:    pgtype.UUID{Bytes: ticket.ID, Valid: true},
				ReferenceLabel: label,
				ContentText:    label,
				Payload:        printing.FormatTicket(tp),
				IdempotencyKey: "reprint:" + ticket.ID.String() + ":" + printer.ID.String() + ":" + suffix,
				CreatedBy:      pgtype.UUID{Bytes: user.UserID, Valid: true},
			})
			if err != nil {
				return nil, mapDBError(err, "")
			}
			out = append(out, toPrintJobDTO(job))
		}
		return &struct{ Body []printJobDTO }{Body: out}, nil
	})
}
