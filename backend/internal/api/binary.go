package api

import (
	"errors"
	"io"
	"net/http"
	"sort"
	"strconv"
	"strings"

	"github.com/danielgtaylor/huma/v2"
	"github.com/go-chi/chi/v5"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"pos-platform/backend/internal/database/sqlc"
	"pos-platform/backend/internal/qr"
)

const maxPhotoBytes = 5 << 20

func (s *server) binaryReady(w http.ResponseWriter) bool {
	if s.pool == nil || s.q == nil {
		writeProblem(w, http.StatusServiceUnavailable, "Service Unavailable", "database is not configured")
		return false
	}
	return true
}

func (s *server) registerBinaryRoutes(router chi.Router) {
	router.Get("/api/v1/products/{productId}/photo", s.handleGetProductPhoto)
	router.Put("/api/v1/products/{productId}/photo", s.handlePutProductPhoto)
	router.Delete("/api/v1/products/{productId}/photo", s.handleDeleteProductPhoto)
	router.Get("/api/v1/public/restaurants/{restaurantId}/logo", s.handleGetRestaurantMedia("logo"))
	router.Get("/api/v1/public/restaurants/{restaurantId}/cover", s.handleGetRestaurantMedia("cover"))
	router.Put("/api/v1/restaurants/{restaurantId}/logo", s.handlePutRestaurantMedia("logo"))
	router.Put("/api/v1/restaurants/{restaurantId}/cover", s.handlePutRestaurantMedia("cover"))
	router.Delete("/api/v1/restaurants/{restaurantId}/logo", s.handleDeleteRestaurantMedia("logo"))
	router.Delete("/api/v1/restaurants/{restaurantId}/cover", s.handleDeleteRestaurantMedia("cover"))
	router.Get("/api/v1/tables/{tableId}/qr.png", s.handleTableQRPNG)
	router.Get("/api/v1/tables/{tableId}/qr.pdf", s.handleTableQRPDF)
	router.Get("/api/v1/restaurants/{restaurantId}/qr-codes.pdf", s.handleRestaurantQRPDF)
	router.Get("/api/v1/restaurants/{restaurantId}/qr-codes.zip", s.handleRestaurantQRZIP)
}

func (s *server) productAdmin(w http.ResponseWriter, r *http.Request, rawProductID string) (sqlc.GetProductRow, bool) {
	user := authFrom(r.Context())
	if user == nil {
		writeProblem(w, http.StatusUnauthorized, "Unauthorized", "Authentication is required.")
		return sqlc.GetProductRow{}, false
	}
	productID, err := parseUUID(rawProductID, "productId")
	if err != nil {
		writeProblem(w, http.StatusBadRequest, "Bad Request", "productId must be a valid UUID.")
		return sqlc.GetProductRow{}, false
	}
	product, err := s.q.GetProduct(r.Context(), productID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			writeProblem(w, http.StatusNotFound, "Not Found", "product not found")
			return sqlc.GetProductRow{}, false
		}
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
		return sqlc.GetProductRow{}, false
	}
	menu, err := s.q.GetMenu(r.Context(), product.MenuID)
	if err != nil {
		writeProblem(w, http.StatusNotFound, "Not Found", "menu not found")
		return sqlc.GetProductRow{}, false
	}
	if _, err := s.authorizeRestaurant(r.Context(), user, menu.RestaurantID, adminRole...); err != nil {
		writeAuthError(w, err)
		return sqlc.GetProductRow{}, false
	}
	return product, true
}

func writeAuthError(w http.ResponseWriter, err error) {
	var he huma.StatusError
	if errors.As(err, &he) {
		status := he.GetStatus()
		writeProblem(w, status, http.StatusText(status), he.Error())
		return
	}
	writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
}

func writeImageResponse(w http.ResponseWriter, r *http.Request, data []byte, contentType string, thumbData []byte, thumbContentType string) {
	body := data
	if r.URL.Query().Get("size") == "thumb" && len(thumbData) > 0 && thumbContentType != "" {
		body = thumbData
		contentType = thumbContentType
	}
	w.Header().Set("Content-Type", contentType)
	w.Header().Set("Cache-Control", "public, max-age=3600")
	w.Header().Set("Content-Length", strconv.Itoa(len(body)))
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write(body)
}

