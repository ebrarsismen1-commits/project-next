"""D-073 build/test items from Challenge's Phase 5 audit (docs/challenge/PHASE5_AUDIT.md §4, §6).

G-3  minors get no challenge push notifications in the beta: nothing can be queued for them
G-7  ANTI_CHEAT Part 6 rate limits: manual creates <= 10/day, edits <= 20/day [C3], same for minors, neutral code
G-13 trust and holds never depend on origin_app or a recording method (HealthKit and manual; Health Connect deferred)
G-14 an activity edit during ACTIVE recomputes daily_credits (R-ACT-4, ANTI_CHEAT Part 5)
"""

import dataclasses
import pathlib
import re
from datetime import UTC, datetime, time, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy import text

from project_next_api.core.db import session_scope
from project_next_api.modules.arena import service as arena_svc
from project_next_api.modules.arena.engine import trust
from project_next_api.modules.arena.engine.constants import ARENA_SEED, EngineConstants
from project_next_api.modules.track import router as track_router
from tests.conftest import sign_in
from tests.integration.test_arena_flow import TZ, _setup, _tick
from tests.integration.test_arena_integration import _at, _par_challenge

REPO = pathlib.Path(__file__).resolve().parents[4]


def _manual(start: datetime, minutes: int = 30, kind: str = "strength_training") -> dict:
    return {
        "activity_type": kind,
        "started_at": start.isoformat(),
        "ended_at": (start + timedelta(minutes=minutes)).isoformat(),
        "timezone": TZ,
    }


# ------------------------------------------------------------------ G-3


async def test_g3_nothing_can_queue_a_push_notification_for_anyone(client):
    """D-073: in the beta minors receive no challenge push notifications, only in-app state. There is no push
    pipeline at all: no notification/outbox table or device-token column, no push plugin or APNs entitlement.
    If one is ever added, this test fails and it must skip minors (and add PTZ quiet hours + 1/day) first."""
    pattern = re.compile(r"notif|push|outbox|apns|fcm|device_token", re.I)
    async with session_scope() as s:
        rows = (
            await s.execute(
                text(
                    "select table_schema, table_name, column_name from information_schema.columns"
                    " where table_schema not in ('pg_catalog', 'information_schema', 'public')"
                )
            )
        ).all()
    hits = sorted({f"{r[0]}.{r[1]}.{r[2]}" for r in rows if pattern.search(r[1]) or pattern.search(r[2])})
    assert hits == [], hits

    pubspec = (REPO / "app/pubspec.yaml").read_text()
    assert not re.search(r"firebase_messaging|flutter_local_notifications|onesignal|push", pubspec, re.I)
    ios = REPO / "app/ios/Runner"
    assert "aps-environment" not in (ios / "Runner.entitlements").read_text()
    assert "remote-notification" not in (ios / "Info.plist").read_text()


def test_g3_a_minors_dispute_never_notifies_anyone():
    c = EngineConstants.from_registry({"arena": ARENA_SEED["arena"]})
    now = datetime.now(UTC)
    req = trust.DisputeRequest("f", "ACTIVE", "o", True, "ACTIVE", now, None, 0, 0)
    assert trust.open_dispute(req, c).notify_creator is False
    assert trust.open_dispute(dataclasses.replace(req, flags_received_by_owner=3), c).route == "MODERATION"


# ------------------------------------------------------------------ G-7


async def test_g7_manual_creates_limited_to_10_a_day_for_adults_and_minors(client):
    year = datetime.now(UTC).year - 17
    for h in (
        await sign_in(client, "g7-c-adult", timezone=TZ),
        await sign_in(client, "g7-c-minor", birth=f"{year}-01", timezone=TZ),
    ):
        base = datetime.now(UTC) - timedelta(hours=40)
        codes = []
        for i in range(10):
            r = await client.post(
                "/track/activities", headers={**h, "Idempotency-Key": f"k{i}"}, json=_manual(base + timedelta(hours=i))
            )
            codes.append(r.status_code)
        assert codes == [201] * 10
        eleventh = await client.post("/track/activities", headers=h, json=_manual(base + timedelta(hours=11)))
        assert eleventh.status_code == 429 and eleventh.json()["code"] == "daily_limit_reached", eleventh.text
        # A replay of an accepted entry is not a new create (ADV-24) and still answers
        replay = await client.post("/track/activities", headers={**h, "Idempotency-Key": "k0"}, json=_manual(base))
        assert replay.status_code == 201


