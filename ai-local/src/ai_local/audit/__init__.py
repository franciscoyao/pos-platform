"""Append-only audit logging for all AI reads, tool executions and writes."""

from __future__ import annotations

from typing import Any

from ai_local.storage import LocalStore, dumps, loads, utc_now_iso


def record_audit(
    store: LocalStore,
    *,
    actor: str,
    action: str,
    resource: str,
    permission_level: str,
    outcome: str,
    details: dict[str, Any] | None = None,
) -> None:
    store.execute(
        """
        INSERT INTO audit_log (actor, action, resource, permission_level, outcome, details_json, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?)
        """,
        (actor, action, resource, permission_level, outcome, dumps(details or {}), utc_now_iso()),
    )


def list_audit_events(store: LocalStore, limit: int = 100) -> list[dict[str, Any]]:
    capped = max(1, min(int(limit), 500))
    rows = store.query_all(
        "SELECT id, actor, action, resource, permission_level, outcome, details_json, created_at "
        "FROM audit_log ORDER BY id DESC LIMIT ?",
        (capped,),
    )
    for row in rows:
        row["details"] = loads(row.pop("details_json", "{}"), {})
    return rows
