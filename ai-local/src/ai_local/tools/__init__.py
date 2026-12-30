"""Typed tool registry with permission tiers and schema metadata."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Callable

from ai_local.permissions import PermissionLevel


@dataclass(frozen=True)
class ToolSpec:
    name: str
    description: str
    permission_level: PermissionLevel
    input_schema: dict[str, Any]
    handler: Callable[..., Any] | None = None

    def to_public_dict(self) -> dict[str, Any]:
        return {
            "name": self.name,
            "description": self.description,
            "permission_level": self.permission_level.value,
            "input_schema": self.input_schema,
        }


class ToolRegistry:
    def __init__(self) -> None:
        self._tools: dict[str, ToolSpec] = {}

    def register(self, spec: ToolSpec) -> None:
        self._tools[spec.name] = spec

    def get(self, name: str) -> ToolSpec:
        if name not in self._tools:
            raise KeyError(f"unknown tool: {name}")
        return self._tools[name]

    def list_tools(self) -> list[dict[str, Any]]:
        return [t.to_public_dict() for t in sorted(self._tools.values(), key=lambda x: x.name)]


def build_default_registry() -> ToolRegistry:
    reg = ToolRegistry()
    specs = [
        ToolSpec(
            name="analytics.reconcile_sales",
            description="Reconcile settled POS bills using exact integer cents and VAT-inclusive rules.",
            permission_level=PermissionLevel.READ_ANALYSE,
            input_schema={"type": "object", "properties": {"bills": {"type": "array"}}, "required": ["bills"]},
        ),
        ToolSpec(
            name="analytics.cost_variance",
            description="Decompose supplier cost change into price variance vs quantity variance.",
            permission_level=PermissionLevel.READ_ANALYSE,
            input_schema={"type": "object", "properties": {"baseline": {"type": "array"}, "current": {"type": "array"}}},
        ),
        ToolSpec(
            name="analytics.sql_query",
            description="Validate and execute read-only SQL over approved analytics.* views.",
            permission_level=PermissionLevel.READ_ANALYSE,
            input_schema={"type": "object", "properties": {"sql": {"type": "string"}, "restaurant_id": {"type": "string"}}},
        ),
        ToolSpec(
            name="documents.verify_invoice",
            description="Independently recalculate invoice totals, discounts and VAT against extracted lines.",
            permission_level=PermissionLevel.READ_ANALYSE,
            input_schema={"type": "object", "properties": {"lines": {"type": "array"}, "stated_total_cents": {"type": "integer"}}},
        ),
        ToolSpec(
            name="prices.compare_suppliers",
            description="Normalize supplier quotes per usable base unit with fresh-vs-frozen equivalence checks.",
            permission_level=PermissionLevel.READ_ANALYSE,
            input_schema={"type": "object", "properties": {"quotes": {"type": "array"}, "target_storage_state": {"type": "string"}}},
        ),
        ToolSpec(
            name="formulas.create_candidate",
            description="Store a new candidate Python formula version for sandbox testing.",
            permission_level=PermissionLevel.CREATE_RECOMMEND,
            input_schema={"type": "object", "properties": {"name": {"type": "string"}, "code": {"type": "string"}}},
        ),
        ToolSpec(
            name="formulas.backtest",
            description="Run sandboxed chronological backtesting and compute MAE/RMSE/WAPE/bias/stockout/waste.",
            permission_level=PermissionLevel.CREATE_RECOMMEND,
            input_schema={"type": "object", "properties": {"formula_version_id": {"type": "string"}}},
        ),
        ToolSpec(
            name="excel.create_report",
            description="Generate a verified 7-sheet analytical Excel workbook with exact Python calculations.",
            permission_level=PermissionLevel.CREATE_RECOMMEND,
            input_schema={"type": "object", "properties": {"title": {"type": "string"}, "data": {"type": "object"}}},
        ),
        ToolSpec(
            name="purchasing.optimise",
            description="Compute optimal reorder quantities and supplier allocation respecting min orders and delivery fees.",
            permission_level=PermissionLevel.CREATE_RECOMMEND,
            input_schema={"type": "object", "properties": {"needs": {"type": "array"}, "quotes": {"type": "array"}}},
        ),
        ToolSpec(
            name="shopping_list.apply",
            description="Submit approved shopping-list draft purchases to the central Go API via idempotent outbox.",
            permission_level=PermissionLevel.RULE_CONTROLLED,
            input_schema={"type": "object", "properties": {"items": {"type": "array"}, "idempotency_key": {"type": "string"}}},
        ),
        ToolSpec(
            name="formulas.activate_high_risk",
            description="Activate a high-risk business formula or production code change (human approval required).",
            permission_level=PermissionLevel.APPROVAL_REQUIRED,
            input_schema={"type": "object", "properties": {"formula_version_id": {"type": "string"}}},
        ),
        ToolSpec(
            name="app_control.dispatch",
            description="Queue a native Flutter Admin command without simulated UI clicks.",
            permission_level=PermissionLevel.RULE_CONTROLLED,
            input_schema={"type": "object", "properties": {"command_name": {"type": "string"}, "args": {"type": "object"}}},
        ),
    ]
    for s in specs:
        reg.register(s)
    return reg
