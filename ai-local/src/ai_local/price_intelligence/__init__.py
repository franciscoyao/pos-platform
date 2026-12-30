"""Supplier price intelligence engine with exact unit normalization & equivalence guards."""

from __future__ import annotations

from decimal import Decimal
from typing import Any

from ai_local.units import apply_discount_bps, convert_unit, round_cents, to_decimal, vat_included_cents


def compare_supplier_quotes(
    quotes: list[dict[str, Any]],
    *,
    target_unit: str,
    required_storage_state: str | None = None,
    order_packs: int = 1,
    include_delivery_fee: bool = True,
    exclude_vat_for_comparison: bool = False,
) -> dict[str, Any]:
    """Rank eligible supplier quotes by effective cost per usable target unit."""
    if order_packs <= 0:
        raise ValueError("order_packs must be positive")
    req_state = required_storage_state.strip().lower() if required_storage_state else None
    eligible: list[dict[str, Any]] = []
    ineligible: list[dict[str, Any]] = []

    for q in quotes:
        supplier = str(q.get("supplier", ""))
        product = str(q.get("product", ""))
        storage_state = str(q.get("storage_state", "other")).strip().lower()
        pack_size = to_decimal(q["pack_size"])
        pack_unit = str(q["pack_unit"]).strip().lower()
        price_cents = int(q["price_cents"])
        vat_rate_bps = int(q.get("vat_rate_bps", 0))
        discount_bps = int(q.get("discount_bps", 0))
        yield_bps = int(q.get("yield_bps", 10000))
        delivery_fee_cents = int(q.get("delivery_fee_cents", 0))
        free_threshold = q.get("free_delivery_threshold_cents")
        min_order_cents = int(q.get("min_order_cents", 0))

        if yield_bps <= 0 or yield_bps > 10000:
            raise ValueError("yield_bps must be between 1 and 10000")

        pack_qty_in_target = convert_unit(pack_size, pack_unit, target_unit)
        usable_qty_per_pack = pack_qty_in_target * (Decimal(yield_bps) / Decimal("10000"))

        gross_order = price_cents * order_packs
        disc_cents, net_order = apply_discount_bps(gross_order, discount_bps)
        vat_cents = vat_included_cents(net_order, vat_rate_bps)
        comparable_goods = net_order - vat_cents if exclude_vat_for_comparison else net_order

        applied_delivery = 0
        if include_delivery_fee:
            if free_threshold is not None and net_order >= int(free_threshold):
                applied_delivery = 0
            else:
                applied_delivery = delivery_fee_cents
        total_effective_cents = comparable_goods + applied_delivery
        total_usable = usable_qty_per_pack * Decimal(order_packs)
        effective_per_unit = Decimal(total_effective_cents) / total_usable

        row = {
            "supplier": supplier,
            "product": product,
            "storage_state": storage_state,
            "pack_size": str(pack_size),
            "pack_unit": pack_unit,
            "target_unit": target_unit,
            "yield_bps": yield_bps,
            "gross_order_cents": gross_order,
            "discount_cents": disc_cents,
            "vat_cents": vat_cents,
            "delivery_fee_applied_cents": applied_delivery,
            "effective_total_cents": total_effective_cents,
            "usable_qty": str(total_usable.quantize(Decimal("0.0001"))),
            "effective_cost_per_unit_cents": round_cents(effective_per_unit),
            "effective_cost_per_unit_decimal": str(effective_per_unit.quantize(Decimal("0.0001"))),
            "meets_min_order": net_order >= min_order_cents,
        }

        reasons: list[str] = []
        if req_state and storage_state != req_state:
            reasons.append(f"storage_state '{storage_state}' != required '{req_state}'")
        if net_order < min_order_cents:
            reasons.append(f"order {net_order}c below minimum {min_order_cents}c")
        if reasons:
            row["ineligible_reasons"] = reasons
            ineligible.append(row)
        else:
            eligible.append(row)

    eligible.sort(key=lambda r: Decimal(r["effective_cost_per_unit_decimal"]))
    return {
        "target_unit": target_unit,
        "required_storage_state": req_state,
        "best": eligible[0] if eligible else None,
        "eligible": eligible,
        "ineligible": ineligible,
        "formula_version": "price-normalization-v1",
    }