async def test_g7_manual_edits_limited_to_20_a_day_and_versions_kept(client):
    year = datetime.now(UTC).year - 17
    for h in (
        await sign_in(client, "g7-e-adult", timezone=TZ),
        await sign_in(client, "g7-e-minor", birth=f"{year}-01", timezone=TZ),
    ):
        start = datetime.now(UTC) - timedelta(hours=3)
        aid = (await client.post("/track/activities", headers=h, json=_manual(start))).json()["id"]
        same = await client.patch(f"/track/activities/{aid}", headers=h, json=_manual(start))
        assert same.status_code == 200 and same.json()["version"] == 1  # a no-op edit is not an edit
        codes = [
            (await client.patch(f"/track/activities/{aid}", headers=h, json=_manual(start, 31 + i))).status_code
            for i in range(20)
        ]
        assert codes == [200] * 20
        last = await client.get("/track/activities", headers=h)
        assert next(a for a in last.json() if a["id"] == aid)["version"] == 21
        over = await client.patch(f"/track/activities/{aid}", headers=h, json=_manual(start, 90))
        assert over.status_code == 429 and over.json()["code"] == "daily_limit_reached", over.text
        async with session_scope() as s:
            kept = (
                await s.execute(text("select count(*) from track.activity_versions where activity_id=:a"), {"a": aid})
            ).scalar()
        assert kept == 20  # the previous version is kept in audit (ANTI_CHEAT Part 5)
        export = (await client.post("/me/exports", headers=h)).json()
        assert len(export["activity_versions"]) == 20  # own edit history is in the data export


async def test_g7_only_own_manual_entries_can_be_edited(client):
    a = await sign_in(client, "g7-own-a", timezone=TZ)
    b = await sign_in(client, "g7-own-b", timezone=TZ)
    start = datetime.now(UTC) - timedelta(hours=2)
    aid = (await client.post("/track/activities", headers=a, json=_manual(start))).json()["id"]
    assert (await client.patch(f"/track/activities/{aid}", headers=b, json=_manual(start, 45))).status_code == 404
    dev = {"source": "DEVICE:healthkit", "source_id": "g7-dev-1", **_manual(start - timedelta(hours=5))}
    await client.post("/track/device-activities/batch", headers=a, json={"items": [dev]})
    acts = (await client.get("/track/activities", headers=a)).json()
    did = next(x["id"] for x in acts if x["source_id"] == "g7-dev-1")
    r = await client.patch(f"/track/activities/{did}", headers=a, json=_manual(start - timedelta(hours=5), 45))
    assert r.status_code == 409 and r.json()["code"] == "invalid_state"  # device edits come from the platform
    old = await client.patch(f"/track/activities/{aid}", headers=a, json=_manual(start - timedelta(hours=60)))
    assert old.status_code == 422 and old.json()["code"] == "backdate_limit_exceeded"  # Part 5: 48 h window


# ------------------------------------------------------------------ G-13


async def test_g13_trust_and_holds_ignore_origin_app_and_recording_method(client):
    """The same implausible run (5 km in 10 min, P-1) from HealthKit with different origin apps and recording
    methods, and typed in manually: identical engine facts (bar id/source) and identical holds."""
    start = datetime.now(UTC) - timedelta(hours=6)
    run = {**_manual(start, 10, "running"), "distance_m": 5000}
    variants = [
        {"origin_app": None},
        {"origin_app": "com.apple.Health", "recording_method": "automatic"},
        {"origin_app": "com.example.thirdparty", "recording_method": "manual_entry"},
        {"recording_method": "active"},
    ]
    users = []
    for i, v in enumerate(variants):
        h = await sign_in(client, f"g13-{i}", timezone=TZ)
        item = {"source": "DEVICE:healthkit", "source_id": f"g13-{i}", **run, **v}
        r = await client.post("/track/device-activities/batch", headers=h, json={"items": [item]})
        assert r.status_code == 200 and r.json()["inserted"] == 1, r.text
        users.append(h)
    m = await sign_in(client, "g13-manual", timezone=TZ)
    assert (await client.post("/track/activities", headers=m, json=run)).status_code == 201
    users.append(m)

    async with session_scope() as s:
        c = await arena_svc.consts(s, "sv-1.1.0")
        facts, trusts, holds = [], set(), []
        for h in users:
            uid = (await client.get("/me", headers=h)).json()["id"]
            row = (await s.execute(text("select * from track.activities where user_id=:u"), {"u": uid})).one()
            f = arena_svc._facts(row)
            facts.append(dataclasses.replace(f, id="x", source="x", first_seen_at=None))
            if row.source != "MANUAL":
                trusts.add(row.trust)
            holds.append(tuple(trust.hold_rules(f, c)))
    assert len(set(facts)) == 1
    assert trusts == {"DEVICE_SOURCED"}
    assert set(holds) == {("P-1",)}  # device and manual get the same plausibility rules (ADV-09)
    assert {f.name for f in dataclasses.fields(trust.ActivityFacts)}.isdisjoint({"origin_app", "recording_method"})


