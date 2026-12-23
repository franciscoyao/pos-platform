// Package qr generates table QR codes and printable PDF / PNG exports.
package qr

import (
	"archive/zip"
	"bytes"
	"fmt"
	"regexp"
	"strings"

	"github.com/go-pdf/fpdf"
	qrcode "github.com/skip2/go-qrcode"
)

// Payload builds the customer ordering URL encoded into a table QR code. The
// URL identifies the restaurant and carries the table's unique QR token.
func Payload(customerBaseURL, restaurantID, tableQRToken string) string {
	base := strings.TrimRight(strings.TrimSpace(customerBaseURL), "/")
	if base == "" {
		base = "http://localhost"
	}
	return fmt.Sprintf("%s/qr/%s?table=%s", base, restaurantID, tableQRToken)
}

// PNG renders content as a QR code PNG. size is the image edge in pixels.
func PNG(content string, size int) ([]byte, error) {
	if size <= 0 {
		size = 512
	}
	code, err := qrcode.New(content, qrcode.Medium)
	if err != nil {
		return nil, fmt.Errorf("encode QR: %w", err)
	}
	code.DisableBorder = false
	png, err := code.PNG(size)
	if err != nil {
		return nil, fmt.Errorf("render QR png: %w", err)
	}
	return png, nil
}

// TableQR describes one table to export.
type TableQR struct {
	TableID    string
	TableLabel string
	ZoneName   string
	Capacity   int32
	QRToken    string
	Payload    string
	PNGBytes   []byte
}

// FileName is the safe file name used inside ZIP archives and PDF labels.
func (t TableQR) FileName() string {
	safe := regexp.MustCompile(`[^A-Za-z0-9._-]+`).ReplaceAllString(strings.TrimSpace(t.TableLabel), "_")
	if safe == "" {
		safe = t.TableID
	}
	return "table-" + safe + ".png"
}

// ZIP bundles every table PNG in one archive.
func ZIP(tables []TableQR) ([]byte, error) {
	var buf bytes.Buffer
	zw := zip.NewWriter(&buf)
	for _, t := range tables {
		w, err := zw.Create(t.FileName())
		if err != nil {
			return nil, fmt.Errorf("zip create: %w", err)
		}
		if _, err := w.Write(t.PNGBytes); err != nil {
			return nil, fmt.Errorf("zip write: %w", err)
		}
	}
	if err := zw.Close(); err != nil {
		return nil, fmt.Errorf("zip close: %w", err)
	}
	return buf.Bytes(), nil
}

// PDFSheet lays out all table QR codes on an A4 sheet, 2 columns x 4 rows per
// page, with zone, table label and the encoded URL printed under each code.
func PDFSheet(restaurantName, restaurantID, customerBaseURL string, tables []TableQR) ([]byte, error) {
	pdf := fpdf.New("P", "mm", "A4", "")
	pdf.SetAutoPageBreak(false, 0)
	pdf.SetMargins(12, 12, 12)
	tr := pdf.UnicodeTranslatorFromDescriptor("")
	// Core fonts use WinAnsi; Portuguese accents fit, other code points are
	// transliterated by the translator.
	pdf.SetTitle("QR codes - "+restaurantName, true)

	const (
		marginX = 12.0
		cols    = 2
		rows    = 4
		cellW   = (210.0 - 2*marginX) / cols
		cellH   = (297.0 - 2*12.0 - 14.0) / rows
	)

	for i, t := range tables {
		slot := i % (cols * rows)
		if slot == 0 {
			pdf.AddPage()
			pdf.SetFont("Helvetica", "B", 14)
			pdf.SetTextColor(16, 42, 67)
			pdf.SetXY(marginX, 10)
			pdf.CellFormat(210-2*marginX, 8, tr("POS Platform - "+restaurantName+" - QR codes (restaurant "+restaurantID+")"), "", 0, "L", false, 0, "")
		}
		col := slot % cols
		row := slot / cols
		x := marginX + float64(col)*cellW
		y := 12.0 + 14.0 + float64(row)*cellH

		// Card border.
		pdf.SetDrawColor(220, 227, 235)
		pdf.SetFillColor(255, 255, 255)
		pdf.Rect(x+2, y+2, cellW-4, cellH-4, "FD")

		imgW := 56.0
		imgX := x + (cellW-imgW)/2
		imgY := y + 8
		name := fmt.Sprintf("qr-%d", i)
		pdf.RegisterImageOptionsReader(name, fpdf.ImageOptions{ImageType: "PNG"}, bytes.NewReader(t.PNGBytes))
		pdf.ImageOptions(name, imgX, imgY, imgW, imgW, false, fpdf.ImageOptions{ImageType: "PNG"}, 0, "")

		pdf.SetFont("Helvetica", "B", 14)
		pdf.SetTextColor(16, 42, 67)
		pdf.SetXY(x+4, imgY+imgW+4)
		pdf.CellFormat(cellW-8, 7, tr("Table "+t.TableLabel), "", 0, "C", false, 0, "")

		pdf.SetFont("Helvetica", "", 10)
		pdf.SetTextColor(72, 101, 129)
		subtitle := t.ZoneName
		if subtitle != "" {
			subtitle += " - "
		}
		subtitle += fmt.Sprintf("%d seats", t.Capacity)
		pdf.SetXY(x+4, imgY+imgW+11)
		pdf.CellFormat(cellW-8, 5, tr(subtitle), "", 0, "C", false, 0, "")

		pdf.SetFont("Helvetica", "", 8)
		pdf.SetTextColor(98, 125, 152)
		pdf.SetXY(x+6, imgY+imgW+18)
		pdf.MultiCell(cellW-12, 4, tr(t.Payload), "", "C", false)
	}

	if len(tables) == 0 {
		pdf.AddPage()
		pdf.SetFont("Helvetica", "", 12)
		pdf.SetXY(marginX, 20)
		pdf.CellFormat(180, 10, tr("No tables configured for "+restaurantName), "", 0, "L", false, 0, "")
	}

	var buf bytes.Buffer
	if err := pdf.Output(&buf); err != nil {
		return nil, fmt.Errorf("render QR PDF: %w", err)
	}
	return buf.Bytes(), nil
}
