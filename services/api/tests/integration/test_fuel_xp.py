"""Fuel logging + XP ledger (Challenge fixtures XP-1…XP-13, PHASE3_TEST_REVIEW §3)."""

import asyncio
from datetime import date, timedelta

import pytest
from sqlalchemy import text

from project_next_api.core.db import session_scope
from project_next_api.modules.progression import service as xp
from tests.conftest import sign_in

D = (date.today() - timedelta(days=1)).isoformat()  # within the 48 h backdate window (D-059)


async def user_id(client, h) -> str:
    return (await client.get("/me", headers=h)).json()["id"]


async def test_food_search_and_log_snapshot(client):
    h = await sign_in(client)
    foods = (await client.get("/fuel/foods?q=simit", headers=h)).json()["items"]
    assert foods and foods[0]["id"] == "simit"
    r = await client.post(
        "/fuel/logs",
        headers=h,
        json={"local_date": D, "meal": "BREAKFAST", "food_id": "simit", "serving_id": "simit-1", "quantity": 2},
    )
    log = r.json()
    assert r.status_code == 201 and log["grams"] == 2 * foods[0]["servings"][0]["grams"]
    assert log["kcal"] == pytest.approx(foods[0]["kcal_100"] * log["grams"] / 100, rel=1e-6)
    s = (await client.get(f"/fuel/summary?from_date={D}&to_date={D}", headers=h)).json()[0]
    assert set(s) >= {"kcal", "protein", "carb", "fat", "energy_split"}
    assert "remaining" not in str(s).lower() and "deficit" not in str(s).lower()
    assert sum(s["energy_split"].values()) == pytest.approx(1.0, abs=1e-6)


async def test_nutrition_target_flag_off_by_default(client):
    # RV-2 / D-059: S-431 stays behind a flag that is OFF until the RK-026 review.
    adult = await sign_in(client, "adult")
    r = await client.put("/fuel/targets", headers=adult, json={"enabled": True, "kcal": 2200})
    assert r.status_code == 404 and r.json()["code"] == "feature_disabled"


async def test_nutrition_target_refused_while_minimum_is_null(client, monkeypatch):
    # D-059/D-060: no uncited value exists; with the flag on, the endpoint still refuses neutrally.
    from project_next_api.core import config

    monkeypatch.setenv("PN_FEATURE_FUEL_REFERENCE", "true")
    config.get_settings.cache_clear()
    try:
        async with session_scope() as s:
            assert (await xp.constants(s))["fuel_target_kcal_min"] is None
        adult = await sign_in(client, "adult")
        r = await client.put("/fuel/targets", headers=adult, json={"enabled": True, "kcal": 2200})
        assert r.status_code == 409 and r.json()["code"] == "target_unavailable"
    finally:
        monkeypatch.delenv("PN_FEATURE_FUEL_REFERENCE")
        config.get_settings.cache_clear()


async def test_nutrition_target_adult_only_and_bound_from_constants(client, monkeypatch):
    # Bound is read from scoring constants (never a literal); a test-only value stands in for a future reviewed one.
    from project_next_api.core import config
    from project_next_api.modules.fuel import router as fuel_router

    real = xp.constants

    async def fake_constants(s, version=xp.SCORING_VERSION):
        return {**(await real(s, version)), "fuel_target_kcal_min": 1234.0}

    monkeypatch.setattr(fuel_router.xp, "constants", fake_constants)
    monkeypatch.setenv("PN_FEATURE_FUEL_REFERENCE", "true")
    config.get_settings.cache_clear()
    try:
        today = date.today()
        teen = await sign_in(client, "teen", f"{today.year - 17:04d}-01")
        r = await client.put("/fuel/targets", headers=teen, json={"enabled": True, "kcal": 2000})
        assert r.status_code == 403 and r.json()["code"] == "target_not_available_for_minors"
        adult = await sign_in(client, "adult")
        low = await client.put("/fuel/targets", headers=adult, json={"enabled": True, "kcal": 1233})
        assert low.status_code == 422 and low.json()["code"] == "target_below_minimum"
        ok = await client.put("/fuel/targets", headers=adult, json={"enabled": True, "kcal": 1234})
        assert ok.status_code == 200
    finally:
        monkeypatch.delenv("PN_FEATURE_FUEL_REFERENCE")
        config.get_settings.cache_clear()


async def test_rv1_two_short_activities_do_not_make_an_active_day(client):
    h = await sign_in(client)
    for hh in ("07", "08"):
        await client.post(
            "/track/activities",
            headers=h,
            json={
                "activity_type": "yoga",
                "started_at": f"{D}T{hh}:00:00Z",
                "ended_at": f"{D}T{hh}:05:00Z",
                "timezone": "UTC",
            },
        )
    assert (await client.get("/progression/xp", headers=h)).json()["total"] == 0


