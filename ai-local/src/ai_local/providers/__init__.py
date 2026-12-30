"""AI model provider manager with local-first routing, privacy gate, keyring secrets & fallback."""

from __future__ import annotations

import os
import uuid
from typing import Any

import httpx

from ai_local.storage import LocalStore, dumps, loads, utc_now_iso

try:
    import keyring  # type: ignore
except ImportError:  # pragma: no cover
    keyring = None


class PrivacyPolicyError(PermissionError):
    """Raised when an external model call violates the privacy classification."""


def resolve_secret(secret_ref: str) -> str:
    """Resolve an API key strictly from OS keyring or environment variable."""
    ref = secret_ref.strip()
    if not ref:
        return ""
    if ref.startswith("env://"):
        return os.environ.get(ref[6:], "")
    if ref.startswith("keyring://") and keyring is not None:
        spec = ref[10:]
        if "/" in spec:
            service, account = spec.split("/", 1)
            return keyring.get_password(service, account) or ""
    raise ValueError("secret_ref must use env://VAR_NAME or keyring://service/account; raw secrets are forbidden")


def ensure_default_provider(store: LocalStore) -> None:
    existing = store.query_one("SELECT id FROM providers LIMIT 1")
    if existing is not None:
        return
    now = utc_now_iso()
    store.execute(
        """
        INSERT INTO providers (
            id, name, provider_type, base_url, model_name, secret_ref,
            privacy_class, supported_tasks, max_context_tokens, max_concurrency,
            daily_cost_limit_cents, fallback_provider_id, enabled, last_status,
            created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (
            "local-deterministic",
            "Local Python Deterministic Analyst",
            "local_deterministic",
            "",
            "python-exact-v1",
            "",
            "local_only",
            dumps(["analysis", "formula", "forecasting", "purchasing"]),
            32768,
            4,
            0,
            None,
            1,
            "ready",
            now,
            now,
        ),
    )


def list_providers(store: LocalStore) -> list[dict[str, Any]]:
    ensure_default_provider(store)
    rows = store.query_all("SELECT * FROM providers ORDER BY enabled DESC, name ASC")
    for row in rows:
        row["supported_tasks"] = loads(row.get("supported_tasks"), [])
        row["enabled"] = bool(row.get("enabled"))
    return rows


def upsert_provider(store: LocalStore, payload: dict[str, Any]) -> dict[str, Any]:
    secret_ref = str(payload.get("secret_ref", "")).strip()
    if secret_ref and not (secret_ref.startswith("env://") or secret_ref.startswith("keyring://")):
        raise ValueError("secret_ref must use env://VAR or keyring://service/account (never store raw API keys)")
    pid = str(payload.get("id") or f"prov-{uuid.uuid4().hex[:10]}")
    now = utc_now_iso()
    existing = store.query_one("SELECT id, created_at FROM providers WHERE id = ?", (pid,))
    created_at = existing["created_at"] if existing else now
    tasks = payload.get("supported_tasks") or ["analysis"]
    store.execute(
        """
        INSERT INTO providers (
            id, name, provider_type, base_url, model_name, secret_ref,
            privacy_class, supported_tasks, max_context_tokens, max_concurrency,
            daily_cost_limit_cents, fallback_provider_id, enabled, last_status,
            quality_score, created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(id) DO UPDATE SET
            name = excluded.name,
            provider_type = excluded.provider_type,
            base_url = excluded.base_url,
            model_name = excluded.model_name,
            secret_ref = excluded.secret_ref,
            privacy_class = excluded.privacy_class,
            supported_tasks = excluded.supported_tasks,
            max_context_tokens = excluded.max_context_tokens,
            max_concurrency = excluded.max_concurrency,
            daily_cost_limit_cents = excluded.daily_cost_limit_cents,
            fallback_provider_id = excluded.fallback_provider_id,
            enabled = excluded.enabled,
            updated_at = excluded.updated_at
        """,
        (
            pid,
            str(payload["name"]).strip(),
            str(payload["provider_type"]).strip(),
            str(payload.get("base_url", "")).strip().rstrip("/"),
            str(payload["model_name"]).strip(),
            secret_ref,
            str(payload.get("privacy_class", "local_only")).strip(),
            dumps(tasks),
            int(payload.get("max_context_tokens", 8192)),
            int(payload.get("max_concurrency", 1)),
            int(payload.get("daily_cost_limit_cents", 0)),
            payload.get("fallback_provider_id"),
            1 if payload.get("enabled", True) else 0,
            "configured",
            payload.get("quality_score"),
            created_at,
            now,
        ),
    )
    row = store.query_one("SELECT * FROM providers WHERE id = ?", (pid,))
    assert row is not None
    row["supported_tasks"] = loads(row.get("supported_tasks"), [])
    row["enabled"] = bool(row.get("enabled"))
    return row


def delete_provider(store: LocalStore, provider_id: str) -> bool:
    if provider_id == "local-deterministic":
        raise ValueError("cannot delete built-in local deterministic provider")
    cur = store.execute("DELETE FROM providers WHERE id = ?", (provider_id,))
    return cur.rowcount > 0


async def invoke_provider(
    store: LocalStore,
    *,
    provider_id: str | None,
    prompt: str,
    task_type: str = "analysis",
    contains_sensitive_docs: bool = False,
    allow_external: bool = False,
) -> dict[str, Any]:
    """Call selected provider (Ollama / OpenAI-compatible / deterministic) with privacy gate & fallback."""
    ensure_default_provider(store)
    selected = None
    if provider_id:
        selected = store.query_one("SELECT * FROM providers WHERE id = ? AND enabled = 1", (provider_id,))
    if selected is None:
        # Prefer local providers first.
        candidates = store.query_all(
            "SELECT * FROM providers WHERE enabled = 1 ORDER BY "
            "CASE provider_type WHEN 'ollama' THEN 0 WHEN 'local_deterministic' THEN 1 ELSE 2 END, name ASC"
        )
        for cand in candidates:
            tasks = loads(cand.get("supported_tasks"), [])
            if task_type in tasks or not tasks:
                selected = cand
                break
        if selected is None and candidates:
            selected = candidates[0]
    if selected is None:
        raise RuntimeError("no enabled AI provider configured")

    chain = [selected]
    fb_id = selected.get("fallback_provider_id")
    if fb_id:
        fb = store.query_one("SELECT * FROM providers WHERE id = ? AND enabled = 1", (fb_id,))
        if fb:
            chain.append(fb)

    last_error = ""
    for prov in chain:
        ptype = prov["provider_type"]
        if ptype in {"openai_compatible", "anthropic_compatible"}:
            if contains_sensitive_docs:
                raise PrivacyPolicyError(
                    "sensitive documents (invoices/receipts/bank statements) cannot leave this workstation"
                )
            if prov["privacy_class"] != "external_allowed" or not allow_external:
                last_error = f"provider {prov['id']} blocked by local-first privacy policy"
                continue
        if ptype == "local_deterministic":
            return {
                "provider_id": prov["id"],
                "model": prov["model_name"],
                "mode": "local_deterministic",
                "text": (
                    "Local deterministic engine ready. Financial metrics and recommendations "
                    "are computed strictly by Python/Decimal tools from synced records."
                ),
                "fallback_used": prov["id"] != selected["id"],
            }
        try:
            text = await _call_http_provider(prov, prompt)
            store.execute(
                "UPDATE providers SET last_status = 'ok', updated_at = ? WHERE id = ?",
                (utc_now_iso(), prov["id"]),
            )
            return {
                "provider_id": prov["id"],
                "model": prov["model_name"],
                "mode": ptype,
                "text": text,
                "fallback_used": prov["id"] != selected["id"],
            }
        except Exception as exc:
            last_error = str(exc)
            store.execute(
                "UPDATE providers SET last_status = ?, updated_at = ? WHERE id = ?",
                (f"error:{last_error[:120]}", utc_now_iso(), prov["id"]),
            )
    raise RuntimeError(f"all providers failed: {last_error}")


async def _call_http_provider(prov: dict[str, Any], prompt: str) -> str:
    ptype = prov["provider_type"]
    base_url = prov["base_url"].rstrip("/")
    if not base_url:
        raise ValueError(f"provider {prov['id']} has empty base_url")
    headers = {"Content-Type": "application/json"}
    if prov.get("secret_ref"):
        key = resolve_secret(prov["secret_ref"])
        if key:
            headers["Authorization"] = f"Bearer {key}"
    async with httpx.AsyncClient(timeout=30.0) as client:
        if ptype == "ollama":
            url = f"{base_url}/api/chat"
            resp = await client.post(
                url,
                headers=headers,
                json={
                    "model": prov["model_name"],
                    "messages": [{"role": "user", "content": prompt}],
                    "stream": False,
                },
            )
            resp.raise_for_status()
            data = resp.json()
            return str(data.get("message", {}).get("content", ""))
        url = f"{base_url}/chat/completions"
        resp = await client.post(
            url,
            headers=headers,
            json={
                "model": prov["model_name"],
                "messages": [{"role": "user", "content": prompt}],
            },
        )
        resp.raise_for_status()
        data = resp.json()
        choices = data.get("choices") or []
        return str(choices[0]["message"]["content"]) if choices else ""