func (s *server) handleGetProductPhoto(w http.ResponseWriter, r *http.Request) {
	if !s.binaryReady(w) {
		return
	}
	productID, err := parseUUID(chi.URLParam(r, "productId"), "productId")
	if err != nil {
		writeProblem(w, http.StatusBadRequest, "Bad Request", "productId must be a valid UUID.")
		return
	}
	if strings.EqualFold(r.URL.Query().Get("source"), "published") {
		product, err := s.q.GetProduct(r.Context(), productID)
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				writeProblem(w, http.StatusNotFound, "Not Found", "photo not found")
				return
			}
			writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
			return
		}
		menu, err := s.q.GetMenu(r.Context(), product.MenuID)
		if err != nil || menu.Status != "published" {
			writeProblem(w, http.StatusNotFound, "Not Found", "photo not found")
			return
		}
		rest, err := s.q.GetRestaurant(r.Context(), menu.RestaurantID)
		if err != nil || rest.ArchivedAt.Valid || !rest.WebsitePublished {
			writeProblem(w, http.StatusNotFound, "Not Found", "photo not found")
			return
		}
		snap, err := loadPublishedMenuSnapshot(r.Context(), s.q, menu)
		if err != nil {
			writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
			return
		}
		photo := snapshotPhotoForProduct(snap, productID)
		if photo == nil {
			writeProblem(w, http.StatusNotFound, "Not Found", "photo not found")
			return
		}
		writeImageResponse(w, r, photo.Data, photo.ContentType, photo.ThumbData, photo.ThumbContentType)
		return
	}
	photo, err := s.q.GetProductPhoto(r.Context(), productID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			writeProblem(w, http.StatusNotFound, "Not Found", "photo not found")
			return
		}
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
		return
	}
	writeImageResponse(w, r, photo.Data, photo.ContentType, photo.ThumbData, photo.ThumbContentType)
}

func (s *server) handlePutProductPhoto(w http.ResponseWriter, r *http.Request) {
	if !s.binaryReady(w) {
		return
	}
	product, ok := s.productAdmin(w, r, chi.URLParam(r, "productId"))
	if !ok {
		return
	}
	data, err := io.ReadAll(io.LimitReader(r.Body, maxPhotoBytes+1))
	if err != nil {
		writeProblem(w, http.StatusBadRequest, "Bad Request", "could not read photo data")
		return
	}
	if len(data) == 0 {
		writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Entity", "photo data is required")
		return
	}
	if len(data) > maxPhotoBytes {
		writeProblem(w, http.StatusRequestEntityTooLarge, "Request Entity Too Large", "photo must be 5 MB or smaller")
		return
	}
	contentType := strings.ToLower(strings.TrimSpace(strings.Split(r.Header.Get("Content-Type"), ";")[0]))
	switch contentType {
	case "image/jpeg", "image/png", "image/webp":
	default:
		contentType = http.DetectContentType(data)
	}
	if contentType == "image/jpeg" || contentType == "image/jpg" {
		contentType = "image/jpeg"
	}
	if contentType != "image/jpeg" && contentType != "image/png" && contentType != "image/webp" {
		writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Entity", "photo must be a JPEG, PNG or WebP image")
		return
	}
	params := sqlc.UpsertProductPhotoParams{
		ID: product.ID, ContentType: contentType, Data: data,
	}
	if processed, ok := optimizeImage(data, contentType, productImageConfig); ok {
		params.ContentType = processed.ContentType
		params.Data = processed.Data
		params.ThumbContentType = processed.ThumbContentType
		params.ThumbData = processed.ThumbData
		params.Width = int32(processed.Width)
		params.Height = int32(processed.Height)
	}
	if err := s.q.UpsertProductPhoto(r.Context(), params); err != nil {
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"product_id":       product.ID.String(),
		"has_photo":        true,
		"size_bytes":       len(params.Data),
		"thumb_size_bytes": len(params.ThumbData),
		"width":            int(params.Width),
		"height":           int(params.Height),
	})
}

