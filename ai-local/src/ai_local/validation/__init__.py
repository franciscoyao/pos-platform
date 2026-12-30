"""Forecast evaluation metrics and automated edge-case validation checks."""

from __future__ import annotations

import math
from typing import Any, Callable


def evaluate_forecast_metrics(actuals: list[float], forecasts: list[float]) -> dict[str, float]:
    """Compute MAE, RMSE, WAPE, forecast bias, stockout rate and waste rate."""
    if len(actuals) != len(forecasts):
        raise ValueError("actuals and forecasts must have identical length")
    if not actuals:
        return {
            "mae": 0.0,
            "rmse": 0.0,
            "wape": 0.0,
            "bias": 0.0,
            "stockout_rate": 0.0,
            "waste_rate": 0.0,
            "observations": 0.0,
        }
    n = len(actuals)
    abs_errors = [abs(a - f) for a, f in zip(actuals, forecasts)]
    sq_errors = [(a - f) ** 2 for a, f in zip(actuals, forecasts)]
    total_actual = sum(actuals)
    signed_sum = sum(f - a for a, f in zip(actuals, forecasts))
    stockouts = sum(1 for a, f in zip(actuals, forecasts) if f < a)
    excess = sum(max(0.0, f - a) for a, f in zip(actuals, forecasts))
    return {
        "mae": round(sum(abs_errors) / n, 4),
        "rmse": round(math.sqrt(sum(sq_errors) / n), 4),
        "wape": round(sum(abs_errors) / total_actual, 4) if total_actual > 0 else 0.0,
        "bias": round(signed_sum / n, 4),
        "stockout_rate": round(stockouts / n, 4),
        "waste_rate": round(excess / total_actual, 4) if total_actual > 0 else 0.0,
        "observations": float(n),
    }


def run_edge_case_checks(runner: Callable[[dict[str, Any]], Any]) -> dict[str, Any]:
    """Verify formula handles zeros, empty history, spikes and high lead times gracefully."""
    cases = [
        ("zero_demand", {"history": [0, 0, 0, 0], "lead_time_days": 2}),
        ("empty_history", {"history": [], "lead_time_days": 1}),
        ("single_point", {"history": [5], "lead_time_days": 3}),
        ("demand_spike", {"history": [10, 10, 12, 80, 11, 10], "lead_time_days": 2}),
        ("zero_lead_time", {"history": [4, 6, 5, 7], "lead_time_days": 0}),
    ]
    results: list[dict[str, Any]] = []
    all_passed = True
    for name, sample in cases:
        try:
            out = runner(sample)
            val = float(out["forecast"]) if isinstance(out, dict) and "forecast" in out else float(out)
            finite = math.isfinite(val) and val >= 0
            results.append({"case": name, "passed": finite, "output": out})
            if not finite:
                all_passed = False
        except Exception as exc:
            all_passed = False
            results.append({"case": name, "passed": False, "error": str(exc)})
    return {"all_passed": all_passed, "cases": results}
