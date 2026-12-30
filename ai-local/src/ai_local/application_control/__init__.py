"""Native Admin Control Gateway command queue and connector registry."""

from __future__ import annotations

import uuid
from typing import Any

from ai_local.storage import LocalStore, dumps, loads, utc_now_iso

ALLOWED_ADMIN_COMMANDS: frozenset[str] = frozenset(
    {
        "get_current_screen",
        "navigate_to",
        "select_restaurant",
        "set_date_range",
        "get_dashboard_data",
        "run_python_analysis",
        "create_excel_report",
        "preview_formula_change",
        "preview_shopping_list",
        "apply_shopping_list_update",
    }
)


def enqueue_command(store: LocalStore, command_name: str, args: dict[str, Any] | None = None) -> dict[str, Any]:
    cmd = command_name.strip()
    if cmd not in ALLOWED_ADMIN_COMMANDS:
        raise ValueError(
            f"unsupported admin command {cmd!r}; allowed: {', '.join(sorted(ALLOWED_ADMIN_COMMANDS))}"
        )
    cid = f"cmd-{uuid.uuid4().hex[:10]}"
    now = utc_now_iso()
    store.execute(
        "INSERT INTO app_control_commands (id, command_name, args_json, status, result_json, created_at) "
        "VALUES (?, ?, ?, 'pending', '{}', ?)",
        (cid, cmd, dumps(args or {}), now),
    )
    return get_command(store, cid)  # type: ignore[return-value]


def list_pending_commands(store: LocalStore, limit: int = 50) -> list[dict[str, Any]]:
    rows = store.query_all(
        "SELECT * FROM app_control_commands WHERE status = 'pending' ORDER BY created_at ASC LIMIT ?",
        (max(1, min(limit, 100)),),
    )
    for row in rows:
        row["args"] = loads(row.pop("args_json", "{}"), {})
        row["result"] = loads(row.pop("result_json", "{}"), {})
    return rows


def ack_command(
    store: LocalStore,
    command_id: str,
    *,
    ok: bool = True,
    result: dict[str, Any] | None = None,
) -> dict[str, Any]:
    status = "acked" if ok else "failed"
    cur = store.execute(
        "UPDATE app_control_commands SET status = ?, result_json = ?, acked_at = ? WHERE id = ?",
        (status, dumps(result or {}), utc_now_iso(), command_id),
    )
    if cur.rowcount == 0:
        raise KeyError(f"command not found: {command_id}")
    return get_command(store, command_id)  # type: ignore[return-value]


def get_command(store: LocalStore, command_id: str) -> dict[str, Any] | None:
    row = store.query_one("SELECT * FROM app_control_commands WHERE id = ?", (command_id,))
    if row is None:
        return None
    row["args"] = loads(row.pop("args_json", "{}"), {})
    row["result"] = loads(row.pop("result_json", "{}"), {})
    return row
