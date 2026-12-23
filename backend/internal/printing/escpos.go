// Package printing renders ESC/POS byte streams for Epson TM-m30II class
// receipt printers. Formatting is pure Go and fully unit-testable without
// hardware.
//
// Character encoding: the ticket is encoded as CP858 (the CP850 code page plus
// the euro sign at 0xD5) and the printer is switched to code page 19 with
// ESC t 19. This covers Portuguese accented characters and '€'. Encoding must
// be verified on the real printer (see docs/printing.md).
package printing

import (
	"bytes"
	"fmt"
	"strings"
	"time"

	"golang.org/x/text/encoding/charmap"

	"pos-platform/backend/internal/money"
)

// ESC/POS control sequences used by the formatter.
var (
	escInit    = []byte{0x1B, 0x40}       // ESC @  initialise printer
	escCodePg  = []byte{0x1B, 0x74, 19}   // ESC t 19  select CP858
	escAlignL  = []byte{0x1B, 0x61, 0}    // ESC a 0  left
	escAlignC  = []byte{0x1B, 0x61, 1}    // ESC a 1  centre
	escBoldOn  = []byte{0x1B, 0x45, 1}    // ESC E 1  bold on
	escBoldOff = []byte{0x1B, 0x45, 0}    // ESC E 0  bold off
	escSize1x  = []byte{0x1D, 0x21, 0x00} // GS !  normal
	escSize2x  = []byte{0x1D, 0x21, 0x11} // GS !  double width + height
	escSize2w  = []byte{0x1D, 0x21, 0x01} // GS !  double width
	escFeed3   = []byte{0x1B, 0x64, 3}    // ESC d 3 feed 3 lines
	escCut     = []byte{0x1D, 0x56, 0x42, 0x00}
)

// Width returns the printable column count for a paper width in millimetres.
func Width(paperWidthMM int) int {
	if paperWidthMM == 58 {
		return 32
	}
	return 48
}

// EncodeCP858 encodes text for ESC/POS using CP850 plus '€' at 0xD5 (CP858).
func EncodeCP858(text string) []byte {
	var out bytes.Buffer
	enc := charmap.CodePage850.NewEncoder()
	parts := strings.Split(text, "€")
	for i, part := range parts {
		if part != "" {
			encoded, err := enc.Bytes([]byte(part))
			if err != nil {
				out.WriteString(part)
			} else {
				out.Write(encoded)
			}
		}
		if i < len(parts)-1 {
			out.WriteByte(0xD5)
		}
	}
	return out.Bytes()
}

// TicketLine is one printed order line.
type TicketLine struct {
	Quantity  int32
	Name      string
	Modifiers []string
	Notes     string
	Course    string
	Allergens []string
}

// TicketPrint is the content of a kitchen, bar or takeaway ticket.
type TicketPrint struct {
	RestaurantName string
	Station        string // kitchen | bar
	TicketKind     string // "kitchen_ticket" | "bar_ticket" | "takeaway_ticket"
	OrderRef       string
	TableLabel     string
	PickupNumber   *int32
	RoundNumber    int32
	CreatedAt      time.Time
	Items          []TicketLine
	PaperWidthMM   int
	Reprint        bool
}

// PaymentLine is a payment shown on a receipt.
type PaymentLine struct {
	Method    string
	Amount    int64
	Tendered  *int64
	Change    int64
	Reference string
}

// ReceiptItem is one line on a customer receipt.
type ReceiptItem struct {
	Quantity  int32
	Name      string
	Modifiers string
	LineTotal int64
}

// ReceiptPrint is a non-fiscal customer receipt.
type ReceiptPrint struct {
	RestaurantName string
	Address        string
	Phone          string
	Email          string
	BillRef        string
	TableLabel     string
	OrderType      string
	IssuedAt       time.Time
	Items          []ReceiptItem
	SubtotalCents  int64
	DiscountCents  int64
	VatCents       int64
	TotalCents     int64
	PaidCents      int64
	VatBreakdown   []VatLine
	Payments       []PaymentLine
	PaperWidthMM   int
}

// VatLine is one VAT rate row on a receipt.
type VatLine struct {
	RateBps    int32
	NetCents   int64
	VatCents   int64
	GrossCents int64
}

type builder struct {
	buf   bytes.Buffer
	width int
}

func newBuilder(paperWidthMM int) *builder {
	b := &builder{width: Width(paperWidthMM)}
	b.raw(escInit)
	b.raw(escCodePg)
	b.raw(escAlignL)
	b.raw(escBoldOff)
	b.raw(escSize1x)
	return b
}

func (b *builder) raw(seq []byte) { b.buf.Write(seq) }

