"""SQLite metadata store and DuckDB/Polars analytical snapshot store."""

from __future__ import annotations

import json
import sqlite3
import threading
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import duckdb
import polars as pl

from .config import Settings


def utc_now_iso() -> str:
    return datetime.now(timezone.utc).isoformat()


class LocalStore:
    """Manages local SQLite state and DuckDB analytical queries."""

    def __init__(self, settings: Settings) -> None:
        self.settings = settings
        self.settings.ensure_dirs()
        self._lock = threading.RLock()
        self.conn = sqlite3.connect(str(settings.sqlite_path), check_same_thread=False)
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA journal_mode=WAL;")
        self.conn.execute("PRAGMA foreign_keys=ON;")
        self._apply_migrations()
        self.duck = duckdb.connect(str(settings.duckdb_path))

    def _apply_migrations(self) -> None:
        migrations_dir = Path(__file__).resolve().parents[2] / "migrations"
        with self._lock:
            self.conn.execute(
                "CREATE TABLE IF NOT EXISTS schema_migrations (version INTEGER PRIMARY KEY, applied_at TEXT NOT NULL)"
            )
            applied = {
                int(row["version"])
                for row in self.conn.execute("SELECT version FROM schema_migrations").fetchall()
            }
            for sql_file in sorted(migrations_dir.glob("*.sql")):
                version = int(sql_file.name.split("_", 1)[0])
                if version in applied:
                    continue
                script = sql_file.read_text(encoding="utf-8")
                self.conn.executescript(script)
                self.conn.execute(
                    "INSERT INTO schema_migrations (version, applied_at) VALUES (?, ?)",
                    (version, utc_now_iso()),
                )
            self.conn.commit()

    def execute(self, sql: str, params: tuple[Any, ...] = ()) -> sqlite3.Cursor:
        with self._lock:
            cur = self.conn.execute(sql, params)
            self.conn.commit()
            return cur

    def query_all(self, sql: str, params: tuple[Any, ...] = ()) -> list[dict[str, Any]]:
        with self._lock:
            rows = self.conn.execute(sql, params).fetchall()
            return [dict(r) for r in rows]

    def query_one(self, sql: str, params: tuple[Any, ...] = ()) -> dict[str, Any] | None:
        with self._lock:
            row = self.conn.execute(sql, params).fetchone()
            return dict(row) if row is not None else None

    def write_snapshot_parquet(self, table_name: str, rows: list[dict[str, Any]]) -> Path:
        """Persist snapshot rows as Parquet and register a DuckDB view over them."""
        if not table_name.replace("_", "").isalnum():
            raise ValueError(f"invalid table name: {table_name!r}")
        out_path = self.settings.parquet_dir / f"{table_name}.parquet"
        if rows:
            df = pl.DataFrame(rows, infer_schema_length=None)
        else:
            df = pl.DataFrame({"_empty": pl.Series([], dtype=pl.Utf8)})
        df.write_parquet(out_path)
        escaped = str(out_path).replace("'", "''")
        with self._lock:
            self.duck.execute(
                f"CREATE OR REPLACE VIEW snap_{table_name} AS SELECT * FROM read_parquet('{escaped}')"
            )
        return out_path

    def query_duckdb(self, sql: str, params: list[Any] | None = None) -> list[dict[str, Any]]:
        with self._lock:
            res = self.duck.execute(sql, params or [])
            cols = [desc[0] for desc in res.description or []]
            return [dict(zip(cols, row)) for row in res.fetchall()]

    def close(self) -> None:
        with self._lock:
            self.duck.close()
            self.conn.close()


def dumps(value: Any) -> str:
    return json.dumps(value, default=str, ensure_ascii=False)


def loads(raw: str | None, default: Any = None) -> Any:
    if not raw:
        return default
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        return default
