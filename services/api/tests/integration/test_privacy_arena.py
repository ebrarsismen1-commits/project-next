"""Phase 5 privacy re-check (D-070): export and deletion cover Arena, Crews and moderation data.

- Export (GDPR access/portability): the user's own Crews, memberships, challenge participations and results,
  reactions, blocks and reports they filed. Never other people's progress.
- Purge (E-CREW-5, OD-10, STATE_MACHINE P-T17): the account leaves its Crews and open challenges; a Crew
  owner hands over instead of taking the Crew down; finished results stay as an anonymous "Former member"
  row so other people's results don't change; personal social rows go; filed reports stay for moderation
  without the reporter link.
"""

from datetime import UTC, datetime, time, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy import text

from project_next_api.core.db import session_scope
from project_next_api.modules.identity.service import purge_due
from tests.conftest import sign_in
from tests.integration.test_arena_flow import TZ, _activity, _crew_of, _setup, _tick, _uid


def _at(day, hour=1):
    return datetime.combine(day, time(hour), ZoneInfo(TZ))


async def _finished_and_open_challenge(client, a, b):
    """Crew owned by a with member b; one FINAL Par Challenge and one SCHEDULED one, both with a and b."""
    crew = await _crew_of(client, a, [b])
    start = datetime.now(ZoneInfo(TZ)).date() + timedelta(days=1)

    async def make(name, starts):
        body = {"template_id": "pgr.minutes_only", "name": name, "start_date": starts.isoformat(), "duration_days": 7}
        ch = (await client.post(f"/crews/{crew['id']}/challenges", headers=a, json=body)).json()
        await client.post(f"/arena/challenges/{ch['id']}/publish", headers=a)
        await client.post(f"/arena/challenges/{ch['id']}/invitation/accept", headers=b)
        for h in (a, b):
            await _setup(client, h, ch["id"])
        return ch

    done = await make("Done", start)
    later = await make("Later", start + timedelta(days=20))  # still SCHEDULED after the last tick (start + 12 d)
    await _tick(_at(start))
    for h in (a, b):
        _activity(await _uid(client, h), start, 9, 40)
    t_end = datetime.combine(start + timedelta(days=7), time(0, 5), ZoneInfo(TZ))
    await _tick(t_end)
    await _tick(t_end + timedelta(hours=49))
    await _tick(t_end + timedelta(hours=49 + 73))
    assert (await client.get(f"/arena/challenges/{done['id']}", headers=a)).json()["state"] == "FINAL"
    return crew, done, later


async def _social_footprint(client, a, b, crew):
    ub = await _uid(client, b)
    feed = (await client.get(f"/crews/{crew['id']}/feed", headers=a)).json()
    event = feed[0]
    r = await client.post(
        f"/crews/{crew['id']}/reactions",
        headers=a,
        json={"target_type": "FEED_EVENT", "target_id": event["id"], "kind": "CHEER"},
    )
    assert r.status_code == 201, r.text
    r = await client.post(
        "/reports",
        headers=a,
        json={"target_type": "CREW_NAME", "target_id": crew["id"], "reason": "SPAM", "note": "test"},
    )
    assert r.status_code == 202, r.text
    assert (await client.post("/blocks", headers=a, json={"user_id": ub})).status_code == 204


async def _participant_ids(user_id) -> set[str]:
    async with session_scope() as s:
        rows = await s.execute(text("select id from arena.participants where user_id = :u"), {"u": user_id})
        return {str(r[0]) for r in rows}


async def test_export_covers_arena_crews_and_moderation(client):
    a = await sign_in(client, "priv-exp-a", timezone=TZ)
    b = await sign_in(client, "priv-exp-b", timezone=TZ)
    crew, done, later = await _finished_and_open_challenge(client, a, b)
    await _social_footprint(client, a, b, crew)

    exp = (await client.post("/me/exports", headers=a)).json()
    assert [c["crew_id"] for c in exp["crews"]] == [crew["id"]] and exp["crews"][0]["role"] == "OWNER"
    by_id = {c["challenge_id"]: c for c in exp["challenges"]}
    assert set(by_id) == {done["id"], later["id"]}
    mine = by_id[done["id"]]
    assert mine["result"]["outcome"] and mine["result"]["completion"] is not None
    assert mine["daily_credits"], "own counted days are part of the export"
    assert len(exp["reactions"]) == 1 and len(exp["blocks"]) == 1 and len(exp["reports"]) == 1
    assert exp["reports"][0]["note"] == "test"
    # Own data only: none of b's participant ids appear anywhere in a's export.
    b_parts = await _participant_ids(await _uid(client, b))
    assert b_parts and not any(pid in str(exp) for pid in b_parts)