async def test_rv1_steps_only_day_is_active(client):
    h = await sign_in(client)
    await client.post(
        "/track/step-samples/batch",
        headers=h,
        json={
            "items": [
                {
                    "source": "DEVICE:healthkit",
                    "source_device_key": "healthkit:phone",
                    "source_id": "w1",
                    "started_at": f"{D}T09:00:00Z",
                    "ended_at": f"{D}T10:00:00Z",
                    "steps": 2000,
                }
            ]
        },
    )
    xpj = (await client.get("/progression/xp", headers=h)).json()
    assert [e["source"] for e in xpj["ledger"]] == ["ACTIVE_DAY"] and xpj["total"] == 10


async def test_rv1_steps_below_threshold_not_active(client):
    h = await sign_in(client)
    await client.post(
        "/track/step-samples/batch",
        headers=h,
        json={
            "items": [
                {
                    "source": "DEVICE:healthkit",
                    "source_device_key": "healthkit:phone",
                    "source_id": "w1",
                    "started_at": f"{D}T09:00:00Z",
                    "ended_at": f"{D}T10:00:00Z",
                    "steps": 1999,
                }
            ]
        },
    )
    assert (await client.get("/progression/xp", headers=h)).json()["total"] == 0


async def _award(uid, source, *, challenge_id=None, key_suffix="", minor=False, cap_override=None):
    async with session_scope() as s:
        return await xp.award(
            s,
            uid,
            source,
            date(2026, 12, 1),
            challenge_id=challenge_id,
            is_minor=minor,
            key_suffix=key_suffix,
            constants_override=cap_override,
        )


async def _total(uid):
    async with session_scope() as s:
        return await xp.total(s, uid)


async def test_xp1_active_day_plus_challenge_not_capped(client):
    uid = await user_id(client, await sign_in(client))
    await _award(uid, "ACTIVE_DAY")
    await _award(uid, "CHALLENGE_FINISHED", challenge_id="c1")
    await _award(uid, "PAR_MET", challenge_id="c1")
    assert await _total(uid) == 70


async def test_xp2_many_activities_one_active_day(client):
    h = await sign_in(client)
    for i in range(20):
        await client.post(
            "/track/activities",
            headers=h,
            json={
                "activity_type": "running",
                "started_at": f"{D}T{i:02d}:00:00Z",
                "ended_at": f"{D}T{i:02d}:15:00Z",
                "timezone": "UTC",
            },
        )
    xpj = (await client.get("/progression/xp", headers=h)).json()
    assert [e["source"] for e in xpj["ledger"]].count("ACTIVE_DAY") == 1 and xpj["total"] == 10


async def test_xp3_active_day_plus_nutrition(client):
    h = await sign_in(client)
    await client.post(
        "/track/activities",
        headers=h,
        json={"activity_type": "yoga", "started_at": f"{D}T07:00:00Z", "ended_at": f"{D}T07:30:00Z", "timezone": "UTC"},
    )
    await client.post(
        "/fuel/logs", headers=h, json={"local_date": D, "meal": "LUNCH", "food_id": "lentil-soup", "quantity": 1}
    )
    xpj = (await client.get("/progression/xp", headers=h)).json()
    assert xpj["total"] == 15
    async with session_scope() as s:
        row = (
            await s.execute(
                text("select nutrition_total from progression.xp_daily where user_id=:u"), {"u": xpj["user_id"]}
            )
        ).one()
    assert row.nutrition_total == 5


async def test_xp4_minor_gets_no_nutrition_xp(client):
    today = date.today()
    h = await sign_in(client, "teen", f"{today.year - 17:04d}-01")
    await client.post(
        "/fuel/logs", headers=h, json={"local_date": D, "meal": "LUNCH", "food_id": "lentil-soup", "quantity": 1}
    )
    assert (await client.get("/progression/xp", headers=h)).json()["ledger"] == []


async def test_xp5_idempotent_award(client):
    uid = await user_id(client, await sign_in(client))
    for _ in range(3):
        await _award(uid, "ACTIVE_DAY")
    assert await _total(uid) == 10


async def test_xp6_reversal_when_only_activity_deleted(client):
    h = await sign_in(client)
    a = (
        await client.post(
            "/track/activities",
            headers=h,
            json={
                "activity_type": "running",
                "started_at": f"{D}T07:00:00Z",
                "ended_at": f"{D}T07:30:00Z",
                "timezone": "UTC",
            },
        )
    ).json()
    assert (await client.get("/progression/xp", headers=h)).json()["total"] == 10
    await client.delete(f"/track/activities/{a['id']}", headers=h)
    xpj = (await client.get("/progression/xp", headers=h)).json()
    rev = [e for e in xpj["ledger"] if e["source"] == "REVERSAL"]
    assert xpj["total"] == 0 and rev and rev[0]["amount"] == -10 and rev[0]["reverses_id"]


async def test_xp7_double_reversal_rejected(client):
    uid = await user_id(client, await sign_in(client))
    row = await _award(uid, "ACTIVE_DAY")
    async with session_scope() as s:
        assert await xp.reverse(s, row.id) is not None
    async with session_scope() as s:
        assert await xp.reverse(s, row.id) is None
    assert await _total(uid) == 0


