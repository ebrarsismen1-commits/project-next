"""Arena lifecycle end to end (Phase 4 deliverables 2 and 5) against real Postgres.

The scheduler is driven with explicit `now` values, so a 7-day challenge runs DRAFT → FINAL in one test.
Activities are written as the migration owner (bypassing the 48 h backdate rule) on future challenge days.
"""

import uuid
from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy import create_engine, text

from project_next_api.core.db import session_scope
from project_next_api.modules.arena import service as svc
from tests.conftest import _sync_url, sign_in

TZ = "Europe/Istanbul"


async def _uid(client, h) -> str:
    return (await client.get("/me", headers=h)).json()["id"]


def _activity(user_id: str, day: date, hour: int, minutes: int, family="STRENGTH_MOBILITY", dist_m=None):
    start = datetime.combine(day, time(hour), ZoneInfo(TZ))
    eng = create_engine(_sync_url())
    with eng.begin() as c:
        c.execute(
            text(
                "insert into track.activities (id, user_id, source, activity_type, activity_family,"
                " family_rule_version, started_at, ended_at, timezone, duration_s, distance_m, trust)"
                " values (:i,:u,'MANUAL','strength_training',:f,'fam-1',:s,:e,:tz,:d,:dm,'SELF_REPORTED')"
            ),
            {
                "i": uuid.uuid4(),
                "u": user_id,
                "f": family,
                "s": start,
                "e": start + timedelta(minutes=minutes),
                "tz": TZ,
                "d": minutes * 60,
                "dm": dist_m,
            },
        )
    eng.dispose()


def _no_nutrition(payload) -> None:
    """ADV-23 / XP-12: no nutrition, XP or level field or value in any board or result payload."""
    import json

    body = json.dumps(payload)
    banned = ("kcal", "protein", "carb", "fat_", "calorie", "NUTRITION", "nutrition", '"xp', "level", "macro")
    assert payload.get("entries") or payload.get("members"), "scan needs entries"
    assert not [w for w in banned if w in body], body[:300]


async def _crew_of(client, owner, others):
    crew = (await client.post("/crews", headers=owner, json={"name": "Night Owls"})).json()
    code = (await client.post(f"/crews/{crew['id']}/invitations", headers=owner, json={})).json()["code"]
    for h in others:
        assert (await client.post(f"/invitations/{code}/accept", headers=h)).status_code == 200
    return crew


async def _tick(now: datetime):
    async with session_scope() as s:
        return await svc.tick(s, now)


async def _setup(client, h, cid, metric="ACTIVE_MINUTES", a=3, level="SOMETIMES_ACTIVE"):
    r = await client.put(
        f"/arena/challenges/{cid}/me",
        headers=h,
        json={"metric": metric, "planned_active_days": a, "starter_level": level, "ptz": TZ},
    )
    assert r.status_code == 200, r.text
    r = await client.post(
        f"/arena/challenges/{cid}/me/complete-setup",
        headers=h,
        json={"rules_ack_version": "rules-1.1.0", "sharing_consent_ack": True, "ptz": TZ},
    )
    assert r.status_code == 200, r.text
    return r.json()