func (s *server) handleDeleteProductPhoto(w http.ResponseWriter, r *http.Request) {
	if !s.binaryReady(w) {
		return
	}
	product, ok := s.productAdmin(w, r, chi.URLParam(r, "productId"))
	if !ok {
		return
	}
	if err := s.q.DeleteProductPhoto(r.Context(), product.ID); err != nil {
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}

func (s *server) tableForQR(w http.ResponseWriter, r *http.Request) (sqlc.DiningTable, sqlc.Restaurant, bool) {
	tableID, err := parseUUID(chi.URLParam(r, "tableId"), "tableId")
	if err != nil {
		writeProblem(w, http.StatusBadRequest, "Bad Request", "tableId must be a valid UUID.")
		return sqlc.DiningTable{}, sqlc.Restaurant{}, false
	}
	table, err := s.q.GetDiningTable(r.Context(), tableID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			writeProblem(w, http.StatusNotFound, "Not Found", "table not found")
			return sqlc.DiningTable{}, sqlc.Restaurant{}, false
		}
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
		return sqlc.DiningTable{}, sqlc.Restaurant{}, false
	}
	rest, err := s.q.GetRestaurant(r.Context(), table.RestaurantID)
	if err != nil {
		writeProblem(w, http.StatusNotFound, "Not Found", "restaurant not found")
		return sqlc.DiningTable{}, sqlc.Restaurant{}, false
	}
	return table, rest, true
}

func (s *server) handleTableQRPNG(w http.ResponseWriter, r *http.Request) {
	if !s.binaryReady(w) {
		return
	}
	table, rest, ok := s.tableForQR(w, r)
	if !ok {
		return
	}
	size := 512
	if raw := strings.TrimSpace(r.URL.Query().Get("size")); raw != "" {
		if parsed, err := strconv.Atoi(raw); err == nil && parsed >= 128 && parsed <= 1024 {
			size = parsed
		}
	}
	payload := qr.Payload(s.customerBaseURLFor(rest.Name), rest.ID.String(), table.QrToken.String())
	png, err := qr.PNG(payload, size)
	if err != nil {
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "could not render QR code")
		return
	}
	w.Header().Set("Content-Type", "image/png")
	w.Header().Set("Content-Disposition", `inline; filename="table-qr.png"`)
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write(png)
}

func (s *server) singleTableQR(table sqlc.DiningTable, zoneName, baseURL string) (qr.TableQR, error) {
	payload := qr.Payload(baseURL, table.RestaurantID.String(), table.QrToken.String())
	png, err := qr.PNG(payload, 512)
	if err != nil {
		return qr.TableQR{}, err
	}
	return qr.TableQR{
		TableID:    table.ID.String(),
		TableLabel: table.Label,
		ZoneName:   zoneName,
		Capacity:   table.Capacity,
		QRToken:    table.QrToken.String(),
		Payload:    payload,
		PNGBytes:   png,
	}, nil
}

func (s *server) handleTableQRPDF(w http.ResponseWriter, r *http.Request) {
	if !s.binaryReady(w) {
		return
	}
	table, rest, ok := s.tableForQR(w, r)
	if !ok {
		return
	}
	zoneName := ""
	if zone, err := s.q.GetZone(r.Context(), table.ZoneID); err == nil {
		zoneName = zone.Name
	}
	baseURL := s.customerBaseURLFor(rest.Name)
	tq, err := s.singleTableQR(table, zoneName, baseURL)
	if err != nil {
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "could not render QR code")
		return
	}
	pdf, err := qr.PDFSheet(rest.Name, rest.ID.String(), baseURL, []qr.TableQR{tq})
	if err != nil {
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "could not render PDF")
		return
	}
	w.Header().Set("Content-Type", "application/pdf")
	w.Header().Set("Content-Disposition", `inline; filename="table-qr.pdf"`)
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write(pdf)
}

