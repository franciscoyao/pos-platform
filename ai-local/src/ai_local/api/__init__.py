"""FastAPI routers exposing /local/v1/* on 127.0.0.1:8765."""

from __future__ import annotations

import base64
import uuid
from typing import Any

from fastapi import APIRouter, Depends, Header, HTTPException, Request
from pydantic import BaseModel, Field

from ai_local import __version__
from ai_local.agents import list_agents
from ai_local.analytics import decompose_cost_variance, reconcile_settled_sales
from ai_local.application_control import ack_command, enqueue_command, list_pending_commands
from ai_local.audit import list_audit_events, record_audit
from ai_local.automation import (
    create_task,
    list_approvals,
    list_tasks,
    resolve_approval,
    run_task_with_idempotency,
    set_task_paused,
)
from ai_local.data_access import APPROVED_ANALYTICS_VIEWS, PosGoClient, SQLGuardError, validate_analytics_sql
from ai_local.documents import extract_document, list_documents, review_document, store_document
from ai_local.excel import analyse_workbook, create_analysis_workbook, list_workbooks, validate_workbook
from ai_local.forecasting import available_backends, chronological_backtest, list_models, train_and_register_model
from ai_local.formula_engine import (
    activate_formula_version,
    create_formula_candidate,
    list_formulas,
    rollback_formula,
    test_formula_version,
)
from ai_local.orchestration import handle_ai_query
from ai_local.price_intelligence import compare_supplier_quotes
from ai_local.product_matching import match_supplier_product
from ai_local.providers import delete_provider, list_providers, upsert_provider
from ai_local.purchasing import optimise_purchases
from ai_local.sandbox import SandboxViolationError
from ai_local.storage import LocalStore, dumps, utc_now_iso
from ai_local.sync import enqueue_outbox_operation, flush_outbox, pull_snapshot, sync_status
from ai_local.tools import build_default_registry


def _store(request: Request) -> LocalStore:
    return request.app.state.store


def _require_local_auth(request: Request, authorization: str | None = Header(default=None)) -> None:
    expected = request.app.state.settings.local_auth_token
    if not expected:
        return
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=401, detail="missing bearer token")
    token = authorization.split(" ", 1)[1].strip()
    if token != expected:
        raise HTTPException(status_code=401, detail="invalid local auth token")


class AIQueryRequest(BaseModel):
    prompt: str
    provider_id: str | None = None
    allow_external: bool = False
    context_data: dict[str, Any] = Field(default_factory=dict)


class ProviderRequest(BaseModel):
    id: str | None = None
    name: str
    provider_type: str
    base_url: str = ""
    model_name: str
    secret_ref: str = ""
    privacy_class: str = "local_only"
    supported_tasks: list[str] = Field(default_factory=lambda: ["analysis"])
    max_context_tokens: int = 8192
    max_concurrency: int = 1
    daily_cost_limit_cents: int = 0
    fallback_provider_id: str | None = None
    enabled: bool = True


class AnalysisRunRequest(BaseModel):
    analysis_type: str
    restaurant_id: str = ""
    payload: dict[str, Any] = Field(default_factory=dict)


class SQLValidateRequest(BaseModel):
    sql: str
    restaurant_id: str
    from_date: str | None = None
    to_date: str | None = None


class FormulaCreateRequest(BaseModel):
    name: str
    category: str = "business_formula"
    description: str = ""
    code: str | None = None
    template: str = "ewma"
    parameters: dict[str, Any] = Field(default_factory=dict)
    unit_contract: dict[str, Any] = Field(default_factory=dict)
    risk_level: str = "medium"
    formula_id: str | None = None
    notes: str = ""


class FormulaTestRequest(BaseModel):
    version_id: str
    series: list[float]
    min_train_window: int = 5
    lead_time_days: int = 1


class FormulaActivateRequest(BaseModel):
    version_id: str
    approved: bool = False


class FormulaRollbackRequest(BaseModel):
    formula_id: str
    target_version_id: str | None = None


