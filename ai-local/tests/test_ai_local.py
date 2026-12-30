"""Comprehensive acceptance tests for the local AI & Python platform."""

from __future__ import annotations

import base64
from decimal import Decimal
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from ai_local.analytics import decompose_cost_variance, reconcile_settled_sales
from ai_local.config import Settings
from ai_local.data_access import SQLGuardError, validate_analytics_sql
from ai_local.documents import verify_invoice_arithmetic
from ai_local.excel import analyse_workbook, create_analysis_workbook, validate_workbook
from ai_local.forecasting import chronological_backtest, train_and_register_model
from ai_local.formula_engine import (
    activate_formula_version,
    create_formula_candidate,
    rollback_formula,
    test_formula_version as run_formula_backtest,
)
from ai_local.main import create_app
from ai_local.price_intelligence import compare_supplier_quotes
from ai_local.product_matching import match_supplier_product
from ai_local.providers import PrivacyPolicyError, invoke_provider, upsert_provider
from ai_local.purchasing import optimise_purchases
from ai_local.sandbox import SandboxViolationError, run_in_sandbox
from ai_local.storage import LocalStore
from ai_local.units import Quantity, UnitMismatchError, apply_discount_bps, vat_included_cents


@pytest.fixture()
def store(tmp_path: Path) -> LocalStore:
    cfg = Settings(data_dir=tmp_path / "ai_data", allow_external_providers=False)
    st = LocalStore(cfg)
    yield st
    st.close()


def test_money_and_unit_safety() -> None:
    # Matches Go money.VatIncluded(grossCents, bps).
    assert vat_included_cents(1230, 2300) == 230
    assert vat_included_cents(1130, 1300) == 130
    assert vat_included_cents(1060, 600) == 60
    assert vat_included_cents(12000, 1300) == 1381
    assert apply_discount_bps(4900, 1000) == (490, 4410)

    with pytest.raises(TypeError):
        Quantity(1.5, "kg")  # type: ignore[arg-type]

    assert (Quantity("2.5", "kg") + Quantity("500", "g")).to("kg").value == Decimal("3.0")
    with pytest.raises(UnitMismatchError):
        _ = Quantity("5", "kg") + Quantity("5", "l")
    with pytest.raises(UnitMismatchError):
        _ = Quantity("5", "kg") + Quantity("5", "unit")


def test_settled_sales_and_cost_variance_exact() -> None:
    rec = reconcile_settled_sales(
        [
            {
                "status": "closed",
                "subtotal_cents": 12000,
                "discount_cents": 0,
                "total_cents": 12000,
                "vat_cents": 1381,
                "items": [{"vat_rate_bps": 1300, "line_total_cents": 12000}],
            },
            {
                "status": "open",  # must be ignored
                "subtotal_cents": 99999,
                "total_cents": 99999,
                "vat_cents": 9999,
            },
        ]
    )
    assert rec["paid_bills"] == 1
    assert rec["ignored_unsettled_bills"] == 1
    assert rec["net_sales_cents"] == 12000
    assert rec["vat_breakdown"][0]["vat_cents"] == 1381

    var = decompose_cost_variance(
        [{"product": "chicken", "quantity": "10", "spend_cents": 4600}],
        [{"product": "chicken", "quantity": "12", "spend_cents": 5880}],
    )
    # p0=460, p1=490 -> price_effect=(490-460)*12=360, qty_effect=(12-10)*460=920, total=1280
    assert var["total_change_cents"] == 1280
    assert var["price_effect_cents"] == 360
    assert var["quantity_effect_cents"] == 920
    assert var["price_effect_cents"] + var["quantity_effect_cents"] == var["total_change_cents"]