func (s *server) restaurantQRTables(w http.ResponseWriter, r *http.Request, rawRestaurantID string) (sqlc.Restaurant, []qr.TableQR, bool, error) {
	restID, err := parseUUID(rawRestaurantID, "restaurantId")
	if err != nil {
		writeProblem(w, http.StatusBadRequest, "Bad Request", "restaurantId must be a valid UUID.")
		return sqlc.Restaurant{}, nil, false, err
	}
	rest, err := s.q.GetRestaurant(r.Context(), restID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			writeProblem(w, http.StatusNotFound, "Not Found", "restaurant not found")
		} else {
			writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
		}
		return sqlc.Restaurant{}, nil, false, err
	}
	zones, err := s.q.ListZonesByRestaurant(r.Context(), restID)
	if err != nil {
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
		return sqlc.Restaurant{}, nil, false, err
	}
	zoneOrder := map[string]int{}
	zoneName := map[string]string{}
	for i, z := range zones {
		zoneOrder[z.ID.String()] = i
		zoneName[z.ID.String()] = z.Name
	}
	tables, err := s.q.ListTablesByRestaurant(r.Context(), restID)
	if err != nil {
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
		return sqlc.Restaurant{}, nil, false, err
	}
	type sortableQR struct {
		zone int
		qr   qr.TableQR
	}
	items := make([]sortableQR, 0, len(tables))
	baseURL := s.customerBaseURLFor(rest.Name)
	for _, t := range tables {
		name, active := zoneName[t.ZoneID.String()]
		if !active {
			continue
		}
		tq, err := s.singleTableQR(t, name, baseURL)
		if err != nil {
			writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "could not render QR code")
			return sqlc.Restaurant{}, nil, false, err
		}
		items = append(items, sortableQR{zone: zoneOrder[t.ZoneID.String()], qr: tq})
	}
	sort.SliceStable(items, func(i, j int) bool {
		if items[i].zone != items[j].zone {
			return items[i].zone < items[j].zone
		}
		return items[i].qr.TableLabel < items[j].qr.TableLabel
	})
	out := make([]qr.TableQR, 0, len(items))
	for _, it := range items {
		out = append(out, it.qr)
	}
	return rest, out, true, nil
}

func (s *server) handleRestaurantQRPDF(w http.ResponseWriter, r *http.Request) {
	if !s.binaryReady(w) {
		return
	}
	rest, tables, ok, err := s.restaurantQRTables(w, r, chi.URLParam(r, "restaurantId"))
	if !ok || err != nil {
		return
	}
	if len(tables) == 0 {
		writeProblem(w, http.StatusNotFound, "Not Found", "No tables are configured for this restaurant.")
		return
	}
	pdf, err := qr.PDFSheet(rest.Name, rest.ID.String(), s.customerBaseURLFor(rest.Name), tables)
	if err != nil {
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "could not render PDF")
		return
	}
	w.Header().Set("Content-Type", "application/pdf")
	disposition := `attachment; filename="qr-codes.pdf"`
	if strings.EqualFold(r.URL.Query().Get("inline"), "1") {
		disposition = `inline; filename="qr-codes.pdf"`
	}
	w.Header().Set("Content-Disposition", disposition)
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write(pdf)
}

func (s *server) handleRestaurantQRZIP(w http.ResponseWriter, r *http.Request) {
	if !s.binaryReady(w) {
		return
	}
	_, tables, ok, err := s.restaurantQRTables(w, r, chi.URLParam(r, "restaurantId"))
	if !ok || err != nil {
		return
	}
	if len(tables) == 0 {
		writeProblem(w, http.StatusNotFound, "Not Found", "No tables are configured for this restaurant.")
		return
	}
	data, err := qr.ZIP(tables)
	if err != nil {
		writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "could not render ZIP")
		return
	}
	w.Header().Set("Content-Type", "application/zip")
	w.Header().Set("Content-Disposition", `attachment; filename="qr-codes.zip"`)
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write(data)
}

// --- Restaurant logo and cover media ---------------------------------------

func restaurantMediaConfig(kind string) imageKindConfig {
	if kind == "logo" {
		return logoImageConfig
	}
	return coverImageConfig
}

func (s *server) restaurantMediaAdmin(w http.ResponseWriter, r *http.Request, rawRestaurantID string) (uuid.UUID, bool) {
	user := authFrom(r.Context())
	if user == nil {
		writeProblem(w, http.StatusUnauthorized, "Unauthorized", "Authentication is required.")
		return uuid.Nil, false
	}
	id, err := parseUUID(rawRestaurantID, "restaurantId")
	if err != nil {
		writeProblem(w, http.StatusBadRequest, "Bad Request", "restaurantId must be a valid UUID.")
		return uuid.Nil, false
	}
	if _, err := s.authorizeRestaurant(r.Context(), user, id, adminRole...); err != nil {
		writeAuthError(w, err)
		return uuid.Nil, false
	}
	return id, true
}