async def test_par_challenge_full_lifecycle_with_cap_ranks_and_xp(client):
    a = await sign_in(client, "pgr-a", display_name="Ada Kaya", timezone=TZ)
    b = await sign_in(client, "pgr-b", display_name="Bora Demir", timezone=TZ)
    crew = await _crew_of(client, a, [b])
    start = datetime.now(ZoneInfo(TZ)).date() + timedelta(days=1)

    r = await client.post(
        f"/crews/{crew['id']}/challenges",
        headers=a,
        json={
            "template_id": "pgr.minutes_only",
            "name": "Week of minutes",
            "start_date": start.isoformat(),
            "duration_days": 7,
        },
    )
    assert r.status_code == 201, r.text
    ch = r.json()
    assert ch["state"] == "DRAFT" and ch["scoring_version"] == "sv-1.1.0" and ch["me"]["state"] == "JOINED"
    # DRAFT is invisible to other members
    assert (await client.get(f"/arena/challenges/{ch['id']}", headers=b)).status_code == 404

    assert (await client.post(f"/arena/challenges/{ch['id']}/publish", headers=a)).json()["state"] == "SCHEDULED"
    mine = (await client.get("/arena/me/challenges", headers=b)).json()
    assert [c["my_invitation"] for c in mine] == ["PENDING"]
    inv_id = None
    async with session_scope() as s:
        inv_id = (await s.execute(text("select id from social.invitations where kind='CHALLENGE'"))).scalar()
    assert (await client.post(f"/invitations/{inv_id}/accept", headers=b)).status_code == 200

    # Par preview: no history → starter levels offered; never a client-sent target
    pv = (
        await client.get(
            f"/arena/challenges/{ch['id']}/me/par-preview?metric=ACTIVE_MINUTES&planned_active_days=3", headers=b
        )
    ).json()
    assert pv["par"] is None and pv["starter_levels"][0] == "GETTING_STARTED"
    pv = (
        await client.get(
            f"/arena/challenges/{ch['id']}/me/par-preview?metric=ACTIVE_MINUTES&planned_active_days=3"
            "&starter_level=SOMETIMES_ACTIVE",
            headers=b,
        )
    ).json()
    assert pv["par"] == 120 and pv["cap_day"] == 80  # min(2·120/3, 0.75·120, 180)

    # ADV-23 precondition: Ada has nutrition XP before any Arena payload is scanned
    foods = (await client.get("/fuel/foods?q=simit", headers=a)).json()["items"]
    today = datetime.now(ZoneInfo(TZ)).date().isoformat()
    log = await client.post(
        "/fuel/logs",
        headers=a,
        json={
            "food_id": foods[0]["id"],
            "serving_id": foods[0]["servings"][0]["id"],
            "quantity": 1,
            "meal": "BREAKFAST",
            "local_date": today,
        },
    )
    assert log.status_code == 201, log.text
    async with session_scope() as s:
        assert (
            await s.execute(
                text("select count(*) from progression.xp_ledger where source='NUTRITION_LOG_DAY' and user_id=:u"),
                {"u": await _uid(client, a)},
            )
        ).scalar() == 1
    pa = await _setup(client, a, ch["id"])
    pb = await _setup(client, b, ch["id"])
    assert pa["state"] == pb["state"] == "READY" and pa["par_value"] == 120

    ua, ub = await _uid(client, a), await _uid(client, b)
    for k in range(3):
        _activity(ua, start + timedelta(days=k), 18, 40)  # 3 × 40 = 120 → GOAL_MET
    _activity(ub, start + timedelta(days=1), 18, 200)  # capped at 80
    _activity(ub, start + timedelta(days=2), 7, 40)  # 120 total → co-winner

    t0 = datetime.combine(start, time(1), ZoneInfo(TZ))
    done = await _tick(t0)
    assert "C-T4" in done[ch["id"]] and done[ch["id"]].count("P-T8") == 2
    assert await _tick(t0) == {}  # replay is a no-op (INV-2)

    # Setup is locked after P-T8
    r = await client.put(
        f"/arena/challenges/{ch['id']}/me",
        headers=a,
        json={"metric": "ACTIVE_MINUTES", "planned_active_days": 4, "starter_level": "SOMETIMES_ACTIVE"},
    )
    assert r.status_code == 409 and r.json()["code"] == "target_locked"

    board = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=b)).json()
    assert board["mode"] == "PERSONAL_GOAL_RACE"
    _no_nutrition(board)
    assert [(e["display_name"], e["completion"], e["rank_group"]) for e in board["entries"]] == [
        ("Ada Kaya", 1.0, 1),
        ("Bora Demir", 1.0, 1),
    ]
    for e in board["entries"]:
        assert "LATE_SYNC" not in e["markers"] and "STARTER" in e["markers"]
        assert not {"kcal", "calories", "protein", "xp", "level"} & set(e)

    days = (await client.get(f"/arena/challenges/{ch['id']}/me/days", headers=b)).json()
    day2 = next(d for d in days if d["challenge_day"] == 2)
    assert day2["raw_amount"] == 200 and day2["counted_amount"] == 80

    end = start + timedelta(days=6)
    t_end = datetime.combine(end + timedelta(days=1), time(0, 5), ZoneInfo(TZ))
    assert (await _tick(t_end))[ch["id"]] == ["C-T7"]
    t_grace = t_end + timedelta(hours=49)
    assert "C-T11" in (await _tick(t_grace))[ch["id"]]
    res = (await client.get(f"/arena/challenges/{ch['id']}/results", headers=a)).json()
    assert res["status"] == "PROVISIONAL" and res["outcome"] == "RANKED"
    _no_nutrition(res)
    assert {e["outcome"] for e in res["entries"]} == {"GOAL_MET"}

    t_final = t_grace + timedelta(hours=73)
    assert "C-T13" in (await _tick(t_final))[ch["id"]]
    assert (await client.get(f"/arena/challenges/{ch['id']}", headers=a)).json()["state"] == "FINAL"
    final = (await client.get(f"/arena/challenges/{ch['id']}/results", headers=a)).json()
    assert final["status"] == "FINAL"
    _no_nutrition(final)
    async with session_scope() as s:
        xp = (
            await s.execute(
                text("select source, amount from progression.xp_ledger where challenge_id=:c order by source"),
                {"c": ch["id"]},
            )
        ).all()
    assert sorted((r.source, r.amount) for r in xp) == sorted([("CHALLENGE_FINISHED", 30), ("PAR_MET", 30)] * 2)
    assert await _tick(t_final + timedelta(days=1)) == {}


