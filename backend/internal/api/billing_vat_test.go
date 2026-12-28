package api

import "testing"

func TestComputeVatBreakdownSingleRate(t *testing.T) {
	lines := computeVatBreakdownFrom([]billItemLike{
		{rate: 2300, line: 1230},
	}, 1230)
	if len(lines) != 1 {
		t.Fatalf("got %d VAT lines, want 1", len(lines))
	}
	line := lines[0]
	if line.RateBps != 2300 || line.GrossCents != 1230 || line.VatCents != 230 || line.NetCents != 1000 {
		t.Fatalf("unexpected VAT line: %+v", line)
	}
}

func TestComputeVatBreakdownMultipleRatesSumsToTotal(t *testing.T) {
	entries := []billItemLike{
		{rate: 1300, line: 1099},
		{rate: 2300, line: 2000},
		{rate: 600, line: 430},
	}
	total := int64(3529)
	lines := computeVatBreakdownFrom(entries, total)
	if len(lines) != 3 {
		t.Fatalf("got %d lines, want 3", len(lines))
	}
	if lines[0].RateBps != 600 || lines[1].RateBps != 1300 || lines[2].RateBps != 2300 {
		t.Fatalf("VAT lines must be sorted by rate ascending: %+v", lines)
	}
	var gross, vat, net int64
	for _, l := range lines {
		gross += l.GrossCents
		vat += l.VatCents
		net += l.NetCents
		if l.NetCents+l.VatCents != l.GrossCents {
			t.Errorf("net + vat must equal gross for %+v", l)
		}
	}
	if gross != total {
		t.Fatalf("VAT gross breakdown sums to %d, want %d", gross, total)
	}
	if net+vat != total {
		t.Fatalf("net (%d) + vat (%d) = %d, want %d", net, vat, net+vat, total)
	}
}

func TestComputeVatBreakdownDiscountProportionalAndRemainder(t *testing.T) {
	entries := []billItemLike{
		{rate: 2300, line: 1000},
		{rate: 1300, line: 1000},
		{rate: 600, line: 1000},
	}
	// A 1 cent total does not divide evenly across three rates; the remainder
	// must be assigned so the breakdown still sums exactly to the total.
	lines := computeVatBreakdownFrom(entries, 1)
	var gross int64
	for _, l := range lines {
		gross += l.GrossCents
	}
	if gross != 1 {
		t.Fatalf("discounted breakdown sums to %d, want 1", gross)
	}

	// A 10% discount reduces each rate proportionally to the discounted total.
	discounted := computeVatBreakdownFrom(entries, 2700)
	gross = 0
	for _, l := range discounted {
		gross += l.GrossCents
		if l.GrossCents != 900 {
			t.Errorf("expected 900 gross at rate %d, got %d", l.RateBps, l.GrossCents)
		}
	}
	if gross != 2700 {
		t.Fatalf("discounted breakdown sums to %d, want 2700", gross)
	}
}

func TestComputeVatBreakdownEdgeCases(t *testing.T) {
	if got := computeVatBreakdownFrom(nil, 100); len(got) != 0 {
		t.Fatalf("empty entries should return empty breakdown: %+v", got)
	}
	if got := computeVatBreakdownFrom([]billItemLike{{rate: 2300, line: 100}}, 0); len(got) != 0 {
		t.Fatalf("zero total should return empty breakdown: %+v", got)
	}
	if got := computeVatBreakdownFrom([]billItemLike{{rate: 2300, line: 0}}, 100); len(got) != 0 {
		t.Fatalf("zero subtotal should return empty breakdown: %+v", got)
	}
}

func TestBillTotalsConsistency(t *testing.T) {
	// Mirrors recomputeBill's arithmetic: subtotal - discount = total, paid is
	// the sum of payments, and VAT is always recalculated from the net total.
	entries := []billItemLike{
		{rate: 2300, line: 1500},
		{rate: 1300, line: 1000},
	}
	subtotal := int64(2500)
	discount := int64(300)
	total := subtotal - discount
	vat := int64(0)
	for _, l := range computeVatBreakdownFrom(entries, total) {
		vat += l.VatCents
	}
	if total != 2200 {
		t.Fatalf("total = %d, want 2200", total)
	}
	// VAT on 22.00 split: 15/25*22 = 13.20 @ 23% -> 2.47; 10/25*22 = 8.80 @ 13% -> 1.01.
	if vat != 348 {
		t.Fatalf("VAT = %d, want 348", vat)
	}
}
