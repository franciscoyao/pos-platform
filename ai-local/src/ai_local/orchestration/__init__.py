"""Natural-language orchestrator linking AI explanations strictly to verified Python results."""

from __future__ import annotations

from typing import Any

from ai_local.analytics import decompose_cost_variance, reconcile_settled_sales
from ai_local.providers import invoke_provider
from ai_local.storage import LocalStore


async def handle_ai_query(
    store: LocalStore,
    *,
    prompt: str,
    provider_id: str | None = None,
    allow_external: bool = False,
    context_data: dict[str, Any] | None = None,
) -> dict[str, Any]:
    """Execute deterministic Python calculations first, then synthesize explanation."""
    ctx = context_data or {}
    calculations: dict[str, Any] = {}
    sources: list[str] = []

    if ctx.get("bills"):
        calculations["settled_sales"] = reconcile_settled_sales(ctx["bills"])
        sources.append("settled_bills")
    if ctx.get("baseline") is not None and ctx.get("current") is not None:
        calculations["cost_variance"] = decompose_cost_variance(ctx["baseline"], ctx["current"])
        sources.append("purchase_comparison")

    enriched_prompt = prompt
    if calculations:
        enriched_prompt = (
            f"{prompt}\n\nVerified Python calculations (do not alter numbers):\n{calculations}"
        )

    provider_resp = await invoke_provider(
        store,
        provider_id=provider_id,
        prompt=enriched_prompt,
        task_type="analysis",
        allow_external=allow_external,
    )
    return {
        "prompt": prompt,
        "explanation": provider_resp["text"],
        "provider": {
            "id": provider_resp["provider_id"],
            "model": provider_resp["model"],
            "mode": provider_resp["mode"],
            "fallback_used": provider_resp["fallback_used"],
        },
        "calculations": calculations,
        "sources": sources,
        "formula_versions": {k: v.get("formula_version", "v1") for k, v in calculations.items() if isinstance(v, dict)},
        "suggested_actions": _suggest_actions(calculations),
    }


def _suggest_actions(calculations: dict[str, Any]) -> list[str]:
    actions: list[str] = []
    if "cost_variance" in calculations:
        delta = calculations["cost_variance"].get("total_change_cents", 0)
        if delta > 0:
            actions.append("Compare equivalent suppliers in Price Intelligence for top variance products.")
            actions.append("Generate a 7-sheet Excel variance report in Excel Studio.")
    if "settled_sales" in calculations:
        actions.append("Run consumption forecasting against effective-dated recipes in Model Studio.")
    if not actions:
        actions.append("Sync latest POS snapshot from the Go server before running analysis.")
    return actions
