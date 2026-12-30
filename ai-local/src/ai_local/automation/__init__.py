"""Persistent automation engine with idempotency keys, approvals and optional APScheduler."""

from __future__ import annotations

import uuid
from typing import Any

from ai_local.permissions import PermissionLevel, evaluate_execution
from ai_local.storage import LocalStore, dumps, loads, utc_now_iso


def create_task(
    store: LocalStore,
    *,
    name: str,
    agent_name: str,
    action_type: str,
    payload: dict[str, Any] | None = None,
    schedule_cron: str = "",
    permission_level: str = "create_recommend",
) -> dict[str, Any]:
    PermissionLevel(permission_level)
    tid = f"tsk-{uuid.uuid4().hex[:10]}"
    now = utc_now_iso()
    store.execute(
        """
        INSERT INTO tasks (
            id, name, agent_name, action_type, payload_json, schedule_cron,
            permission_level, paused, created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, 0, ?, ?)
        """,
        (tid, name.strip(), agent_name.strip(), action_type.strip(), dumps(payload or {}), schedule_cron, permission_level, now, now),
    )
    return get_task(store, tid)  # type: ignore[return-value]


def list_tasks(store: LocalStore) -> list[dict[str, Any]]:
    rows = store.query_all("SELECT * FROM tasks ORDER BY created_at DESC")
    for row in rows:
        row["payload"] = loads(row.pop("payload_json", "{}"), {})
        row["paused"] = bool(row.get("paused"))
    return rows


def get_task(store: LocalStore, task_id: str) -> dict[str, Any] | None:
    row = store.query_one("SELECT * FROM tasks WHERE id = ?", (task_id,))
    if row is None:
        return None
    row["payload"] = loads(row.pop("payload_json", "{}"), {})
    row["paused"] = bool(row.get("paused"))
    return row


def set_task_paused(store: LocalStore, task_id: str, paused: bool) -> dict[str, Any]:
    cur = store.execute(
        "UPDATE tasks SET paused = ?, updated_at = ? WHERE id = ?",
        (1 if paused else 0, utc_now_iso(), task_id),
    )
    if cur.rowcount == 0:
        raise KeyError(f"task not found: {task_id}")
    return get_task(store, task_id)  # type: ignore[return-value]


def run_task_with_idempotency(
    store: LocalStore,
    *,
    task_id: str | None = None,
    agent_name: str,
    action_type: str,
    idempotency_key: str,
    permission_level: str,
    input_payload: dict[str, Any] | None = None,
    approved: bool = False,
) -> dict[str, Any]:
    existing = store.query_one("SELECT * FROM task_runs WHERE idempotency_key = ?", (idempotency_key,))
    if existing is not None:
        existing["input"] = loads(existing.pop("input_json", "{}"), {})
        existing["output"] = loads(existing.pop("output_json", "{}"), {})
        existing["replayed"] = True
        return existing

    level = PermissionLevel(permission_level)
    allowed, reason = evaluate_execution(level, approved=approved)
    rid = f"run-{uuid.uuid4().hex[:10]}"
    now = utc_now_iso()
    if not allowed:
        store.execute(
            """
            INSERT INTO task_runs (id, task_id, agent_name, idempotency_key, status, input_json, output_json, started_at)
            VALUES (?, ?, ?, ?, 'awaiting_approval', ?, ?, ?)
            """,
            (rid, task_id, agent_name, idempotency_key, dumps(input_payload or {}), dumps({"reason": reason}), now),
        )
        aid = f"apr-{uuid.uuid4().hex[:10]}"
        store.execute(
            """
            INSERT INTO approvals (id, task_run_id, action_type, summary, payload_json, status, created_at)
            VALUES (?, ?, ?, ?, ?, 'pending', ?)
            """,
            (aid, rid, action_type, f"{agent_name}: {action_type}", dumps(input_payload or {}), now),
        )
    else:
        store.execute(
            """
            INSERT INTO task_runs (id, task_id, agent_name, idempotency_key, status, input_json, output_json, started_at, finished_at)
            VALUES (?, ?, ?, ?, 'completed', ?, ?, ?, ?)
            """,
            (rid, task_id, agent_name, idempotency_key, dumps(input_payload or {}), dumps({"reason": reason, "action_type": action_type}), now, now),
        )
        if task_id:
            store.execute("UPDATE tasks SET last_run_at = ?, updated_at = ? WHERE id = ?", (now, now, task_id))

    row = store.query_one("SELECT * FROM task_runs WHERE id = ?", (rid,))
    assert row is not None
    row["input"] = loads(row.pop("input_json", "{}"), {})
    row["output"] = loads(row.pop("output_json", "{}"), {})
    row["replayed"] = False
    return row


def list_approvals(store: LocalStore, status: str | None = None) -> list[dict[str, Any]]:
    if status:
        rows = store.query_all("SELECT * FROM approvals WHERE status = ? ORDER BY created_at DESC", (status,))
    else:
        rows = store.query_all("SELECT * FROM approvals ORDER BY created_at DESC LIMIT 100")
    for row in rows:
        row["payload"] = loads(row.pop("payload_json", "{}"), {})
    return rows


def resolve_approval(store: LocalStore, approval_id: str, *, approve: bool, resolved_by: str) -> dict[str, Any]:
    row = store.query_one("SELECT * FROM approvals WHERE id = ?", (approval_id,))
    if row is None:
        raise KeyError(f"approval not found: {approval_id}")
    if row["status"] != "pending":
        raise ValueError(f"approval already resolved as {row['status']!r}")
    now = utc_now_iso()
    new_status = "approved" if approve else "rejected"
    store.execute(
        "UPDATE approvals SET status = ?, resolved_by = ?, resolved_at = ? WHERE id = ?",
        (new_status, resolved_by, now, approval_id),
    )
    if row.get("task_run_id"):
        run_status = "completed" if approve else "skipped"
        store.execute(
            "UPDATE task_runs SET status = ?, finished_at = ? WHERE id = ?",
            (run_status, now, row["task_run_id"]),
        )
    updated = store.query_one("SELECT * FROM approvals WHERE id = ?", (approval_id,))
    assert updated is not None
    updated["payload"] = loads(updated.pop("payload_json", "{}"), {})
    return updated
