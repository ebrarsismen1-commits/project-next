"""S-5 beta telemetry (ANTI_CHEAT Part 1, D-073 G-6): weekly aggregates from existing arena tables only.

- D1-flag rate per join, by unit type and overall
- comeback claims per user over the trailing 90 days
- win rate of comeback-marked participants vs others, by unit type and overall

Every cell needs at least K_MIN distinct users or it is suppressed (no value, no count). The output carries no
ids, no names and no health values, and nothing is collected for it. It is an internal function and a CLI
(`python -m project_next_api.modules.arena.telemetry --week YYYY-MM-DD`); there is deliberately no HTTP route.
"""

from __future__ import annotations

import argparse
import asyncio
import json
from datetime import UTC, date, datetime, time, timedelta

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

K_MIN = 10
# Alert thresholds [C3], placeholders until real beta data (PHASE5_AUDIT §6):
D1_SYNTHETIC_HONEST_RATE = 0.049  # docs/challenge/simulations/c3_results.json, D1_restore_on_flag.honest
D1_ALERT_RATE = 2 * D1_SYNTHETIC_HONEST_RATE
COMEBACK_WIN_GAP_ALERT = 0.13  # top of the residual accepted in D-044
ALL = "ALL"


def _cell(num: int, den: int, users: int) -> dict:
    if users < K_MIN or den == 0:
        return {"value": None, "suppressed": True}
    return {"value": round(num / den, 3), "n": users, "suppressed": False}


def _unit(metric: str | None, grouped: int) -> str:
    return ALL if grouped else (metric or "UNSET")


async def weekly_aggregates(s: AsyncSession, week_start: date) -> dict:
    ws = datetime.combine(week_start, time(0), UTC)
    we = ws + timedelta(days=7)
    params = {"ws": ws, "we": we}

    d1 = {}
    for r in await s.execute(
        text(
            "select metric, grouping(metric) g, count(*) joins, count(*) filter (where d1_flagged) flagged,"
            " count(distinct user_id) users from arena.participants"
            " where joined_at >= :ws and joined_at < :we group by grouping sets ((metric), ())"
        ),
        params,
    ):
        d1[_unit(r.metric, r.g)] = _cell(r.flagged, r.joins, r.users)
    d1.setdefault(ALL, _cell(0, 0, 0))

    cb = (
        await s.execute(
            text(
                "select count(*) filter (where comeback_declared_at >= :from and comeback_declared_at < :we) claims,"
                " count(distinct user_id) users from arena.participants where joined_at >= :from and joined_at < :we"
            ),
            {**params, "from": we - timedelta(days=90)},
        )
    ).one()
    comeback = {ALL: _cell(cb.claims, cb.users, cb.users)}

    wins: dict[str, dict] = {}
    for r in await s.execute(
        text(
            "with latest as (select challenge_id, max(revision) rv from arena.results where result_kind='FINAL'"
            "  group by challenge_id),"
            " fin as (select r.* from arena.results r join latest l on l.challenge_id=r.challenge_id"
            "  and l.rv=r.revision where r.result_kind='FINAL' and r.created_at >= :ws and r.created_at < :we)"
            " select p.metric, grouping(p.metric) g, ('COMEBACK' = any(fin.markers)) marked, count(*) rows,"
            " count(*) filter (where fin.rankable and fin.rank = 1) won, count(distinct p.user_id) users"
            " from fin join arena.participants p on p.id = fin.participant_id"
            " group by grouping sets ((p.metric, marked), (marked))"
        ),
        params,
    ):
        unit = wins.setdefault(_unit(r.metric, r.g), {})
        unit["comeback_marked" if r.marked else "other"] = _cell(r.won, r.rows, r.users)
    empty = _cell(0, 0, 0)
    for unit in wins.values():
        unit.setdefault("comeback_marked", dict(empty))
        unit.setdefault("other", dict(empty))
        a, b = unit["comeback_marked"], unit["other"]
        unit["gap"] = None if a["suppressed"] or b["suppressed"] else round(a["value"] - b["value"], 3)

    alerts = [f"d1_flag_rate_high:{u}" for u, c in d1.items() if not c["suppressed"] and c["value"] > D1_ALERT_RATE]
    alerts += [
        f"comeback_win_gap_high:{u}"
        for u, c in wins.items()
        if c["gap"] is not None and c["gap"] > COMEBACK_WIN_GAP_ALERT
    ]
    return {
        "week_start": week_start.isoformat(),
        "week_end": (week_start + timedelta(days=7)).isoformat(),
        "k_min": K_MIN,
        "thresholds_c3": {"d1_flag_rate": round(D1_ALERT_RATE, 3), "comeback_win_gap": COMEBACK_WIN_GAP_ALERT},
        "d1_flag_rate_per_join": d1,
        "comeback_claims_per_user_90d": comeback,
        "win_rate_by_unit": wins,
        "alerts": sorted(alerts),
    }


async def _run(week: date) -> dict:
    from project_next_api.core.db import dispose_engine, session_scope

    try:
        async with session_scope() as s:
            return await weekly_aggregates(s, week)
    finally:
        await dispose_engine()


def main(argv: list[str] | None = None) -> None:
    ap = argparse.ArgumentParser(description="Weekly aggregate-only beta telemetry (S-5, D-073)")
    ap.add_argument("--week", type=date.fromisoformat, required=True, help="first day of the week, YYYY-MM-DD")
    args = ap.parse_args(argv)
    print(json.dumps(asyncio.run(_run(args.week)), indent=2))


if __name__ == "__main__":
    main()
