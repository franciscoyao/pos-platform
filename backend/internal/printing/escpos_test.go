package printing

import (
	"bytes"
	"strings"
	"testing"
	"time"
)

func TestWidth(t *testing.T) {
	if got := Width(58); got != 32 {
		t.Fatalf("Width(58) = %d, want 32", got)
	}
	if got := Width(80); got != 48 {
		t.Fatalf("Width(80) = %d, want 48", got)
	}
	if got := Width(0); got != 48 {
		t.Fatalf("Width(0) = %d, want default 48", got)
	}
}

func TestEncodeCP858EuroAndAccents(t *testing.T) {
	got := EncodeCP858("Ação €12,50")
	if !bytes.Contains(got, []byte{0xD5}) {
		t.Fatalf("euro sign was not encoded as CP858 0xD5: % x", got)
	}
	if bytes.Contains(got, []byte("€")) {
		t.Fatalf("euro sign leaked as UTF-8 bytes: % x", got)
	}
	// 'ç' is 0x87 and 'ã' is 0xC6 in CP850/CP858.
	if !bytes.Contains(got, []byte{0x87}) || !bytes.Contains(got, []byte{0xC6}) {
		t.Fatalf("Portuguese accents were not encoded as CP850 bytes: % x", got)
	}
	if empty := EncodeCP858(""); len(empty) != 0 {
		t.Fatalf("EncodeCP858(\"\") = % x, want empty", empty)
	}
}

func ticketFixture() TicketPrint {
	return TicketPrint{
		RestaurantName: "Brasa de Miraflores",
		Station:        "kitchen",
		TicketKind:     "kitchen_ticket",
		OrderRef:       "abcd1234-5678-90ab-cdef-1234567890ab",
		TableLabel:     "12",
		RoundNumber:    2,
		CreatedAt:      time.Date(2026, 1, 2, 15, 4, 0, 0, time.UTC),
		PaperWidthMM:   80,
		Items: []TicketLine{
			{Quantity: 2, Name: "Picanha grelhada", Modifiers: []string{"Bem passada", "Sem molho"}, Notes: "Sem sal", Course: "main", Allergens: []string{"Mostarda"}},
			{Quantity: 1, Name: "Batata frita", Course: "main"},
		},
	}
}

func TestFormatTicketContainsWorkflowFields(t *testing.T) {
	out := FormatTicket(ticketFixture())
	if !bytes.HasPrefix(out, []byte{0x1B, 0x40, 0x1B, 0x74, 19}) {
		t.Fatalf("ticket must start with ESC @ and ESC t 19 (CP858), got % x", out[:min(len(out), 8)])
	}
	mustContain := []string{
		"COZINHA",              // kitchen station heading
		"Brasa de Miraflores",  // restaurant name
		"MESA 12",              // table label
		"2x Picanha grelhada",  // quantity and item
		"+ Bem passada",        // modifier
		"+ Sem molho",          // modifier
		"NOTA: Sem sal",        // notes
		"! ALÉRGENO: Mostarda", // allergen warning
		"[Prato principal]",    // course label
		"ABCD1234",             // short order reference
		"Rodada",               // round label
	}
	for _, want := range mustContain {
		if !bytes.Contains(out, EncodeCP858(want)) {
			t.Errorf("ticket missing %q", want)
		}
	}
	if !bytes.HasSuffix(out, escCut) {
		t.Errorf("ticket must end with cut command")
	}
	if !bytes.Contains(out, escFeed3) {
		t.Errorf("ticket must feed before cut")
	}
}

func TestFormatTicketTakeawayAndReprint(t *testing.T) {
	number := int32(7)
	tk := ticketFixture()
	tk.Station = ""
	tk.TicketKind = "takeaway_ticket"
	tk.TableLabel = ""
	tk.PickupNumber = &number
	tk.Reprint = true
	tk.PaperWidthMM = 58
	out := FormatTicket(tk)
	for _, want := range []string{"TAKEAWAY", "Nº 7", "*** REIMPRESSÃO ***"} {
		if !bytes.Contains(out, EncodeCP858(want)) {
			t.Errorf("takeaway ticket missing %q", want)
		}
	}
	if bytes.Contains(out, EncodeCP858("MESA")) {
		t.Errorf("takeaway ticket must not print a table label")
	}
}

