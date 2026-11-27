"""C's integration-only IDs (PHASE4_ENGINE §4; TEST_MATRIX): ADV-04/06/07/22/24/26/27/29, CON-01/02/04,
AC-CREW-04/06, AC-CON-06. ADV-23 (XP-12) lives in test_fuel_xp.py; ADV-25 in the XP tests."""

import asyncio
import json
import pathlib
import re
from datetime import UTC, datetime, time, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy import text

from project_next_api.core.db import session_scope
from tests.conftest import sign_in
from tests.integration.test_arena_flow import TZ, _activity, _crew_of, _setup, _tick, _uid


async def _par_challenge(client, a, others, *, template="pgr.minutes_only"):
    crew = await _crew_of(client, a, others)
    start = datetime.now(ZoneInfo(TZ)).date() + timedelta(days=1)
    body = {"template_id": template, "name": "Integration", "start_date": start.isoformat(), "duration_days": 7}
    ch = (await client.post(f"/crews/{crew['id']}/challenges", headers=a, json=body)).json()
    await client.post(f"/arena/challenges/{ch['id']}/publish", headers=a)
    for h in others:
        await client.post(f"/arena/challenges/{ch['id']}/invitation/accept", headers=h)
    return crew, ch, start


def _at(day, hour=1):
    return datetime.combine(day, time(hour), ZoneInfo(TZ))


async def test_adv04_comeback_marker_and_no_reason_stored(client):
    a = await sign_in(client, "adv04-a", timezone=TZ)
    b = await sign_in(client, "adv04-b", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b])
    r = await client.put(
        f"/arena/challenges/{ch['id']}/me",
        headers=a,
        json={
            "metric": "ACTIVE_MINUTES",
            "planned_active_days": 3,
            "starter_level": "SOMETIMES_ACTIVE",
            "comeback": True,
        },
    )
    assert r.status_code == 200 and r.json()["par_kind"] == "COMEBACK"
    await client.post(
        f"/arena/challenges/{ch['id']}/me/complete-setup",
        headers=a,
        json={"rules_ack_version": "rules-1.1.0", "sharing_consent_ack": True, "ptz": TZ},
    )
    await _setup(client, b, ch["id"])
    await _tick(_at(start))
    board = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=b)).json()
    other = next(e for e in board["entries"] if not e["is_me"])
    assert "COMEBACK" in other["markers"]
    async with session_scope() as s:
        cols = [
            r[0]
            for r in await s.execute(
                text(
                    "select column_name from information_schema.columns"
                    " where table_schema='arena' and table_name='participants'"
                )
            )
        ]
    assert not [c for c in cols if "reason" in c and c != "state_reason"]  # no comeback reason is ever stored


async def test_adv06_adv07_adv26_confirmed_hold_counts_marked_then_attachment_required(client):
    a = await sign_in(client, "adv06-a", timezone=TZ)
    b = await sign_in(client, "adv06-b", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b], template="pgr.move_your_way")
    for h in (a, b):
        await _setup(client, h, ch["id"])
    ua = await _uid(client, a)
    # P-1: 10 km run in 20 min (pace 2:00/km) → hold
    _activity(ua, start, 7, 20, family="WALK_RUN", dist_m=10000)
    _activity(ua, start + timedelta(days=1), 7, 20, family="WALK_RUN", dist_m=10000)
    await _tick(_at(start))
    await _tick(_at(start + timedelta(days=2)))
    holds = (await client.get("/arena/me/holds", headers=a)).json()
    assert len(holds) == 2 and {h["rule"] for h in holds} == {"P-1"}
    days = (await client.get(f"/arena/challenges/{ch['id']}/me/days", headers=a)).json()
    assert days[0]["counted_amount"] == 0 and days[0]["held_amount"] == 20

    for h in holds:  # ADV-06: confirming makes the record count, marked SELF_CONFIRMED
        assert (await client.post(f"/arena/me/holds/{h['id']}/confirm", headers=a)).status_code == 200
    days = (await client.get(f"/arena/challenges/{ch['id']}/me/days", headers=a)).json()
    assert days[0]["counted_amount"] == 20
    board = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=b)).json()
    other = next(e for e in board["entries"] if not e["is_me"])
    assert "SELF_CONFIRMED" in other["markers"]

    # ADV-07: 2 confirmed holds in 30 days → manual entries need an attachment
    now = datetime.now(UTC)
    body = {
        "activity_type": "walking",
        "started_at": (now - timedelta(hours=2)).isoformat(),
        "ended_at": (now - timedelta(hours=1)).isoformat(),
        "timezone": TZ,
    }
    r = await client.post("/track/activities", headers=a, json=body)
    assert r.status_code == 422 and r.json()["code"] == "attachment_required"
    ok = await client.post("/track/activities", headers=a, json={**body, "attachment_ref": "img-1"})
    assert ok.status_code == 201

    # ADV-26: the audit row holds IDs, rule and decision only, never values
    async with session_scope() as s:
        row = (
            (await s.execute(text("select * from arena.engine_audit where event='HOLD_CONFIRMED' limit 1")))
            .mappings()
            .one()
        )
    assert row["rule_id"] == "P-1" and row["decision"] == "CONFIRMED_BY_OWNER"
    assert not re.search(r"\d+\s*(min|km)\b", json.dumps({k: str(v) for k, v in row.items()}))
    assert row["actor_ref"] and ua not in row["actor_ref"]


