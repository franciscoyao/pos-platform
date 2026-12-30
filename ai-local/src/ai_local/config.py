"""Runtime configuration for the local AI workstation service."""

from __future__ import annotations

import os
from dataclasses import dataclass, field
from pathlib import Path


@dataclass(frozen=True)
class Settings:
    host: str = "127.0.0.1"
    port: int = 8765
    data_dir: Path = field(default_factory=lambda: Path.home() / ".local" / "share" / "pos_ai_local")
    pos_api_base_url: str = "http://127.0.0.1:8080"
    pos_api_token: str = ""
    local_auth_token: str = ""
    allow_external_providers: bool = False
    sandbox_timeout_seconds: float = 10.0
    sandbox_memory_mb: int = 256
    max_sql_rows: int = 1000
    max_sql_range_days: int = 366

    @property
    def sqlite_path(self) -> Path:
        return self.data_dir / "metadata.sqlite3"

    @property
    def duckdb_path(self) -> Path:
        return self.data_dir / "analytics.duckdb"

    @property
    def parquet_dir(self) -> Path:
        return self.data_dir / "snapshots"

    @property
    def documents_dir(self) -> Path:
        return self.data_dir / "documents"

    @property
    def workbooks_dir(self) -> Path:
        return self.data_dir / "workbooks"

    @property
    def formula_history_dir(self) -> Path:
        return self.data_dir / "formulas"

    def ensure_dirs(self) -> None:
        for path in (
            self.data_dir,
            self.parquet_dir,
            self.documents_dir,
            self.workbooks_dir,
            self.formula_history_dir,
        ):
            path.mkdir(parents=True, exist_ok=True)


def load_settings() -> Settings:
    host = os.environ.get("AI_LOCAL_HOST", "127.0.0.1").strip() or "127.0.0.1"
    if host not in {"127.0.0.1", "localhost", "::1"}:
        # Enforce localhost binding per blueprint security boundary.
        raise ValueError(f"AI_LOCAL_HOST must be a loopback address, got {host!r}")
    port = int(os.environ.get("AI_LOCAL_PORT", "8765"))
    data_dir = Path(
        os.environ.get("AI_LOCAL_DATA_DIR", str(Path.home() / ".local" / "share" / "pos_ai_local"))
    ).expanduser()
    return Settings(
        host=host,
        port=port,
        data_dir=data_dir,
        pos_api_base_url=os.environ.get("POS_API_BASE_URL", "http://127.0.0.1:8080").rstrip("/"),
        pos_api_token=os.environ.get("POS_API_TOKEN", ""),
        local_auth_token=os.environ.get("AI_LOCAL_TOKEN", ""),
        allow_external_providers=os.environ.get("AI_ALLOW_EXTERNAL", "").lower() in {"1", "true", "yes"},
        sandbox_timeout_seconds=float(os.environ.get("AI_SANDBOX_TIMEOUT", "10.0")),
        sandbox_memory_mb=int(os.environ.get("AI_SANDBOX_MEMORY_MB", "256")),
    )
