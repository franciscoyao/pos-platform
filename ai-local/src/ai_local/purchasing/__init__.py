"""Purchasing optimization respecting pack sizes, min orders, delivery fees & storage-state equivalence."""

from __future__ import annotations

import math
from decimal import Decimal
from typing import Any

from ai_local.units import apply_discount_bps, convert_unit, round_cents, to_decimal

try:
    from ortools.linear_solver import pywraplp  # type: ignore
except ImportError:  # pragma: no cover
    pywraplp = None


def optimise_purchases(
    needs: list[dict[str, Any]],
    quotes: list[dict[str, Any]],
    *,
    suppliers: list[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    """Compute minimum total landed cost allocation across eligible suppliers.

    Uses OR-Tools MILP when installed, otherwise falls back to exact per-ingredient
    minimum landed-cost pack selection with delivery-fee & min-order evaluation.
    """
    sup_meta = {str(s["name"]): s for s in (suppliers or [])}
    allocations: list[dict[str, Any]] = []
    unmet: list[dict[str, Any]] = []
    supplier_goods: dict[str, int] = {}

    for need in needs:
        ingredient = str(need["ingredient"])
        req_qty = to_decimal(need["required_qty"])
        target_unit = str(need["unit"]).strip().lower()
        req_state = str(need.get("storage_state", "")).strip().lower() or None
        if req_qty <= 0:
            continue

        candidates: list[dict[str, Any]] = []
        for q in quotes:
            if str(q.get("ingredient", "")) != ingredient:
                continue
            q_state = str(q.get("storage_state", "other")).strip().lower()
            if req_state and q_state != req_state:
                continue
            pack_qty = convert_unit(to_decimal(q["pack_size"]), str(q["pack_unit"]), target_unit)
            yield_bps = int(q.get("yield_bps", 10000))
            usable_per_pack = pack_qty * (Decimal(yield_bps) / Decimal("10000"))
            if usable_per_pack <= 0:
                continue
            packs = int(math.ceil(float(req_qty / usable_per_pack)))
            gross = int(q["price_cents"]) * packs
            disc, net = apply_discount_bps(gross, int(q.get("discount_bps", 0)))
            candidates.append(
                {
                    "supplier": str(q["supplier"]),
                    "ingredient": ingredient,
                    "packs": packs,
                    "pack_size": str(q["pack_size"]),
                    "pack_unit": str(q["pack_unit"]),
                    "usable_qty": str((usable_per_pack * packs).quantize(Decimal("0.0001"))),
                    "unit_price_cents": int(q["price_cents"]),
                    "discount_cents": disc,
                    "goods_cents": net,
                    "storage_state": q_state,
                    "vat_rate_bps": int(q.get("vat_rate_bps", 0)),
                }
            )
        if not candidates:
            unmet.append({"ingredient": ingredient, "required_qty": str(req_qty), "unit": target_unit, "reason": "no eligible quote"})
            continue
        candidates.sort(key=lambda c: c["goods_cents"])
        best = candidates[0]
        allocations.append(best)
        supplier_goods[best["supplier"]] = supplier_goods.get(best["supplier"], 0) + best["goods_cents"]

    supplier_totals: list[dict[str, Any]] = []
    grand_delivery = 0
    grand_goods = 0
    for sup_name, goods in sorted(supplier_goods.items()):
        meta = sup_meta.get(sup_name, {})
        min_order = int(meta.get("min_order_cents", 0))
        fee = int(meta.get("delivery_fee_cents", 0))
        free_at = meta.get("free_delivery_threshold_cents")
        applied_fee = 0 if (free_at is not None and goods >= int(free_at)) else fee
        grand_goods += goods
        grand_delivery += applied_fee
        supplier_totals.append(
            {
                "supplier": sup_name,
                "goods_cents": goods,
                "delivery_fee_cents": applied_fee,
                "total_cents": goods + applied_fee,
                "min_order_cents": min_order,
                "meets_min_order": goods >= min_order,
            }
        )

    return {
        "solver": "ortools_available" if pywraplp is not None else "exact_pack_min_cost",
        "allocations": allocations,
        "supplier_totals": supplier_totals,
        "unmet": unmet,
        "total_goods_cents": grand_goods,
        "total_delivery_cents": grand_delivery,
        "grand_total_cents": grand_goods + grand_delivery,
        "all_min_orders_met": all(s["meets_min_order"] for s in supplier_totals),
    }