def test_sql_guard_blocks_unsafe_queries() -> None:
    ok = validate_analytics_sql(
        "WITH d AS (SELECT local_date, net_sales_cents FROM analytics.sales_daily) SELECT * FROM d LIMIT 5000",
        restaurant_id="r-1",
        from_date="2026-06-01",
        to_date="2026-06-30",
    )
    assert ok["views"] == ["analytics.sales_daily"]
    assert "LIMIT 1000" in str(ok["validated_sql"])

    for bad in (
        "DELETE FROM analytics.sales_daily",
        "SELECT * FROM bills",
        "SELECT * FROM pg_shadow",
        "SELECT * FROM analytics.sales_daily; DROP TABLE bills",
        "SELECT * FROM analytics.sales_daily -- comment",
    ):
        with pytest.raises(SQLGuardError):
            validate_analytics_sql(bad, restaurant_id="r-1")

    with pytest.raises(SQLGuardError):
        validate_analytics_sql(
            "SELECT * FROM analytics.sales_daily",
            restaurant_id="r-1",
            from_date="2025-01-01",
            to_date="2026-06-01",
        )


def test_invoice_verification_and_fresh_vs_frozen_matching() -> None:
    check = verify_invoice_arithmetic(
        lines=[
            {
                "description": "Chicken breast fresh 5kg",
                "quantity": "2",
                "unit_price_cents": 2450,
                "discount_bps": 1000,
                "vat_rate_bps": 600,
                "stated_line_total_cents": 4410,
            }
        ],
        delivery_fee_cents=800,
        stated_total_cents=5210,
    )
    assert check["verified"] is True
    assert check["calculated_total_cents"] == 5210

    bad = verify_invoice_arithmetic(
        lines=[{"description": "Oil", "quantity": "1", "unit_price_cents": 1000, "vat_rate_bps": 600}],
        stated_total_cents=999,
    )
    assert bad["verified"] is False

    catalog = [
        {"id": "cat-fresh", "name": "Chicken breast fresh", "storage_state": "fresh", "barcode": "560123"},
        {"id": "cat-frozen", "name": "Chicken breast frozen", "storage_state": "frozen", "barcode": "560999"},
    ]
    frozen_match = match_supplier_product(
        {"description": "Chicken breast fresh", "storage_state": "frozen"}, catalog
    )
    assert frozen_match["catalog_id"] == "cat-frozen"
    assert any("fresh" in r for r in frozen_match["blocked_alternatives"])


def test_price_intelligence_and_purchasing_optimizer() -> None:
    # Blueprint Table 8 example: A €24.50/5kg (€4.90), B €46.00/10kg (€4.60), C frozen €19.00/5kg (€3.80).
    res = compare_supplier_quotes(
        [
            {"supplier": "A", "product": "Chicken fresh", "price_cents": 2450, "pack_size": "5", "pack_unit": "kg", "storage_state": "fresh"},
            {"supplier": "B", "product": "Chicken fresh", "price_cents": 4600, "pack_size": "10", "pack_unit": "kg", "storage_state": "fresh"},
            {"supplier": "C", "product": "Chicken frozen", "price_cents": 1900, "pack_size": "5", "pack_unit": "kg", "storage_state": "frozen"},
        ],
        target_unit="kg",
        required_storage_state="fresh",
    )
    assert res["best"]["supplier"] == "B"
    assert res["best"]["effective_cost_per_unit_cents"] == 460
    assert len(res["ineligible"]) == 1 and res["ineligible"][0]["supplier"] == "C"

    plan = optimise_purchases(
        needs=[{"ingredient": "chicken", "required_qty": "8", "unit": "kg", "storage_state": "fresh"}],
        quotes=[
            {"supplier": "A", "ingredient": "chicken", "price_cents": 2450, "pack_size": "5", "pack_unit": "kg", "storage_state": "fresh"},
            {"supplier": "B", "ingredient": "chicken", "price_cents": 4600, "pack_size": "10", "pack_unit": "kg", "storage_state": "fresh"},
            {"supplier": "C", "ingredient": "chicken", "price_cents": 1900, "pack_size": "5", "pack_unit": "kg", "storage_state": "frozen"},
        ],
        suppliers=[
            {"name": "A", "min_order_cents": 0, "delivery_fee_cents": 500},
            {"name": "B", "min_order_cents": 4000, "delivery_fee_cents": 300},
        ],
    )
    assert plan["allocations"][0]["supplier"] == "B"
    assert plan["grand_total_cents"] == 4900
    assert plan["all_min_orders_met"] is True