func (s *server) handleGetRestaurantMedia(kind string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if !s.binaryReady(w) {
			return
		}
		id, err := parseUUID(chi.URLParam(r, "restaurantId"), "restaurantId")
		if err != nil {
			writeProblem(w, http.StatusBadRequest, "Bad Request", "restaurantId must be a valid UUID.")
			return
		}
		media, err := s.q.GetRestaurantMedia(r.Context(), sqlc.GetRestaurantMediaParams{RestaurantID: id, Kind: kind})
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				writeProblem(w, http.StatusNotFound, "Not Found", "image not found")
				return
			}
			writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
			return
		}
		body := media.Data
		contentType := media.ContentType
		if r.URL.Query().Get("size") == "thumb" && len(media.ThumbData) > 0 && media.ThumbContentType != "" {
			body = media.ThumbData
			contentType = media.ThumbContentType
		}
		w.Header().Set("Content-Type", contentType)
		w.Header().Set("Cache-Control", "public, max-age=3600")
		w.Header().Set("Content-Length", strconv.Itoa(len(body)))
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write(body)
	}
}

func (s *server) handlePutRestaurantMedia(kind string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if !s.binaryReady(w) {
			return
		}
		id, ok := s.restaurantMediaAdmin(w, r, chi.URLParam(r, "restaurantId"))
		if !ok {
			return
		}
		data, err := io.ReadAll(io.LimitReader(r.Body, maxPhotoBytes+1))
		if err != nil {
			writeProblem(w, http.StatusBadRequest, "Bad Request", "could not read image data")
			return
		}
		if len(data) == 0 {
			writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Entity", "image data is required")
			return
		}
		if len(data) > maxPhotoBytes {
			writeProblem(w, http.StatusRequestEntityTooLarge, "Request Entity Too Large", "image must be 5 MB or smaller")
			return
		}
		contentType := strings.ToLower(strings.TrimSpace(strings.Split(r.Header.Get("Content-Type"), ";")[0]))
		switch contentType {
		case "image/jpeg", "image/png", "image/webp":
		default:
			contentType = http.DetectContentType(data)
		}
		if contentType == "image/jpeg" || contentType == "image/jpg" {
			contentType = "image/jpeg"
		}
		if contentType != "image/jpeg" && contentType != "image/png" && contentType != "image/webp" {
			writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Entity", "image must be a JPEG, PNG or WebP")
			return
		}
		params := sqlc.UpsertRestaurantMediaParams{
			RestaurantID: id, Kind: kind, ContentType: contentType, Data: data,
		}
		if processed, ok := optimizeImage(data, contentType, restaurantMediaConfig(kind)); ok {
			params.ContentType = processed.ContentType
			params.Data = processed.Data
			params.ThumbContentType = processed.ThumbContentType
			params.ThumbData = processed.ThumbData
			params.Width = int32(processed.Width)
			params.Height = int32(processed.Height)
		}
		if err := s.q.UpsertRestaurantMedia(r.Context(), params); err != nil {
			writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
			return
		}
		writeJSON(w, http.StatusOK, map[string]any{
			"restaurant_id":    id.String(),
			"kind":             kind,
			"has_image":        true,
			"content_type":     params.ContentType,
			"size_bytes":       len(params.Data),
			"thumb_size_bytes": len(params.ThumbData),
			"width":            int(params.Width),
			"height":           int(params.Height),
			"image_url":        restaurantMediaURL(id.String(), kind, true, "full"),
			"thumb_url":        restaurantMediaURL(id.String(), kind, true, "thumb"),
		})
	}
}

func (s *server) handleDeleteRestaurantMedia(kind string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if !s.binaryReady(w) {
			return
		}
		id, ok := s.restaurantMediaAdmin(w, r, chi.URLParam(r, "restaurantId"))
		if !ok {
			return
		}
		if err := s.q.DeleteRestaurantMedia(r.Context(), sqlc.DeleteRestaurantMediaParams{RestaurantID: id, Kind: kind}); err != nil {
			writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "internal error")
			return
		}
		w.WriteHeader(http.StatusNoContent)
	}
}