# ------------------------------------------------------------------ G-14


async def test_g14_editing_an_activity_during_active_recomputes_daily_credits(client, monkeypatch):
    a = await sign_in(client, "g14-a", timezone=TZ)
    b = await sign_in(client, "g14-b", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b])
    for h in (a, b):
        await _setup(client, h, ch["id"])
    await _tick(_at(start))
    assert (await client.get(f"/arena/challenges/{ch['id']}", headers=b)).json()["state"] == "ACTIVE"

    t0 = datetime.combine(start, time(10), ZoneInfo(TZ))
    monkeypatch.setattr(track_router, "_now", lambda: t0 + timedelta(hours=1))
    aid = (await client.post("/track/activities", headers=b, json=_manual(t0, 30))).json()["id"]
    await _tick(t0 + timedelta(hours=2))

    board = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=b)).json()
    pb = next(e for e in board["entries"] if e["is_me"])["participant_id"]

    async def raw():
        async with session_scope() as s:
            return (
                await s.execute(
                    text("select raw_amount from arena.daily_credits where participant_id=:p and local_date=:d"),
                    {"p": pb, "d": start},
                )
            ).scalar()

    assert float(await raw()) == 30
    r = await client.patch(f"/track/activities/{aid}", headers=b, json=_manual(t0, 50))
    assert r.status_code == 200, r.text
    await _tick(t0 + timedelta(hours=3))
    assert float(await raw()) == 50


async def test_g14_an_edit_re_evaluates_the_activitys_hold(client, monkeypatch):
    """ANTI_CHEAT Part 4/5: a held activity that is edited is re-evaluated. The open hold ends as EDITED; a
    plausible edit counts, and an implausible edit is held again."""
    a = await sign_in(client, "g14h-a", timezone=TZ)
    b = await sign_in(client, "g14h-b", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b])
    for h in (a, b):
        await _setup(client, h, ch["id"])
    await _tick(_at(start))
    t0 = datetime.combine(start, time(10), ZoneInfo(TZ))
    monkeypatch.setattr(track_router, "_now", lambda: t0 + timedelta(hours=1))
    fast = {**_manual(t0, 10, "running"), "distance_m": 5000}  # P-1
    aid = (await client.post("/track/activities", headers=b, json=fast)).json()["id"]
    await _tick(t0 + timedelta(hours=2))

    async def holds():
        async with session_scope() as s:
            rows = await s.execute(
                text("select rule, state from arena.activity_holds where record_id=:r order by id"), {"r": aid}
            )
            return [tuple(r) for r in rows]

    assert await holds() == [("P-1", "OPEN")]
    plausible = {**_manual(t0, 40, "running"), "distance_m": 5000}
    assert (await client.patch(f"/track/activities/{aid}", headers=b, json=plausible)).status_code == 200
    await _tick(t0 + timedelta(hours=3))
    assert await holds() == [("P-1", "EDITED")]
    assert (await client.patch(f"/track/activities/{aid}", headers=b, json=fast)).status_code == 200
    await _tick(t0 + timedelta(hours=4))
    assert await holds() == [("P-1", "EDITED"), ("P-1", "OPEN")]


async def test_g7_limits_reset_at_local_midnight(client, monkeypatch):
    """D-073: counts are per local calendar day in the profile timezone, not a rolling 24 h."""
    h = await sign_in(client, "g7-midnight", timezone=TZ)
    now = datetime.now(UTC)
    for i in range(10):
        r = await client.post("/track/activities", headers=h, json=_manual(now - timedelta(hours=1, minutes=i)))
        assert r.status_code == 201
    assert (
        await client.post("/track/activities", headers=h, json=_manual(now - timedelta(hours=2)))
    ).status_code == 429
    local_tomorrow = datetime.combine(now.astimezone(ZoneInfo(TZ)).date() + timedelta(days=1), time(0, 5), ZoneInfo(TZ))
    monkeypatch.setattr(track_router, "_now", lambda: local_tomorrow)
    r = await client.post("/track/activities", headers=h, json=_manual(now - timedelta(hours=2)))
    assert r.status_code == 201, r.text


async def test_g7_limit_day_uses_the_challenge_ptz(client):
    """Inside a challenge the participant's PTZ sets the day (D-073), otherwise the profile timezone."""
    a = await sign_in(client, "g7-ptz-a", timezone=TZ)
    b = await sign_in(client, "g7-ptz-b", timezone=TZ)
    uid = (await client.get("/me", headers=b)).json()["id"]
    async with session_scope() as s:
        assert await track_router._limit_timezone(s, uid, TZ) == TZ
    _, ch, _ = await _par_challenge(client, a, [b])
    await _setup(client, b, ch["id"])
    async with session_scope() as s:
        await s.execute(
            text("update arena.participants set state='ACTIVE', timezone='Pacific/Auckland' where user_id=:u"),
            {"u": uid},
        )
    async with session_scope() as s:
        assert await track_router._limit_timezone(s, uid, TZ) == "Pacific/Auckland"


