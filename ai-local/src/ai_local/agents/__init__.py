"""Definitions for the 10 specialized agents sharing the typed tool registry."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any


@dataclass(frozen=True)
class AgentDefinition:
    name: str
    role: str
    allowed_tools: tuple[str, ...]
    default_permission: str

    def to_dict(self) -> dict[str, Any]:
        return {
            "name": self.name,
            "role": self.role,
            "allowed_tools": list(self.allowed_tools),
            "default_permission": self.default_permission,
        }


AGENTS: dict[str, AgentDefinition] = {
    "data_analyst": AgentDefinition(
        name="data_analyst",
        role="Analyse sales, finance, stock and restaurant performance",
        allowed_tools=("analytics.reconcile_sales", "analytics.cost_variance", "analytics.sql_query"),
        default_permission="read_analyse",
    ),
    "formula_engineer": AgentDefinition(
        name="formula_engineer",
        role="Develop mathematical formulas and Python code",
        allowed_tools=("formulas.create_candidate", "formulas.backtest", "formulas.activate_high_risk"),
        default_permission="create_recommend",
    ),
    "forecasting_agent": AgentDefinition(
        name="forecasting_agent",
        role="Evaluate and improve consumption prediction",
        allowed_tools=("analytics.sql_query", "formulas.backtest"),
        default_permission="create_recommend",
    ),
    "document_agent": AgentDefinition(
        name="document_agent",
        role="Process local invoices and receipts",
        allowed_tools=("documents.verify_invoice",),
        default_permission="read_analyse",
    ),
    "price_intelligence_agent": AgentDefinition(
        name="price_intelligence_agent",
        role="Research supplier prices and product alternatives",
        allowed_tools=("prices.compare_suppliers",),
        default_permission="read_analyse",
    ),
    "purchasing_agent": AgentDefinition(
        name="purchasing_agent",
        role="Calculate purchase quantities and optimise suppliers",
        allowed_tools=("prices.compare_suppliers", "purchasing.optimise", "shopping_list.apply", "excel.create_report"),
        default_permission="rule_controlled",
    ),
    "excel_agent": AgentDefinition(
        name="excel_agent",
        role="Create, analyse and modify Excel workbooks",
        allowed_tools=("excel.create_report",),
        default_permission="create_recommend",
    ),
    "inventory_agent": AgentDefinition(
        name="inventory_agent",
        role="Detect stock discrepancies, shortages and waste",
        allowed_tools=("analytics.sql_query",),
        default_permission="read_analyse",
    ),
    "development_agent": AgentDefinition(
        name="development_agent",
        role="Test and propose Python code improvements",
        allowed_tools=("formulas.create_candidate", "formulas.backtest"),
        default_permission="create_recommend",
    ),
    "provider_manager": AgentDefinition(
        name="provider_manager",
        role="Select local models and external APIs",
        allowed_tools=("app_control.dispatch",),
        default_permission="rule_controlled",
    ),
}


def list_agents() -> list[dict[str, Any]]:
    return [agent.to_dict() for agent in AGENTS.values()]
