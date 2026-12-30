"""Candidate Python formula generators (safety stock, EWMA demand, reorder point)."""

from __future__ import annotations

TEMPLATES: dict[str, str] = {
    "moving_average": """import math

def calculate(inputs, params):
    history = [float(x) for x in inputs.get("history", [])]
    if not history:
        return {"forecast": 0.0, "safety_stock": 0.0}
    window = max(1, int(params.get("window", 7)))
    recent = history[-window:]
    mean = sum(recent) / len(recent)
    variance = sum((x - mean) ** 2 for x in recent) / max(1, len(recent) - 1) if len(recent) > 1 else 0.0
    lead = max(0.0, float(inputs.get("lead_time_days", 1)))
    z = float(params.get("z_score", 1.28))
    safety = z * math.sqrt(variance) * math.sqrt(lead) if lead > 0 else 0.0
    return {"forecast": round(mean, 4), "safety_stock": round(safety, 4)}
""",
    "ewma": """import math

def calculate(inputs, params):
    history = [float(x) for x in inputs.get("history", [])]
    if not history:
        return {"forecast": 0.0, "safety_stock": 0.0}
    alpha = min(1.0, max(0.05, float(params.get("alpha", 0.35))))
    level = history[0]
    for value in history[1:]:
        level = alpha * value + (1.0 - alpha) * level
    mean = sum(history) / len(history)
    variance = sum((x - mean) ** 2 for x in history) / max(1, len(history) - 1) if len(history) > 1 else 0.0
    lead = max(0.0, float(inputs.get("lead_time_days", 1)))
    z = float(params.get("z_score", 1.65))
    safety = z * math.sqrt(variance) * math.sqrt(lead) if lead > 0 else 0.0
    return {"forecast": round(max(0.0, level), 4), "safety_stock": round(safety, 4)}
""",
    "safety_stock_waste_adjusted": """import math

def calculate(inputs, params):
    history = [float(x) for x in inputs.get("history", [])]
    if not history:
        return {"forecast": 0.0, "safety_stock": 0.0}
    window = max(1, int(params.get("window", 14)))
    recent = history[-window:]
    mean = sum(recent) / len(recent)
    variance = sum((x - mean) ** 2 for x in recent) / max(1, len(recent) - 1) if len(recent) > 1 else 0.0
    lead = max(0.0, float(inputs.get("lead_time_days", 1)))
    waste_factor = 1.0 + max(0.0, float(params.get("waste_rate", 0.03)))
    z = float(params.get("z_score", 1.65))
    demand_forecast = mean * waste_factor
    safety = z * math.sqrt(variance) * math.sqrt(lead) * waste_factor if lead > 0 else 0.0
    return {"forecast": round(demand_forecast, 4), "safety_stock": round(safety, 4)}
""",
}


def generate_candidate_code(template_name: str = "ewma") -> str:
    key = template_name.strip().lower()
    if key not in TEMPLATES:
        raise ValueError(f"unknown formula template {template_name!r}; available: {', '.join(sorted(TEMPLATES))}")
    return TEMPLATES[key]
