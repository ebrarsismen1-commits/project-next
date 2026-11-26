"""FastAPI app factory (ADR-0001 modular monolith)."""

import uuid

from fastapi import FastAPI, Request
from sqlalchemy import text

from project_next_api.core import errors
from project_next_api.core.config import get_settings
from project_next_api.core.db import session_scope
from project_next_api.core.errors import ApiError
from project_next_api.modules.fuel.router import router as fuel_router
from project_next_api.modules.home.router import router as home_router
from project_next_api.modules.identity.router import dev_auth_router
from project_next_api.modules.identity.router import router as identity_router
from project_next_api.modules.progression.router import router as progression_router
from project_next_api.modules.track.router import router as track_router

API = "/api/v1"


def create_app() -> FastAPI:
    settings = get_settings()
    app = FastAPI(title="Project Next API", version="0.1.0-slice")
    errors.install(app)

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

    for r in (identity_router, track_router, fuel_router, progression_router, home_router):
        app.include_router(r, prefix=API)
    if settings.dev_auth_enabled:  # DEV-ONLY: never mounted outside local/test (Settings guard)
        app.include_router(dev_auth_router, prefix=API)
    return app