async def test_adv22_ac_crew_04_06_projection(client):
    """No amounts for others unless they opted in; no ranks on a Crew Goal; no others' activity lists."""
    a = await sign_in(client, "adv22-a", display_name="Ada", timezone=TZ)
    b = await sign_in(client, "adv22-b", display_name="Bora", timezone=TZ)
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
                "pledge_per_week": 120,
            },
        )
    ).json()
    await client.post(f"/arena/challenges/{ch['id']}/publish", headers=a)
    await client.post(f"/arena/challenges/{ch['id']}/invitation/accept", headers=b)
    for h in (a, b):
        await client.put(f"/arena/challenges/{ch['id']}/me", headers=h, json={"metric": "ACTIVE_MINUTES"})
        await client.post(
            f"/arena/challenges/{ch['id']}/me/complete-setup",
            headers=h,
            json={"rules_ack_version": "rules-1.1.0", "sharing_consent_ack": True, "ptz": TZ},
        )
    _activity(await _uid(client, a), start, 9, 60)
    _activity(await _uid(client, b), start, 9, 30)
    await _tick(_at(start))

    def bora(board):
        return next(m for m in board["members"] if m["display_name"] == "Bora")

    board = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=a)).json()
    assert "contribution" not in bora(board)
    assert not {"rank", "rank_group", "mvp"} & set(re.findall(r'"(\w+)":', json.dumps(board)))
    await client.put(f"/arena/challenges/{ch['id']}/me/sharing", headers=b, json={"share_crew_contribution": True})
    board = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=a)).json()
    assert bora(board)["contribution"] > 0 and "share" not in bora(board) and "capped" not in bora(board)
    me = next(m for m in board["members"] if m["is_me"])
    assert me["share"] > 0 and isinstance(me["capped"], bool)  # own line: amount + share, cap note flag
    mine = (await client.get(f"/arena/challenges/{ch['id']}/me/days", headers=a)).json()
    ua = await _uid(client, a)
    async with session_scope() as s:
        own = {str(r[0]) for r in await s.execute(text("select id from track.activities where user_id=:u"), {"u": ua})}
    assert {i["activity_id"] for d in mine for i in d["items"]} <= own  # only the caller's own records


async def test_adv24_idempotent_manual_entry(client):
    a = await sign_in(client, "adv24-a", timezone=TZ)
    now = datetime.now(UTC)
    body = {
        "activity_type": "running",
        "started_at": (now - timedelta(hours=3)).isoformat(),
        "ended_at": (now - timedelta(hours=2)).isoformat(),
        "timezone": TZ,
    }
    ids = set()
    for _ in range(3):
        r = await client.post("/track/activities", headers={**a, "Idempotency-Key": "k-1"}, json=body)
        ids.add(r.json()["id"])
    assert len(ids) == 1
    async with session_scope() as s:
        n = (
            await s.execute(
                text("select count(*) from progression.xp_ledger where user_id=:u and source='ACTIVE_DAY'"),
                {"u": await _uid(client, a)},
            )
        ).scalar()
    assert n == 1
    r = await client.post(
        "/track/activities", headers={**a, "Idempotency-Key": "k-1"}, json={**body, "activity_type": "walking"}
    )
    assert r.status_code == 422 and r.json()["code"] == "idempotency_key_reused"


