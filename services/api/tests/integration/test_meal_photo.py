"""D-084 photo meal analysis (T-14): flag, minors, consent, daily cap, fake result shape, no stored image bytes,
and confirmed PHOTO_ESTIMATE logs in export and purge. Fuel only: nothing reaches Arena (D-017)."""

import logging
import uuid
from datetime import date

import pytest
from sqlalchemy import text

from project_next_api.core import config
from tests.conftest import sign_in

URL = "/fuel/photo-analyses"


@pytest.fixture
def provider(monkeypatch):
    def set_(name: str, cap: int | None = None):
        monkeypatch.setenv("PN_MEAL_PHOTO_PROVIDER", name)
        if cap is not None:
            monkeypatch.setenv("PN_MEAL_PHOTO_DAILY_CAP", str(cap))
        config.get_settings.cache_clear()

    yield set_
    monkeypatch.delenv("PN_MEAL_PHOTO_PROVIDER", raising=False)
    monkeypatch.delenv("PN_MEAL_PHOTO_DAILY_CAP", raising=False)
    config.get_settings.cache_clear()


def _jpeg(marker: str = "") -> bytes:
    return b"\xff\xd8\xff\xe0" + b"JFIF-test-" + marker.encode() + b"\x00" * 64 + b"\xff\xd9"


async def _photo_user(client, subject: str, photo_consent: bool = True, **kw) -> dict:
    h = await sign_in(client, subject, **kw)
    if photo_consent:
        await client.post(
            "/me/consents", headers=h, json={"purpose": "MEAL_PHOTO_ANALYSIS", "granted": True, "notice_version": "t"}
        )
    return h


async def _post(client, h, data: bytes):
    return await client.post(URL, headers=h, files={"image": ("meal.jpg", data, "image/jpeg")})


async def test_flag_off_answers_404_and_status_says_off(client, provider):
    provider("none")
    h = await _photo_user(client, "photo-off")
    r = await _post(client, h, _jpeg())
    assert r.status_code == 404 and r.json()["code"] == "feature_disabled"
    assert (await client.get(f"{URL}/status", headers=h)).json() == {"enabled": False, "available": False}


async def test_minor_refused(client, provider):
    provider("fake")
    t = date.today()
    h = await _photo_user(client, "photo-minor", birth=f"{t.year - 17:04d}-01")
    r = await _post(client, h, _jpeg())
    assert r.status_code == 403 and r.json()["code"] == "not_available_for_minors"
    assert (await client.get(f"{URL}/status", headers=h)).json() == {"enabled": True, "available": False}
    log = await client.post(
        "/fuel/logs",
        headers=h,
        json={
            "local_date": t.isoformat(),
            "meal": "LUNCH",
            "source": "PHOTO_ESTIMATE",
            "food_id": "banana",
            "grams": 100,
        },
    )
    assert log.status_code == 403


async def test_consent_required_for_both_purposes(client, provider):
    provider("fake")
    h = await _photo_user(client, "photo-noconsent", photo_consent=False)
    r = await _post(client, h, _jpeg())
    assert r.status_code == 403 and r.json()["code"] == "consent_required"
    h2 = await _photo_user(client, "photo-nofuel", consents=False)  # photo consent only, no Fuel consent
    r2 = await _post(client, h2, _jpeg())
    assert r2.status_code == 403 and r2.json()["code"] == "consent_required"


async def test_daily_cap(client, provider):
    provider("fake", cap=2)
    h = await _photo_user(client, "photo-cap")
    assert (await _post(client, h, _jpeg("a"))).status_code == 200
    assert (await _post(client, h, _jpeg("b"))).status_code == 200
    r = await _post(client, h, _jpeg("c"))
    assert r.status_code == 429 and r.json()["code"] == "daily_limit_reached"


async def test_size_and_type_limits(client, provider):
    provider("fake")
    h = await _photo_user(client, "photo-limits")
    big = await _post(client, h, b"\xff\xd8\xff" + b"\x00" * (5 * 1024 * 1024 + 1))
    assert big.status_code == 413
    png = await _post(client, h, b"\x89PNG\r\n\x1a\n" + b"\x00" * 64)
    assert png.status_code == 415
    none = await client.post(URL, headers=h, json={"x": 1})
    assert none.status_code == 415


async def test_fake_result_shape_is_deterministic(client, provider):
    provider("fake")
    h = await _photo_user(client, "photo-shape")
    img = _jpeg("same")
    a = (await _post(client, h, img)).json()
    b = (await _post(client, h, img)).json()
    assert a == b and set(a) == {"candidates"}
    assert 1 <= len(a["candidates"]) <= 3
    for c in a["candidates"]:
        assert set(c) == {"name", "food_id", "grams", "kcal", "protein", "carb", "fat", "confidence"}
        assert isinstance(c["name"], str) and c["name"]
        assert c["grams"] > 0 and 0 <= c["confidence"] <= 1
        assert min(c["kcal"], c["protein"], c["carb"], c["fat"]) >= 0


