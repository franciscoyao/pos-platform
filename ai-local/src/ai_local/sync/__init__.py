"""Cursor-based sync pull from Go API and transactional outbox push with idempotency."""

from __future__ import annotations

import uuid
from typing import Any

from ai_local.data_access import PosGoClient
from ai_local.storage import LocalStore, dumps, loads, utc_now_iso


async def pull_snapshot(
    store: LocalStore,
    client: PosGoClient,
    *,
    restaurant_id: str,
    from_date: str | None = None,
    to_date: str | None = None,
) -> dict[str, Any]:
    snap = await client.fetch_sync_snapshot(restaurant_id, from_date=from_date, to_date=to_date)
    cursor = str(snap.get("cursor") or utc_now_iso())
    now = utc_now_iso()
    for table_key in (
        "ingredients",
        "inventory_positions",
        "suppliers",
        "supplier_products",
        "price_history",
        "sales_daily",
    ):
        rows = snap.get(table_key) or []
        store.write_snapshot_parquet(f"{restaurant_id.replace('-', '')[:8]}_{table_key}", rows)
    store.execute(
        """
        INSERT INTO sync_cursors (restaurant_id, stream_name, cursor_value, synced_at)
        VALUES (?, 'snapshot', ?, ?)
        ON CONFLICT(restaurant_id, stream_name) DO UPDATE SET
            cursor_value = excluded.cursor_value,
            synced_at = excluded.synced_at
        """,
        (restaurant_id, cursor, now),
    )
    return {
        "restaurant_id": restaurant_id,
        "cursor": cursor,
        "synced_at": now,
        "counts": {
            "ingredients": len(snap.get("ingredients") or []),
            "inventory_positions": len(snap.get("inventory_positions") or []),
            "recipes": len(snap.get("recipes") or []),
            "suppliers": len(snap.get("suppliers") or []),
            "price_history": len(snap.get("price_history") or []),
            "sales_daily": len(snap.get("sales_daily") or []),
        },
    }


def enqueue_outbox_operation(
    store: LocalStore,
    *,
    restaurant_id: str,
    idempotency_key: str,
    operation_type: str,
    payload: dict[str, Any],
) -> dict[str, Any]:
    existing = store.query_one("SELECT * FROM sync_outbox WHERE idempotency_key = ?", (idempotency_key,))
    if existing is not None:
        existing["payload"] = loads(existing.pop("payload_json", "{}"), {})
        return existing
    oid = f"out-{uuid.uuid4().hex[:10]}"
    now = utc_now_iso()
    store.execute(
        """
        INSERT INTO sync_outbox (
            id, restaurant_id, idempotency_key, operation_type, payload_json,
            status, attempts, created_at
        ) VALUES (?, ?, ?, ?, ?, 'pending', 0, ?)
        """,
        (oid, restaurant_id, idempotency_key, operation_type, dumps(payload), now),
    )
    row = store.query_one("SELECT * FROM sync_outbox WHERE id = ?", (oid,))
    assert row is not None
    row["payload"] = loads(row.pop("payload_json", "{}"), {})
    return row


async def flush_outbox(store: LocalStore, client: PosGoClient, limit: int = 25) -> dict[str, Any]:
    pending = store.query_all(
        "SELECT * FROM sync_outbox WHERE status = 'pending' ORDER BY created_at ASC LIMIT ?",
        (max(1, min(limit, 100)),),
    )
    synced = 0
    failed = 0
    for row in pending:
        try:
            resp = await client.submit_sync_operation(
                restaurant_id=row["restaurant_id"],
                idempotency_key=row["idempotency_key"],
                operation_type=row["operation_type"],
                payload=loads(row["payload_json"], {}),
            )
            store.execute(
                "UPDATE sync_outbox SET status = 'synced', attempts = attempts + 1, result_ref = ?, synced_at = ?, last_error = '' WHERE id = ?",
                (str(resp.get("result_ref", "")), utc_now_iso(), row["id"]),
            )
            synced += 1
        except Exception as exc:
            store.execute(
                "UPDATE sync_outbox SET attempts = attempts + 1, last_error = ? WHERE id = ?",
                (str(exc)[:300], row["id"]),
            )
            failed += 1
    return {"processed": len(pending), "synced": synced, "failed": failed}


def sync_status(store: LocalStore) -> dict[str, Any]:
    cursors = store.query_all("SELECT * FROM sync_cursors ORDER BY synced_at DESC")
    outbox = store.query_all("SELECT * FROM sync_outbox ORDER BY created_at DESC LIMIT 50")
    for row in outbox:
        row["payload"] = loads(row.pop("payload_json", "{}"), {})
    pending_count = store.query_one("SELECT COUNT(*) AS n FROM sync_outbox WHERE status = 'pending'")
    return {
        "cursors": cursors,
        "pending_outbox_count": int((pending_count or {}).get("n") or 0),
        "recent_outbox": outbox,
    }
