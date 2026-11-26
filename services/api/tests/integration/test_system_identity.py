"""Health, errors, dev-auth guard, age gate, /me, consents, deletion, export."""

from datetime import UTC, date
from datetime import UTC as _UTC
from datetime import datetime as _dt
from datetime import timedelta as _td

import pytest

from tests.conftest import sign_in

Y = (_dt.now(_UTC) - _td(days=1)).date().isoformat()  # manual entries must be within 48 h (D-059)


async def test_health_and_ready(client):
    assert (await client.get("/health")).json() == {"status": "ok"}
    r = await client.get("/health/ready")
    assert r.status_code == 200 and r.json()["database"] == "ok"


async def test_problem_json_and_request_id(client):
    r = await client.get("/me", headers={"X-Request-ID": "req-123"})
    assert r.status_code == 401
    assert r.headers["content-type"].startswith("application/problem+json")
    body = r.json()
    assert body["code"] == "unauthenticated" and body["request_id"] == "req-123"
    assert r.headers["x-request-id"] == "req-123"


def test_dev_auth_refused_outside_local():
    from project_next_api.core.config import Settings

    with pytest.raises(ValueError, match="dev auth"):
        Settings(environment="production", dev_auth_enabled=True, database_url="x", jwt_secret="y" * 40)


async def test_dev_auth_route_absent_when_disabled(monkeypatch):
    from httpx import ASGITransport, AsyncClient

    from project_next_api.core import config
    from project_next_api.main import create_app

    monkeypatch.setenv("PN_DEV_AUTH_ENABLED", "false")
    config.get_settings.cache_clear()
    try:
        app = create_app()
        async with AsyncClient(transport=ASGITransport(app=app), base_url="http://t/api/v1") as c:
            r = await c.post("/auth/dev", json={"subject": "x"})
        assert r.status_code == 404
    finally:
        monkeypatch.setenv("PN_DEV_AUTH_ENABLED", "true")
        config.get_settings.cache_clear()


async def test_age_gate_required_for_new_account(client):
    r = await client.post("/auth/dev", json={"subject": "new", "locale": "en", "timezone": "UTC", "region": "TR"})
    assert r.status_code == 422 and r.json()["code"] == "age_gate_required"


async def test_age_gate_under_16_creates_nothing(client):
    today = date.today()
    too_young = f"{today.year - 15:04d}-{today.month:02d}"
    r = await client.post(
        "/auth/dev",
        json={"subject": "kid", "birth_year_month": too_young, "locale": "en", "timezone": "UTC", "region": "TR"},
    )
    assert r.status_code == 403 and r.json()["code"] == "age_gate_failed"
    # A retry without a birth date must not find a stored account.
    r2 = await client.post("/auth/dev", json={"subject": "kid", "locale": "en", "timezone": "UTC", "region": "TR"})
    assert r2.status_code == 422


async def test_me_minor_flag_and_existing_sign_in(client):
    today = date.today()
    h = await sign_in(client, "teen", f"{today.year - 17:04d}-01")
    me = (await client.get("/me", headers=h)).json()
    assert me["is_minor"] is True and me["status"] == "ACTIVE"
    # A second sign-in without a birth date works for an existing subject.
    r = await client.post("/auth/dev", json={"subject": "teen"})
    assert r.status_code == 200


async def test_consents_append_only(client):
    h = await sign_in(client)
    await client.post(
        "/me/consents", headers=h, json={"purpose": "HEALTH_STEPS", "granted": True, "notice_version": "v0"}
    )
    await client.post(
        "/me/consents", headers=h, json={"purpose": "HEALTH_STEPS", "granted": False, "notice_version": "v0"}
    )
    cur = {c["purpose"]: c["granted"] for c in (await client.get("/me/consents", headers=h)).json()}
    assert cur["HEALTH_STEPS"] is False


