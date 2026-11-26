"""Personal XP ledger (D-040, D-048 / CD-036, DATA_MODEL R-18/R-19).

Append-only: corrections are REVERSAL rows. Caps come from arena.scoring_versions
(never literals). Deterministic idempotency keys + an advisory lock per
(user, day) make concurrent awards safe (XP-5, XP-10).
"""

import uuid
from dataclasses import dataclass
from datetime import date

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

SCORING_VERSION = "sv-1.0.0"
SOURCES = (
    "ACTIVE_DAY",
    "CHALLENGE_FINISHED",
    "PAR_MET",
    "CONSISTENCY_ON_TARGET",
    "CREW_GOAL_REACHED",
    "NUTRITION_LOG_DAY",
    "REVERSAL",
)


@dataclass
class LedgerRow:
    id: uuid.UUID
    amount: int


async def constants(s: AsyncSession, version: str = SCORING_VERSION) -> dict:
    row = (
        await s.execute(text("select constants from arena.scoring_versions where scoring_version = :v"), {"v": version})
    ).one()
    return dict(row.constants)


def _key(user_id, source: str, day: date, challenge_id: str | None, suffix: str) -> str:
    scope = challenge_id if challenge_id else day.isoformat()
    return f"{source}:{user_id}:{scope}{(':' + suffix) if suffix else ''}"


async def _lock(s: AsyncSession, user_id, day: date) -> None:
    await s.execute(text("select pg_advisory_xact_lock(hashtextextended(:k, 0))"), {"k": f"xp:{user_id}:{day}"})


async def award(
    s: AsyncSession,
    user_id,
    source: str,
    day: date,
    *,
    challenge_id: str | None = None,
    ref_id: str | None = None,
    is_minor: bool = False,
    key_suffix: str = "",
    constants_override: dict | None = None,
) -> LedgerRow | None:
    if source not in SOURCES or source == "REVERSAL":
        raise ValueError(f"unknown award source {source}")
    if source == "NUTRITION_LOG_DAY" and is_minor:
        return None  # R-MIN-4
    c = {**(await constants(s)), **(constants_override or {})}
    await _lock(s, user_id, day)
    key = _key(user_id, source, day, challenge_id, key_suffix)
    if (await s.execute(text("select 1 from progression.xp_ledger where idempotency_key = :k"), {"k": key})).first():
        return None

    amount = int(c["xp"][source])
    daily = (
        await s.execute(
            text("select behaviour_total from progression.xp_daily where user_id=:u and local_date=:d"),
            {"u": user_id, "d": day},
        )
    ).one_or_none()
    behaviour_total = daily.behaviour_total if daily else 0
    if source in c["behaviour_sources"]:
        amount = min(amount, max(0, int(c["behaviour_daily_cap"]) - behaviour_total))
    elif challenge_id is not None:
        already = (
            (
                await s.execute(
                    text(
                        "select coalesce(sum(amount),0) as s from progression.xp_ledger where user_id=:u and challenge_id=:c"
                    ),
                    {"u": user_id, "c": challenge_id},
                )
            )
            .one()
            .s
        )
        amount = min(amount, max(0, int(c["challenge_xp_cap"]) - int(already)))
    if amount <= 0:
        return None

    row_id = uuid.uuid7()
    await s.execute(
        text(
            "insert into progression.xp_ledger (id, user_id, local_date, source, challenge_id, ref_id, amount,"
            " idempotency_key, scoring_version) values (:id,:u,:d,:src,:c,:r,:a,:k,:v)"
        ),
        {
            "id": row_id,
            "u": user_id,
            "d": day,
            "src": source,
            "c": challenge_id,
            "r": ref_id,
            "a": amount,
            "k": key,
            "v": SCORING_VERSION,
        },
    )
    await _bump_daily(s, user_id, day, amount, source in c["behaviour_sources"], source == "NUTRITION_LOG_DAY")
    return LedgerRow(row_id, amount)


async def reverse(s: AsyncSession, original_id) -> LedgerRow | None:
    orig = (
        await s.execute(
            text("select user_id, local_date, source, amount from progression.xp_ledger where id=:i"),
            {"i": original_id},
        )
    ).one_or_none()
    if orig is None or orig.source == "REVERSAL":
        return None
    await _lock(s, orig.user_id, orig.local_date)
    if (
        await s.execute(text("select 1 from progression.xp_ledger where reverses_id = :i"), {"i": original_id})
    ).first():
        return None  # XP-7: already reversed
    c = await constants(s)
    row_id = uuid.uuid7()
    await s.execute(
        text(
            "insert into progression.xp_ledger (id, user_id, local_date, source, amount, reverses_id, idempotency_key,"
            " scoring_version) values (:id,:u,:d,'REVERSAL',:a,:o,:k,:v)"
        ),
        {
            "id": row_id,
            "u": orig.user_id,
            "d": orig.local_date,
            "a": -orig.amount,
            "o": original_id,
            "k": f"REVERSAL:{original_id}",
            "v": SCORING_VERSION,
        },
    )
    await _bump_daily(
        s,
        orig.user_id,
        orig.local_date,
        -orig.amount,
        orig.source in c["behaviour_sources"],
        orig.source == "NUTRITION_LOG_DAY",
    )
    return LedgerRow(row_id, -orig.amount)


async def _bump_daily(s, user_id, day, amount, behaviour: bool, nutrition: bool) -> None:
    await s.execute(
        text(
            "insert into progression.xp_daily (user_id, local_date, total, behaviour_total, nutrition_total)"
            " values (:u,:d,:a,:b,:n) on conflict (user_id, local_date) do update set"
            " total = xp_daily.total + excluded.total,"
            " behaviour_total = xp_daily.behaviour_total + excluded.behaviour_total,"
            " nutrition_total = xp_daily.nutrition_total + excluded.nutrition_total"
        ),
        {"u": user_id, "d": day, "a": amount, "b": amount if behaviour else 0, "n": amount if nutrition else 0},
    )


async def active_award_for(s: AsyncSession, user_id, source: str, day: date):
    return (
        await s.execute(
            text(
                "select l.id from progression.xp_ledger l where l.user_id=:u and l.local_date=:d and l.source=:src"
                " and not exists (select 1 from progression.xp_ledger r where r.reverses_id = l.id)"
            ),
            {"u": user_id, "d": day, "src": source},
        )
    ).scalar_one_or_none()


async def total(s: AsyncSession, user_id) -> int:
    return int(
        (
            await s.execute(
                text("select coalesce(sum(amount),0) from progression.xp_ledger where user_id=:u"), {"u": user_id}
            )
        ).scalar_one()
    )
