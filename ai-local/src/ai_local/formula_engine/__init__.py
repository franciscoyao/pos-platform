"""Formula lifecycle engine: versioned Python formulas, sandbox testing, chronological backtest, activate & rollback."""

from __future__ import annotations

import hashlib
import uuid
from typing import Any

from ai_local.code_generation import generate_candidate_code
from ai_local.sandbox import run_in_sandbox, validate_code_ast
from ai_local.storage import LocalStore, dumps, loads, utc_now_iso
from ai_local.validation import evaluate_forecast_metrics, run_edge_case_checks


def list_formulas(store: LocalStore) -> list[dict[str, Any]]:
    formulas = store.query_all("SELECT * FROM formulas ORDER BY updated_at DESC")
    for f in formulas:
        vers = store.query_all(
            "SELECT * FROM formula_versions WHERE formula_id = ? ORDER BY version_number DESC",
            (f["id"],),
        )
        for v in vers:
            v["parameters"] = loads(v.pop("parameters_json", "{}"), {})
            v["unit_contract"] = loads(v.pop("unit_contract_json", "{}"), {})
            v["metrics"] = loads(v.pop("metrics_json", "{}"), {})
            v["validation_passed"] = bool(v.get("validation_passed"))
        f["versions"] = vers
    return formulas


def create_formula_candidate(
    store: LocalStore,
    *,
    name: str,
    category: str = "business_formula",
    description: str = "",
    code: str | None = None,
    template: str = "ewma",
    parameters: dict[str, Any] | None = None,
    unit_contract: dict[str, Any] | None = None,
    risk_level: str = "medium",
    formula_id: str | None = None,
    notes: str = "",
) -> dict[str, Any]:
    if category not in {"business_formula", "prediction_model", "python_program"}:
        raise ValueError("invalid formula category")
    if risk_level not in {"low", "medium", "high"}:
        raise ValueError("invalid risk_level")
    source = code if code and code.strip() else generate_candidate_code(template)
    validate_code_ast(source)
    now = utc_now_iso()

    if formula_id:
        existing = store.query_one("SELECT * FROM formulas WHERE id = ?", (formula_id,))
        if existing is None:
            raise KeyError(f"formula not found: {formula_id}")
        fid = formula_id
    else:
        fid = f"frm-{uuid.uuid4().hex[:10]}"
        store.execute(
            "INSERT INTO formulas (id, name, category, description, active_version_id, created_at, updated_at) "
            "VALUES (?, ?, ?, ?, NULL, ?, ?)",
            (fid, name.strip(), category, description.strip(), now, now),
        )

    last = store.query_one(
        "SELECT MAX(version_number) AS max_v FROM formula_versions WHERE formula_id = ?",
        (fid,),
    )
    next_ver = int((last or {}).get("max_v") or 0) + 1
    vid = f"fver-{uuid.uuid4().hex[:10]}"
    commit_hash = hashlib.sha256(f"{fid}:{next_ver}:{source}:{dumps(parameters or {})}".encode()).hexdigest()[:16]

    # Persist immutable versioned snapshot on disk for audit/rollback.
    snap_dir = store.settings.formula_history_dir / fid
    snap_dir.mkdir(parents=True, exist_ok=True)
    (snap_dir / f"v{next_ver}_{commit_hash}.py").write_text(source, encoding="utf-8")

    store.execute(
        """
        INSERT INTO formula_versions (
            id, formula_id, version_number, code, parameters_json, unit_contract_json,
            metrics_json, validation_passed, risk_level, status, commit_hash, notes, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, '{}', 0, ?, 'candidate', ?, ?, ?)
        """,
        (
            vid, fid, next_ver, source, dumps(parameters or {}), dumps(unit_contract or {}),
            risk_level, commit_hash, notes, now,
        ),
    )
    store.execute("UPDATE formulas SET updated_at = ? WHERE id = ?", (now, fid))
    return _get_version(store, vid)


