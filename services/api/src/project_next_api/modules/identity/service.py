"""Identity: account creation behind the 16+ age gate, deletion window, purge, export."""

import secrets
import uuid
from datetime import UTC, date, datetime, timedelta

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.errors import ApiError

MIN_AGE_YEARS = 16  # D-027
# D-081 (Founder: "ABD'de 18+"): a US account needs 18+. Other regions keep 16+ (D-027) with R-MIN for 16-17.
MIN_AGE_BY_REGION = {"US": 18}
REGIONS = ("TR", "US", "EU", "AMERICAS", "ARAB")  # S-010
DELETION_WINDOW = timedelta(days=30)  # R-023


def parse_birth_year_month(v: str) -> date:
    try:
        y, m = (int(x) for x in v.split("-"))
        return date(y, m, 1)
    except (ValueError, AttributeError) as e:
        raise ApiError(422, "validation_failed", "birth_year_month must be YYYY-MM") from e


def normalize_region(v: str) -> str:
    r = (v or "").strip().upper()
    if r not in REGIONS:
        raise ApiError(422, "validation_failed", f"region must be one of {', '.join(REGIONS)}")
    return r


def min_age(region: str) -> int:
    return MIN_AGE_BY_REGION.get(region, MIN_AGE_YEARS)


def passes_age_gate(birth: date, today: date | None = None, years: int = MIN_AGE_YEARS) -> bool:
    """Conservative: without a day of birth, someone born in the current month 16 (or 18) years ago
    is treated as not yet that age (a few days' delay rather than letting a younger person in)."""
    today = today or datetime.now(UTC).date()
    months = (today.year * 12 + today.month) - (birth.year * 12 + birth.month)
    return months > years * 12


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
            "activity_versions": await q(
                "select activity_id, version, activity_type, started_at, ended_at, distance_m, changed_at"
                " from track.activity_versions where user_id=:u order by changed_at"
            ),
            "daily_steps": await q(
                "select local_date, source_device_key, steps_union from track.daily_steps where user_id=:u"
            ),
            "food_logs": await q(
                "select local_date, meal, food_id, name, source, grams, kcal, protein, carb, fat from fuel.food_logs"
                " where user_id=:u"
            ),
            # D-084: the daily photo-analysis counts (the photos themselves are never stored).
            "photo_analysis_usage": await q(
                "select day, analyses from fuel.photo_analysis_usage where user_id=:u order by day"
            ),
            "nutrition_target": await q(
                "select enabled, kcal, protein_g, carb_g, fat_g from fuel.nutrition_targets where user_id=:u"
            ),
            "xp_ledger": await q(
                "select local_date, source, amount, created_at from progression.xp_ledger where user_id=:u"
            ),
            # Arena, Crews and moderation (Phase 5 privacy re-check, D-070): own rows only, never other people's.
            "crews": await q(
                "select m.crew_id, c.name, m.role, m.joined_at, m.left_at, m.left_reason"
                " from social.crew_members m join social.crews c on c.id = m.crew_id where m.user_id=:u"
                " order by m.joined_at"
            ),
            "challenges": await _challenges(s, user_id),
            "invitations_sent": await q(
                "select kind, crew_id, challenge_id, status, created_at from social.invitations where inviter_id=:u"
            ),
            "reactions": await q(
                "select crew_id, target_type, target_id, kind, created_at from social.reactions where user_id=:u"
            ),
            "blocks": await q("select blocked_id, created_at from social.blocks where blocker_id=:u"),
            "reports": await q(
                "select target_type, target_id, reason, note, anonymous, status, created_at"
                " from moderation.reports where reporter_id=:u"
            ),
            "activity_holds": await q(
                "select record_type, record_id, rule, state, opened_at, resolved_at, resolution"
                " from arena.activity_holds where user_id=:u"
            ),
            "appeals": await q(
                "select object_type, object_id, state, created_at, resolved_at from arena.appeals where user_id=:u"
            ),
            # D-076 / S-535: recorded routes as GPX 1.1 (owner-only; minors' routes are never stored).
            "routes": await _routes(s, user_id),
        }
    )


