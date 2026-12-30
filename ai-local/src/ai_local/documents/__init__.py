"""Local document storage metadata, optional PaddleOCR adapter & exact invoice verification."""

from __future__ import annotations

import hashlib
import uuid
from pathlib import Path
from typing import Any

from ai_local.storage import LocalStore, dumps, loads, utc_now_iso
from ai_local.units import apply_discount_bps, round_cents, to_decimal, vat_included_cents

try:
    from paddleocr import PaddleOCR  # type: ignore
except ImportError:  # pragma: no cover
    PaddleOCR = None


def verify_invoice_arithmetic(
    *,
    lines: list[dict[str, Any]],
    delivery_fee_cents: int = 0,
    stated_total_cents: int | None = None,
    stated_vat_cents: int | None = None,
) -> dict[str, Any]:
    """Independently recalculate invoice totals, VAT and unit prices using Decimal/cents."""
    calc_subtotal = 0
    calc_discount = 0
    calc_vat = 0
    line_checks: list[dict[str, Any]] = []

    for idx, line in enumerate(lines):
        qty = to_decimal(line["quantity"])
        unit_price_cents = int(line["unit_price_cents"])
        discount_bps = int(line.get("discount_bps", 0))
        vat_rate_bps = int(line.get("vat_rate_bps", 0))
        gross = round_cents(qty * unit_price_cents)
        disc, net = apply_discount_bps(gross, discount_bps)
        vat = vat_included_cents(net, vat_rate_bps)
        calc_subtotal += gross
        calc_discount += disc
        calc_vat += vat
        stated_line = line.get("stated_line_total_cents")
        ok = True if stated_line is None else int(stated_line) == net
        line_checks.append(
            {
                "index": idx,
                "description": str(line.get("description", "")),
                "calculated_line_total_cents": net,
                "calculated_vat_cents": vat,
                "stated_line_total_cents": stated_line,
                "matches": ok,
            }
        )

    calc_total = calc_subtotal - calc_discount + int(delivery_fee_cents)
    total_matches = True if stated_total_cents is None else int(stated_total_cents) == calc_total
    vat_matches = True if stated_vat_cents is None else int(stated_vat_cents) == calc_vat
    all_lines_match = all(lc["matches"] for lc in line_checks)
    return {
        "calculated_subtotal_cents": calc_subtotal,
        "calculated_discount_cents": calc_discount,
        "calculated_delivery_fee_cents": int(delivery_fee_cents),
        "calculated_vat_cents": calc_vat,
        "calculated_total_cents": calc_total,
        "stated_total_cents": stated_total_cents,
        "stated_vat_cents": stated_vat_cents,
        "total_matches": total_matches,
        "vat_matches": vat_matches,
        "all_lines_match": all_lines_match,
        "verified": total_matches and vat_matches and all_lines_match,
        "lines": line_checks,
    }


def store_document(store: LocalStore, *, filename: str, doc_type: str, content: bytes) -> dict[str, Any]:
    if doc_type not in {"invoice", "receipt", "bank_statement", "other"}:
        raise ValueError("invalid doc_type")
    doc_id = f"doc-{uuid.uuid4().hex[:12]}"
    safe_name = Path(filename).name.replace("..", "_") or "document.bin"
    digest = hashlib.sha256(content).hexdigest()
    target = store.settings.documents_dir / f"{doc_id}_{safe_name}"
    target.write_bytes(content)
    now = utc_now_iso()
    store.execute(
        """
        INSERT INTO documents (
            id, filename, doc_type, sha256, local_path, extraction_status,
            extracted_json, arithmetic_checks_json, created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, 'pending', '{}', '{}', ?, ?)
        """,
        (doc_id, safe_name, doc_type, digest, str(target), now, now),
    )
    return get_document(store, doc_id)  # type: ignore[return-value]


def extract_document(store: LocalStore, doc_id: str, structured_override: dict[str, Any] | None = None) -> dict[str, Any]:
    doc = store.query_one("SELECT * FROM documents WHERE id = ?", (doc_id,))
    if doc is None:
        raise KeyError(f"document not found: {doc_id}")
    extracted: dict[str, Any] = structured_override or {}
    status = "needs_review"
    ocr_engine = "paddleocr" if PaddleOCR is not None else "unavailable"
    if not structured_override:
        if PaddleOCR is not None:  # pragma: no cover
            engine = PaddleOCR(use_angle_cls=True, lang="pt")
            raw = engine.ocr(doc["local_path"])
            lines = [item[1][0] for page in (raw or []) for item in (page or [])]
            extracted = {"ocr_engine": ocr_engine, "raw_lines": lines}
        else:
            extracted = {
                "ocr_engine": "none",
                "note": "PaddleOCR optional extra is not installed; install ai-local[ocr] or submit structured lines for arithmetic verification.",
            }
    checks: dict[str, Any] = {}
    if extracted.get("lines"):
        checks = verify_invoice_arithmetic(
            lines=extracted["lines"],
            delivery_fee_cents=int(extracted.get("delivery_fee_cents", 0)),
            stated_total_cents=extracted.get("stated_total_cents"),
            stated_vat_cents=extracted.get("stated_vat_cents"),
        )
        status = "extracted" if checks["verified"] else "needs_review"

    store.execute(
        "UPDATE documents SET extraction_status = ?, extracted_json = ?, arithmetic_checks_json = ?, updated_at = ? WHERE id = ?",
        (status, dumps(extracted), dumps(checks), utc_now_iso(), doc_id),
    )
    return get_document(store, doc_id)  # type: ignore[return-value]


def review_document(store: LocalStore, doc_id: str, *, reviewer: str, verified: bool) -> dict[str, Any]:
    status = "verified" if verified else "needs_review"
    cur = store.execute(
        "UPDATE documents SET extraction_status = ?, reviewed_by = ?, updated_at = ? WHERE id = ?",
        (status, reviewer, utc_now_iso(), doc_id),
    )
    if cur.rowcount == 0:
        raise KeyError(f"document not found: {doc_id}")
    return get_document(store, doc_id)  # type: ignore[return-value]


def get_document(store: LocalStore, doc_id: str) -> dict[str, Any] | None:
    row = store.query_one("SELECT * FROM documents WHERE id = ?", (doc_id,))
    if row is None:
        return None
    row["extracted"] = loads(row.pop("extracted_json", "{}"), {})
    row["arithmetic_checks"] = loads(row.pop("arithmetic_checks_json", "{}"), {})
    return row


def list_documents(store: LocalStore, limit: int = 100) -> list[dict[str, Any]]:
    rows = store.query_all("SELECT * FROM documents ORDER BY created_at DESC LIMIT ?", (max(1, min(limit, 500)),))
    for row in rows:
        row["extracted"] = loads(row.pop("extracted_json", "{}"), {})
        row["arithmetic_checks"] = loads(row.pop("arithmetic_checks_json", "{}"), {})
    return rows