async def test_cancel_window_and_insufficient_participants(client):
    a = await sign_in(client, "cx-a", timezone=TZ)
    b = await sign_in(client, "cx-b", timezone=TZ)
    crew = await _crew_of(client, a, [b])
    start = datetime.now(ZoneInfo(TZ)).date() + timedelta(days=1)
    ch = (
        await client.post(
            f"/crews/{crew['id']}/challenges",
            headers=a,
            json={
                "template_id": "pgr.minutes_only",
                "name": "Solo week",
                "start_date": start.isoformat(),
                "duration_days": 7,
            },
        )
    ).json()
    await client.post(f"/arena/challenges/{ch['id']}/publish", headers=a)
    await _setup(client, a, ch["id"])
    done = await _tick(datetime.combine(start, time(1), ZoneInfo(TZ)))
    assert done[ch["id"]][0] == "C-T5"  # < 2 READY at start
    got = (await client.get(f"/arena/challenges/{ch['id']}", headers=a)).json()
    assert got["state"] == "CANCELLED" and got["cancel_reason"] == "INSUFFICIENT_PARTICIPANTS"


async def test_creator_only_and_limits(client):
    a = await sign_in(client, "lim-a", timezone=TZ)
    b = await sign_in(client, "lim-b", timezone=TZ)
    crew = await _crew_of(client, a, [b])
    start = (datetime.now(ZoneInfo(TZ)).date() + timedelta(days=1)).isoformat()
    body = {"template_id": "pgr.minutes_only", "name": "Race", "start_date": start, "duration_days": 7}
    ch = (await client.post(f"/crews/{crew['id']}/challenges", headers=a, json=body)).json()
    r = await client.post(f"/arena/challenges/{ch['id']}/publish", headers=b)
    assert r.status_code == 404  # DRAFT invisible to b
    bad = await client.post(f"/crews/{crew['id']}/challenges", headers=a, json={**body, "duration_days": 9})
    assert bad.status_code == 422 and bad.json()["code"] == "duration_not_allowed"
    today = datetime.now(ZoneInfo(TZ)).date().isoformat()
    d2 = (await client.post(f"/crews/{crew['id']}/challenges", headers=b, json={**body, "start_date": today})).json()
    r = await client.post(f"/arena/challenges/{d2['id']}/publish", headers=b)
    assert r.status_code == 422 and r.json()["code"] == "start_date_invalid"  # CD-006


async def test_crew_goal_board_has_no_ranks(client):
    a = await sign_in(client, "cg-a", display_name="Ada", timezone=TZ)
    b = await sign_in(client, "cg-b", display_name="Bora", timezone=TZ)
    crew = await _crew_of(client, a, [b])
    start = datetime.now(ZoneInfo(TZ)).date() + timedelta(days=1)
    ch = (
        await client.post(
            f"/crews/{crew['id']}/challenges",
            headers=a,
            json={
                "template_id": "crew.minutes_together",
                "name": "Together",
                "start_date": start.isoformat(),
                "duration_days": 7,
                "pledge_per_week": 100,
            },
        )
    ).json()
    assert ch["mode"] == "CREW_GOAL" and ch["crew_metric"] == "ACTIVE_MINUTES"
    await client.post(f"/arena/challenges/{ch['id']}/publish", headers=a)
    await client.post(f"/arena/challenges/{ch['id']}/invitation/accept", headers=b)
    for h in (a, b):
        r = await client.put(f"/arena/challenges/{ch['id']}/me", headers=h, json={"metric": "ACTIVE_MINUTES"})
        assert r.status_code == 200, r.text
        r = await client.post(
            f"/arena/challenges/{ch['id']}/me/complete-setup",
            headers=h,
            json={"rules_ack_version": "rules-1.1.0", "sharing_consent_ack": True, "ptz": TZ},
        )
        assert r.status_code == 200, r.text
    _activity(await _uid(client, a), start, 9, 60)
    await _tick(datetime.combine(start, time(1), ZoneInfo(TZ)))
    board = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=b)).json()
    assert board["crew_target_g"] == 200 and abs(board["crew_progress"] - 0.3) < 1e-9
    assert "rank_group" not in str(board)
    other = next(m for m in board["members"] if m["display_name"] == "Ada")
    assert "contribution" not in other  # not opted in