async def test_deleting_an_activity_closes_its_open_holds(client, monkeypatch):
    """ANTI_CHEAT Part 4: delete is one of the owner's ways to resolve a hold. The open hold ends as DELETED;
    a confirmed hold stays confirmed (it counts toward the attachment rule)."""
    a = await sign_in(client, "g7del-a", timezone=TZ)
    b = await sign_in(client, "g7del-b", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b])
    for h in (a, b):
        await _setup(client, h, ch["id"])
    await _tick(_at(start))
    t0 = datetime.combine(start, time(10), ZoneInfo(TZ))
    monkeypatch.setattr(track_router, "_now", lambda: t0 + timedelta(hours=1))
    fast = {**_manual(t0, 10, "running"), "distance_m": 5000}  # P-1
    aid = (await client.post("/track/activities", headers=b, json=fast)).json()["id"]
    await _tick(t0 + timedelta(hours=2))

    async def holds():
        async with session_scope() as s:
            rows = await s.execute(
                text("select rule, state, resolved_at is not null from arena.activity_holds where record_id=:r"),
                {"r": aid},
            )
            return [tuple(r) for r in rows]

    assert await holds() == [("P-1", "OPEN", False)]
    assert (await client.delete(f"/track/activities/{aid}", headers=b)).status_code == 204
    assert await holds() == [("P-1", "DELETED", True)]
    await _tick(t0 + timedelta(hours=3))
    assert await holds() == [("P-1", "DELETED", True)]  # a deleted record is never held again


async def test_track_config_exposes_the_backdate_window(client):
    """The app needs the D-059 backdate window to show a kept log as "too old to add" (never a literal)."""
    h = await sign_in(client, "cfg-1", timezone=TZ)
    r = await client.get("/track/config", headers=h)
    assert r.status_code == 200 and r.json() == {"backdate_hours": 48}
    assert (await client.get("/track/config")).status_code == 401


async def test_a_retry_after_grace_end_leaves_the_challenge_credits_unchanged(client, monkeypatch):
    """Challenge §8 / R-GRACE-2: a kept manual log counts for a challenge only if it syncs before grace end,
    and never gets a late-sync marker. Grace ends window end + grace_hours, which equals the backdate window,
    so a retry of an in-window entry after grace end is turned away as too old. Even an in-window device
    record arriving then leaves the frozen credits as they were."""
    a = await sign_in(client, "grace-a", timezone=TZ)
    b = await sign_in(client, "grace-b", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b])
    for h in (a, b):
        await _setup(client, h, ch["id"])
    await _tick(_at(start))
    last_day = start + timedelta(days=6)
    t_end = datetime.combine(start + timedelta(days=7), time(0, 5), ZoneInfo(TZ))
    await _tick(t_end)
    after_grace = t_end + timedelta(hours=49)
    await _tick(after_grace)
    assert (await client.get(f"/arena/challenges/{ch['id']}", headers=b)).json()["state"] == "PROVISIONAL"
    board = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=b)).json()
    pb = next(e for e in board["entries"] if e["is_me"])["participant_id"]

    async def credits():
        async with session_scope() as s:
            rows = await s.execute(
                text("select local_date, raw_amount from arena.daily_credits where participant_id=:p order by 1"),
                {"p": pb},
            )
            return [tuple(r) for r in rows]

    before = await credits()
    assert len(before) == 7  # one frozen row per window day
    monkeypatch.setattr(track_router, "_now", lambda: after_grace + timedelta(minutes=5))
    kept = _manual(datetime.combine(last_day, time(22), ZoneInfo(TZ)), 45)
    retry = await client.post("/track/activities", headers={**b, "Idempotency-Key": "kept-1"}, json=kept)
    assert retry.status_code == 422 and retry.json()["code"] == "backdate_limit_exceeded"  # app: "too old"
    dev = {"source": "DEVICE:healthkit", "source_id": "grace-dev", **kept}
    assert (await client.post("/track/device-activities/batch", headers=b, json={"items": [dev]})).status_code == 200
    await _tick(after_grace + timedelta(hours=1))
    assert await credits() == before

    manual_late = trust.ActivityFacts("m", "STRENGTH_MOBILITY", "MANUAL", t_end - timedelta(days=5), t_end, 0.0, t_end)
    async with session_scope() as s:
        assert trust.late_sync(manual_late, await arena_svc.consts(s, "sv-1.1.0")) is False
