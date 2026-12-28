#!/usr/bin/env python3
"""Measure API latency and DB query counts against a live ephemeral backend.

Requires an empty PostgreSQL database with pg_stat_statements enabled, a
running API process pointing at it, and Docker access to `psql` inside that
database container. Intended only for scripts/perf-baseline.sh; never point it
at production data.
"""
from __future__ import annotations

import http.client
import json
import math
import os
import statistics
import subprocess
import sys
import time
import uuid
from datetime import datetime, timedelta, timezone
from urllib.parse import urlsplit

API_BASE = os.environ.get("PERF_API_BASE", "http://127.0.0.1:18080")
RESTAURANT_NAME = os.environ.get("PERF_RESTAURANT_NAME", "Baseline Bistro")
PG_CONTAINER = os.environ.get("PERF_PG_CONTAINER", "")
PG_USER = os.environ.get("PERF_PG_USER", "postgres")
PG_DB = os.environ.get("PERF_PG_DB", "pos_baseline_test")

READ_SAMPLES = int(os.environ.get("PERF_READ_SAMPLES", "100"))
WRITE_SAMPLES = int(os.environ.get("PERF_WRITE_SAMPLES", "25"))
PAYMENT_SAMPLES = int(os.environ.get("PERF_PAYMENT_SAMPLES", "15"))
RESERVATION_SAMPLES = int(os.environ.get("PERF_RESERVATION_SAMPLES", "15"))
PRINT_SAMPLES = int(os.environ.get("PERF_PRINT_SAMPLES", "20"))
WARMUP = int(os.environ.get("PERF_WARMUP", "10"))


def safe_path(path: str) -> str:
    if "/api/v1/public/reservations/" in path:
        return "/api/v1/public/reservations/<redacted>"
    return path


class ApiError(RuntimeError):
    pass


class Api:
    def __init__(self, base: str) -> None:
        parts = urlsplit(base)
        if parts.scheme != "http" or not parts.hostname:
            raise ValueError("PERF_API_BASE must be a plain http URL")
        self.host = parts.hostname
        self.port = parts.port or 80
        self.conn: http.client.HTTPConnection | None = None

    def _connect(self) -> http.client.HTTPConnection:
        if self.conn is None:
            self.conn = http.client.HTTPConnection(self.host, self.port, timeout=30)
        return self.conn

    def close(self) -> None:
        if self.conn is not None:
            self.conn.close()
            self.conn = None

    def call(
        self,
        method: str,
        path: str,
        body: object | None = None,
        token: str | None = None,
        expected: tuple[int, ...] = (200,),
    ) -> tuple[object | None, int]:
        payload = None if body is None else json.dumps(body).encode("utf-8")
        headers = {"Accept": "application/json"}
        if body is not None:
            headers["Content-Type"] = "application/json"
        if token:
            headers["Authorization"] = f"Bearer {token}"
        for attempt in range(2):
            conn = self._connect()
            try:
                conn.request(method, path, body=payload, headers=headers)
                response = conn.getresponse()
                raw = response.read()
                break
            except (http.client.HTTPException, OSError):
                conn.close()
                self.conn = None
                if attempt == 1:
                    raise
        if response.status not in expected:
            snippet = raw[:300].decode("utf-8", "replace").replace("\n", " ")
            raise ApiError(
                f"{method} {safe_path(path)} returned {response.status}, expected {expected}: {snippet}"
            )
        if not raw:
            return None, len(raw)
        try:
            return json.loads(raw.decode("utf-8")), len(raw)
        except json.JSONDecodeError:
            return raw.decode("utf-8", "replace"), len(raw)

    def timed(
        self,
        method: str,
        path: str,
        body: object | None = None,
        token: str | None = None,
        expected: tuple[int, ...] = (200,),
    ) -> tuple[float, int]:
        started = time.perf_counter()
        _, size = self.call(method, path, body=body, token=token, expected=expected)
        return (time.perf_counter() - started) * 1000.0, size


