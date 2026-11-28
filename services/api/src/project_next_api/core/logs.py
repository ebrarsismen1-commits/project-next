"""T-6: structured logs (one JSON object per line on stdout) without a paid vendor (ADR-0008: 30 days at the host).

Privacy (PRIVACY_BY_DEFAULT): a request line carries the route template, never the raw path (ids), the query
string, the body or any header except the request id. Errors log their type and the request id, not the
exception text, which may hold user values.
"""

from __future__ import annotations

import json
import logging
import sys
import time
import uuid
from datetime import UTC, datetime

from fastapi import FastAPI, Request

log = logging.getLogger("project_next_api.http")

_EXTRA = (
    "request_id",
    "method",
    "route",
    "status",
    "duration_ms",
    "error_type",
    "app_version",
    "platform",
    "at",
    "crash_message",
    "stack",
)


class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        d = {
            "ts": datetime.fromtimestamp(record.created, UTC).isoformat(timespec="milliseconds"),
            "level": record.levelname,
            "logger": record.name,
            "msg": record.getMessage(),
        }
        for k in _EXTRA:
            if hasattr(record, k):
                d[k] = getattr(record, k)
        if record.exc_info and record.exc_info[0] is not None:
            d.setdefault("error_type", record.exc_info[0].__name__)
        return json.dumps(d, ensure_ascii=False, default=str)


def configure(level: int = logging.INFO) -> None:
    """Deployed servers: JSON on stdout for our loggers. Uvicorn's access log is off (the entrypoint passes
    --no-access-log), so the request line below is the only one."""
    h = logging.StreamHandler(sys.stdout)
    h.setFormatter(JsonFormatter())
    root = logging.getLogger("project_next_api")
    root.handlers[:] = [h]
    root.setLevel(level)
    root.propagate = False


def route_template(request: Request) -> str:
    """The matched route with its path parameters as `{name}` (no ids). Unmatched paths are never logged raw."""
    if request.scope.get("route") is None:
        return "unmatched"
    names = {str(v): k for k, v in (request.scope.get("path_params") or {}).items()}
    parts = request.scope.get("path", "").split("/")
    return "/".join(f"{{{names[p]}}}" if p in names else p for p in parts)


def install(app: FastAPI) -> None:
    """Request logging. Install before the request-id middleware so that one wraps this and sets the id."""

    @app.middleware("http")
    async def _request_log(request: Request, call_next):
        start = time.perf_counter()
        rid = getattr(request.state, "request_id", None) or request.headers.get("x-request-id") or str(uuid.uuid4())
        status = 500
        try:
            response = await call_next(request)
            status = response.status_code
            return response
        except Exception as e:
            log.error("unhandled_error", extra={"request_id": rid, "error_type": type(e).__name__})
            raise
        finally:
            log.info(
                "request",
                extra={
                    "request_id": rid,
                    "method": request.method,
                    "route": route_template(request),
                    "status": status,
                    "duration_ms": round((time.perf_counter() - start) * 1000, 2),
                },
            )
