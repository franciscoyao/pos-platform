package money

import "testing"

func TestVatIncludedStandardRate(t *testing.T) {
	cases := []struct {
		gross int64
		rate  int32
		want  int64
	}{
		{1230, 2300, 230}, // 12.30 gross @ 23% -> 2.30 VAT
		{1000, 2300, 187}, // 10.00 gross -> 1.87 VAT (1.8699 rounded)
		{100, 2300, 19},   // 1.00 gross -> 0.19 VAT (0.18699 rounded)
		{1050, 600, 59},   // 10.50 gross @ 6% -> 0.59 VAT (0.5943 rounded)
		{1230, 1300, 142}, // 12.30 gross @ 13% -> 1.415... rounds to 1.42 VAT
		{0, 2300, 0},      // zero gross
		{-1000, 2300, 0},  // negative gross returns zero
		{1000, 0, 0},      // zero rate
		{1000, -2300, 0},  // negative rate returns zero
		{1, 2300, 0},      // rounds to zero for tiny amounts
		{10, 10000, 5},    // 10 cents at 100% -> 5 cents (half away from zero)
	}
	for _, tc := range cases {
		if got := VatIncluded(tc.gross, tc.rate); got != tc.want {
			t.Errorf("VatIncluded(%d, %d) = %d, want %d", tc.gross, tc.rate, got, tc.want)
		}
	}
}

func TestVatIncludedNeverExceedsGross(t *testing.T) {
	for gross := int64(0); gross <= 500; gross++ {
		for _, rate := range []int32{600, 1300, 2300} {
			vat := VatIncluded(gross, rate)
			if vat < 0 {
				t.Fatalf("VatIncluded(%d, %d) produced negative VAT %d", gross, rate, vat)
			}
			if gross > 0 && vat > gross {
				t.Fatalf("VatIncluded(%d, %d) = %d exceeds gross", gross, rate, vat)
			}
		}
	}
}

func TestLineTotal(t *testing.T) {
	if got := LineTotal(1250, 3); got != 3750 {
		t.Fatalf("LineTotal(1250, 3) = %d, want 3750", got)
	}
	if got := LineTotal(0, 5); got != 0 {
		t.Fatalf("LineTotal(0, 5) = %d, want 0", got)
	}
}

func TestFormatting(t *testing.T) {
	if got := Format(1250); got != "12.50" {
		t.Errorf("Format(1250) = %q", got)
	}
	if got := Format(5); got != "0.05" {
		t.Errorf("Format(5) = %q", got)
	}
	if got := Format(-1250); got != "-12.50" {
		t.Errorf("Format(-1250) = %q", got)
	}
	if got := FormatEUR(1250); got != "€12.50" {
		t.Errorf("FormatEUR(1250) = %q", got)
	}
	for bps, want := range map[int32]string{2300: "23%", 650: "6.5%", 600: "6%", 1250: "12.5%", 0: "0%"} {
		if got := FormatPercent(bps); got != want {
			t.Errorf("FormatPercent(%d) = %q, want %q", bps, got, want)
		}
	}
}