def test_sandbox_isolation_and_formula_lifecycle(store: LocalStore) -> None:
    for malicious in (
        "import os\ndef calculate(i, p): return os.listdir('/')",
        "def calculate(i, p): return open('/etc/passwd').read()",
        "def calculate(i, p): return __import__('subprocess').check_output(['id'])",
    ):
        with pytest.raises(SandboxViolationError):
            run_in_sandbox(malicious, inputs={})

    series = [10, 12, 11, 13, 12, 14, 13, 12, 15, 14, 13, 14]
    v1 = create_formula_candidate(
        store, name="Chicken safety stock", template="ewma", parameters={"alpha": 0.35}, risk_level="low"
    )
    with pytest.raises(ValueError):
        activate_formula_version(store, v1["id"])  # untested!

    tested1 = run_formula_backtest(store, v1["id"], series=series, min_train_window=4)
    assert tested1["validation_passed"] is True
    active1 = activate_formula_version(store, v1["id"])
    assert active1["status"] == "active"

    v2 = create_formula_candidate(
        store,
        name="Chicken safety stock",
        formula_id=v1["formula_id"],
        template="moving_average",
        parameters={"window": 3},
        risk_level="high",
    )
    tested2 = run_formula_backtest(store, v2["id"], series=series, min_train_window=4)
    assert tested2["validation_passed"] is True
    with pytest.raises(PermissionError):
        activate_formula_version(store, v2["id"], approved=False)
    active2 = activate_formula_version(store, v2["id"], approved=True)
    assert active2["status"] == "active"

    rolled = rollback_formula(store, v1["formula_id"])
    assert rolled["id"] == v1["id"]
    assert rolled["status"] == "active"


def test_forecasting_excel_duckdb_and_provider_privacy(store: LocalStore) -> None:
    series = [10, 11, 12, 11, 13, 12, 14, 13, 15, 14, 16, 15]
    bt = chronological_backtest(series, backend="ewma", min_train_window=5)
    assert bt["leakage_free"] is True
    assert bt["metrics"]["mae"] >= 0
    mdl = train_and_register_model(store, model_name="chicken_daily", series=series, backend="ewma", min_train_window=5)
    assert mdl["version_number"] == 1

    wb = create_analysis_workbook(
        store,
        title="Q2 Supplier Comparison",
        summary_rows=[{"metric": "Best Supplier", "value": "B"}],
        supplier_rows=[{"supplier": "A", "cost_per_kg_cents": 490}, {"supplier": "B", "cost_per_kg_cents": 460}],
    )
    assert wb["validation"]["valid"] is True
    info = analyse_workbook(wb["local_path"])
    assert len(info["sheets"]) == 7
    assert validate_workbook(wb["local_path"])["missing_required_sheets"] == []

    # DuckDB + Parquet + Polars interop.
    store.write_snapshot_parquet("sales_sample", [{"local_date": "2026-06-15", "net_sales_cents": 12000}])
    rows = store.query_duckdb("SELECT SUM(net_sales_cents) AS total FROM snap_sales_sample")
    assert rows[0]["total"] == 12000

    # Raw API keys forbidden.
    with pytest.raises(ValueError):
        upsert_provider(
            store,
            {"name": "Bad", "provider_type": "openai_compatible", "model_name": "gpt", "secret_ref": "sk-raw-secret"},
        )
    upsert_provider(
        store,
        {
            "id": "ext-test",
            "name": "External API",
            "provider_type": "openai_compatible",
            "base_url": "https://example.invalid/v1",
            "model_name": "test",
            "secret_ref": "env://DOES_NOT_EXIST",
            "privacy_class": "external_allowed",
        },
    )