async def test_no_image_bytes_persisted_or_logged(client, provider, caplog):
    from project_next_api.core.db import session_scope

    provider("fake")
    h = await _photo_user(client, "photo-bytes")
    marker = f"PNIMG{uuid.uuid4().hex}"
    caplog.set_level(logging.DEBUG)
    assert (await _post(client, h, _jpeg(marker))).status_code == 200
    assert marker not in caplog.text
    schemas = "('identity','social','track','fuel','progression','arena','moderation')"
    async with session_scope() as s:
        # No column in our schemas can hold an image.
        binary = (
            await s.execute(
                text(
                    "select table_schema||'.'||table_name||'.'||column_name from information_schema.columns"
                    f" where table_schema in {schemas} and data_type in ('bytea','oid')"
                )
            )
        ).all()
        # The only binary column is the encrypted Apple refresh token (ADR-0006); any new one fails here.
        assert [b[0] for b in binary] == ["identity.user_identities.apple_refresh_token_enc"]
        tables = (
            await s.execute(
                text(
                    "select table_schema||'.'||table_name from information_schema.tables"
                    f" where table_type='BASE TABLE' and table_schema in {schemas}"
                )
            )
        ).scalars()
        for t in list(tables):
            hit = await s.execute(text(f"select count(*) from {t} x where x::text like :m"), {"m": f"%{marker}%"})
            assert hit.scalar_one() == 0, t


async def test_confirmed_estimate_in_export_and_purged(client, provider):
    from project_next_api.core.db import session_scope
    from project_next_api.modules.identity.service import purge_user

    provider("fake")
    h = await _photo_user(client, "photo-confirm")
    assert (await _post(client, h, _jpeg("confirm"))).status_code == 200  # one counted analysis
    today = date.today().isoformat()
    matched = await client.post(
        "/fuel/logs",
        headers=h,
        json={"local_date": today, "meal": "LUNCH", "source": "PHOTO_ESTIMATE", "food_id": "banana", "grams": 150},
    )
    assert matched.status_code == 201, matched.text
    m = matched.json()
    assert m["source"] == "PHOTO_ESTIMATE" and m["grams"] == 150 and m["kcal"] > 0
    custom = await client.post(
        "/fuel/logs",
        headers=h,
        json={
            "local_date": today,
            "meal": "LUNCH",
            "source": "PHOTO_ESTIMATE",
            "name": "Mixed green salad",
            "grams": 120,
            "kcal": 40,
            "protein": 2,
            "carb": 6,
            "fat": 1.5,
        },
    )
    assert custom.status_code == 201, custom.text
    assert custom.json()["food_id"] is None and custom.json()["name"] == "Mixed green salad"
    incomplete = await client.post(
        "/fuel/logs",
        headers=h,
        json={"local_date": today, "meal": "LUNCH", "source": "PHOTO_ESTIMATE", "name": "x", "grams": 10},
    )
    assert incomplete.status_code == 422
    logs = (await client.get("/fuel/logs", headers=h, params={"date": today})).json()
    assert {x["source"] for x in logs} == {"PHOTO_ESTIMATE"} and len(logs) == 2
    exp = (await client.post("/me/exports", headers=h)).json()
    assert [x["source"] for x in exp["food_logs"]].count("PHOTO_ESTIMATE") == 2
    assert "Mixed green salad" in [x["name"] for x in exp["food_logs"]]
    assert [x["analyses"] for x in exp["photo_analysis_usage"]] == [1]
    # D-017: nothing from Fuel reaches Arena or Track.
    uid = (await client.get("/me", headers=h)).json()["id"]
    async with session_scope() as s:
        acts = await s.execute(text("select count(*) from track.activities where user_id=:u"), {"u": uid})
        assert acts.scalar_one() == 0
        parts = await s.execute(text("select count(*) from arena.participants where user_id=:u"), {"u": uid})
        assert parts.scalar_one() == 0
    async with session_scope() as s:
        await purge_user(s, uuid.UUID(uid))
    async with session_scope() as s:
        left = await s.execute(text("select count(*) from fuel.food_logs where user_id=:u"), {"u": uid})
        usage = await s.execute(text("select count(*) from fuel.photo_analysis_usage where user_id=:u"), {"u": uid})
        assert left.scalar_one() == 0 and usage.scalar_one() == 0


async def test_manual_logs_unchanged(client):
    h = await sign_in(client, "photo-manual")
    day = date.today().isoformat()
    r = await client.post(
        "/fuel/logs", headers=h, json={"local_date": day, "meal": "SNACK", "food_id": "banana", "quantity": 1}
    )
    assert r.status_code == 201 and r.json()["source"] == "MANUAL" and r.json()["name"] is None
    bad = await client.post("/fuel/logs", headers=h, json={"local_date": day, "meal": "SNACK", "food_id": "banana"})
    assert bad.status_code == 422
