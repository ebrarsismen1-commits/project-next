"""Social service: Crew membership checks used by other modules (arena). ARCHITECTURE §2 rule 2:
other modules call these functions instead of reading social tables directly."""

import uuid

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.errors import ApiError


async def active_role(s: AsyncSession, crew_id: uuid.UUID | str, user_id: uuid.UUID) -> str | None:
    return (
        await s.execute(
            text(
                "select m.role from social.crew_members m join social.crews c on c.id = m.crew_id"
                " where m.crew_id = :c and m.user_id = :u and m.left_at is null and c.hidden_at is null"
            ),
            {"c": str(crew_id), "u": user_id},
        )
    ).scalar()


async def require_member(s: AsyncSession, crew_id: uuid.UUID | str, user_id: uuid.UUID) -> str:
    """Non-members get 404, never 403, so a Crew's existence isn't revealed (API_CONTRACT §2)."""
    role = await active_role(s, crew_id, user_id)
    if role is None:
        raise ApiError(404, "not_found", "Not found")
    return role


async def active_member_ids(s: AsyncSession, crew_id: uuid.UUID | str) -> list[uuid.UUID]:
    rows = await s.execute(
        text("select user_id from social.crew_members where crew_id = :c and left_at is null order by joined_at"),
        {"c": str(crew_id)},
    )
    return [r[0] for r in rows]


async def blocked_either_way(s: AsyncSession, a: uuid.UUID, b: uuid.UUID) -> bool:
    return bool(
        (
            await s.execute(
                text(
                    "select 1 from social.blocks where (blocker_id = :a and blocked_id = :b)"
                    " or (blocker_id = :b and blocked_id = :a)"
                ),
                {"a": a, "b": b},
            )
        ).first()
    )


async def hidden_ids_for(s: AsyncSession, viewer: uuid.UUID) -> set[uuid.UUID]:
    """Users hidden from `viewer`: a block in either direction, or an account in its deletion window
    (deletion copy: "from today your Crews no longer see you"; cancelling brings the account back)."""
    rows = await s.execute(
        text(
            "select blocked_id from social.blocks where blocker_id = :v"
            " union select blocker_id from social.blocks where blocked_id = :v"
            " union select id from identity.users where status = 'PENDING_DELETION' and id <> :v"
        ),
        {"v": viewer},
    )
    return {r[0] for r in rows}


async def leave_crew(s: AsyncSession, crew_id, user_id, reason: str) -> None:
    """Leave (LEFT), removal (REMOVED) or account purge (ACCOUNT_DELETED): challenge invitations lapse (P-T5),
    open participations follow P-T17, and an owner hands the Crew to the longest-standing member."""
    role = await active_role(s, crew_id, user_id)
    if role is None:
        raise ApiError(404, "not_found", "Not found")
    await s.execute(
        text(
            "update social.crew_members set left_at = now(), left_reason = :r"
            " where crew_id = :c and user_id = :u and left_at is null"
        ),
        {"c": crew_id, "u": user_id, "r": reason},
    )
    # Challenge invitations for this Crew lapse (P-T5); arena participations follow P-T17 in the arena service.
    await s.execute(
        text(
            "update social.invitations set status = 'REVOKED', responded_at = now()"
            " where kind = 'CHALLENGE' and crew_id = :c and invitee_id = :u and status = 'PENDING'"
        ),
        {"c": crew_id, "u": user_id},
    )
    from project_next_api.modules.arena import service as arena

    await arena.on_crew_left(s, crew_id, user_id)
    if role == "OWNER":
        nxt = (
            await s.execute(
                text(
                    "select user_id from social.crew_members where crew_id = :c and left_at is null"
                    " order by joined_at limit 1"
                ),
                {"c": crew_id},
            )
        ).scalar()
        if nxt is None:
            await s.execute(text("update social.crews set hidden_at = now() where id = :c"), {"c": crew_id})
        else:
            await s.execute(
                text(
                    "update social.crew_members set role = 'OWNER'"
                    " where crew_id = :c and user_id = :u and left_at is null"
                ),
                {"c": crew_id, "u": nxt},
            )