def pg_exec(sql: str) -> str:
    if not PG_CONTAINER:
        raise RuntimeError("PERF_PG_CONTAINER is required for query counts")
    result = subprocess.run(
        [
            "docker",
            "exec",
            PG_CONTAINER,
            "psql",
            "-U",
            PG_USER,
            "-d",
            PG_DB,
            "-tAc",
            sql,
        ],
        check=True,
        capture_output=True,
        text=True,
    )
    return result.stdout.strip()


def pg_reset() -> None:
    pg_exec("SELECT pg_stat_statements_reset();")


def pg_stats() -> tuple[int, int, float]:
    out = pg_exec(
        "SELECT coalesce(sum(calls),0) || '|' || coalesce(sum(rows),0) || '|' || "
        "coalesce(sum(total_exec_time),0) FROM pg_stat_statements "
        "WHERE dbid = (SELECT oid FROM pg_database WHERE datname = current_database()) "
        "AND query NOT ILIKE '%pg_stat_statements%';"
    )
    calls, rows, exec_ms = out.split("|")
    return int(calls), int(rows), float(exec_ms)


def percentile(sorted_values: list[float], pct: float) -> float:
    if not sorted_values:
        return 0.0
    index = max(0, min(len(sorted_values) - 1, math.ceil(pct / 100.0 * len(sorted_values)) - 1))
    return sorted_values[index]


def summarize(samples: list[float], bytes_list: list[int]) -> dict:
    ordered = sorted(samples)
    return {
        "n": len(samples),
        "min": ordered[0],
        "p50": percentile(ordered, 50),
        "p95": percentile(ordered, 95),
        "p99": percentile(ordered, 99),
        "max": ordered[-1],
        "mean": statistics.fmean(samples),
        "bytes": int(statistics.fmean(bytes_list)) if bytes_list else 0,
    }


