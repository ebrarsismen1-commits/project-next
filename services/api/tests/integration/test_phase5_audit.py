"""Tests requested by Challenge's Phase 5 audit (docs/challenge/PHASE5_AUDIT.md §4), test-only items.

G-2  a minor's confirmed hold: others see no SELF_CONFIRMED marker; the minor sees it (R-MIN-5)
G-8  concurrent_challenge_limit (D-033) and appeal once per item (ANTI_CHEAT Part 7)
G-10 no public Crew, challenge or profile search or listing (route inventory)
G-11 no accusatory words in the Arena copy (ANTI_CHEAT S-6)
G-15 challenge participants must be Crew members (R-MIN-7 by construction)
G-16 no birth-date column in arena, social or moderation
G-1  dispute limits, minor routing, provisional removal, and F-2: flagger display_name to the flagged adult only
"""

import json
import pathlib
import re
import uuid
from datetime import UTC, datetime, time, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy import text

from project_next_api.core.db import session_scope
from tests.conftest import sign_in
from tests.integration.test_arena_flow import TZ, _activity, _crew_of, _setup, _tick, _uid
from tests.integration.test_arena_integration import _at, _par_challenge


async def test_g2_minor_confirmed_hold_is_private(client):
    """R-MIN-5 / Part 4: a minor confirms a held record. It counts, the minor sees SELF_CONFIRMED on their own
    row, and other members see neither the marker nor the hold."""
    a = await sign_in(client, "g2-adult", timezone=TZ)
    year = datetime.now(UTC).year - 17
    m = await sign_in(client, "g2-minor", birth=f"{year}-01", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [m], template="pgr.move_your_way")
    for h in (a, m):
        await _setup(client, h, ch["id"])
    um = await _uid(client, m)
    _activity(um, start, 7, 20, family="WALK_RUN", dist_m=10000)  # P-1 pace hold
    await _tick(_at(start))
    await _tick(_at(start + timedelta(days=1)))
    holds = (await client.get("/arena/me/holds", headers=m)).json()
    assert len(holds) == 1
    assert (await client.post(f"/arena/me/holds/{holds[0]['id']}/confirm", headers=m)).status_code == 200

    own = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=m)).json()
    assert "SELF_CONFIRMED" in next(e for e in own["entries"] if e["is_me"])["markers"]
    other = (await client.get(f"/arena/challenges/{ch['id']}/board", headers=a)).json()
    minor_row = next(e for e in other["entries"] if not e["is_me"])
    assert "SELF_CONFIRMED" not in minor_row["markers"]
    assert (await client.get("/arena/me/holds", headers=a)).json() == []  # holds are per-user only


async def test_g8_concurrent_challenge_limit(client):
    """D-033: at most 3 open challenges per person; the 4th create gets 409 concurrent_challenge_limit."""
    a = await sign_in(client, "g8-limit", timezone=TZ)
    b = await sign_in(client, "g8-limit-b", timezone=TZ)
    crew = await _crew_of(client, a, [b])
    start = datetime.now(ZoneInfo(TZ)).date() + timedelta(days=2)
    codes = []
    for i in range(4):
        body = {
            "template_id": "pgr.minutes_only",
            "name": f"Limit {i}",
            "start_date": start.isoformat(),
            "duration_days": 7,
        }
        r = await client.post(f"/crews/{crew['id']}/challenges", headers=a, json=body)
        codes.append((r.status_code, r.json().get("code")))
    assert [c[0] for c in codes[:3]] == [201, 201, 201], codes
    assert codes[3] == (409, "concurrent_challenge_limit"), codes


async def test_g8_appeal_once_per_item(client):
    """ANTI_CHEAT Part 7: one appeal per item; a second gets 409 appeal_exists; someone else's hold is 404."""
    a = await sign_in(client, "g8-appeal-a", timezone=TZ)
    b = await sign_in(client, "g8-appeal-b", timezone=TZ)
    item = str(uuid.uuid4())
    body = {"object_type": "PLATFORM_ACTION", "object_id": item}
    assert (await client.post("/arena/appeals", headers=a, json=body)).status_code == 201
    again = await client.post("/arena/appeals", headers=a, json=body)
    assert again.status_code == 409 and again.json()["code"] == "appeal_exists"
    # The same item is a separate appeal for another person.
    assert (await client.post("/arena/appeals", headers=b, json=body)).status_code == 201
    # A HOLD that isn't yours is not found (no existence leak).
    other = await client.post("/arena/appeals", headers=b, json={"object_type": "HOLD", "object_id": item})
    assert other.status_code == 404