def test_formula_version(
    store: LocalStore,
    version_id: str,
    *,
    series: list[float],
    min_train_window: int = 5,
    lead_time_days: int = 1,
) -> dict[str, Any]:
    """Chronologically backtest a candidate formula against a naive baseline in the sandbox."""
    ver = store.query_one("SELECT * FROM formula_versions WHERE id = ?", (version_id,))
    if ver is None:
        raise KeyError(f"formula version not found: {version_id}")
    code = ver["code"]
    params = loads(ver["parameters_json"], {})

    # 1. Edge-case validation in sandbox.
    edge = run_edge_case_checks(
        lambda sample: run_in_sandbox(
            code,
            inputs=sample,
            params=params,
            timeout_seconds=store.settings.sandbox_timeout_seconds,
            memory_mb=store.settings.sandbox_memory_mb,
        )
    )

    # 2. Strict chronological rolling-origin evaluation (no future leakage).
    actuals: list[float] = []
    candidate_preds: list[float] = []
    baseline_preds: list[float] = []
    clean_series = [float(x) for x in series]
    start = max(1, min_train_window)
    for idx in range(start, len(clean_series)):
        history = clean_series[:idx]  # strictly past observations only
        target = clean_series[idx]
        out = run_in_sandbox(
            code,
            inputs={"history": history, "lead_time_days": lead_time_days},
            params=params,
            timeout_seconds=store.settings.sandbox_timeout_seconds,
            memory_mb=store.settings.sandbox_memory_mb,
        )
        pred = float(out["forecast"]) if isinstance(out, dict) and "forecast" in out else float(out)
        actuals.append(target)
        candidate_preds.append(pred)
        baseline_preds.append(history[-1])  # naive last-observation baseline

    cand_metrics = evaluate_forecast_metrics(actuals, candidate_preds)
    base_metrics = evaluate_forecast_metrics(actuals, baseline_preds)
    passed = bool(edge["all_passed"]) and (not actuals or cand_metrics["mae"] <= base_metrics["mae"] * 1.15)
    report = {
        "candidate": cand_metrics,
        "naive_baseline": base_metrics,
        "edge_cases": edge,
        "leakage_free": True,
        "passed": passed,
    }
    store.execute(
        "UPDATE formula_versions SET metrics_json = ?, validation_passed = ?, status = ? WHERE id = ?",
        (dumps(report), 1 if passed else 0, "tested" if passed else "rejected", version_id),
    )
    return _get_version(store, version_id)


def activate_formula_version(
    store: LocalStore,
    version_id: str,
    *,
    approved: bool = False,
) -> dict[str, Any]:
    ver = store.query_one("SELECT * FROM formula_versions WHERE id = ?", (version_id,))
    if ver is None:
        raise KeyError(f"formula version not found: {version_id}")
    if not ver["validation_passed"]:
        raise ValueError("cannot activate formula version before passing sandbox validation and backtesting")
    if ver["risk_level"] == "high" and not approved:
        raise PermissionError("high-risk formula version requires explicit human approval")
    fid = ver["formula_id"]
    store.execute(
        "UPDATE formula_versions SET status = 'rolled_back' WHERE formula_id = ? AND status = 'active'",
        (fid,),
    )
    store.execute("UPDATE formula_versions SET status = 'active' WHERE id = ?", (version_id,))
    store.execute(
        "UPDATE formulas SET active_version_id = ?, updated_at = ? WHERE id = ?",
        (version_id, utc_now_iso(), fid),
    )
    return _get_version(store, version_id)


def rollback_formula(store: LocalStore, formula_id: str, target_version_id: str | None = None) -> dict[str, Any]:
    formula = store.query_one("SELECT * FROM formulas WHERE id = ?", (formula_id,))
    if formula is None:
        raise KeyError(f"formula not found: {formula_id}")
    current_id = formula.get("active_version_id")
    if target_version_id:
        target = store.query_one(
            "SELECT * FROM formula_versions WHERE id = ? AND formula_id = ?",
            (target_version_id, formula_id),
        )
    else:
        target = store.query_one(
            "SELECT * FROM formula_versions WHERE formula_id = ? AND id != COALESCE(?, '') "
            "AND validation_passed = 1 ORDER BY version_number DESC LIMIT 1",
            (formula_id, current_id),
        )
    if target is None:
        raise ValueError("no validated previous formula version available to roll back to")
    if current_id:
        store.execute("UPDATE formula_versions SET status = 'rolled_back' WHERE id = ?", (current_id,))
    store.execute("UPDATE formula_versions SET status = 'active' WHERE id = ?", (target["id"],))
    store.execute(
        "UPDATE formulas SET active_version_id = ?, updated_at = ? WHERE id = ?",
        (target["id"], utc_now_iso(), formula_id),
    )
    return _get_version(store, target["id"])


def _get_version(store: LocalStore, version_id: str) -> dict[str, Any]:
    row = store.query_one("SELECT * FROM formula_versions WHERE id = ?", (version_id,))
    assert row is not None
    row["parameters"] = loads(row.pop("parameters_json", "{}"), {})
    row["unit_contract"] = loads(row.pop("unit_contract_json", "{}"), {})
    row["metrics"] = loads(row.pop("metrics_json", "{}"), {})
    row["validation_passed"] = bool(row.get("validation_passed"))
    return row
