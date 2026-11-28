"""T-6 (RELEASE_READINESS): structured server logs without a paid vendor, and opt-in crash reports from the app.

Logs are one JSON object per line. They carry the route template, never the raw path, query string, body or
auth header (PRIVACY_BY_DEFAULT: no PII or health values in logs).
"""

import json
import logging

from httpx import ASGITransport, AsyncClient

from project_next_api.core import logs


def _lines(caplog) -> list[dict]:
    out = []
    for r in caplog.records:
        if r.name.startswith("project_next_api"):
            out.append(json.loads(logs.JsonFormatter().format(r)))
    return out


def test_formatter_writes_one_json_object():
    rec = logging.LogRecord("project_next_api.x", logging.INFO, __file__, 1, "hello", None, None)
    rec.request_id = "rid-1"
    d = json.loads(logs.JsonFormatter().format(rec))
    assert d["msg"] == "hello" and d["level"] == "INFO" and d["logger"] == "project_next_api.x"
    assert d["request_id"] == "rid-1" and "ts" in d


async def test_request_log_has_route_template_and_no_secrets(client, caplog):
    caplog.set_level(logging.INFO, logger="project_next_api")
    from tests.conftest import sign_in

    h = await sign_in(client, subject="log-user")
    caplog.clear()
    aid = "0193e1a2-0000-7000-8000-000000000000"
    await client.get(f"/track/gps-activities/{aid}/route?secret=birth-1990", headers=h)
    req = [d for d in _lines(caplog) if d["msg"] == "request"]
    assert req, caplog.text
    d = req[-1]
    assert d["route"] == "/api/v1/track/gps-activities/{aid}/route"
    assert d["method"] == "GET" and d["status"] == 404 and isinstance(d["duration_ms"], float)
    assert d["request_id"]
    raw = json.dumps(d)
    for leak in (aid, "secret", "birth-1990", "Bearer", h["Authorization"].split()[1]):
        assert leak not in raw


async def test_unhandled_error_is_logged_with_request_id_not_values(caplog):
    from fastapi import FastAPI

    app = FastAPI()
    logs.install(app)

    @app.get("/boom")
    async def boom():
        raise RuntimeError("weight=81.5 for user x@example.com")

    caplog.set_level(logging.INFO, logger="project_next_api")
    async with AsyncClient(transport=ASGITransport(app=app, raise_app_exceptions=False), base_url="http://t") as c:
        r = await c.get("/boom")
    assert r.status_code == 500
    err = [d for d in _lines(caplog) if d["msg"] == "unhandled_error"]
    assert err and err[-1]["error_type"] == "RuntimeError" and err[-1]["request_id"]
    assert "81.5" not in json.dumps(err[-1]) and "example.com" not in json.dumps(err[-1])


async def test_crash_report_is_logged_only_in_scrubbed_form(client, caplog):
    from tests.conftest import sign_in

    h = await sign_in(client, subject="crash-user")
    caplog.set_level(logging.INFO, logger="project_next_api")
    caplog.clear()
    body = {
        "app_version": "0.9.0+12",
        "platform": "ios 26.1",
        "entries": [
            {
                "at": "2026-11-29T00:10:00Z",
                "type": "StateError",
                "message": "Bad state: user x@example.com weighed 81.5",
                "stack": ["#0 Record._save (package:project_next/features/record.dart:300:5)"],
            }
        ],
    }
    r = await client.post("/diagnostics/crash-reports", headers=h, json=body)
    assert r.status_code == 202
    rep = [d for d in _lines(caplog) if d["msg"] == "crash_report"]
    assert len(rep) == 1
    raw = json.dumps(rep[0])
    assert rep[0]["error_type"] == "StateError" and rep[0]["app_version"] == "0.9.0+12"
    assert "example.com" not in raw and "81.5" not in raw  # message digits and emails scrubbed
    assert "record.dart:300" in raw  # our own stack frames are kept


async def test_crash_report_limits(client):
    from tests.conftest import sign_in

    h = await sign_in(client, subject="crash-limits")
    many = {
        "app_version": "1",
        "platform": "ios",
        "entries": [{"at": "x", "type": "E", "message": "m", "stack": []}] * 21,
    }
    assert (await client.post("/diagnostics/crash-reports", headers=h, json=many)).status_code == 422
    assert (await client.post("/diagnostics/crash-reports", json=many)).status_code == 401