def test_g10_no_public_search_or_listing_routes():
    """Discovery is invite-only (R-MIN-1, P-T1): no search, discover, explore or public listing of Crews,
    challenges or profiles, and no route that lists other users."""
    from project_next_api.main import create_app

    spec = create_app().openapi()["paths"]
    paths = {(m.upper(), p) for p, ops in spec.items() for m in ops}
    words = re.compile(r"search|discover|explore|public|directory|leaderboard|trending|nearby", re.I)
    assert not [p for p in paths if words.search(p[1])], sorted(p for p in paths if words.search(p[1]))
    listing = {
        p for m, p in paths if m == "GET" and re.fullmatch(r"/api/v1/(users|profiles|challenges|arena/challenges)", p)
    }
    assert listing == set(), listing
    assert ("GET", "/api/v1/crews") in paths  # the only Crew listing, scoped to the caller (next test)


async def test_g10_crew_listing_is_scoped_to_the_caller(client):
    a = await sign_in(client, "g10-a", timezone=TZ)
    outsider = await sign_in(client, "g10-out", timezone=TZ)
    await client.post("/crews", headers=a, json={"name": "Private Crew"})
    assert (await client.get("/crews", headers=outsider)).json() == []


def test_g11_no_accusatory_words_in_arena_copy():
    """ANTI_CHEAT S-6: holds and markers never accuse. EN/TR Arena copy has no cheat/suspect/fraud wording."""
    root = pathlib.Path(__file__).parents[4] / "docs/design/phase3/l10n"
    banned = {
        "en": ["cheat", "suspect", "suspicious", "fraud", "fake", "liar", "caught"],
        "tr": ["hile", "şüphe", "sahte", "yalan", "dolandır", "yakalan"],
    }
    prefixes = ("arena", "board", "result", "crewGoal", "rules", "marker", "member", "join", "pause", "hold", "dispute")
    for lang, words in banned.items():
        arb = json.loads((root / f"app_{lang}.arb").read_text())
        hits = [
            (k, v)
            for k, v in arb.items()
            if k.startswith(prefixes) and isinstance(v, str) and any(w in v.lower() for w in words)
        ]
        assert hits == [], (lang, hits)


async def test_g15_only_crew_members_can_join(client):
    """R-MIN-7 by construction: a challenge is reachable only through its Crew. An outsider can neither see
    nor accept it, even with the id."""
    a = await sign_in(client, "g15-a", timezone=TZ)
    b = await sign_in(client, "g15-b", timezone=TZ)
    outsider = await sign_in(client, "g15-out", timezone=TZ)
    _, ch, _ = await _par_challenge(client, a, [b])
    assert (await client.get(f"/arena/challenges/{ch['id']}", headers=outsider)).status_code == 404
    r = await client.post(f"/arena/challenges/{ch['id']}/invitation/accept", headers=outsider)
    assert r.status_code == 404
    async with session_scope() as s:
        n = (
            await s.execute(
                text("select count(*) from arena.participants where challenge_id = :c and user_id = :u"),
                {"c": ch["id"], "u": await _uid(client, outsider)},
            )
        ).scalar()
    assert n == 0


async def test_g16_no_birth_date_outside_identity(client):
    """Age lives only in identity (birth_year_month); arena keeps a boolean is_minor_at_join, never a date."""
    async with session_scope() as s:
        cols = (
            (
                await s.execute(
                    text(
                        "select table_schema || '.' || table_name || '.' || column_name from information_schema.columns"
                        " where table_schema in ('arena', 'social', 'moderation')"
                        " and (column_name like '%birth%' or column_name like '%dob%' or column_name like '%age%')"
                        " and column_name not like '%stage%' and column_name not like '%usage%'"
                    )
                )
            )
            .scalars()
            .all()
        )
    assert cols == [], cols