async def test_adv27_backdating_over_48h_rejected(client):
    a = await sign_in(client, "adv27-a", timezone=TZ)
    then = datetime.now(UTC) - timedelta(days=3)
    r = await client.post(
        "/track/activities",
        headers=a,
        json={
            "activity_type": "running",
            "started_at": then.isoformat(),
            "ended_at": (then + timedelta(minutes=30)).isoformat(),
            "timezone": TZ,
        },
    )
    assert r.status_code == 422 and r.json()["code"] == "backdate_limit_exceeded"


async def _results(cid):
    async with session_scope() as s:
        rows = await s.execute(
            text(
                "select participant_id, completion from arena.results where challenge_id=:c"
                " and result_kind='PROVISIONAL' and revision ="
                " (select max(revision) from arena.results where challenge_id=:c)"
            ),
            {"c": cid},
        )
        return sorted((str(r.participant_id), float(r.completion)) for r in rows)


async def test_adv29_con02_snapshot_ignores_later_records(client):
    a = await sign_in(client, "adv29-a", timezone=TZ)
    b = await sign_in(client, "adv29-b", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b])
    for h in (a, b):
        await _setup(client, h, ch["id"])
    ua, ub = await _uid(client, a), await _uid(client, b)
    _activity(ua, start, 9, 40)
    _activity(ub, start, 9, 60)
    await _tick(_at(start))
    t_end = datetime.combine(start + timedelta(days=7), time(0, 5), ZoneInfo(TZ))
    assert (await _tick(t_end))[ch["id"]] == ["C-T7"]
    _activity(ua, start + timedelta(days=1), 9, 50)  # late sync during GRACE: counts (before the snapshot)
    await _tick(t_end + timedelta(hours=49))  # C-T11 snapshot
    before = await _results(ch["id"])
    _activity(ua, start + timedelta(days=2), 9, 90)  # after the snapshot: ignored for the challenge
    await _tick(t_end + timedelta(hours=50))
    assert await _results(ch["id"]) == before
    assert (await client.get(f"/arena/challenges/{ch['id']}", headers=a)).json()["provisional_revision"] == 0
    mine = (await client.get(f"/arena/challenges/{ch['id']}/me/days", headers=a)).json()
    assert sum(d["counted_amount"] for d in mine) == 90  # 40 + GRACE sync 50 (cap 80/day); never the later 90


async def test_con03_concurrent_ticks_one_transition_set(client):
    a = await sign_in(client, "con01-a", timezone=TZ)
    b = await sign_in(client, "con01-b", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b])
    for h in (a, b):
        await _setup(client, h, ch["id"])
    _activity(await _uid(client, a), start, 9, 30)
    now = _at(start, 12)
    results = await asyncio.gather(_tick(now), _tick(now), _tick(now), return_exceptions=True)
    assert not [r for r in results if isinstance(r, Exception)]
    applied = [x for r in results for x in r.get(ch["id"], [])]
    assert applied.count("C-T4") == 1 and applied.count("P-T8") == 2
    async with session_scope() as s:
        n = (
            await s.execute(
                text(
                    "select count(*) from arena.daily_credits d join arena.participants p on p.id=d.participant_id"
                    " where p.challenge_id=:c and d.challenge_day=1"
                ),
                {"c": ch["id"]},
            )
        ).scalar()
    assert n == 2  # one credit row per participant-day: no duplicates, no lost update