def seed(api: Api) -> dict:
    status, _ = api.call("GET", "/api/v1/setup/status")
    if not isinstance(status, dict) or not status.get("needs_setup"):
        raise RuntimeError("baseline database is not empty")

    hours = []
    for day in range(7):
        hours.append(
            {
                "day_of_week": day,
                "service": "lunch",
                "opens_at": "11:30",
                "closes_at": "15:00",
                "closed": False,
            }
        )
        hours.append(
            {
                "day_of_week": day,
                "service": "dinner",
                "opens_at": "18:00",
                "closes_at": "22:30",
                "closed": False,
            }
        )
    setup, _ = api.call(
        "POST",
        "/api/v1/setup",
        {
            "organization_name": "Baseline Organization",
            "owner_name": "Baseline Owner",
            "owner_email": "owner@example.test",
            "owner_pin": "13572468",
            "restaurant": {
                "name": RESTAURANT_NAME,
                "address": "Test Street 1",
                "phone": "+351 210 000 000",
                "email": "bistro@example.test",
                "currency": "EUR",
                "timezone": "UTC",
                "takeaway_enabled": True,
                "reservations_enabled": True,
                "qr_ordering_enabled": False,
                "opening_hours": hours,
            },
        },
        expected=(201,),
    )
    token = setup["token"]
    rid = setup["user"]["memberships"][0]["restaurant_id"]

    def auth_call(method: str, path: str, body: object | None = None, expected: tuple[int, ...] = (200,)):
        return api.call(method, path, body=body, token=token, expected=expected)

    zone, _ = auth_call(
        "POST", f"/api/v1/restaurants/{rid}/zones", {"name": "Sala"}, expected=(201,)
    )
    zone_id = zone["id"]

    def create_table(label: str, capacity: int, x: int) -> str:
        table, _ = auth_call(
            "POST",
            f"/api/v1/zones/{zone_id}/tables",
            {
                "label": label,
                "capacity": capacity,
                "position_x": x,
                "position_y": 10,
                "width": 140,
                "height": 90,
            },
            expected=(201,),
        )
        return table["id"]

    table1 = create_table("1", 2, 10)
    create_table("2", 4, 200)
    create_table("3", 4, 390)
    create_table("4", 4, 580)
    table5 = create_table("5", 2, 770)

    printer, _ = auth_call(
        "POST",
        f"/api/v1/restaurants/{rid}/printers",
        {
            "name": "Kitchen Printer",
            "ip_address": "127.0.0.1",
            "port": 9100,
            "station": "kitchen",
            "paper_width_mm": 80,
            "enabled": True,
        },
        expected=(201,),
    )
    printer_id = printer["id"]

    def create_menu(menu_type: str, name: str) -> str:
        menu, _ = auth_call(
            "POST",
            f"/api/v1/restaurants/{rid}/menus",
            {"type": menu_type, "name": name},
            expected=(201,),
        )
        return menu["id"]

    def create_category(menu_id: str, name: str) -> str:
        category, _ = auth_call(
            "POST",
            f"/api/v1/menus/{menu_id}/categories",
            {"name_pt": name, "name_en": name},
            expected=(201,),
        )
        return category["id"]

    def create_product(
        menu_id: str,
        category_id: str,
        name: str,
        price: int,
        vat: int,
        station: str,
        prep: int,
    ) -> str:
        product, _ = auth_call(
            "POST",
            f"/api/v1/menus/{menu_id}/products",
            {
                "category_id": category_id,
                "name_pt": name,
                "name_en": name,
                "description_pt": "",
                "description_en": "",
                "price_cents": price,
                "vat_rate_bps": vat,
                "allergens": [],
                "dietary": [],
                "station": station,
                "prep_minutes": prep,
                "in_stock": True,
                "enabled": True,
            },
            expected=(201,),
        )
        return product["id"]

    takeaway_menu = create_menu("takeaway", "Takeaway")
    takeaway_main = create_category(takeaway_menu, "Pratos")
    takeaway_drinks = create_category(takeaway_menu, "Bebidas")
    takeaway_products = []
    for i in range(1, 13):
        takeaway_products.append(
            create_product(
                takeaway_menu,
                takeaway_main,
                f"Prato {i:02d}",
                1200 + i * 100,
                2300,
                "kitchen",
                15,
            )
        )
    for i in range(1, 9):
        create_product(
            takeaway_menu,
            takeaway_drinks,
            f"Bebida {i:02d}",
            150 + i * 50,
            1300,
            "bar",
            1,
        )
    takeaway_kitchen_id = takeaway_products[0]

    dine_menu = create_menu("dine_in", "Dine-In")
    dine_main = create_category(dine_menu, "Pratos")
    picanha_id = create_product(dine_menu, dine_main, "Picanha", 2500, 2300, "kitchen", 20)
    agua_id = create_product(dine_menu, dine_main, "Água", 150, 1300, "bar", 1)

    session, _ = auth_call(
        "POST", f"/api/v1/tables/{table1}/session", {"guest_count": 2}, expected=(201,)
    )
    session_id = session["id"]
    auth_call(
        "POST",
        f"/api/v1/restaurants/{rid}/orders",
        {
            "session_id": session_id,
            "type": "dine_in",
            "submission_id": str(uuid.uuid4()),
            "notes": "Sem cebola",
            "items": [
                {
                    "product_id": picanha_id,
                    "quantity": 2,
                    "course": "main",
                    "notes": "mal passado",
                    "modifier_option_ids": [],
                },
                {
                    "product_id": agua_id,
                    "quantity": 1,
                    "course": "drink",
                    "notes": "",
                    "modifier_option_ids": [],
                },
            ],
        },
        expected=(201,),
    )
    auth_call(
        "POST",
        f"/api/v1/restaurants/{rid}/orders",
        {
            "session_id": session_id,
            "type": "dine_in",
            "submission_id": str(uuid.uuid4()),
            "notes": "",
            "items": [
                {
                    "product_id": agua_id,
                    "quantity": 1,
                    "course": "drink",
                    "notes": "",
                    "modifier_option_ids": [],
                }
            ],
        },
        expected=(201,),
    )

    now = datetime.now(timezone.utc)
    pickup_day = (now + timedelta(days=2)).replace(hour=19, minute=0, second=0, microsecond=0)

    def takeaway_body(submission_id: str, index: int = 0) -> dict:
        day = (now + timedelta(days=2 + index // 8)).date()
        slot = datetime(day.year, day.month, day.day, 18, 0, tzinfo=timezone.utc) + timedelta(
            minutes=15 * (index % 8)
        )
        return {
            "submission_id": submission_id,
            "customer_name": "Ana Test",
            "customer_phone": "+351 912 345 676",
            "customer_email": "ana@example.test",
            "customer_nif": "123456789",
            "pickup_at": slot.strftime("%Y-%m-%dT%H:%M:%SZ"),
            "notes": "Sem talheres",
            "items": [
                {
                    "product_id": takeaway_kitchen_id,
                    "quantity": 1,
                    "course": "main",
                    "notes": "sem molho",
                    "modifier_option_ids": [],
                }
            ],
        }

    first_takeaway_body = takeaway_body(str(uuid.uuid4()), 0)
    first_order, _ = api.call(
        "POST",
        f"/api/v1/public/restaurants/{rid}/takeaway-orders",
        first_takeaway_body,
        expected=(201,),
    )
    # A second order remains received for the pending-orders list query.
    api.call(
        "POST",
        f"/api/v1/public/restaurants/{rid}/takeaway-orders",
        takeaway_body(str(uuid.uuid4()), 1),
        expected=(201,),
    )
    pending_orders, _ = auth_call(
        "GET", f"/api/v1/restaurants/{rid}/customer-orders?status=received"
    )
    first_staff = next(o for o in pending_orders if o["reference"] == first_order["reference"])
    auth_call(
        "POST", f"/api/v1/customer-orders/{first_staff['id']}/accept", None
    )
    kds, _ = auth_call("GET", f"/api/v1/restaurants/{rid}/kds?station=kitchen")
    ticket_id = kds["tickets"][0]["id"]

    for i in range(PRINT_SAMPLES + 6):
        auth_call(
            "POST",
            f"/api/v1/kds/tickets/{ticket_id}/reprint",
            {"idempotency_key": f"baseline-reprint-{i}"},
            expected=(201,),
        )

    auth_call(
        "POST",
        f"/api/v1/restaurants/{rid}/shifts",
        {"opening_float_cents": 10000},
        expected=(201,),
    )

    session_detail, _ = auth_call("GET", f"/api/v1/sessions/{session_id}")
    bill_id = session_detail["bill"]["id"]

    return {
        "token": token,
        "rid": rid,
        "printer_id": printer_id,
        "table1": table1,
        "table5": table5,
        "session_id": session_id,
        "bill_id": bill_id,
        "agua_id": agua_id,
        "takeaway_kitchen_id": takeaway_kitchen_id,
        "ticket_id": ticket_id,
        "first_takeaway_body": first_takeaway_body,
        "now": now,
    }


def main() -> int:
    api = Api(API_BASE)
    ctx = seed(api)
    token = ctx["token"]
    rid = ctx["rid"]
    base = f"/api/v1/restaurants/{rid}"

    tomorrow = (ctx["now"] + timedelta(days=5)).date().isoformat()

    reads: list[tuple[str, str, str | None]] = [
        ("health", "/api/v1/health", None),
        ("public restaurants", "/api/v1/public/restaurants", None),
        ("public takeaway menu (20 products)", f"/api/v1/public/restaurants/{rid}/menu?type=takeaway", None),
        ("public dine-in menu (2 products)", f"/api/v1/public/restaurants/{rid}/menu?type=dine_in", None),
        ("staff floor status", f"{base}/floor", token),
        ("KDS kitchen snapshot", f"{base}/kds?station=kitchen", token),
        ("KDS bar snapshot", f"{base}/kds?station=bar", token),
        ("session detail", f"/api/v1/sessions/{ctx['session_id']}", token),
        ("bill detail", f"/api/v1/bills/{ctx['bill_id']}", token),
        ("bill receipt", f"/api/v1/bills/{ctx['bill_id']}/receipt", token),
        ("print job list (pending)", f"{base}/print-jobs", token),
        ("customer orders received", f"{base}/customer-orders?status=received", token),
        (
            "reservation availability",
            f"/api/v1/public/restaurants/{rid}/reservation-availability?date={tomorrow}&party_size=2",
            None,
        ),
    ]

    print("## API latency (live backend over loopback HTTP)\n")
    print("| Endpoint | N | min ms | p50 ms | p95 ms | p99 ms | max ms | mean ms | mean bytes |")
    print("|---|---:|---:|---:|---:|---:|---:|---:|---:|")
    read_samples: dict[str, list[float]] = {}
    for label, path, auth_token in reads:
        for _ in range(WARMUP):
            api.call("GET", path, token=auth_token)
        samples: list[float] = []
        sizes: list[int] = []
        for _ in range(READ_SAMPLES):
            elapsed, size = api.timed("GET", path, token=auth_token)
            samples.append(elapsed)
            sizes.append(size)
        read_samples[label] = samples
        s = summarize(samples, sizes)
        print(
            f"| {label} | {s['n']} | {s['min']:.3f} | {s['p50']:.3f} | {s['p95']:.3f} | "
            f"{s['p99']:.3f} | {s['max']:.3f} | {s['mean']:.3f} | {s['bytes']} |"
        )

    query_rows: list[tuple[str, tuple[int, int, float]]] = []

    def query_measure(label: str, fn) -> None:
        pg_reset()
        fn()
        stats = pg_stats()
        query_rows.append((label, stats))

    for label, path, auth_token in reads:
        query_measure(label, lambda p=path, t=auth_token: api.call("GET", p, token=t))

    # Dine-in order submission latency.
    order_samples: list[float] = []
    order_sizes: list[int] = []
    order_path = f"{base}/orders"

    def order_body() -> dict:
        return {
            "session_id": ctx["session_id"],
            "type": "dine_in",
            "submission_id": str(uuid.uuid4()),
            "notes": "",
            "items": [
                {
                    "product_id": ctx["agua_id"],
                    "quantity": 1,
                    "course": "drink",
                    "notes": "",
                    "modifier_option_ids": [],
                }
            ],
        }

    for _ in range(WARMUP):
        api.call("POST", order_path, order_body(), token=token, expected=(201,))
    for _ in range(WRITE_SAMPLES):
        elapsed, size = api.timed("POST", order_path, order_body(), token=token, expected=(201,))
        order_samples.append(elapsed)
        order_sizes.append(size)
    query_measure(
        "dine-in order submission", lambda: api.call("POST", order_path, order_body(), token=token, expected=(201,))
    )

    # Public takeaway submission latency and offline-style replay.
    takeaway_path = f"/api/v1/public/restaurants/{rid}/takeaway-orders"
    takeaway_samples: list[float] = []
    takeaway_sizes: list[int] = []

    def seeded_takeaway_body(index: int) -> dict:
        day = (ctx["now"] + timedelta(days=2 + index // 8)).date()
        slot = datetime(day.year, day.month, day.day, 18, 0, tzinfo=timezone.utc) + timedelta(
            minutes=15 * (index % 8)
        )
        return {
            "submission_id": str(uuid.uuid4()),
            "customer_name": "Ana Test",
            "customer_phone": "+351 912 345 676",
            "customer_email": "ana@example.test",
            "customer_nif": "123456789",
            "pickup_at": slot.strftime("%Y-%m-%dT%H:%M:%SZ"),
            "notes": "Sem talheres",
            "items": [
                {
                    "product_id": ctx["takeaway_kitchen_id"],
                    "quantity": 1,
                    "course": "main",
                    "notes": "sem molho",
                    "modifier_option_ids": [],
                }
            ],
        }

    # Give the first write sample its own body so later replay measurements can reuse it.
    replay_body = seeded_takeaway_body(2)
    for i in range(WARMUP):
        api.call("POST", takeaway_path, seeded_takeaway_body(3 + i), expected=(201,))
    elapsed, size = api.timed("POST", takeaway_path, replay_body, expected=(201,))
    takeaway_samples.append(elapsed)
    takeaway_sizes.append(size)
    for i in range(1, WRITE_SAMPLES):
        elapsed, size = api.timed("POST", takeaway_path, seeded_takeaway_body(3 + i), expected=(201,))
        takeaway_samples.append(elapsed)
        takeaway_sizes.append(size)

    query_measure(
        "public takeaway submission",
        lambda: api.call("POST", takeaway_path, seeded_takeaway_body(3 + WRITE_SAMPLES), expected=(201,)),
    )

    for _ in range(WARMUP):
        api.call("POST", takeaway_path, replay_body, expected=(201,))
    replay_samples: list[float] = []
    replay_sizes: list[int] = []
    for _ in range(WRITE_SAMPLES):
        elapsed, size = api.timed("POST", takeaway_path, replay_body, expected=(201,))
        replay_samples.append(elapsed)
        replay_sizes.append(size)
    query_measure(
        "takeaway idempotent replay",
        lambda: api.call("POST", takeaway_path, replay_body, expected=(201,)),
    )

    # Payment flow: prepare a fresh table-5 session + order per sample, time only the payment.
    payment_samples: list[float] = []
    payment_sizes: list[int] = []

    def prepare_payment_bill() -> str:
        session, _ = api.call(
            "POST", f"/api/v1/tables/{ctx['table5']}/session", {"guest_count": 1}, token=token, expected=(201,)
        )
        order, _ = api.call(
            "POST",
            order_path,
            {
                "session_id": session["id"],
                "type": "dine_in",
                "submission_id": str(uuid.uuid4()),
                "notes": "",
                "items": [
                    {
                        "product_id": ctx["agua_id"],
                        "quantity": 1,
                        "course": "drink",
                        "notes": "",
                        "modifier_option_ids": [],
                    }
                ],
            },
            token=token,
            expected=(201,),
        )
        detail, _ = api.call("GET", f"/api/v1/sessions/{session['id']}", token=token)
        return detail["bill"]["id"]

    def pay_card(bill_id: str) -> tuple[object | None, int]:
        return api.call(
            "POST",
            f"/api/v1/bills/{bill_id}/payments",
            {
                "idempotency_key": str(uuid.uuid4()),
                "method": "card",
                "amount_cents": 150,
                "tendered_cents": None,
                "reference": "CARD-BASELINE",
                "allocations": [],
            },
            token=token,
        )

    for _ in range(WARMUP // 2):
        bid = prepare_payment_bill()
        api.call(
            "POST",
            f"/api/v1/bills/{bid}/payments",
            {
                "idempotency_key": str(uuid.uuid4()),
                "method": "card",
                "amount_cents": 150,
                "tendered_cents": None,
                "reference": "CARD-BASELINE",
                "allocations": [],
            },
            token=token,
        )
    for _ in range(PAYMENT_SAMPLES):
        bid = prepare_payment_bill()
        elapsed, size = api.timed(
            "POST",
            f"/api/v1/bills/{bid}/payments",
            {
                "idempotency_key": str(uuid.uuid4()),
                "method": "card",
                "amount_cents": 150,
                "tendered_cents": None,
                "reference": "CARD-BASELINE",
                "allocations": [],
            },
            token=token,
        )
        payment_samples.append(elapsed)
        payment_sizes.append(size)

    payment_query_bill = prepare_payment_bill()
    query_measure("card payment (closes bill)", lambda: pay_card(payment_query_bill))

    # Reservation creation across unique future dates.
    reservation_path = f"/api/v1/public/restaurants/{rid}/reservations"
    reservation_samples: list[float] = []
    reservation_sizes: list[int] = []

    def reservation_body(offset_days: int) -> dict:
        day = (ctx["now"] + timedelta(days=offset_days)).date()
        starts = datetime(day.year, day.month, day.day, 19, 0, tzinfo=timezone.utc)
        return {
            "customer_name": "Baseline Guest",
            "phone": "+351 912 345 677",
            "email": "guest@example.test",
            "party_size": 2,
            "starts_at": starts.strftime("%Y-%m-%dT%H:%M:%SZ"),
            "notes": "Baseline",
        }

    start_offset = 5
    for i in range(WARMUP // 2):
        api.call("POST", reservation_path, reservation_body(start_offset + i), expected=(201,))
    for i in range(RESERVATION_SAMPLES):
        elapsed, size = api.timed(
            "POST", reservation_path, reservation_body(start_offset + WARMUP // 2 + i), expected=(201,)
        )
        reservation_samples.append(elapsed)
        reservation_sizes.append(size)
    query_measure(
        "public reservation creation",
        lambda: api.call(
            "POST",
            reservation_path,
            reservation_body(start_offset + WARMUP // 2 + RESERVATION_SAMPLES),
            expected=(201,),
        ),
    )

    # Printing claim + complete using pending reprint jobs.
    claim_samples: list[float] = []
    complete_samples: list[float] = []
    claim_sizes: list[int] = []
    complete_sizes: list[int] = []
    claim_path = f"{base}/print-jobs/claim"
    claim_body = {"printer_id": ctx["printer_id"], "station": "kitchen"}

    def timed_call(method: str, path: str, body: dict | None = None):
        started = time.perf_counter()
        payload, size = api.call(method, path, body=body, token=token)
        return (time.perf_counter() - started) * 1000.0, size, payload

    for _ in range(PRINT_SAMPLES):
        elapsed, size, claim = timed_call("POST", claim_path, claim_body)
        claim_samples.append(elapsed)
        claim_sizes.append(size)
        job = claim.get("job") if isinstance(claim, dict) else None
        if not job:
            raise RuntimeError("ran out of seeded print jobs during baseline")
        elapsed, size, _ = timed_call(
            "POST", f"/api/v1/print-jobs/{job['id']}/complete", {"status": "printed", "error": ""}
        )
        complete_samples.append(elapsed)
        complete_sizes.append(size)

    # One DB-counted claim and complete pair while a pending job remains.
    pg_reset()
    claim, _ = api.call("POST", claim_path, body=claim_body, token=token)
    claim_query_stats = pg_stats()
    job = claim.get("job") if isinstance(claim, dict) else None
    if not job:
        raise RuntimeError("ran out of seeded print jobs for claim query count")
    job_id = job["id"]
    complete_path = f"/api/v1/print-jobs/{job_id}/complete"
    pg_reset()
    api.call("POST", complete_path, body={"status": "printed", "error": ""}, token=token)
    complete_query_stats = pg_stats()
    query_rows.append(("print job claim", claim_query_stats))
    query_rows.append(("print job complete", complete_query_stats))

    # Idle claim (no pending jobs for the bar station).
    pg_reset()
    idle_claim, _ = api.call(
        "POST", claim_path, body={"printer_id": ctx["printer_id"], "station": "bar"}, token=token
    )
    if isinstance(idle_claim, dict) and idle_claim.get("job") is not None:
        raise RuntimeError("unexpected pending bar print job during idle claim measurement")
    query_rows.append(("print job claim (idle, no job)", pg_stats()))

    print("\n## API latency: write and state-changing workflows (live backend over loopback HTTP)\n")
    print("| Operation | N | min ms | p50 ms | p95 ms | p99 ms | max ms | mean ms | mean bytes |")
    print("|---|---:|---:|---:|---:|---:|---:|---:|---:|")
    write_cases = [
        ("dine-in order submission", order_samples, order_sizes),
        ("public takeaway submission", takeaway_samples, takeaway_sizes),
        ("takeaway idempotent replay", replay_samples, replay_sizes),
        ("card payment (single Água, closes bill)", payment_samples, payment_sizes),
        ("public reservation creation", reservation_samples, reservation_sizes),
        ("print job claim (pending reprint)", claim_samples, claim_sizes),
        ("print job complete (printed)", complete_samples, complete_sizes),
    ]
    for label, samples, sizes in write_cases:
        s = summarize(samples, sizes)
        print(
            f"| {label} | {s['n']} | {s['min']:.3f} | {s['p50']:.3f} | {s['p95']:.3f} | "
            f"{s['p99']:.3f} | {s['max']:.3f} | {s['mean']:.3f} | {s['bytes']} |"
        )

    print("\n## Database query counts per operation (pg_stat_statements)\n")
    print("| Operation | SQL calls | rows | sum DB exec ms |")
    print("|---|---:|---:|---:|")
    for label, (calls, rows, exec_ms) in query_rows:
        print(f"| {label} | {calls} | {rows} | {exec_ms:.3f} |")

    api.close()
    return 0


def seed_only() -> int:
    api = Api(API_BASE)
    ctx = seed(api)
    api.close()
    out_path = os.environ.get("PERF_SEED_OUT", "")
    if out_path:
        with open(out_path, "w", encoding="utf-8") as handle:
            json.dump({"restaurant_id": ctx["rid"], "restaurant_name": RESTAURANT_NAME}, handle)
    return 0


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--seed-only":
        sys.exit(seed_only())
    sys.exit(main())