async def test_g1_dispute_api_limits_minor_routing_and_provisional_removal(client):
    """G-1 (R-DISP, ADV-20, R-MIN-5, C-T12):
    - flagging yourself is refused;
    - a minor's 4th received flag goes to moderation (202), not to an open dispute;
    - a flagger's 6th flag in a challenge gets 429 flag_limit_reached;
    - a minor sees their disputes with no flagger identity; other members don't see them at all;
    - an owner removing a flagged entry in PROVISIONAL starts a new provisional revision (C-T12);
    - after the dispute window, responding gets 409 dispute_window_closed."""
    a = await sign_in(client, "g1-a", timezone=TZ)
    b = await sign_in(client, "g1-b", timezone=TZ)
    year = datetime.now(UTC).year - 17
    m = await sign_in(client, "g1-m", birth=f"{year}-01", timezone=TZ)
    _, ch, start = await _par_challenge(client, a, [b, m])
    for h in (a, b, m):
        await _setup(client, h, ch["id"])
    ub = await _uid(client, b)
    _activity(ub, start, 9, 40)
    await _tick(_at(start))
    await _tick(_at(start + timedelta(days=1)))

    async def pid(h):
        days = await client.get(f"/arena/challenges/{ch['id']}/board", headers=h)
        return next(e for e in days.json()["entries"] if e["is_me"])["participant_id"]

    pa, pb, pm = await pid(a), await pid(b), await pid(m)
    url = f"/arena/challenges/{ch['id']}/disputes"

    def par(p):
        return {"participant_id": p, "target_type": "PAR", "reason": "IMPLAUSIBLE"}

    own = await client.post(url, headers=a, json=par(pa))
    assert own.status_code in (409, 422) and own.json()["code"] == "cannot_flag_self", own.text
    assert [(await client.post(url, headers=a, json=par(pm))).status_code for _ in range(3)] == [201] * 3
    fourth = await client.post(url, headers=a, json=par(pm))
    assert fourth.status_code == 202 and fourth.json() == {"routed": "MODERATION"}
    assert [(await client.post(url, headers=a, json=par(pb))).status_code for _ in range(2)] == [201, 201]
    sixth = await client.post(url, headers=a, json=par(pb))  # a has 5 open disputes in this challenge
    assert sixth.status_code == 429 and sixth.json()["code"] == "flag_limit_reached"

    seen_by_minor = (await client.get(url, headers=m)).json()
    assert len(seen_by_minor) == 3 and all(d["is_mine_as_owner"] for d in seen_by_minor)
    assert all(d["flagger_display_name"] is None for d in seen_by_minor)  # R-MIN-5: never to a minor owner
    assert not any(
        "flagger" in k and k not in ("is_mine_as_flagger", "flagger_display_name") for d in seen_by_minor for k in d
    )
    assert not [d for d in (await client.get(url, headers=b)).json() if d["owner_participant_id"] == pm]

    # F-2 (R-DISP-2 + D-033): the flagged adult owner sees the flagger's display_name, never a user id.
    ua = await _uid(client, a)
    a_name = "Ayla G1"
    async with session_scope() as s:
        await s.execute(text("update identity.users set display_name=:n where id=:u"), {"n": a_name, "u": ua})
    seen_by_b = [d for d in (await client.get(url, headers=b)).json() if d["owner_participant_id"] == pb]
    assert len(seen_by_b) == 2 and all(d["flagger_display_name"] == a_name for d in seen_by_b)
    assert not any(str(ua) in json.dumps(d) for d in seen_by_b)
    # The flagger (here also the creator) sees its own flags with no name; nobody else sees one.
    seen_by_a = (await client.get(url, headers=a)).json()
    assert seen_by_a and all(d["flagger_display_name"] is None for d in seen_by_a)

    # PROVISIONAL: m flags b's counted entry; b removes it → C-T12, provisional_revision 0 → 1.
    t_end = datetime.combine(start + timedelta(days=7), time(0, 5), ZoneInfo(TZ))
    await _tick(t_end)
    await _tick(t_end + timedelta(hours=49))
    assert (await client.get(f"/arena/challenges/{ch['id']}", headers=b)).json()["state"] == "PROVISIONAL"
    async with session_scope() as s:
        act = (
            await s.execute(
                text("select activity_id from arena.contributions where participant_id = :p limit 1"), {"p": pb}
            )
        ).scalar()
    flag = await client.post(
        url, headers=m, json={"participant_id": pb, "target_type": "CONTRIBUTION", "contribution_id": str(act),
                              "reason": "DUPLICATE"}
    )  # fmt: skip
    assert flag.status_code == 201, flag.text
    res = await client.post(f"/arena/disputes/{flag.json()['id']}/respond", headers=b, json={"action": "remove"})
    assert res.status_code == 200 and res.json()["state"] == "RESOLVED_WITHDRAWN_BY_OWNER"
    results = (await client.get(f"/arena/challenges/{ch['id']}/results", headers=b)).json()
    assert results["provisional_revision"] == 1
    assert next(e for e in results["entries"] if e["is_me"])["completion"] == 0

    # Open disputes hold finalisation up to 7 days after provisional (R-FIN-3, C-T13); then FINAL, and an
    # open dispute can no longer be answered.
    open_on_b = next(d for d in (await client.get(url, headers=b)).json() if d["state"] == "OPEN")
    await _tick(t_end + timedelta(hours=49 + 73))
    assert (await client.get(f"/arena/challenges/{ch['id']}", headers=b)).json()["state"] == "PROVISIONAL"
    ticked = await _tick(t_end + timedelta(hours=49) + timedelta(days=7, hours=1))
    state = (await client.get(f"/arena/challenges/{ch['id']}", headers=b)).json()["state"]
    assert state == "FINAL", (state, ticked.get(ch["id"]))
    late = await client.post(f"/arena/disputes/{open_on_b['id']}/respond", headers=b, json={"action": "keep"})
    assert late.status_code == 409 and late.json()["code"] == "dispute_window_closed"