func (b *builder) line(s string) {
	b.buf.Write(EncodeCP858(s))
	b.buf.WriteByte('\n')
}

func (b *builder) align(center bool) {
	if center {
		b.raw(escAlignC)
	} else {
		b.raw(escAlignL)
	}
}

func (b *builder) bold(on bool) {
	if on {
		b.raw(escBoldOn)
	} else {
		b.raw(escBoldOff)
	}
}

func (b *builder) size2x() { b.raw(escSize2x) }
func (b *builder) size1x() { b.raw(escSize1x) }
func (b *builder) size2w() { b.raw(escSize2w) }

func (b *builder) divider(ch string) {
	if ch == "" {
		ch = "-"
	}
	b.line(strings.Repeat(ch, b.width))
}

// leftRight prints a label on the left and value right-aligned to the width.
func (b *builder) leftRight(left, right string) {
	leftLen := displayLen(left)
	rightLen := displayLen(right)
	spaces := b.width - leftLen - rightLen
	if spaces < 1 {
		b.line(left)
		b.line(strings.Repeat(" ", maxInt(b.width-rightLen, 0)) + right)
		return
	}
	b.line(left + strings.Repeat(" ", spaces) + right)
}

// wrap breaks text into lines no longer than the printer width.
func (b *builder) wrap(text string, indent string) {
	runes := []rune(text)
	limit := b.width - displayLen(indent)
	if limit < 8 {
		limit = 8
	}
	for len(runes) > 0 {
		n := limit
		if len(runes) < n {
			n = len(runes)
		}
		b.line(indent + string(runes[:n]))
		runes = runes[n:]
	}
}

func displayLen(s string) int { return len([]rune(s)) }

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func (b *builder) finish() []byte {
	b.raw(escSize1x)
	b.raw(escBoldOff)
	b.raw(escAlignL)
	b.raw(escFeed3)
	b.raw(escCut)
	return b.buf.Bytes()
}

func stationLabel(station string) string {
	switch station {
	case "bar":
		return "BAR"
	case "kitchen":
		return "COZINHA"
	default:
		return strings.ToUpper(station)
	}
}

func courseLabel(course string) string {
	switch course {
	case "starter":
		return "Entrada"
	case "main":
		return "Prato principal"
	case "dessert":
		return "Sobremesa"
	case "drink":
		return "Bebida"
	default:
		return course
	}
}

// FormatTicket renders a kitchen or bar ticket.
func FormatTicket(t TicketPrint) []byte {
	b := newBuilder(t.PaperWidthMM)
	b.align(true)
	b.bold(true)
	b.size2x()
	if t.TicketKind == "takeaway_ticket" {
		b.line("TAKEAWAY")
	} else {
		b.line(stationLabel(t.Station))
	}
	b.size1x()
	b.line(t.RestaurantName)
	if t.Reprint {
		b.line("*** REIMPRESSÃO ***")
	}
	b.bold(false)
	b.align(false)
	b.divider("=")

	if t.PickupNumber != nil {
		b.size2x()
		b.bold(true)
		b.line(fmt.Sprintf("Nº %d", *t.PickupNumber))
		b.size1x()
		b.bold(false)
	}
	if t.TableLabel != "" {
		b.size2x()
		b.bold(true)
		b.line("MESA " + t.TableLabel)
		b.size1x()
		b.bold(false)
	}
	b.leftRight("Rodada", fmt.Sprintf("%d", maxInt(int(t.RoundNumber), 1)))
	b.leftRight("Recebido", t.CreatedAt.Local().Format("02/01 15:04"))
	b.leftRight("Ref.", shortRef(t.OrderRef))
	b.line("")
	b.divider("-")

	for _, it := range t.Items {
		b.bold(true)
		b.size2w()
		b.wrap(fmt.Sprintf("%dx %s", it.Quantity, it.Name), "")
		b.size1x()
		b.bold(false)
		if it.Course != "" {
			b.line("  [" + courseLabel(it.Course) + "]")
		}
		for _, mod := range it.Modifiers {
			b.wrap("+ "+mod, "  ")
		}
		for _, allergen := range it.Allergens {
			b.bold(true)
			b.wrap("! ALÉRGENO: "+allergen, "  ")
			b.bold(false)
		}
		if strings.TrimSpace(it.Notes) != "" {
			b.bold(true)
			b.wrap("NOTA: "+it.Notes, "  ")
			b.bold(false)
		}
		b.line("")
	}

	b.divider("-")
	b.align(true)
	b.line(t.CreatedAt.Local().Format("02/01/2006 15:04"))
	b.align(false)
	return b.finish()
}