async def _routes(s: AsyncSession, user_id) -> list[dict]:
    rows = (
        await s.execute(
            text(
                "select g.activity_id, a.activity_type, a.started_at, g.points from track.gps_routes g"
                " join track.activities a on a.id = g.activity_id"
                " where g.user_id=:u and a.deleted_at is null order by a.started_at"
            ),
            {"u": user_id},
        )
    ).all()
    return [
        {
            "activity_id": str(r.activity_id),
            "activity_type": r.activity_type,
            "started_at": r.started_at.isoformat(),
            "gpx": _gpx(r.activity_type, r.points),
        }
        for r in rows
    ]


def _gpx(activity_type: str, points: list[dict]) -> str:
    """GPX 1.1 with one track and one segment. Only numbers and our own activity type go in: no user text."""

    def t(ms: int) -> str:
        return datetime.fromtimestamp(ms / 1000, tz=UTC).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"

    kind = "".join(ch for ch in activity_type if ch.isalnum() or ch == "_")
    pts = "".join(
        f'<trkpt lat="{float(p["lat"]):.7f}" lon="{float(p["lon"]):.7f}"><time>{t(int(p["t"]))}</time></trkpt>'
        for p in points
    )
    return (
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<gpx version="1.1" creator="Project Next" xmlns="http://www.topografix.com/GPX/1/1">'
        f"<trk><type>{kind}</type><trkseg>{pts}</trkseg></trk></gpx>"
    )


async def _challenges(s: AsyncSession, user_id) -> list[dict]:
    """The user's participations with their own par, counted days and result; nothing about others."""
    parts = (
        (
            await s.execute(
                text(
                    "select p.id, p.challenge_id, c.name, c.mode, c.start_date, c.duration_days, p.state, p.metric,"
                    " p.par_value, p.par_kind, p.planned_active_days, p.cap_day, p.timezone, p.joined_at,"
                    " p.share_activity_list, p.share_crew_contribution"
                    " from arena.participants p join arena.challenges c on c.id = p.challenge_id"
                    " where p.user_id = :u order by c.start_date"
                ),
                {"u": user_id},
            )
        )
        .mappings()
        .all()
    )
    out = []
    for p in parts:
        pid = {"p": p["id"]}
        credits = (
            (
                await s.execute(
                    text(
                        "select challenge_day, local_date, raw_amount, counted_amount, qualifies, is_paused from arena.daily_credits"
                        " where participant_id = :p order by challenge_day"
                    ),
                    pid,
                )
            )
            .mappings()
            .all()
        )
        result = (
            (
                await s.execute(
                    text(
                        "select result_kind, revision, outcome, completion, rank_group from arena.results"
                        " where participant_id = :p order by created_at desc, revision desc limit 1"
                    ),
                    pid,
                )
            )
            .mappings()
            .first()
        )
        row = {k: v for k, v in p.items() if k != "id"}
        out.append({**row, "daily_credits": [dict(c) for c in credits], "result": dict(result) if result else None})
    return out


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
        await purge_user(s, uid)
    return len(ids)


