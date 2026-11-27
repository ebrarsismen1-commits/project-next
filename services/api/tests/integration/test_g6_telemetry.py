"""G-6 / D-073: weekly beta telemetry from existing arena tables, aggregates only.

D1-flag rate per join, comeback claims per user per 90 days, comeback-marked vs other win rate by unit type.
Cells with fewer than 10 distinct users are suppressed. No ids, no health values, no public endpoint.
"""

import json
import os
import pathlib
import re
import subprocess
import sys
from datetime import date, datetime, timedelta

from sqlalchemy import text

from project_next_api.core.db import session_scope
from project_next_api.modules.arena import telemetry
from tests.conftest import sign_in
from tests.integration.test_arena_flow import TZ, _setup
from tests.integration.test_arena_integration import _par_challenge

WEEK = date(2020, 1, 6)  # a Monday no other test writes to
UUID = re.compile(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")


async def _seed_week(client):
    """Ten users join one ACTIVE_MINUTES challenge in WEEK (3 D1-flagged, 2 comebacks); FINAL results give 3
    wins to unmarked participants. A second challenge has 9 STEPS joins, below k."""
    users = [await sign_in(client, f"g6-{i}", timezone=TZ) for i in range(10)]
    _, ch, _ = await _par_challenge(client, users[0], users[1:])
    for h in users:
        await _setup(client, h, ch["id"])
    small = [await sign_in(client, f"g6-s{i}", timezone=TZ) for i in range(9)]
    _, ch2, _ = await _par_challenge(client, small[0], small[1:])
    for h in small:
        await _setup(client, h, ch2["id"])
    joined = datetime.combine(WEEK, datetime.min.time()) + timedelta(days=1, hours=9)
    async with session_scope() as s:
        await s.execute(
            text(
                "update arena.participants set joined_at=:j, d1_flagged=false, comeback_declared_at=null where challenge_id in (:a, :b)"
            ),
            {"j": joined, "a": ch["id"], "b": ch2["id"]},
        )
        await s.execute(
            text(
                "update arena.participants set metric='STEPS', declared_step_source='healthkit:default' where challenge_id=:b"
            ),
            {"b": ch2["id"]},
        )
        pids = [
            r[0]
            for r in await s.execute(
                text("select id from arena.participants where challenge_id=:c order by id"), {"c": ch["id"]}
            )
        ]
        await s.execute(text("update arena.participants set d1_flagged=true where id = any(:p)"), {"p": pids[:3]})
        await s.execute(
            text("update arena.participants set comeback_declared_at=:j, par_kind='COMEBACK' where id = any(:p)"),
            {"j": joined, "p": pids[3:5]},
        )
        spids = [
            r[0]
            for r in await s.execute(text("select id from arena.participants where challenge_id=:c"), {"c": ch2["id"]})
        ]
        rows = [(ch["id"], p, i in (5, 6, 7), i in (3, 4)) for i, p in enumerate(pids)]
        rows += [(ch2["id"], p, False, False) for p in spids]
        for cid, p, win, marked in rows:
            await s.execute(
                text(
                    "insert into arena.results (challenge_id, result_kind, revision, participant_id, completion,"
                    " score_rank_value, rankable, rank, rank_group, outcome, markers, created_at)"
                    " values (:c, 'FINAL', 0, :p, 1, 1, true, :r, :r, 'GOAL_MET', :m, :t)"
                ),
                {
                    "c": cid,
                    "p": p,
                    "r": 1 if win else 2,
                    "m": ["COMEBACK"] if marked else [],
                    "t": joined + timedelta(days=2),
                },
            )


async def test_g6_weekly_aggregates_with_k_suppression_and_no_identifiers(client):
    await _seed_week(client)
    async with session_scope() as s:
        out = await telemetry.weekly_aggregates(s, WEEK)

    d1 = out["d1_flag_rate_per_join"]
    assert d1["ACTIVE_MINUTES"] == {"value": 0.3, "n": 10, "suppressed": False}
    assert d1["STEPS"] == {"value": None, "suppressed": True}  # 9 users < k
    assert d1["ALL"]["n"] == 19

    cb = out["comeback_claims_per_user_90d"]
    assert cb["ALL"]["suppressed"] is False and cb["ALL"]["n"] >= 19

    wins = out["win_rate_by_unit"]
    assert wins["ACTIVE_MINUTES"]["other"] == {"value": None, "suppressed": True}  # 8 users < k
    assert wins["ALL"]["other"] == {"value": round(3 / 17, 3), "n": 17, "suppressed": False}
    assert wins["ALL"]["comeback_marked"] == {"value": None, "suppressed": True}
    assert wins["ALL"]["gap"] is None  # never computed from a suppressed cell

    assert "d1_flag_rate_high:ACTIVE_MINUTES" in out["alerts"]  # 0.3 > 2 × 0.049 [C3]
    blob = json.dumps(out)
    assert not UUID.search(blob)
    for banned in ("user_id", "participant_id", "par_value", "target", 'steps"', 'minutes"', "distance", "kcal"):
        assert banned not in blob, banned


async def test_g6_cli_prints_the_same_aggregates(client):
    await _seed_week(client)
    r = subprocess.run(
        [sys.executable, "-m", "project_next_api.modules.arena.telemetry", "--week", WEEK.isoformat()],
        capture_output=True,
        text=True,
        env=os.environ.copy(),
        timeout=60,
    )
    assert r.returncode == 0, r.stderr
    printed = json.loads(r.stdout)
    assert printed["week_start"] == WEEK.isoformat() and printed["k_min"] == 10
    assert printed["d1_flag_rate_per_join"]["ACTIVE_MINUTES"]["value"] == 0.3


def test_g6_has_no_public_endpoint():
    src = pathlib.Path(__file__).resolve().parents[2] / "src" / "project_next_api"
    routes = re.compile(r'@router\.\w+\(\s*"([^"]*)"')
    paths = [p for f in src.rglob("*.py") for p in routes.findall(f.read_text())]
    assert paths and not [p for p in paths if "telemetry" in p or "metrics" in p or "stats" in p]
    assert "router" not in (src / "modules/arena/telemetry.py").read_text()