// FormatReceipt renders a non-fiscal customer receipt.
func FormatReceipt(r ReceiptPrint) []byte {
	b := newBuilder(r.PaperWidthMM)
	b.align(true)
	b.bold(true)
	b.size2w()
	b.line(r.RestaurantName)
	b.size1x()
	b.bold(false)
	if r.Address != "" {
		b.wrap(r.Address, "")
	}
	if r.Phone != "" {
		b.line("Tel: " + r.Phone)
	}
	if r.Email != "" {
		b.line(r.Email)
	}
	b.line("")
	b.bold(true)
	b.line("RECIBO (NÃO FISCAL)")
	b.bold(false)
	b.line("Documento de desenvolvimento")
	b.align(false)
	b.divider("=")
	if r.OrderType == "takeaway" {
		b.leftRight("Tipo", "Takeaway")
	} else if r.TableLabel != "" {
		b.leftRight("Mesa", r.TableLabel)
	}
	b.leftRight("Fatura", shortRef(r.BillRef))
	b.leftRight("Data", r.IssuedAt.Local().Format("02/01/2006 15:04"))
	b.divider("-")
	for _, it := range r.Items {
		b.leftRight(fmt.Sprintf("%dx %s", it.Quantity, it.Name), money.FormatEUR(it.LineTotal))
		if it.Modifiers != "" {
			b.wrap(it.Modifiers, "  ")
		}
	}
	b.divider("-")
	b.leftRight("Subtotal", money.FormatEUR(r.SubtotalCents))
	if r.DiscountCents > 0 {
		b.leftRight("Desconto", "-"+money.FormatEUR(r.DiscountCents))
	}
	b.leftRight("IVA incluído", money.FormatEUR(r.VatCents))
	b.bold(true)
	b.leftRight("TOTAL", money.FormatEUR(r.TotalCents))
	b.bold(false)
	b.leftRight("Pago", money.FormatEUR(r.PaidCents))
	if r.DiscountCents == 0 && r.DiscountCents < 0 {
		b.line("")
	}
	if len(r.VatBreakdown) > 0 {
		b.divider("-")
		b.line("IVA")
		for _, v := range r.VatBreakdown {
			b.leftRight(fmt.Sprintf("Taxa %s (base %s)", money.FormatPercent(v.RateBps), money.FormatEUR(v.NetCents)), money.FormatEUR(v.VatCents))
		}
	}
	if len(r.Payments) > 0 {
		b.divider("-")
		b.line("Pagamentos")
		for _, p := range r.Payments {
			label := paymentLabel(p.Method)
			b.leftRight(label, money.FormatEUR(p.Amount))
			if p.Method == "cash" && p.Tendered != nil {
				b.line("  Entregue: " + money.FormatEUR(*p.Tendered))
				b.line("  Troco: " + money.FormatEUR(p.Change))
			}
			if p.Reference != "" {
				b.line("  Ref: " + p.Reference)
			}
		}
	}
	b.divider("=")
	b.align(true)
	b.line("Obrigado pela sua visita!")
	b.line("IVA incluído à taxa legal")
	b.line("Recibo não válido para efeitos fiscais.")
	b.line("Emissão de fatura por integração fiscal pendente.")
	b.line("")
	return b.finish()
}

// FormatTestPage renders a printer test page with Portuguese characters and €.
func FormatTestPage(printerName, restaurantName string, paperWidthMM int) []byte {
	b := newBuilder(paperWidthMM)
	b.align(true)
	b.bold(true)
	b.size2x()
	b.line("TESTE DE IMPRESSÃO")
	b.size1x()
	b.bold(false)
	b.line(restaurantName)
	b.align(false)
	b.divider("=")
	b.line("Impressora: " + printerName)
	b.line("Largura: " + fmt.Sprintf("%d mm", paperWidthMM))
	b.line("Data: " + time.Now().Format("02/01/2006 15:04"))
	b.divider("-")
	b.line("Ação, coração, pão, maçã, café, almoço, €12,50")
	b.line("“Aspas” — travessão  1.º andar")
	b.line("1234567890 ABCDEFGHIJKLMNOPQRSTUVWXYZ")
	b.line("abcdefghijklmnopqrstuvwxyz")
	b.divider("=")
	b.align(true)
	b.line("Se está a ler isto, o teste foi bem-sucedido.")
	b.line("")
	return b.finish()
}

func paymentLabel(method string) string {
	switch method {
	case "cash":
		return "Dinheiro"
	case "card":
		return "Cartão (terminal)"
	case "mb_way":
		return "MB WAY"
	default:
		return method
	}
}

func shortRef(id string) string {
	if len(id) > 8 {
		return strings.ToUpper(id[:8])
	}
	return strings.ToUpper(id)
}
