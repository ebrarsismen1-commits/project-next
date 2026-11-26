"""Identity: account creation behind the 16+ age gate, deletion window, purge, export."""

import uuid
from datetime import UTC, date, datetime, timedelta

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.errors import ApiError

MIN_AGE_YEARS = 16  # D-027
DELETION_WINDOW = timedelta(days=30)  # R-023


def parse_birth_year_month(v: str) -> date:
    try:
        y, m = (int(x) for x in v.split("-"))
        return date(y, m, 1)
    except (ValueError, AttributeError) as e:
        raise ApiError(422, "validation_failed", "birth_year_month must be YYYY-MM") from e


def passes_age_gate(birth: date, today: date | None = None) -> bool:
    """Conservative: without a day of birth, someone born in the current month 16 years ago
    is treated as not yet 16 (a few days' delay rather than letting a 15-year-old in)."""
    today = today or datetime.now(UTC).date()
    months = (today.year * 12 + today.month) - (birth.year * 12 + birth.month)
    return months > MIN_AGE_YEARS * 12


async def find_identity(s: AsyncSession, provider: str, subject: str):
    return (
        await s.execute(
            text(
                "select u.id, u.status from identity.user_identities i join identity.users u on u.id = i.user_id"
                " where i.provider=:p and i.provider_subject=:sub"
            ),
            {"p": provider, "sub": subject},
        )
    ).one_or_none()


async def create_account(
    s: AsyncSession,
    provider: str,
    subject: str,
    birth: date,
    *,
    region: str,
    locale: str,
    tz: str,
    display_name: str | None,
) -> uuid.UUID:
    uid = uuid.uuid7()
    await s.execute(
        text(
            "insert into identity.users (id, display_name, birth_year_month, data_region, locale, timezone)"
            " values (:i,:n,:b,:r,:l,:tz)"
        ),
        {"i": uid, "n": display_name, "b": birth, "r": region, "l": locale, "tz": tz},
    )
    await s.execute(
        text(
            "insert into identity.user_identities (id, user_id, provider, provider_subject, last_auth_at)"
            " values (:i,:u,:p,:sub, now())"
        ),
        {"i": uuid.uuid7(), "u": uid, "p": provider, "sub": subject},
    )
    return uid


async def export_user(s: AsyncSession, user_id) -> dict:
    user = (
        (
            await s.execute(
                text(
                    "select id, display_name, birth_year_month, data_region, locale, timezone, status, created_at,"
                    " units, digit_style, sport_shortcuts, onboarding_done"
                    " from identity.users where id=:u"
                ),
                {"u": user_id},
            )
        )
        .mappings()
        .one()
    )
    idents = (
        (await s.execute(text("select provider from identity.user_identities where user_id=:u"), {"u": user_id}))
        .scalars()
        .all()
    )

    async def q(sql: str):
        return [dict(r) for r in (await s.execute(text(sql), {"u": user_id})).mappings().all()]

    return _jsonable(
        {
            "format": "project-next-export-v1",
            "profile": {**dict(user), "identities": list(idents)},
            "consents": await q(
                "select purpose, granted, notice_version, region, created_at from identity.consents"
                " where user_id=:u order by created_at"
            ),
            "activities": await q(
                "select id, source, activity_type, started_at, ended_at, distance_m, trust"
                " from track.activities where user_id=:u and deleted_at is null"
            ),
            "daily_steps": await q(
                "select local_date, source_device_key, steps_union from track.daily_steps where user_id=:u"
            ),
            "food_logs": await q(
                "select local_date, meal, food_id, grams, kcal, protein, carb, fat from fuel.food_logs where user_id=:u"
            ),
            "nutrition_target": await q(
                "select enabled, kcal, protein_g, carb_g, fat_g from fuel.nutrition_targets where user_id=:u"
            ),
            "xp_ledger": await q(
                "select local_date, source, amount, created_at from progression.xp_ledger where user_id=:u"
            ),
        }
    )


def _jsonable(v):
    if isinstance(v, dict):
        return {k: _jsonable(x) for k, x in v.items()}
    if isinstance(v, list):
        return [_jsonable(x) for x in v]
    if isinstance(v, (datetime, date)):
        return v.isoformat()
    if isinstance(v, uuid.UUID):
        return str(v)
    if hasattr(v, "is_finite"):  # Decimal
        return float(v)
    return v


async def purge_due(s: AsyncSession, now: datetime | None = None) -> int:
    """Hard-delete accounts whose recovery window has passed (ON DELETE CASCADE removes their rows)."""
    now = now or datetime.now(UTC)
    ids = (
        (
            await s.execute(
                text("select id from identity.users where status='PENDING_DELETION' and purge_after <= :n"), {"n": now}
            )
        )
        .scalars()
        .all()
    )
    for uid in ids:
        # Apple/Google grant revocation happens at request time (ADR-0006 §5); the DEV stub has nothing to revoke.
        await s.execute(text("delete from identity.users where id=:u"), {"u": uid})
    return len(ids)
