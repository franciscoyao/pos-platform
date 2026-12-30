"""Exact financial analytics matching POS Platform v2 settled-bill definitions."""

from __future__ import annotations

from decimal import Decimal
from typing import Any

from ai_local.units import round_cents, to_decimal, vat_included_cents


def reconcile_settled_sales(bills: list[dict[str, Any]]) -> dict[str, Any]:
    """Summarize strictly settled bills ('paid' or 'closed') using integer cents."""
    gross_sales = 0
    discounts = 0
    net_sales = 0
    vat_total = 0
    paid_bills = 0
    ignored_unsettled = 0
    vat_by_rate: dict[int, dict[str, int]] = {}

    for bill in bills:
        status = str(bill.get("status", "")).lower()
        if status not in {"paid", "closed"}:
            ignored_unsettled += 1
            continue
        gross_sales += int(bill.get("subtotal_cents", 0))
        discounts += int(bill.get("discount_cents", 0))
        net_sales += int(bill.get("total_cents", 0))
        vat_total += int(bill.get("vat_cents", 0))
        paid_bills += 1
        for item in bill.get("items") or []:
            rate = int(item.get("vat_rate_bps", 0))
            line_total = int(item.get("line_total_cents", 0))
            vat_extracted = vat_included_cents(line_total, rate)
            bucket = vat_by_rate.setdefault(rate, {"rate_bps": rate, "gross_cents": 0, "vat_cents": 0, "net_cents": 0})
            bucket["gross_cents"] += line_total
            bucket["vat_cents"] += vat_extracted
            bucket["net_cents"] += line_total - vat_extracted

    avg_ticket = net_sales // paid_bills if paid_bills > 0 else 0
    return {
        "gross_sales_cents": gross_sales,
        "discount_cents": discounts,
        "net_sales_cents": net_sales,
        "vat_cents": vat_total,
        "paid_bills": paid_bills,
        "ignored_unsettled_bills": ignored_unsettled,
        "average_ticket_cents": avg_ticket,
        "vat_breakdown": [vat_by_rate[k] for k in sorted(vat_by_rate)],
        "formula_version": "settled-sales-v1",
    }


def decompose_cost_variance(
    baseline: list[dict[str, Any]],
    current: list[dict[str, Any]],
) -> dict[str, Any]:
    """Exact price-vs-quantity decomposition (Laspeyres price + current quantity effect).

    total_change = (P1 * Q1 - P0 * Q0)
    price_effect = (P1 - P0) * Q1
    qty_effect   = (Q1 - Q0) * P0
    Invariant: price_effect + qty_effect == total_change (exact in Decimal before rounding).
    """
    base_map: dict[str, dict[str, Decimal]] = {}
    for row in baseline:
        key = str(row["product"])
        qty = to_decimal(row["quantity"])
        spend = Decimal(int(row["spend_cents"]))
        entry = base_map.setdefault(key, {"qty": Decimal("0"), "spend": Decimal("0")})
        entry["qty"] += qty
        entry["spend"] += spend

    curr_map: dict[str, dict[str, Decimal]] = {}
    for row in current:
        key = str(row["product"])
        qty = to_decimal(row["quantity"])
        spend = Decimal(int(row["spend_cents"]))
        entry = curr_map.setdefault(key, {"qty": Decimal("0"), "spend": Decimal("0")})
        entry["qty"] += qty
        entry["spend"] += spend

    all_products = sorted(set(base_map) | set(curr_map))
    details: list[dict[str, Any]] = []
    total_base = Decimal("0")
    total_curr = Decimal("0")
    total_price_eff = Decimal("0")
    total_qty_eff = Decimal("0")

    for prod in all_products:
        b = base_map.get(prod, {"qty": Decimal("0"), "spend": Decimal("0")})
        c = curr_map.get(prod, {"qty": Decimal("0"), "spend": Decimal("0")})
        b_spend = b["spend"]
        c_spend = c["spend"]
        delta = c_spend - b_spend
        if b["qty"] > 0 and c["qty"] > 0:
            p0 = b_spend / b["qty"]
            p1 = c_spend / c["qty"]
            price_eff = (p1 - p0) * c["qty"]
            qty_eff = (c["qty"] - b["qty"]) * p0
        elif b["qty"] == 0:
            price_eff = Decimal("0")
            qty_eff = c_spend
        else:
            price_eff = Decimal("0")
            qty_eff = -b_spend

        total_base += b_spend
        total_curr += c_spend
        total_price_eff += price_eff
        total_qty_eff += qty_eff
        details.append(
            {
                "product": prod,
                "baseline_spend_cents": round_cents(b_spend),
                "current_spend_cents": round_cents(c_spend),
                "total_change_cents": round_cents(delta),
                "price_effect_cents": round_cents(price_eff),
                "quantity_effect_cents": round_cents(qty_eff),
                "baseline_qty": str(b["qty"]),
                "current_qty": str(c["qty"]),
            }
        )

    details.sort(key=lambda r: abs(r["total_change_cents"]), reverse=True)
    total_change = total_curr - total_base
    pct_change = (
        str(((total_change / total_base) * Decimal("100")).quantize(Decimal("0.01")))
        if total_base > 0
        else None
    )
    return {
        "baseline_total_cents": round_cents(total_base),
        "current_total_cents": round_cents(total_curr),
        "total_change_cents": round_cents(total_change),
        "total_change_pct": pct_change,
        "price_effect_cents": round_cents(total_price_eff),
        "quantity_effect_cents": round_cents(total_qty_eff),
        "products": details,
        "formula_version": "cost-variance-v1",
    }