class ModelTrainRequest(BaseModel):
    model_name: str
    series: list[float]
    backend: str = "ewma"
    min_train_window: int = 7
    params: dict[str, Any] = Field(default_factory=dict)


class TaskCreateRequest(BaseModel):
    name: str
    agent_name: str
    action_type: str
    payload: dict[str, Any] = Field(default_factory=dict)
    schedule_cron: str = ""
    permission_level: str = "create_recommend"


class TaskRunRequest(BaseModel):
    task_id: str | None = None
    agent_name: str
    action_type: str
    idempotency_key: str
    permission_level: str = "create_recommend"
    payload: dict[str, Any] = Field(default_factory=dict)
    approved: bool = False


class TaskPauseRequest(BaseModel):
    task_id: str
    paused: bool


class ApprovalResolveRequest(BaseModel):
    approve: bool
    resolved_by: str = "manager"


class ExcelCreateRequest(BaseModel):
    title: str
    summary_rows: list[dict[str, Any]] | None = None
    raw_rows: list[dict[str, Any]] | None = None
    normalised_rows: list[dict[str, Any]] | None = None
    calculation_rows: list[dict[str, Any]] | None = None
    supplier_rows: list[dict[str, Any]] | None = None
    assumptions: list[dict[str, Any]] | None = None


class ExcelPathRequest(BaseModel):
    path: str


class DocumentUploadRequest(BaseModel):
    filename: str
    doc_type: str = "invoice"
    content_base64: str


class DocumentExtractRequest(BaseModel):
    document_id: str
    structured_override: dict[str, Any] | None = None


class DocumentReviewRequest(BaseModel):
    document_id: str
    reviewer: str = "manager"
    verified: bool = True


class PriceCompareRequest(BaseModel):
    quotes: list[dict[str, Any]]
    target_unit: str
    required_storage_state: str | None = None
    order_packs: int = 1
    include_delivery_fee: bool = True
    exclude_vat_for_comparison: bool = False


class ProductMatchRequest(BaseModel):
    candidate: dict[str, Any]
    catalog: list[dict[str, Any]]


class PurchasingOptimiseRequest(BaseModel):
    needs: list[dict[str, Any]]
    quotes: list[dict[str, Any]]
    suppliers: list[dict[str, Any]] | None = None


class ShoppingListPreviewRequest(BaseModel):
    restaurant_id: str
    needs: list[dict[str, Any]]
    quotes: list[dict[str, Any]]
    suppliers: list[dict[str, Any]] | None = None


class ShoppingListApplyRequest(BaseModel):
    restaurant_id: str
    idempotency_key: str
    supplier_id: str
    items: list[dict[str, Any]]
    notes: str = "AI shopping list recommendation"


class SyncPullRequest(BaseModel):
    restaurant_id: str
    from_date: str | None = None
    to_date: str | None = None
    pos_api_base_url: str | None = None
    pos_api_token: str | None = None


class AppCommandRequest(BaseModel):
    command_name: str
    args: dict[str, Any] = Field(default_factory=dict)


class AppCommandAckRequest(BaseModel):
    ok: bool = True
    result: dict[str, Any] = Field(default_factory=dict)


