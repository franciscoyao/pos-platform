"""FastAPI application entrypoint for the local AI workstation (127.0.0.1:8765)."""

from __future__ import annotations

from contextlib import asynccontextmanager
from typing import AsyncIterator

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from ai_local import __version__
from ai_local.api import build_router
from ai_local.config import Settings, load_settings
from ai_local.providers import ensure_default_provider
from ai_local.storage import LocalStore


def create_app(settings: Settings | None = None) -> FastAPI:
    cfg = settings or load_settings()

    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncIterator[None]:
        store = LocalStore(cfg)
        ensure_default_provider(store)
        app.state.settings = cfg
        app.state.store = store
        try:
            yield
        finally:
            store.close()

    app = FastAPI(
        title="POS Platform Local AI Engine",
        version=__version__,
        lifespan=lifespan,
    )
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["http://127.0.0.1", "http://localhost"],
        allow_origin_regex=r"^http://(127\.0\.0\.1|localhost)(:\d+)?$",
        allow_methods=["*"],
        allow_headers=["*"],
    )
    app.include_router(build_router())
    return app


app = create_app()


def main() -> None:  # pragma: no cover
    import uvicorn

    cfg = load_settings()
    uvicorn.run("ai_local.main:app", host=cfg.host, port=cfg.port, reload=False)


if __name__ == "__main__":  # pragma: no cover
    main()