@pytest.mark.asyncio
async def test_privacy_gate_blocks_sensitive_documents(store: LocalStore) -> None:
    upsert_provider(
        store,
        {
            "id": "ext-doc",
            "name": "External API",
            "provider_type": "openai_compatible",
            "base_url": "https://example.invalid/v1",
            "model_name": "test",
            "privacy_class": "external_allowed",
        },
    )
    with pytest.raises(PrivacyPolicyError):
        await invoke_provider(
            store,
            provider_id="ext-doc",
            prompt="invoice bytes",
            contains_sensitive_docs=True,
            allow_external=True,
        )


def test_fastapi_end_to_end(tmp_path: Path) -> None:
    cfg = Settings(data_dir=tmp_path / "api_data", local_auth_token="secret-local-token")
    app = create_app(cfg)
    with TestClient(app) as client:
        assert client.get("/local/v1/health").status_code == 200
        assert client.get("/local/v1/ai/tools").status_code == 401
        hdr = {"Authorization": "Bearer secret-local-token"}

        tools = client.get("/local/v1/ai/tools", headers=hdr).json()
        assert len(tools["tools"]) >= 10
        assert len(tools["agents"]) == 10

        # Idempotent automation run + approval gate.
        run1 = client.post(
            "/local/v1/automation/run",
            headers=hdr,
            json={
                "agent_name": "formula_engineer",
                "action_type": "activate_high_risk",
                "idempotency_key": "idem-run-1",
                "permission_level": "approval_required",
            },
        ).json()
        assert run1["status"] == "awaiting_approval"
        run2 = client.post(
            "/local/v1/automation/run",
            headers=hdr,
            json={
                "agent_name": "formula_engineer",
                "action_type": "activate_high_risk",
                "idempotency_key": "idem-run-1",
                "permission_level": "approval_required",
            },
        ).json()
        assert run2["replayed"] is True and run2["id"] == run1["id"]

        approvals = client.get("/local/v1/automation/approvals?status=pending", headers=hdr).json()
        assert len(approvals) == 1
        resolved = client.post(
            f"/local/v1/automation/approvals/{approvals[0]['id']}/resolve",
            headers=hdr,
            json={"approve": True, "resolved_by": "owner"},
        ).json()
        assert resolved["status"] == "approved"

        # Document upload & arithmetic verify.
        doc = client.post(
            "/local/v1/documents/upload",
            headers=hdr,
            json={
                "filename": "inv.txt",
                "doc_type": "invoice",
                "content_base64": base64.b64encode(b"sample invoice").decode(),
            },
        ).json()
        extracted = client.post(
            "/local/v1/documents/extract",
            headers=hdr,
            json={
                "document_id": doc["id"],
                "structured_override": {
                    "lines": [{"description": "Rice", "quantity": "10", "unit_price_cents": 200, "vat_rate_bps": 600}],
                    "stated_total_cents": 2000,
                },
            },
        ).json()
        assert extracted["extraction_status"] == "extracted"

        # Native Admin control command enqueue + ack.
        cmd = client.post(
            "/local/v1/app-control/commands",
            headers=hdr,
            json={"command_name": "navigate_to", "args": {"section": "aiIntelligence"}},
        ).json()
        pending = client.get("/local/v1/app-control/commands", headers=hdr).json()
        assert any(c["id"] == cmd["id"] for c in pending)
        acked = client.post(
            f"/local/v1/app-control/commands/{cmd['id']}/ack",
            headers=hdr,
            json={"ok": True, "result": {"screen": "aiIntelligence"}},
        ).json()
        assert acked["status"] == "acked"

        # Outbox enqueue idempotency.
        item = client.post(
            "/local/v1/shopping-list/apply",
            headers=hdr,
            json={
                "restaurant_id": "rest-1",
                "idempotency_key": "sl-1",
                "supplier_id": "sup-1",
                "items": [],
            },
        ).json()
        assert item["status"] == "pending"

        # Audit trail populated.
        audit = client.get("/local/v1/audit", headers=hdr).json()
        assert len(audit) >= 4