def build_router() -> APIRouter:
    router = APIRouter(prefix="/local/v1")
    registry = build_default_registry()

    @router.get("/health")
    def health(request: Request) -> dict[str, Any]:
        store = _store(request)
        return {
            "status": "ok",
            "version": __version__,
            "bind": f"{request.app.state.settings.host}:{request.app.state.settings.port}",
            "forecast_backends": available_backends(),
            "approved_views": sorted(APPROVED_ANALYTICS_VIEWS),
            "sync": sync_status(store)["pending_outbox_count"],
        }

    # --- AI & Providers -------------------------------------------------------

    @router.post("/ai/query", dependencies=[Depends(_require_local_auth)])
    async def ai_query(body: AIQueryRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        res = await handle_ai_query(
            store,
            prompt=body.prompt,
            provider_id=body.provider_id,
            allow_external=body.allow_external and request.app.state.settings.allow_external_providers,
            context_data=body.context_data,
        )
        record_audit(store, actor="ai_orchestrator", action="ai.query", resource=res["provider"]["id"], permission_level="read_analyse", outcome="ok", details={"sources": res["sources"]})
        return res

    @router.get("/ai/providers", dependencies=[Depends(_require_local_auth)])
    def get_providers(request: Request) -> list[dict[str, Any]]:
        return list_providers(_store(request))

    @router.post("/ai/providers", dependencies=[Depends(_require_local_auth)])
    def save_provider(body: ProviderRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            prov = upsert_provider(store, body.model_dump())
        except ValueError as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        record_audit(store, actor="admin", action="provider.upsert", resource=prov["id"], permission_level="rule_controlled", outcome="ok")
        return prov

    @router.delete("/ai/providers/{provider_id}", dependencies=[Depends(_require_local_auth)])
    def remove_provider(provider_id: str, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            deleted = delete_provider(store, provider_id)
        except ValueError as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        if not deleted:
            raise HTTPException(status_code=404, detail="provider not found")
        record_audit(store, actor="admin", action="provider.delete", resource=provider_id, permission_level="approval_required", outcome="ok")
        return {"deleted": True, "id": provider_id}

    @router.get("/ai/tools", dependencies=[Depends(_require_local_auth)])
    def get_tools() -> dict[str, Any]:
        return {"tools": registry.list_tools(), "agents": list_agents()}

    # --- Analytics & SQL Guard ------------------------------------------------

    @router.post("/analysis/run", dependencies=[Depends(_require_local_auth)])
    def run_analysis(body: AnalysisRunRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        if body.analysis_type == "reconcile_sales":
            result = reconcile_settled_sales(body.payload.get("bills") or [])
        elif body.analysis_type == "cost_variance":
            result = decompose_cost_variance(body.payload.get("baseline") or [], body.payload.get("current") or [])
        elif body.analysis_type == "forecast_backtest":
            result = chronological_backtest(
                body.payload.get("series") or [],
                backend=str(body.payload.get("backend", "ewma")),
                min_train_window=int(body.payload.get("min_train_window", 7)),
            )
        else:
            raise HTTPException(status_code=422, detail=f"unsupported analysis_type: {body.analysis_type}")

        aid = f"an-{uuid.uuid4().hex[:10]}"
        now = utc_now_iso()
        store.execute(
            """
            INSERT INTO analysis_results (id, analysis_type, restaurant_id, params_json, result_json, data_version, formula_version, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (aid, body.analysis_type, body.restaurant_id, dumps(body.payload), dumps(result), now, str(result.get("formula_version", "v1")), now),
        )
        record_audit(store, actor="python_engine", action="analysis.run", resource=body.analysis_type, permission_level="read_analyse", outcome="ok", details={"id": aid})
        return {"id": aid, "analysis_type": body.analysis_type, "result": result, "created_at": now}

    @router.get("/analysis/results", dependencies=[Depends(_require_local_auth)])
    def get_analysis_results(request: Request, limit: int = 50) -> list[dict[str, Any]]:
        rows = _store(request).query_all(
            "SELECT id, analysis_type, restaurant_id, result_json, data_version, formula_version, created_at "
            "FROM analysis_results ORDER BY created_at DESC LIMIT ?",
            (max(1, min(limit, 200)),),
        )
        import json
        for row in rows:
            row["result"] = json.loads(row.pop("result_json", "{}"))
        return rows

    @router.post("/analysis/sql", dependencies=[Depends(_require_local_auth)])
    def validate_sql(body: SQLValidateRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            validated = validate_analytics_sql(
                body.sql,
                restaurant_id=body.restaurant_id,
                from_date=body.from_date,
                to_date=body.to_date,
                max_range_days=request.app.state.settings.max_sql_range_days,
                max_rows=request.app.state.settings.max_sql_rows,
            )
        except SQLGuardError as exc:
            record_audit(store, actor="sql_guard", action="analysis.sql_rejected", resource=body.restaurant_id, permission_level="read_analyse", outcome="blocked", details={"reason": str(exc)})
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        record_audit(store, actor="sql_guard", action="analysis.sql_validated", resource=",".join(validated["views"]), permission_level="read_analyse", outcome="ok")  # type: ignore[arg-type]
        return validated

    # --- Formula Studio -------------------------------------------------------

    @router.get("/formulas", dependencies=[Depends(_require_local_auth)])
    def get_formulas(request: Request) -> list[dict[str, Any]]:
        return list_formulas(_store(request))

    @router.post("/formulas/create", dependencies=[Depends(_require_local_auth)])
    def create_formula(body: FormulaCreateRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            ver = create_formula_candidate(store, **body.model_dump())
        except (ValueError, SandboxViolationError) as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc
        record_audit(store, actor="formula_engine", action="formula.create", resource=ver["id"], permission_level="create_recommend", outcome="ok")
        return ver

    @router.post("/formulas/test", dependencies=[Depends(_require_local_auth)])
    def test_formula(body: FormulaTestRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            ver = test_formula_version(
                store, body.version_id, series=body.series, min_train_window=body.min_train_window, lead_time_days=body.lead_time_days
            )
        except SandboxViolationError as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc
        record_audit(store, actor="sandbox", action="formula.test", resource=body.version_id, permission_level="create_recommend", outcome="passed" if ver["validation_passed"] else "failed")
        return ver

    @router.post("/formulas/activate", dependencies=[Depends(_require_local_auth)])
    def activate_formula(body: FormulaActivateRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            ver = activate_formula_version(store, body.version_id, approved=body.approved)
        except PermissionError as exc:
            raise HTTPException(status_code=403, detail=str(exc)) from exc
        except ValueError as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc
        record_audit(store, actor="formula_engine", action="formula.activate", resource=body.version_id, permission_level="approval_required" if body.approved else "rule_controlled", outcome="ok")
        return ver

    @router.post("/formulas/rollback", dependencies=[Depends(_require_local_auth)])
    def do_rollback(body: FormulaRollbackRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            ver = rollback_formula(store, body.formula_id, target_version_id=body.target_version_id)
        except ValueError as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc
        record_audit(store, actor="formula_engine", action="formula.rollback", resource=body.formula_id, permission_level="rule_controlled", outcome="ok")
        return ver

    # --- Model Studio ---------------------------------------------------------

    @router.post("/models/train", dependencies=[Depends(_require_local_auth)])
    def train_model(body: ModelTrainRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            mdl = train_and_register_model(store, **body.model_dump())
        except (ValueError, RuntimeError) as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        record_audit(store, actor="model_studio", action="model.train", resource=mdl["id"], permission_level="create_recommend", outcome="ok")
        return mdl

    @router.post("/models/evaluate", dependencies=[Depends(_require_local_auth)])
    def eval_model(body: ModelTrainRequest) -> dict[str, Any]:
        try:
            return chronological_backtest(body.series, backend=body.backend, min_train_window=body.min_train_window, params=body.params)
        except ValueError as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc

    @router.get("/models/versions", dependencies=[Depends(_require_local_auth)])
    def get_models(request: Request) -> dict[str, Any]:
        return {"available_backends": available_backends(), "models": list_models(_store(request))}

    # --- Automation Centre ----------------------------------------------------

    @router.get("/automation/tasks", dependencies=[Depends(_require_local_auth)])
    def get_tasks(request: Request) -> dict[str, Any]:
        return {"tasks": list_tasks(_store(request)), "agents": list_agents()}

    @router.post("/automation/tasks", dependencies=[Depends(_require_local_auth)])
    def add_task(body: TaskCreateRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        t = create_task(store, **body.model_dump())
        record_audit(store, actor="automation", action="task.create", resource=t["id"], permission_level=body.permission_level, outcome="ok")
        return t

    @router.post("/automation/run", dependencies=[Depends(_require_local_auth)])
    def run_task(body: TaskRunRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        run = run_task_with_idempotency(
            store,
            task_id=body.task_id,
            agent_name=body.agent_name,
            action_type=body.action_type,
            idempotency_key=body.idempotency_key,
            permission_level=body.permission_level,
            input_payload=body.payload,
            approved=body.approved,
        )
        record_audit(store, actor=body.agent_name, action="task.run", resource=run["id"], permission_level=body.permission_level, outcome=run["status"])
        return run

    @router.post("/automation/pause", dependencies=[Depends(_require_local_auth)])
    def pause_task(body: TaskPauseRequest, request: Request) -> dict[str, Any]:
        try:
            return set_task_paused(_store(request), body.task_id, body.paused)
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc

    @router.get("/automation/approvals", dependencies=[Depends(_require_local_auth)])
    def get_approvals(request: Request, status: str | None = None) -> list[dict[str, Any]]:
        return list_approvals(_store(request), status=status)

    @router.post("/automation/approvals/{approval_id}/resolve", dependencies=[Depends(_require_local_auth)])
    def do_resolve_approval(approval_id: str, body: ApprovalResolveRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            res = resolve_approval(store, approval_id, approve=body.approve, resolved_by=body.resolved_by)
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc
        except ValueError as exc:
            raise HTTPException(status_code=409, detail=str(exc)) from exc
        record_audit(store, actor=body.resolved_by, action="approval.resolve", resource=approval_id, permission_level="approval_required", outcome=res["status"])
        return res

    # --- Excel Studio ---------------------------------------------------------

    @router.get("/excel/workbooks", dependencies=[Depends(_require_local_auth)])
    def get_workbooks(request: Request) -> list[dict[str, Any]]:
        return list_workbooks(_store(request))

    @router.post("/excel/create", dependencies=[Depends(_require_local_auth)])
    def create_excel(body: ExcelCreateRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        wb = create_analysis_workbook(store, **body.model_dump())
        record_audit(store, actor="excel_agent", action="excel.create", resource=wb["id"], permission_level="create_recommend", outcome="ok")
        return wb

    @router.post("/excel/analyse", dependencies=[Depends(_require_local_auth)])
    def analyse_excel(body: ExcelPathRequest) -> dict[str, Any]:
        try:
            return analyse_workbook(body.path)
        except FileNotFoundError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc

    @router.post("/excel/validate", dependencies=[Depends(_require_local_auth)])
    def check_excel(body: ExcelPathRequest) -> dict[str, Any]:
        return validate_workbook(body.path)

    # --- Documents ------------------------------------------------------------

    @router.get("/documents", dependencies=[Depends(_require_local_auth)])
    def get_docs(request: Request) -> list[dict[str, Any]]:
        return list_documents(_store(request))

    @router.post("/documents/upload", dependencies=[Depends(_require_local_auth)])
    def upload_doc(body: DocumentUploadRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        raw = base64.b64decode(body.content_base64)
        doc = store_document(store, filename=body.filename, doc_type=body.doc_type, content=raw)
        record_audit(store, actor="document_agent", action="document.upload", resource=doc["id"], permission_level="read_analyse", outcome="ok")
        return doc

    @router.post("/documents/extract", dependencies=[Depends(_require_local_auth)])
    def extract_doc(body: DocumentExtractRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            doc = extract_document(store, body.document_id, structured_override=body.structured_override)
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc
        record_audit(store, actor="document_agent", action="document.extract", resource=doc["id"], permission_level="read_analyse", outcome=doc["extraction_status"])
        return doc

    @router.post("/documents/review", dependencies=[Depends(_require_local_auth)])
    def review_doc(body: DocumentReviewRequest, request: Request) -> dict[str, Any]:
        try:
            return review_document(_store(request), body.document_id, reviewer=body.reviewer, verified=body.verified)
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc

    # --- Price Intelligence & Purchasing -------------------------------------

    @router.post("/price-intelligence/compare", dependencies=[Depends(_require_local_auth)])
    def compare_prices(body: PriceCompareRequest) -> dict[str, Any]:
        return compare_supplier_quotes(**body.model_dump())

    @router.post("/price-intelligence/match", dependencies=[Depends(_require_local_auth)])
    def match_product(body: ProductMatchRequest) -> dict[str, Any]:
        return match_supplier_product(body.candidate, body.catalog)

    @router.post("/purchasing/optimise", dependencies=[Depends(_require_local_auth)])
    def run_optimise(body: PurchasingOptimiseRequest) -> dict[str, Any]:
        return optimise_purchases(body.needs, body.quotes, suppliers=body.suppliers)

    @router.post("/shopping-list/preview", dependencies=[Depends(_require_local_auth)])
    def preview_shopping_list(body: ShoppingListPreviewRequest) -> dict[str, Any]:
        plan = optimise_purchases(body.needs, body.quotes, suppliers=body.suppliers)
        return {"restaurant_id": body.restaurant_id, "preview_only": True, "plan": plan}

    @router.post("/shopping-list/apply", dependencies=[Depends(_require_local_auth)])
    def apply_shopping_list(body: ShoppingListApplyRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        item = enqueue_outbox_operation(
            store,
            restaurant_id=body.restaurant_id,
            idempotency_key=body.idempotency_key,
            operation_type="purchase_draft",
            payload={
                "supplier_id": body.supplier_id,
                "status": "draft",
                "notes": body.notes,
                "items": body.items,
            },
        )
        record_audit(store, actor="purchasing_agent", action="shopping_list.enqueue", resource=item["id"], permission_level="rule_controlled", outcome="queued")
        return item

    # --- Sync -----------------------------------------------------------------

    @router.post("/sync/pull", dependencies=[Depends(_require_local_auth)])
    async def do_sync_pull(body: SyncPullRequest, request: Request) -> dict[str, Any]:
        settings = request.app.state.settings
        client = PosGoClient(
            base_url=body.pos_api_base_url or settings.pos_api_base_url,
            token=body.pos_api_token or settings.pos_api_token,
        )
        return await pull_snapshot(_store(request), client, restaurant_id=body.restaurant_id, from_date=body.from_date, to_date=body.to_date)

    @router.post("/sync/push", dependencies=[Depends(_require_local_auth)])
    async def do_sync_push(request: Request, pos_api_base_url: str | None = None, pos_api_token: str | None = None) -> dict[str, Any]:
        settings = request.app.state.settings
        client = PosGoClient(
            base_url=pos_api_base_url or settings.pos_api_base_url,
            token=pos_api_token or settings.pos_api_token,
        )
        return await flush_outbox(_store(request), client)

    @router.get("/sync/status", dependencies=[Depends(_require_local_auth)])
    def get_sync_status(request: Request) -> dict[str, Any]:
        return sync_status(_store(request))

    # --- Native Flutter Admin Control Gateway --------------------------------

    @router.get("/app-control/commands", dependencies=[Depends(_require_local_auth)])
    def get_app_commands(request: Request) -> list[dict[str, Any]]:
        return list_pending_commands(_store(request))

    @router.post("/app-control/commands", dependencies=[Depends(_require_local_auth)])
    def post_app_command(body: AppCommandRequest, request: Request) -> dict[str, Any]:
        store = _store(request)
        try:
            cmd = enqueue_command(store, body.command_name, body.args)
        except ValueError as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        record_audit(store, actor="ai_orchestrator", action="app_control.enqueue", resource=cmd["command_name"], permission_level="rule_controlled", outcome="pending")
        return cmd

    @router.post("/app-control/commands/{command_id}/ack", dependencies=[Depends(_require_local_auth)])
    def ack_app_command(command_id: str, body: AppCommandAckRequest, request: Request) -> dict[str, Any]:
        try:
            return ack_command(_store(request), command_id, ok=body.ok, result=body.result)
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc

    # --- Audit ----------------------------------------------------------------

    @router.get("/audit", dependencies=[Depends(_require_local_auth)])
    def get_audit(request: Request, limit: int = 100) -> list[dict[str, Any]]:
        return list_audit_events(_store(request), limit=limit)

    return router
