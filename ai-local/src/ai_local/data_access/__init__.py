"""Data access layer: Go API client, approved analytics SQL guard, and DuckDB snapshots."""

from .go_client import PosGoClient
from .sql_guard import APPROVED_ANALYTICS_VIEWS, SQLGuardError, validate_analytics_sql

__all__ = ["PosGoClient", "APPROVED_ANALYTICS_VIEWS", "SQLGuardError", "validate_analytics_sql"]
