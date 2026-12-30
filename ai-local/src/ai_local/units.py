"""Exact monetary (integer cents + Decimal) and unit-checked quantity helpers.

Matches backend/internal/money/money.go conventions:
- Money exchanged with Go is always integer cents (int).
- VAT rates, discounts and yield factors are basis points (10000 = 100%).
- Intermediate monetary calculations use Decimal with ROUND_HALF_UP (away from zero).
- Quantities carry explicit units; incompatible dimensions fail fast.
"""

from __future__ import annotations

from dataclasses import dataclass
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
from typing import Mapping


class UnitMismatchError(ValueError):
    """Raised when attempting to combine or convert incompatible physical units."""


_MASS_TO_KG: dict[str, Decimal] = {
    "kg": Decimal("1"),
    "g": Decimal("0.001"),
    "mg": Decimal("0.000001"),
}
_VOLUME_TO_L: dict[str, Decimal] = {
    "l": Decimal("1"),
    "ml": Decimal("0.001"),
    "cl": Decimal("0.01"),
}
_COUNT_TO_UNIT: dict[str, Decimal] = {
    "unit": Decimal("1"),
    "un": Decimal("1"),
    "pcs": Decimal("1"),
    "portion": Decimal("1"),
}


def unit_dimension(unit: str) -> str:
    u = unit.strip().lower()
    if u in _MASS_TO_KG:
        return "mass"
    if u in _VOLUME_TO_L:
        return "volume"
    if u in _COUNT_TO_UNIT:
        return "count"
    return f"custom:{u}"


def to_decimal(value: Decimal | int | str) -> Decimal:
    if isinstance(value, bool):
        raise TypeError("boolean cannot be converted to Decimal")
    if isinstance(value, Decimal):
        if value.is_nan() or value.is_infinite():
            raise ValueError("Decimal must be finite")
        return value
    if isinstance(value, float):
        raise TypeError("floats are forbidden in exact financial/quantity calculations; pass str or Decimal")
    try:
        d = Decimal(str(value).strip())
    except InvalidOperation as exc:
        raise ValueError(f"invalid decimal value: {value!r}") from exc
    if d.is_nan() or d.is_infinite():
        raise ValueError("Decimal must be finite")
    return d


def round_cents(value: Decimal) -> int:
    """Round a Decimal cent value half away from zero to an integer cent."""
    return int(value.quantize(Decimal("1"), rounding=ROUND_HALF_UP))


def vat_included_cents(gross_cents: int, vat_rate_bps: int) -> int:
    """Extract VAT contained in a VAT-inclusive gross amount (matches Go money.VatIncluded)."""
    if gross_cents <= 0 or vat_rate_bps <= 0:
        return 0
    rate = Decimal(int(vat_rate_bps))
    gross = Decimal(int(gross_cents))
    return round_cents((gross * rate) / (Decimal("10000") + rate))


def apply_discount_bps(amount_cents: int, discount_bps: int) -> tuple[int, int]:
    """Return (discount_cents, net_cents) for a basis-point discount."""
    if discount_bps < 0 or discount_bps > 10000:
        raise ValueError("discount_bps must be between 0 and 10000")
    disc = round_cents((Decimal(int(amount_cents)) * Decimal(int(discount_bps))) / Decimal("10000"))
    return disc, int(amount_cents) - disc


def format_cents_eur(cents: int) -> str:
    sign = "-" if cents < 0 else ""
    abs_cents = abs(int(cents))
    return f"{sign}€{abs_cents // 100}.{abs_cents % 100:02d}"


def format_decimal_plain(value: Decimal) -> str:
    s = format(value.normalize(), "f")
    if s == "-0":
        return "0"
    return s


def convert_unit(
    amount: Decimal | int | str,
    from_unit: str,
    to_unit: str,
    custom_conversions: Mapping[tuple[str, str], Decimal] | None = None,
) -> Decimal:
    """Convert an exact Decimal quantity between compatible units."""
    qty = to_decimal(amount)
    src = from_unit.strip().lower()
    dst = to_unit.strip().lower()
    if src == dst:
        return qty
    if custom_conversions:
        if (src, dst) in custom_conversions:
            return qty * to_decimal(custom_conversions[(src, dst)])
        if (dst, src) in custom_conversions:
            factor = to_decimal(custom_conversions[(dst, src)])
            if factor == 0:
                raise UnitMismatchError(f"zero conversion factor between {src!r} and {dst!r}")
            return qty / factor
    if src in _MASS_TO_KG and dst in _MASS_TO_KG:
        return qty * _MASS_TO_KG[src] / _MASS_TO_KG[dst]
    if src in _VOLUME_TO_L and dst in _VOLUME_TO_L:
        return qty * _VOLUME_TO_L[src] / _VOLUME_TO_L[dst]
    if src in _COUNT_TO_UNIT and dst in _COUNT_TO_UNIT:
        return qty
    raise UnitMismatchError(f"incompatible units: cannot convert {src!r} ({unit_dimension(src)}) to {dst!r} ({unit_dimension(dst)})")


@dataclass(frozen=True)
class Quantity:
    value: Decimal
    unit: str

    def __post_init__(self) -> None:
        object.__setattr__(self, "value", to_decimal(self.value))
        object.__setattr__(self, "unit", self.unit.strip().lower())

    def to(self, target_unit: str, custom_conversions: Mapping[tuple[str, str], Decimal] | None = None) -> "Quantity":
        return Quantity(convert_unit(self.value, self.unit, target_unit, custom_conversions), target_unit)

    def __add__(self, other: "Quantity") -> "Quantity":
        if not isinstance(other, Quantity):
            return NotImplemented
        converted = other.to(self.unit)
        return Quantity(self.value + converted.value, self.unit)

    def __sub__(self, other: "Quantity") -> "Quantity":
        if not isinstance(other, Quantity):
            return NotImplemented
        converted = other.to(self.unit)
        return Quantity(self.value - converted.value, self.unit)
