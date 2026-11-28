"""FastAPI app factory (ADR-0001 modular monolith)."""

import asyncio
import contextlib
import logging
import uuid
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from sqlalchemy import text

from project_next_api.core import errors, logs
from project_next_api.core.config import get_settings
from project_next_api.core.db import session_scope
from project_next_api.core.errors import ApiError
from project_next_api.modules.arena import service as arena_service
from project_next_api.modules.arena.router import internal_router as arena_internal_router
from project_next_api.modules.arena.router import router as arena_router
from project_next_api.modules.diagnostics.router import router as diagnostics_router
from project_next_api.modules.fuel.router import router as fuel_router
from project_next_api.modules.home.router import router as home_router
from project_next_api.modules.identity.router import dev_auth_router, provider_auth_router
from project_next_api.modules.identity.router import router as identity_router
from project_next_api.modules.progression.router import router as progression_router
from project_next_api.modules.social.router import router as social_router
from project_next_api.modules.track.router import router as track_router

API = "/api/v1"
log = logging.getLogger("project_next_api.arena.scheduler")


async def _arena_scheduler(every: int) -> None:
    """Daily close and lifecycle timers (STATE_MACHINE INV-2). Each pass is idempotent."""
    while True:
        try:
            async with session_scope() as s:
                done = await arena_service.tick(s)
            if done:
                log.info("arena tick: %s", done)
        except Exception:  # noqa: BLE001 - keep the loop alive; the next tick retries
            log.exception("arena tick failed")
        await asyncio.sleep(every)


def create_app() -> FastAPI:
    settings = get_settings()

    @asynccontextmanager
    async def lifespan(_: FastAPI):
        task = None
        if settings.arena_tick_seconds > 0 and settings.environment != "test":
            task = asyncio.create_task(_arena_scheduler(settings.arena_tick_seconds))
        yield
        if task:
            task.cancel()
            with contextlib.suppress(asyncio.CancelledError):
                await task

    # T-5: no interactive API docs or schema on a deployed server.
    docs = {} if not settings.deployed else {"docs_url": None, "redoc_url": None, "openapi_url": None}
    app = FastAPI(title="Project Next API", version="0.2.0-arena", lifespan=lifespan, **docs)
    errors.install(app)
    if settings.deployed:
        logs.configure()  # T-6: JSON lines on stdout
    logs.install(app)  # before the request-id middleware, which then wraps it and sets the id first

    @app.middleware("http")
    async def request_id(request: Request, call_next):
        rid = request.headers.get("x-request-id") or str(uuid.uuid4())
        request.state.request_id = rid
        response = await call_next(request)
        response.headers["X-Request-ID"] = rid
        return response

    @app.get(f"{API}/health")
    async def health():
        return {"status": "ok"}

    @app.get(f"{API}/health/ready")
    async def ready():
        try:
            async with session_scope() as s:
                await s.execute(text("select 1"))
        except Exception as e:  # noqa: BLE001
            raise ApiError(503, "database_unavailable", "Database unavailable") from e
        return {"status": "ok", "database": "ok"}

    for r in (
        identity_router,
        track_router,
        fuel_router,
        progression_router,
        home_router,
        social_router,
        arena_router,
        diagnostics_router,
    ):
        app.include_router(r, prefix=API)
    if settings.auth_apple_enabled or settings.auth_google_enabled:  # ADR-0006, off until F-1 / F-5
        app.include_router(provider_auth_router, prefix=API)
    if settings.dev_auth_enabled:  # DEV-ONLY: never mounted outside local/test (Settings guard)
        app.include_router(dev_auth_router, prefix=API)
        app.include_router(arena_internal_router, prefix=API)
    return app
