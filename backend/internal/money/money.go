// Package money holds integer minor-unit money helpers.
//
// Prices in the POS are stored as integer cents (never floats). Menu prices are
// VAT-inclusive, so the VAT portion of a gross amount is extracted with
// rounding to the nearest cent.
package money

import (
	"fmt"
	"strings"
)

// VatIncluded returns the VAT contained in a VAT-inclusive gross amount.
// vatRateBps is the VAT percentage in basis points (2300 = 23%).
func VatIncluded(grossCents int64, vatRateBps int32) int64 {
	if grossCents <= 0 || vatRateBps <= 0 {
		return 0
	}
	rate := int64(vatRateBps)
	denom := 10000 + rate
	numerator := grossCents * rate
	if numerator >= 0 {
		return (numerator + denom/2) / denom
	}
	return (numerator - denom/2) / denom
}

// LineTotal returns unitPrice * quantity as an int64.
func LineTotal(unitPriceCents int64, quantity int32) int64 {
	return unitPriceCents * int64(quantity)
}

// Format renders cents as a plain decimal string such as "12.50".
func Format(cents int64) string {
	sign := ""
	if cents < 0 {
		sign = "-"
		cents = -cents
	}
	return fmt.Sprintf("%s%d.%02d", sign, cents/100, cents%100)
}

// FormatEUR renders cents with the euro symbol, e.g. "€12.50".
func FormatEUR(cents int64) string {
	return "€" + Format(cents)
}

// FormatPercent renders basis points as a percentage label, e.g. "23%".
func FormatPercent(bps int32) string {
	whole := bps / 100
	frac := bps % 100
	if frac == 0 {
		return fmt.Sprintf("%d%%", whole)
	}
	return strings.TrimRight(fmt.Sprintf("%d.%02d", whole, frac), "0") + "%"
}
