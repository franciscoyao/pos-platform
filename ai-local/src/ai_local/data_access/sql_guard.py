"""Restricted read-only SQL validator for approved analytics.* views."""

from __future__ import annotations

import re
from datetime import date

APPROVED_ANALYTICS_VIEWS: frozenset[str] = frozenset(
    {
        "analytics.sales_daily",
        "analytics.sales_by_product",
        "analytics.sales_by_restaurant",
        "analytics.recipe_consumption",
        "analytics.stock_movements",
        "analytics.waste_history",
        "analytics.supplier_price_history",
        "analytics.purchase_history",
        "analytics.inventory_position",
    }
)

_FORBIDDEN_TOKENS = re.compile(
    r"\b(insert|update|delete|drop|alter|create|truncate|grant|revoke|copy|vacuum|analyze|execute|call|do|pg_catalog|pg_shadow|pg_authid|information_schema|dblink)\b",
    re.IGNORECASE,
)
_RELATION_RE = re.compile(r"\b(?:from|join)\s+([a-zA-Z_][a-zA-Z0-9_.]*)", re.IGNORECASE)


class SQLGuardError(ValueError):
    """Raised when a query violates the restricted analytics SQL policy."""


def validate_analytics_sql(
    sql: str,
    *,
    restaurant_id: str,
    from_date: str | None = None,
    to_date: str | None = None,
    max_range_days: int = 366,
    max_rows: int = 1000,
) -> dict[str, object]:
    """Validate SQL strictly allows read-only SELECT/WITH over approved analytics.* views."""
    cleaned = sql.strip()
    if not cleaned:
        raise SQLGuardError("SQL query must not be empty")
    if ";" in cleaned.rstrip(";"):
        raise SQLGuardError("multiple SQL statements are forbidden")
    cleaned = cleaned.rstrip(";").strip()
    if "--" in cleaned or "/*" in cleaned or "*/" in cleaned:
        raise SQLGuardError("SQL comments are forbidden in validated analytical queries")
    if not re.match(r"^(select|with)\b", cleaned, re.IGNORECASE):
        raise SQLGuardError("only SELECT or WITH queries are permitted")
    if _FORBIDDEN_TOKENS.search(cleaned):
        raise SQLGuardError("query contains a forbidden keyword or restricted system schema")
    if not restaurant_id.strip():
        raise SQLGuardError("restaurant_id scope is required")
    if from_date and to_date:
        start = date.fromisoformat(from_date)
        end = date.fromisoformat(to_date)
        if end < start:
            raise SQLGuardError("to_date must be on or after from_date")
        if (end - start).days + 1 > max_range_days:
            raise SQLGuardError(f"date range exceeds maximum {max_range_days} days")

    relations = [m.group(1).lower() for m in _RELATION_RE.finditer(cleaned)]
    if not relations:
        raise SQLGuardError("query must select from at least one approved analytics view")

    # Collect CTE names defined in WITH clause so references to them pass validation.
    cte_names = {
        m.group(1).lower()
        for m in re.finditer(r"(?:with|,)\s*([a-zA-Z_][a-zA-Z0-9_]*)\s+as\s*\(", cleaned, re.IGNORECASE)
    }
    disallowed = [rel for rel in relations if rel not in APPROVED_ANALYTICS_VIEWS and rel not in cte_names]
    if disallowed:
        raise SQLGuardError(
            f"unapproved tables/views referenced: {', '.join(sorted(set(disallowed)))}; "
            f"only {', '.join(sorted(APPROVED_ANALYTICS_VIEWS))} are allowed"
        )

    # Ensure row cap.
    limit_match = re.search(r"\blimit\s+(\d+)\b", cleaned, re.IGNORECASE)
    if limit_match:
        requested = int(limit_match.group(1))
        if requested > max_rows:
            cleaned = re.sub(r"\blimit\s+\d+\b", f"LIMIT {max_rows}", cleaned, count=1, flags=re.IGNORECASE)
    else:
        cleaned = f"{cleaned} LIMIT {max_rows}"

    return {
        "validated_sql": cleaned,
        "views": sorted({rel for rel in relations if rel in APPROVED_ANALYTICS_VIEWS}),
        "restaurant_id": restaurant_id,
        "max_rows": max_rows,
        "timeout_seconds": 10,
    }