async def test_deletion_window_cancel_and_purge(client):
    from datetime import datetime, timedelta

    from project_next_api.core.db import session_scope
    from project_next_api.modules.identity.service import purge_due

    h = await sign_in(client, "del-me")
    await client.post(
        "/track/activities",
        headers=h,
        json={
            "activity_type": "running",
            "started_at": f"{Y}T07:00:00Z",
            "ended_at": f"{Y}T07:30:00Z",
            "timezone": "Europe/Istanbul",
        },
    )
    bad = await client.post("/me/deletion", headers=h, json={"reauth_subject": "someone-else"})
    assert bad.status_code == 401
    r = await client.post("/me/deletion", headers=h, json={"reauth_subject": "del-me", "export_requested": True})
    assert r.status_code == 202
    body = r.json()
    assert body["export"]["activities"], "export offered before deletion"
    purge_after = datetime.fromisoformat(body["purge_after"])
    assert timedelta(days=29, hours=23) < purge_after - datetime.now(UTC) <= timedelta(days=30)
    # D-066: the deletion request revoked this token; cancelling needs a fresh sign-in.
    revoked = await client.get("/me", headers=h)
    assert revoked.status_code == 401 and revoked.json()["code"] == "session_revoked"
    h = await sign_in(client, "del-me")
    assert (await client.get("/me", headers=h)).json()["status"] == "PENDING_DELETION"
    assert (await client.delete("/me/deletion", headers=h)).status_code == 204
    assert (await client.get("/me", headers=h)).json()["status"] == "ACTIVE"

    await client.post("/me/deletion", headers=h, json={"reauth_subject": "del-me"})
    async with session_scope() as s:
        assert await purge_due(s, now=datetime.now(UTC) + timedelta(days=29)) == 0
    async with session_scope() as s:
        assert await purge_due(s, now=datetime.now(UTC) + timedelta(days=31)) == 1
    assert (await client.get("/me", headers=h)).status_code == 401


async def test_export_contains_own_data_only(client):
    a = await sign_in(client, "a")
    b = await sign_in(client, "b")
    await client.post(
        "/fuel/logs",
        headers=b,
        json={"local_date": f"{Y}", "meal": "LUNCH", "food_id": "lentil-soup", "quantity": 1},
    )
    exp = (await client.post("/me/exports", headers=a)).json()
    assert exp["food_logs"] == [] and exp["profile"]["identities"] == ["DEV"]


async def test_profile_prefs_s015_s016(client):
    h = await sign_in(client, subject="prefs-user")
    me = (await client.get("/me", headers=h)).json()
    assert (me["units"], me["digit_style"], me["sport_shortcuts"], me["onboarding_done"]) == (
        "metric",
        "western",
        [],
        False,
    )
    r = await client.patch(
        "/me",
        headers=h,
        json={
            "display_name": "  Ece Kaya ",
            "units": "imperial",
            "digit_style": "eastern",
            "sport_shortcuts": ["running", "walking", "running"],
            "onboarding_done": True,
        },
    )
    assert r.status_code == 200
    me = r.json()
    assert me["display_name"] == "Ece Kaya" and me["initials"] == "EK"
    assert me["units"] == "imperial" and me["digit_style"] == "eastern" and me["onboarding_done"] is True
    assert me["sport_shortcuts"] == ["running", "walking"]
    for bad in ({"units": "stone"}, {"digit_style": "roman"}, {"sport_shortcuts": ["chess"]}, {"display_name": "   "}):
        assert (await client.patch("/me", headers=h, json=bad)).status_code == 422
    export = (await client.post("/me/exports", headers=h)).json()
    assert '"digit_style"' in str(export).replace("'", '"')


async def test_deletion_revokes_every_device_d066(client):
    phone = await sign_in(client, "two-devices")
    tablet = await sign_in(client, "two-devices")  # same account, second device
    assert (await client.get("/me", headers=tablet)).status_code == 200
    r = await client.post("/me/deletion", headers=phone, json={"reauth_subject": "two-devices"})
    assert r.status_code == 202
    for h in (phone, tablet):
        res = await client.get("/home/summary", headers=h, params={"day": Y})
        assert res.status_code == 401 and res.json()["code"] == "session_revoked"
    fresh = await sign_in(client, "two-devices")  # fresh provider sign-in (DEV stub locally)
    assert (await client.get("/me", headers=fresh)).json()["status"] == "PENDING_DELETION"
    assert (await client.delete("/me/deletion", headers=fresh)).status_code == 204
    assert (await client.get("/me", headers=fresh)).json()["status"] == "ACTIVE"  # cancel keeps the fresh token
    assert (await client.get("/me", headers=tablet)).status_code == 401  # old devices stay signed out
