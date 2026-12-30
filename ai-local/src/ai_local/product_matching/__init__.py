"""Deterministic canonical product matching with strict equivalence guards."""

from __future__ import annotations

import re
from typing import Any

_SPACE_RE = re.compile(r"[^a-z0-9]+")


def _normalize_text(text: str) -> str:
    return _SPACE_RE.sub(" ", text.lower()).strip()


def _token_jaccard(a: str, b: str) -> float:
    sa = set(_normalize_text(a).split())
    sb = set(_normalize_text(b).split())
    if not sa or not sb:
        return 0.0
    return len(sa & sb) / len(sa | sb)


def match_supplier_product(
    candidate: dict[str, Any],
    catalog: list[dict[str, Any]],
) -> dict[str, Any]:
    """Match a supplier product against canonical catalog items.

    Enforces storage-state equivalence (e.g. 'fresh' never auto-matches 'frozen').
    """
    cand_barcode = str(candidate.get("barcode", "")).strip()
    cand_desc = str(candidate.get("description", "")).strip()
    cand_state = str(candidate.get("storage_state", "other")).strip().lower()
    cand_spec = _normalize_text(str(candidate.get("spec_grade", "")))

    best: dict[str, Any] | None = None
    best_score = -1.0
    blocked_reasons: list[str] = []

    for item in catalog:
        item_state = str(item.get("storage_state", "other")).strip().lower()
        item_barcode = str(item.get("barcode", "")).strip()
        item_spec = _normalize_text(str(item.get("specification", "")))

        if cand_state != "other" and item_state != "other" and cand_state != item_state:
            blocked_reasons.append(f"{item.get('name')}: storage_state mismatch ({cand_state} vs {item_state})")
            continue

        if cand_barcode and item_barcode and cand_barcode == item_barcode:
            return {
                "matched": True,
                "catalog_id": item.get("id"),
                "catalog_name": item.get("name"),
                "match_method": "barcode_exact",
                "confidence": 1.0,
                "storage_state_verified": True,
                "blocked_alternatives": blocked_reasons,
            }

        score = _token_jaccard(cand_desc, str(item.get("name", "")))
        if cand_spec and item_spec and cand_spec == item_spec:
            score = min(1.0, score + 0.15)
        if score > best_score:
            best_score = score
            best = item

    if best is not None and best_score >= 0.5:
        return {
            "matched": True,
            "catalog_id": best.get("id"),
            "catalog_name": best.get("name"),
            "match_method": "token_similarity",
            "confidence": round(best_score, 4),
            "storage_state_verified": True,
            "blocked_alternatives": blocked_reasons,
        }
    return {
        "matched": False,
        "catalog_id": None,
        "catalog_name": None,
        "match_method": "none",
        "confidence": round(max(0.0, best_score), 4),
        "storage_state_verified": False,
        "blocked_alternatives": blocked_reasons,
    }