async def test_con04_leave_and_pause_together_stay_consistent(client):
    a = await sign_in(client, "con04-a", timezone=TZ)
    b = await sign_in(client, "con04-b", timezone=TZ)
    c = await sign_in(client, "con04-c", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b, c])
    for h in (a, b, c):
        await _setup(client, h, ch["id"])
    # Move the window to today so the participant is in-window now (DEV-style, as in the demo seed)
    today = datetime.now(ZoneInfo(TZ)).date()
    await _tick(datetime.now(UTC) + timedelta(days=1, hours=1))
    async with session_scope() as s:
        state = (await s.execute(text("select state from arena.challenges where id=:i"), {"i": ch["id"]})).scalar()
    assert state == "ACTIVE"
    later = (today + timedelta(days=3)).isoformat()
    leave, pause = await asyncio.gather(
        client.post(f"/arena/challenges/{ch['id']}/me/leave", headers=b, json={}),
        client.post(f"/arena/challenges/{ch['id']}/me/pauses", headers=b, json={"dates": [later]}),
    )
    assert leave.status_code == 204
    assert pause.status_code in (200, 409, 422)  # deterministic winner: never a 500, never a half state
    me = (await client.get(f"/arena/challenges/{ch['id']}", headers=b)).json()["me"]
    assert me["state"] == "LEFT"
    async with session_scope() as s:
        live = (
            await s.execute(
                text(
                    "select count(*) from arena.participant_pauses where participant_id=:p and cancelled_at is null"
                    " and local_date > :t"
                ),
                {"p": me["id"], "t": today},
            )
        ).scalar()
    assert live == 0  # if the pause won the race, leaving cancelled it


def test_ac_con06_no_loss_wording_in_arena_copy():
    """§13: no "streak lost" / "failed" / "behind" / "last place" wording in the Arena copy (EN/TR)."""
    root = pathlib.Path(__file__).parents[4] / "docs/design/phase3/l10n"
    banned = {
        "en": ["streak lost", "failed", "behind", "loser", "last place", "you lost"],
        "tr": ["seri bitti", "başarısız", "geride", "kaybett", "sonuncu"],
    }
    prefixes = ("arena", "board", "result", "crewGoal", "rules", "marker", "member", "join", "pause")
    for lang, words in banned.items():
        arb = json.loads((root / f"app_{lang}.arb").read_text())
        for k, v in arb.items():
            if k.startswith(prefixes) and isinstance(v, str):
                assert not [w for w in words if w in v.lower()], (lang, k, v)


async def test_con01_two_syncs_same_day_concurrently(client):
    """Two device syncs for the same participant-day arrive at once → one credit row, capped sum of both."""
    a = await sign_in(client, "con01-a", timezone=TZ)
    b = await sign_in(client, "con01-b", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b])
    for h in (a, b):
        await _setup(client, h, ch["id"])  # par 120, a = 3 → cap 80 per day
    await _tick(_at(start))

    def batch(sid, hour, minutes):
        st = datetime.combine(start, time(hour), ZoneInfo(TZ))
        return {
            "items": [
                {
                    "source": "DEVICE:healthkit",
                    "source_id": sid,
                    "activity_type": "strength_training",
                    "started_at": st.isoformat(),
                    "ended_at": (st + timedelta(minutes=minutes)).isoformat(),
                    "timezone": TZ,
                    "has_workout_summary": True,
                }
            ]
        }

    r1, r2 = await asyncio.gather(
        client.post("/track/device-activities/batch", headers=a, json=batch("sync-1", 7, 50)),
        client.post("/track/device-activities/batch", headers=a, json=batch("sync-2", 18, 45)),
    )
    assert r1.status_code == r2.status_code == 200
    results = await asyncio.gather(
        client.get(f"/arena/challenges/{ch['id']}/me/days", headers=a),
        client.get(f"/arena/challenges/{ch['id']}/me/days", headers=a),
        return_exceptions=True,
    )
    assert all(not isinstance(x, Exception) and x.status_code == 200 for x in results)
    await _tick(_at(start, 23))
    async with session_scope() as s:
        rows = (
            await s.execute(
                text(
                    "select d.counted_amount, d.raw_amount from arena.daily_credits d join arena.participants p"
                    " on p.id = d.participant_id where p.challenge_id=:c and p.user_id=:u and d.challenge_day=1"
                ),
                {"c": ch["id"], "u": await _uid(client, a)},
            )
        ).all()
    assert len(rows) == 1 and float(rows[0].raw_amount) == 95 and float(rows[0].counted_amount) == 80