async def purge_user(s: AsyncSession, uid, record_ledger: bool = True) -> None:
    """Hard-delete one account. D-077: the purge ledger records HMAC(id) first, so a restore can purge it again."""
    from project_next_api.modules.identity import purge_ledger
    from project_next_api.modules.social import service as social

    if record_ledger:
        await purge_ledger.record(s, uid)
    # E-CREW-5 / P-T17: leave every Crew first, so owners hand over and open challenges see a LEFT
    # participant. Finished results keep an unlinked row ("Former member", OD-10) via ON DELETE SET NULL.
    crews = (
        (
            await s.execute(
                text(
                    "select m.crew_id from social.crew_members m join social.crews c on c.id = m.crew_id"
                    " where m.user_id = :u and m.left_at is null and c.hidden_at is null"
                ),
                {"u": uid},
            )
        )
        .scalars()
        .all()
    )
    for crew_id in crews:
        await social.leave_crew(s, crew_id, uid, "ACCOUNT_DELETED")
    # Each participation gets its own random pseudonym (never derived from the user id), so rows from
    # different challenges can't be linked back together once the user link is gone (OD-10).
    parts = (await s.execute(text("select id from arena.participants where user_id = :u"), {"u": uid})).scalars().all()
    for pid in parts:
        await s.execute(
            text("update arena.participants set pseudonym = :n where id = :p and pseudonym is null"),
            {"n": f"former-{secrets.token_hex(8)}", "p": pid},
        )
    # Apple/Google grant revocation happens at request time (ADR-0006 §5); the DEV stub has nothing to revoke.
    await s.execute(text("delete from identity.users where id=:u"), {"u": uid})


# ------------------------------------------------------------------------------------- T-15 refresh tokens


def _token_hash(raw: str) -> str:
    import hashlib

    return hashlib.sha256(raw.encode()).hexdigest()


async def issue_refresh_token(s: AsyncSession, user_id, token_version: int, family_id=None) -> str:
    """A new opaque refresh token (only its SHA-256 is stored). A sign-in starts a family; a refresh continues it."""
    from project_next_api.core.config import get_settings

    raw = secrets.token_urlsafe(48)
    await s.execute(
        text(
            "insert into identity.sessions (id, user_id, refresh_token_hash, family_id, expires_at, token_version)"
            " values (:i, :u, :h, :f, :e, :tv)"
        ),
        {
            "i": uuid.uuid7(),
            "u": user_id,
            "h": _token_hash(raw),
            "f": family_id or uuid.uuid7(),
            "e": datetime.now(UTC) + timedelta(days=get_settings().refresh_token_days),
            "tv": token_version,
        },
    )
    return raw


class RefreshRejected(Exception):
    """The refresh token is unknown, expired, revoked or reused. `revoke_family` is set on reuse."""

    def __init__(self, reason: str, family_id=None):
        super().__init__(reason)
        self.reason = reason
        self.family_id = family_id


async def rotate_refresh_token(s: AsyncSession, raw: str) -> tuple:
    """Exchange a refresh token: (user_id, token_version, new raw token). Each token works once; presenting a
    rotated one again means it was copied, so the whole family is revoked (the caller commits that)."""
    row = (
        await s.execute(
            text(
                "select se.id, se.user_id, se.family_id, se.expires_at, se.revoked_at, se.rotated_at,"
                " se.token_version, u.token_version as user_tv, u.status"
                " from identity.sessions se join identity.users u on u.id = se.user_id"
                " where se.refresh_token_hash = :h"
            ),
            {"h": _token_hash(raw)},
        )
    ).one_or_none()
    if row is None:
        raise RefreshRejected("unknown")
    if row.rotated_at is not None:
        raise RefreshRejected("reused", row.family_id)
    if row.revoked_at is not None or row.status == "DELETED" or row.token_version != row.user_tv:
        raise RefreshRejected("revoked")
    if row.expires_at <= datetime.now(UTC):
        raise RefreshRejected("expired")
    # Atomic: of two parallel uses of one token, only one rotates it; the other counts as reuse.
    done = (
        await s.execute(
            text(
                "update identity.sessions set rotated_at = now() where id = :i and rotated_at is null"
                " and revoked_at is null returning id"
            ),
            {"i": row.id},
        )
    ).first()
    if done is None:
        raise RefreshRejected("reused", row.family_id)
    new = await issue_refresh_token(s, row.user_id, row.user_tv, row.family_id)
    return row.user_id, row.user_tv, new


async def revoke_family(s: AsyncSession, family_id) -> None:
    await s.execute(
        text("update identity.sessions set revoked_at = now() where family_id = :f and revoked_at is null"),
        {"f": family_id},
    )
