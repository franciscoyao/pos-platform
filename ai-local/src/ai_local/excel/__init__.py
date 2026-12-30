"""Excel Studio: 7-sheet report builder (openpyxl/XlsxWriter), analyzer, validator & xlwings adapter."""

from __future__ import annotations

import uuid
from pathlib import Path
from typing import Any

import openpyxl
from openpyxl.chart import BarChart, Reference
from openpyxl.styles import Font, PatternFill

from ai_local.storage import LocalStore, dumps, loads, utc_now_iso

try:
    import xlwings  # type: ignore
except ImportError:  # pragma: no cover
    xlwings = None

REQUIRED_REPORT_SHEETS = (
    "Executive Summary",
    "Raw Source Records",
    "Normalised Data",
    "Calculations",
    "Supplier Comparisons",
    "Charts",
    "Assumptions & Versions",
)

_HEADER_FILL = PatternFill(start_color="102A43", end_color="102A43", fill_type="solid")
_HEADER_FONT = Font(color="FFFFFF", bold=True)


def _write_table_sheet(ws: Any, rows: list[dict[str, Any]], empty_note: str = "No records") -> None:
    if not rows:
        ws.append([empty_note])
        return
    headers = list(rows[0].keys())
    ws.append(headers)
    for col_idx in range(1, len(headers) + 1):
        cell = ws.cell(row=1, column=col_idx)
        cell.fill = _HEADER_FILL
        cell.font = _HEADER_FONT
    for row in rows:
        ws.append([row.get(h, "") for h in headers])


def create_analysis_workbook(
    store: LocalStore,
    *,
    title: str,
    summary_rows: list[dict[str, Any]] | None = None,
    raw_rows: list[dict[str, Any]] | None = None,
    normalised_rows: list[dict[str, Any]] | None = None,
    calculation_rows: list[dict[str, Any]] | None = None,
    supplier_rows: list[dict[str, Any]] | None = None,
    assumptions: list[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    """Generate a verified 7-sheet .xlsx workbook populated strictly from Python results."""
    wb_id = f"wb-{uuid.uuid4().hex[:10]}"
    safe_title = "".join(c if c.isalnum() or c in "-_" else "_" for c in title).strip("_") or "report"
    out_path = store.settings.workbooks_dir / f"{safe_title}_{wb_id}.xlsx"

    wb = openpyxl.Workbook()
    ws_summary = wb.active
    ws_summary.title = REQUIRED_REPORT_SHEETS[0]
    _write_table_sheet(ws_summary, summary_rows or [{"metric": "title", "value": title}])

    ws_raw = wb.create_sheet(REQUIRED_REPORT_SHEETS[1])
    _write_table_sheet(ws_raw, raw_rows or [])

    ws_norm = wb.create_sheet(REQUIRED_REPORT_SHEETS[2])
    _write_table_sheet(ws_norm, normalised_rows or [])

    ws_calc = wb.create_sheet(REQUIRED_REPORT_SHEETS[3])
    _write_table_sheet(ws_calc, calculation_rows or [])

    ws_sup = wb.create_sheet(REQUIRED_REPORT_SHEETS[4])
    sup_data = supplier_rows or []
    _write_table_sheet(ws_sup, sup_data)

    ws_charts = wb.create_sheet(REQUIRED_REPORT_SHEETS[5])
    ws_charts.append(["Charts Sheet"])
    if sup_data:
        numeric_col = None
        for idx, key in enumerate(sup_data[0].keys(), start=1):
            if isinstance(sup_data[0][key], (int, float)):
                numeric_col = idx
                break
        if numeric_col is not None:
            chart = BarChart()
            chart.title = "Supplier Comparison"
            data_ref = Reference(ws_sup, min_col=numeric_col, min_row=1, max_row=len(sup_data) + 1)
            cats_ref = Reference(ws_sup, min_col=1, min_row=2, max_row=len(sup_data) + 1)
            chart.add_data(data_ref, titles_from_data=True)
            chart.set_categories(cats_ref)
            ws_charts.add_chart(chart, "A3")

    ws_assump = wb.create_sheet(REQUIRED_REPORT_SHEETS[6])
    _write_table_sheet(
        ws_assump,
        assumptions
        or [{"key": "money_convention", "value": "integer cents / Decimal"}, {"key": "generated_at", "value": utc_now_iso()}],
    )

    wb.save(out_path)
    validation = validate_workbook(out_path)
    now = utc_now_iso()
    store.execute(
        """
        INSERT INTO excel_workbooks (id, filename, local_path, sheet_names_json, summary_json, validation_json, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?)
        """,
        (
            wb_id,
            out_path.name,
            str(out_path),
            dumps(list(wb.sheetnames)),
            dumps({"title": title, "xlwings_available": xlwings is not None}),
            dumps(validation),
            now,
        ),
    )
    return get_workbook(store, wb_id)  # type: ignore[return-value]


def analyse_workbook(path: str | Path) -> dict[str, Any]:
    target = Path(path)
    if not target.exists():
        raise FileNotFoundError(f"workbook not found: {target}")
    wb = openpyxl.load_workbook(target, data_only=True, read_only=True)
    try:
        sheets = []
        for name in wb.sheetnames:
            ws = wb[name]
            rows = list(ws.iter_rows(values_only=True))
            headers = [str(h) if h is not None else "" for h in rows[0]] if rows else []
            sheets.append(
                {
                    "name": name,
                    "row_count": len(rows),
                    "column_count": len(headers),
                    "headers": headers,
                    "preview": [list(r) for r in rows[1:6]],
                }
            )
        return {"filename": target.name, "path": str(target), "sheets": sheets}
    finally:
        wb.close()


def validate_workbook(path: str | Path) -> dict[str, Any]:
    target = Path(path)
    if not target.exists():
        return {"valid": False, "error": "file missing"}
    wb = openpyxl.load_workbook(target, data_only=False, read_only=True)
    try:
        names = list(wb.sheetnames)
        missing = [s for s in REQUIRED_REPORT_SHEETS if s not in names]
        return {
            "valid": len(missing) == 0,
            "sheet_count": len(names),
            "sheets": names,
            "missing_required_sheets": missing,
        }
    finally:
        wb.close()


def list_workbooks(store: LocalStore) -> list[dict[str, Any]]:
    rows = store.query_all("SELECT * FROM excel_workbooks ORDER BY created_at DESC LIMIT 100")
    for row in rows:
        row["sheet_names"] = loads(row.pop("sheet_names_json", "[]"), [])
        row["summary"] = loads(row.pop("summary_json", "{}"), {})
        row["validation"] = loads(row.pop("validation_json", "{}"), {})
    return rows


def get_workbook(store: LocalStore, workbook_id: str) -> dict[str, Any] | None:
    row = store.query_one("SELECT * FROM excel_workbooks WHERE id = ?", (workbook_id,))
    if row is None:
        return None
    row["sheet_names"] = loads(row.pop("sheet_names_json", "[]"), [])
    row["summary"] = loads(row.pop("summary_json", "{}"), {})
    row["validation"] = loads(row.pop("validation_json", "{}"), {})
    return row