func TestFormatReceiptTotalsVatAndPayments(t *testing.T) {
	tendered := int64(5000)
	r := ReceiptPrint{
		RestaurantName: "Brasa de Miraflores",
		Address:        "Rua do Miraflores 14, Algés",
		Phone:          "210000000",
		Email:          "hello@example.com",
		BillRef:        "12345678-aaaa-bbbb-cccc-000000000000",
		TableLabel:     "12",
		OrderType:      "dine_in",
		IssuedAt:       time.Date(2026, 1, 2, 15, 4, 0, 0, time.UTC),
		Items: []ReceiptItem{
			{Quantity: 2, Name: "Picanha grelhada", Modifiers: "+ Bem passada", LineTotal: 3000},
			{Quantity: 1, Name: "Água", LineTotal: 150},
		},
		SubtotalCents: 3150,
		DiscountCents: 150,
		VatCents:      561,
		TotalCents:    3000,
		PaidCents:     3000,
		VatBreakdown: []VatLine{
			{RateBps: 1300, NetCents: 1233, VatCents: 160, GrossCents: 1393},
			{RateBps: 2300, NetCents: 1309, VatCents: 301, GrossCents: 1607},
		},
		Payments: []PaymentLine{
			{Method: "cash", Amount: 2000, Tendered: &tendered, Change: 3000},
			{Method: "card", Amount: 1000, Reference: "AUTH-1"},
		},
		PaperWidthMM: 80,
	}
	out := FormatReceipt(r)
	mustContain := []string{
		"RECIBO (NÃO FISCAL)",
		"Mesa", "12",
		"2x Picanha grelhada", "€30.00",
		"Subtotal", "€31.50",
		"Desconto", "-€1.50",
		"IVA incluído", "€5.61",
		"TOTAL", "€30.00",
		"Pago", "€30.00",
		"Taxa 13% (base €12.33)", "€1.60",
		"Taxa 23% (base €13.09)", "€3.01",
		"Dinheiro", "€20.00",
		"Entregue: €50.00",
		"Troco: €30.00",
		"Cartão (terminal)", "€10.00",
		"Ref: AUTH-1",
		"Recibo não válido para efeitos fiscais.",
	}
	for _, want := range mustContain {
		if !bytes.Contains(out, EncodeCP858(want)) {
			t.Errorf("receipt missing %q", want)
		}
	}
	if bytes.Contains(out, EncodeCP858("Takeaway")) {
		t.Errorf("dine-in receipt must not be labelled Takeaway")
	}
	if !bytes.HasSuffix(out, escCut) {
		t.Errorf("receipt must end with cut command")
	}
}

func TestFormatReceiptTakeaway(t *testing.T) {
	out := FormatReceipt(ReceiptPrint{
		RestaurantName: "Brasa Quente",
		OrderType:      "takeaway",
		BillRef:        "ref",
		IssuedAt:       time.Date(2026, 1, 2, 15, 4, 0, 0, time.UTC),
		PaperWidthMM:   58,
	})
	if !bytes.Contains(out, EncodeCP858("Tipo")) || !bytes.Contains(out, EncodeCP858("Takeaway")) {
		t.Errorf("takeaway receipt must show takeaway type")
	}
	if bytes.Contains(out, EncodeCP858("Mesa")) {
		t.Errorf("takeaway receipt must not show a table")
	}
}

func TestFormatTestPageEncodesSpecialCharacters(t *testing.T) {
	out := FormatTestPage("Cozinha", "Brasa de Miraflores", 80)
	for _, want := range []string{"TESTE DE IMPRESSÃO", "Cozinha", "Ação, coração, pão, maçã, café, almoço, €12,50", "Se está a ler isto, o teste foi bem-sucedido."} {
		if !bytes.Contains(out, EncodeCP858(want)) {
			t.Errorf("test page missing %q", want)
		}
	}
	if !bytes.Contains(out, []byte{0xD5}) {
		t.Errorf("test page must contain CP858 euro byte")
	}
}

func TestWrapRespectsPaperWidth(t *testing.T) {
	for _, width := range []int{58, 80} {
		b := newBuilder(width)
		b.wrap("Costeleta de novilho grelhada na brasa com batata frita e salada", "  ")
		// Skip the initialisation/control prefix and inspect printable lines.
		body := b.buf.Bytes()
		printable := strings.Split(string(body), "\n")
		if len(printable) < 2 {
			t.Fatalf("width %d: expected the long text to wrap, got %q", width, printable)
		}
		for _, line := range printable[1:] {
			clean := strings.TrimRight(line, "\r")
			if n := displayLen(clean); n > Width(width) {
				t.Errorf("width %d: line %q has %d columns (> %d)", width, clean, n, Width(width))
			}
		}
	}
}

func TestTicketStationAndCourseLabels(t *testing.T) {
	if got := stationLabel("kitchen"); got != "COZINHA" {
		t.Errorf("stationLabel(kitchen) = %q", got)
	}
	if got := stationLabel("bar"); got != "BAR" {
		t.Errorf("stationLabel(bar) = %q", got)
	}
	if got := courseLabel("starter"); got != "Entrada" {
		t.Errorf("courseLabel(starter) = %q", got)
	}
	if got := courseLabel("drink"); got != "Bebida" {
		t.Errorf("courseLabel(drink) = %q", got)
	}
	if got := paymentLabel("mb_way"); got != "MB WAY" {
		t.Errorf("paymentLabel(mb_way) = %q", got)
	}
}