async def test_xp8_three_challenges_plus_active_day(client):
    uid = await user_id(client, await sign_in(client))
    await _award(uid, "ACTIVE_DAY")
    for c in ("c1", "c2", "c3"):
        await _award(uid, "CHALLENGE_FINISHED", challenge_id=c)
        await _award(uid, "PAR_MET", challenge_id=c)
    assert await _total(uid) == 190


async def test_xp9_placement_gives_no_xp(client):
    a = await user_id(client, await sign_in(client, "a"))
    b = await user_id(client, await sign_in(client, "b"))
    for uid in (a, b):  # rank 1 and rank 3 finalise identically: no placement source exists
        await _award(uid, "CHALLENGE_FINISHED", challenge_id="c1")
    assert await _total(a) == await _total(b) == 30
    assert "PLACEMENT" not in xp.SOURCES


async def test_xp10_concurrent_active_day(client):
    uid = await user_id(client, await sign_in(client))
    await asyncio.gather(_award(uid, "ACTIVE_DAY"), _award(uid, "ACTIVE_DAY"))
    assert await _total(uid) == 10


async def test_xp11_behaviour_cap_from_scoring_constants(client):
    uid = await user_id(client, await sign_in(client))
    cap12 = {"behaviour_daily_cap": 12}
    await _award(uid, "ACTIVE_DAY", cap_override=cap12)
    row = await _award(uid, "NUTRITION_LOG_DAY", cap_override=cap12)
    assert row.amount == 2 and await _total(uid) == 12


async def test_xp11_cap_is_read_from_scoring_versions(client):
    async with session_scope() as s:
        c = await xp.constants(s)
    assert c["behaviour_daily_cap"] == 50 and c["xp"]["ACTIVE_DAY"] == 10


async def test_xp12_no_nutrition_xp_in_arena(client):
    """XP-12 / ADV-23 / D-017: a user with nutrition logs and XP sees none of it anywhere in Arena."""
    import pathlib
    from datetime import UTC, datetime, timedelta

    h = await sign_in(client, "xp12-a", timezone="Europe/Istanbul")
    b = await sign_in(client, "xp12-b", timezone="Europe/Istanbul")
    today = datetime.now(UTC).date()
    foods = (await client.get("/fuel/foods?q=simit", headers=h)).json()["items"]
    r = await client.post(
        "/fuel/logs",
        headers=h,
        json={
            "food_id": foods[0]["id"],
            "serving_id": foods[0]["servings"][0]["id"],
            "quantity": 1,
            "meal": "BREAKFAST",
            "local_date": today.isoformat(),
        },
    )
    assert r.status_code == 201, r.text
    crew = (await client.post("/crews", headers=h, json={"name": "Fuel-free"})).json()
    code = (await client.post(f"/crews/{crew['id']}/invitations", headers=h, json={})).json()["code"]
    await client.post(f"/invitations/{code}/accept", headers=b)
    start = (today + timedelta(days=2)).isoformat()
    ch = (
        await client.post(
            f"/crews/{crew['id']}/challenges",
            headers=h,
            json={"template_id": "pgr.minutes_only", "name": "No food here", "start_date": start, "duration_days": 7},
        )
    ).json()
    await client.post(f"/arena/challenges/{ch['id']}/publish", headers=h)
    await client.put(
        f"/arena/challenges/{ch['id']}/me",
        headers=h,
        json={"metric": "ACTIVE_MINUTES", "planned_active_days": 3, "starter_level": "SOMETIMES_ACTIVE"},
    )
    paths = (
        f"/arena/challenges/{ch['id']}",
        f"/arena/challenges/{ch['id']}/board",
        "/arena/me/challenges",
        f"/crews/{crew['id']}/challenges",
        f"/arena/challenges/{ch['id']}/me/days",
        "/arena/templates",
        f"/crews/{crew['id']}/members",
    )
    forbidden = ("kcal", "protein", "carb", "fat_", "calorie", "NUTRITION", "nutrition", '"xp', "level", "macro")
    for p in paths:
        body = (await client.get(p, headers=h)).text
        assert not [w for w in forbidden if w in body], (p, body[:300])
    # INV-10: the arena and social modules never import the fuel module or query the fuel schema
    import re

    root = pathlib.Path(__file__).parents[2] / "src/project_next_api/modules"
    for mod in ("arena", "social"):
        for f in (root / mod).rglob("*.py"):
            src = f.read_text()
            imports = [ln for ln in src.splitlines() if ln.lstrip().startswith(("import ", "from "))]
            assert not [ln for ln in imports if re.search(r"\bfuel\b", ln)], f
            assert not re.search(r"\bfuel\s*\.\s*[a-z_]+", src), f


async def test_xp13_app_role_cannot_update_or_delete_ledger(client):
    uid = await user_id(client, await sign_in(client))
    await _award(uid, "ACTIVE_DAY")
    async with session_scope() as s:
        for stmt in ("update progression.xp_ledger set amount = 99", "delete from progression.xp_ledger"):
            with pytest.raises(Exception, match="permission denied"):
                async with s.begin_nested():
                    await s.execute(text(stmt))