async def test_purge_keeps_others_whole_and_anonymises(client):
    a = await sign_in(client, "priv-del-a", timezone=TZ)
    b = await sign_in(client, "priv-del-b", timezone=TZ)
    ua, ub = await _uid(client, a), await _uid(client, b)
    crew, done, later = await _finished_and_open_challenge(client, a, b)
    before = (await client.get(f"/arena/challenges/{done['id']}/results", headers=b)).json()  # before a blocks b
    await _social_footprint(client, a, b, crew)

    assert (await client.post("/me/deletion", headers=a, json={"reauth_subject": "priv-del-a"})).status_code == 202
    async with session_scope() as s:
        assert await purge_due(s, now=datetime.now(UTC) + timedelta(days=31)) == 1

    # The Crew stays for b, who is now its owner (hand-over, not take-down).
    assert (await client.get(f"/crews/{crew['id']}", headers=b)).status_code == 200
    # Finished results are unchanged for b; a's row is an anonymous former member.
    after = (await client.get(f"/arena/challenges/{done['id']}/results", headers=b)).json()
    assert sorted(e["completion"] for e in after["entries"]) == sorted(e["completion"] for e in before["entries"])
    assert "Former member" in {e["display_name"] for e in after["entries"]}

    async with session_scope() as s:

        async def one(sql, **p):
            return (await s.execute(text(sql), {"u": ua, **p})).scalar()

        assert (
            await one(
                "select role from social.crew_members where crew_id = :c and user_id = :b and left_at is null",
                c=crew["id"],
                b=ub,
            )
            == "OWNER"
        )
        assert await one("select count(*) from arena.participants where user_id = :u") == 0
        # The open challenge: a's row is LEFT (P-T17) and unlinked.
        assert (
            await one("select state from arena.participants where challenge_id = :c and user_id is null", c=later["id"])
            == "LEFT"
        )
        for table, col in (
            ("social.crew_members", "user_id"),
            ("social.reactions", "user_id"),
            ("social.blocks", "blocker_id"),
            ("arena.user_integrity_state", "user_id"),
        ):
            assert await one(f"select count(*) from {table} where {col} = :u") == 0, table
        # Reports stay for moderation, without the reporter link.
        assert await one("select count(*) from moderation.reports where reporter_id is null") == 1
        # Challenges a created survive, without the creator link.
        assert (
            await one(
                "select count(*) from arena.challenges where id in (:d, :l) and created_by is null",
                d=done["id"],
                l=later["id"],
            )
            == 2
        )


async def test_pending_deletion_hidden_from_crew_until_cancelled(client):
    """S-deletion copy: "Bugün … Ekiplerin artık seni görmez". From the request, crew-mates stop seeing the
    account in member lists and boards; cancelling within the window brings it back."""
    a = await sign_in(client, "priv-hide-a", timezone=TZ, display_name="Hide A")
    b = await sign_in(client, "priv-hide-b", timezone=TZ, display_name="Hide B")
    crew, done, _ = await _finished_and_open_challenge(client, a, b)
    name = "Hide A"

    async def b_sees_a():
        members = (await client.get(f"/crews/{crew['id']}/members", headers=b)).json()
        board = (await client.get(f"/arena/challenges/{done['id']}/results", headers=b)).json()
        return (
            name in str(members),
            name in {e["display_name"] for e in board["entries"]},
        )

    assert await b_sees_a() == (True, True)
    assert (await client.post("/me/deletion", headers=a, json={"reauth_subject": "priv-hide-a"})).status_code == 202
    assert await b_sees_a() == (False, False)
    a = await sign_in(client, "priv-hide-a", timezone=TZ)
    assert (await client.delete("/me/deletion", headers=a)).status_code == 204
    assert await b_sees_a() == (True, True)