async def test_minor_row_projection_for_other_members(client):
    """R-MIN-2 / API_CONTRACT §4 / Brand §8: others see a minor's %, rank and markers, no unit or par line."""
    a = await sign_in(client, "minor-a", timezone=TZ)
    year = datetime.now(UTC).year - 17
    m = await sign_in(client, "minor-m", birth=f"{year}-01", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [m])
    for h in (a, m):
        await _setup(client, h, ch["id"])
    await _tick(_at(start))
    other = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=a)).json()
    row = next(e for e in other["entries"] if not e["is_me"])
    # D-069: the exact key set; no par, unit, metric, pause count or late-join day for others
    assert set(row) == {
        "participant_id",
        "display_name",
        "initials",
        "is_me",
        "completion",
        "markers",
        "rank_group",
        "state",
    }
    own = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=m)).json()
    me = next(e for e in own["entries"] if e["is_me"])
    assert me["par_week"] is not None and me["unit"] == "min"
    assert "paused_days_count" in me  # the minor's own row keeps it


async def test_minor_row_projection_on_results(client):
    """D-069 on /results: another participant sees a minor's row as the board allowlist + outcome; a Crew
    member outside the challenge sees only the final-outcome set; the minor's own row stays complete."""
    a = await sign_in(client, "minres-a", timezone=TZ)
    year = datetime.now(UTC).year - 17
    m = await sign_in(client, "minres-m", birth=f"{year}-01", timezone=TZ)
    x = await sign_in(client, "minres-x", timezone=TZ)
    crew = await _crew_of(client, a, [m, x])
    start = datetime.now(ZoneInfo(TZ)).date() + timedelta(days=1)
    body = {"template_id": "pgr.minutes_only", "name": "Results", "start_date": start.isoformat(), "duration_days": 7}
    ch = (await client.post(f"/crews/{crew['id']}/challenges", headers=a, json=body)).json()
    await client.post(f"/arena/challenges/{ch['id']}/publish", headers=a)
    await client.post(f"/arena/challenges/{ch['id']}/invitation/accept", headers=m)  # x stays out
    for h in (a, m):
        await _setup(client, h, ch["id"])
    await _tick(_at(start))
    _activity(await _uid(client, m), start, 9, 30)

    t_end = datetime.combine(start + timedelta(days=7), time(0, 5), ZoneInfo(TZ))
    await _tick(t_end)
    t_grace = t_end + timedelta(hours=49)
    await _tick(t_grace)
    in_challenge = {
        "participant_id", "display_name", "initials", "is_me", "completion", "markers", "rank_group", "state", "outcome",
    }  # fmt: skip
    outside = {"participant_id", "display_name", "initials", "completion", "rank_group", "outcome"}

    async def minor_row(h):
        res = (await client.get(f"/arena/challenges/{ch['id']}/results", headers=h)).json()
        return res["status"], next(e for e in res["entries"] if e["participant_id"] == mid)

    own = (await client.get(f"/arena/challenges/{ch['id']}/results", headers=m)).json()
    me = next(e for e in own["entries"] if e["is_me"])
    mid = me["participant_id"]
    assert {"par_week", "unit", "metric", "paused_days_count", "outcome"} <= set(me)  # own row complete

    for status in ("PROVISIONAL", "FINAL"):
        if status == "FINAL":
            await _tick(t_grace + timedelta(hours=73))
        st, row = await minor_row(a)
        assert st == status and set(row) == in_challenge, (status, sorted(row))
        if status == "PROVISIONAL":  # OD-12: Crew members outside the challenge see the final outcome only
            r = await client.get(f"/arena/challenges/{ch['id']}/results", headers=x)
            assert r.status_code == 404
            continue
        st, row = await minor_row(x)
        assert st == status and set(row) == outside, (status, sorted(row))
