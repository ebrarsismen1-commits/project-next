"""Crews: create, invite (code / link), join, leave, roles, reactions, report and block.

No chat or free text between members (R-022). Discovery is invite-only: there is no search or
public listing of Crews or profiles (R-MIN-1, PRIVACY §7). Invite codes are stored only as a hash.
"""

import hashlib
import secrets
import uuid
from datetime import UTC, datetime, timedelta
from typing import Literal

from fastapi import APIRouter, Depends, Response
from pydantic import BaseModel, Field, field_validator
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.db import get_session
from project_next_api.core.errors import ApiError
from project_next_api.core.security import CurrentUser, current_user
from project_next_api.modules.social import service as svc

router = APIRouter(tags=["Social"])

INVITE_TTL = timedelta(days=7)
CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"  # no 0/O/1/I
INVITE_BASE_URL = "https://projectnext.app/join/"


def _hash(code: str) -> str:
    return hashlib.sha256(code.strip().upper().encode()).hexdigest()


def _clean_name(v: str) -> str:
    v = " ".join(v.split())
    low = v.lower()
    if len(v) < 3 or "http" in low or "www." in low or "://" in low:
        raise ValueError("name_invalid")
    return v


class CrewIn(BaseModel):
    name: str = Field(min_length=1, max_length=40)

    @field_validator("name")
    @classmethod
    def _name(cls, v: str) -> str:
        return _clean_name(v)


async def _crew_out(s: AsyncSession, crew_id, viewer: uuid.UUID) -> dict:
    r = (
        await s.execute(
            text(
                "select c.id, c.name, c.max_members, m.role,"
                " (select count(*) from social.crew_members x where x.crew_id = c.id and x.left_at is null) n"
                " from social.crews c join social.crew_members m on m.crew_id = c.id"
                " where c.id = :c and m.user_id = :u and m.left_at is null and c.hidden_at is null"
            ),
            {"c": str(crew_id), "u": viewer},
        )
    ).one_or_none()
    if r is None:
        raise ApiError(404, "not_found", "Not found")
    return {"id": str(r.id), "name": r.name, "member_count": r.n, "max_members": r.max_members, "role": r.role}


@router.get("/crews")
async def list_my_crews(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    rows = await s.execute(
        text(
            "select c.id from social.crews c join social.crew_members m on m.crew_id = c.id"
            " where m.user_id = :u and m.left_at is null and c.hidden_at is null order by m.joined_at"
        ),
        {"u": u.id},
    )
    return [await _crew_out(s, r.id, u.id) for r in rows]


@router.post("/crews", status_code=201)
async def create_crew(body: CrewIn, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    cid = uuid.uuid7()
    await s.execute(
        text("insert into social.crews (id, name, created_by) values (:i, :n, :u)"),
        {"i": cid, "n": body.name, "u": u.id},
    )
    await s.execute(
        text("insert into social.crew_members (crew_id, user_id, role) values (:c, :u, 'OWNER')"),
        {"c": cid, "u": u.id},
    )
    return await _crew_out(s, cid, u.id)


@router.get("/crews/{crew_id}")
async def get_crew(crew_id: uuid.UUID, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    return await _crew_out(s, crew_id, u.id)


@router.patch("/crews/{crew_id}")
async def rename_crew(
    crew_id: uuid.UUID, body: CrewIn, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)
):
    if await svc.require_member(s, crew_id, u.id) != "OWNER":
        raise ApiError(403, "not_owner", "Only the Crew owner can do this")
    await s.execute(
        text("update social.crews set name = :n, updated_at = now() where id = :c"), {"n": body.name, "c": crew_id}
    )
    return await _crew_out(s, crew_id, u.id)


@router.get("/crews/{crew_id}/members")
async def list_crew_members(
    crew_id: uuid.UUID, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)
):
    await svc.require_member(s, crew_id, u.id)
    hidden = await svc.hidden_ids_for(s, u.id)
    rows = await s.execute(
        text(
            "select m.user_id, m.role, m.joined_at, u.display_name from social.crew_members m"
            " join identity.users u on u.id = m.user_id"
            " where m.crew_id = :c and m.left_at is null and u.status = 'ACTIVE' order by m.joined_at"
        ),
        {"c": crew_id},
    )
    out = []
    for r in rows:
        if r.user_id in hidden:
            continue
        name = (r.display_name or "").strip()
        out.append(
            {
                "user_id": str(r.user_id),
                "display_name": name or None,
                "initials": "".join(w[0] for w in name.split()[:2]).upper() or None,
                "role": r.role,
                "is_me": r.user_id == u.id,
            }
        )
    return out  # no health, nutrition or age fields (PublicProfile)


async def _leave(s: AsyncSession, crew_id, user_id, reason: str) -> None:
    role = await svc.active_role(s, crew_id, user_id)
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


@router.post("/crews/{crew_id}/leave", status_code=204)
async def leave_crew(
    crew_id: uuid.UUID, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)
):
    await _leave(s, crew_id, u.id, "LEFT")
    return Response(status_code=204)


@router.delete("/crews/{crew_id}/members/{user_id}", status_code=204)
async def remove_member(
    crew_id: uuid.UUID,
    user_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session),
):
    if await svc.require_member(s, crew_id, u.id) != "OWNER":
        raise ApiError(403, "not_owner", "Only the Crew owner can do this")
    if user_id == u.id:
        raise ApiError(422, "cannot_remove_self", "Use leave instead")
    await _leave(s, crew_id, user_id, "REMOVED")
    return Response(status_code=204)


class OwnerIn(BaseModel):
    user_id: uuid.UUID


@router.post("/crews/{crew_id}/owner")
async def transfer_owner(
    crew_id: uuid.UUID, body: OwnerIn, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)
):
    if await svc.require_member(s, crew_id, u.id) != "OWNER":
        raise ApiError(403, "not_owner", "Only the Crew owner can do this")
    if body.user_id == u.id or await svc.active_role(s, crew_id, body.user_id) is None:
        raise ApiError(422, "invalid_target", "Not a member of this Crew")
    await s.execute(
        text("update social.crew_members set role = 'MEMBER' where crew_id = :c and user_id = :u and left_at is null"),
        {"c": crew_id, "u": u.id},
    )
    await s.execute(
        text("update social.crew_members set role = 'OWNER' where crew_id = :c and user_id = :u and left_at is null"),
        {"c": crew_id, "u": body.user_id},
    )
    return await _crew_out(s, crew_id, u.id)


# ---- invitations ---------------------------------------------------------------
class InviteIn(BaseModel):
    invitee_user_id: uuid.UUID | None = None


@router.post("/crews/{crew_id}/invitations", status_code=201)
async def create_invitation(
    crew_id: uuid.UUID,
    body: InviteIn | None = None,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session),
):
    """A code / link any member can share privately. The code is shown once and stored only as a hash."""
    await svc.require_member(s, crew_id, u.id)
    crew = (await s.execute(text("select max_members from social.crews where id = :c"), {"c": crew_id})).one()
    code = "".join(secrets.choice(CODE_ALPHABET) for _ in range(8))
    iid = uuid.uuid7()
    expires = datetime.now(UTC) + INVITE_TTL
    await s.execute(
        text(
            "insert into social.invitations (id, kind, crew_id, inviter_id, invitee_id, token_hash, max_uses,"
            " expires_at) values (:i, 'CREW', :c, :u, :inv, :h, :m, :e)"
        ),
        {
            "i": iid,
            "c": crew_id,
            "u": u.id,
            "inv": body.invitee_user_id if body else None,
            "h": _hash(code),
            "m": crew.max_members,
            "e": expires,
        },
    )
    return {"id": str(iid), "code": code, "url": INVITE_BASE_URL + code, "expires_at": expires.isoformat()}


async def _crew_invite_by_code(s: AsyncSession, code: str):
    inv = (
        await s.execute(
            text(
                "select i.*, c.name crew_name, c.max_members, c.hidden_at from social.invitations i"
                " join social.crews c on c.id = i.crew_id where i.kind = 'CREW' and i.token_hash = :h for update of i"
            ),
            {"h": _hash(code)},
        )
    ).one_or_none()
    if inv is None:
        raise ApiError(404, "not_found", "Not found")
    if (
        inv.status != "PENDING"
        or inv.expires_at <= datetime.now(UTC)
        or inv.hidden_at is not None
        or (inv.max_uses is not None and inv.uses >= inv.max_uses)
    ):
        raise ApiError(410, "not_joinable", "This invitation is no longer valid")
    return inv


@router.get("/invitations/{code}")
async def preview_invitation(code: str, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    """What the joiner sees before accepting: Crew name and size only."""
    inv = await _crew_invite_by_code(s, code)
    n = len(await svc.active_member_ids(s, inv.crew_id))
    already = await svc.active_role(s, inv.crew_id, u.id) is not None
    return {"crew_id": str(inv.crew_id), "crew_name": inv.crew_name, "member_count": n, "already_member": already}


@router.post("/invitations/{code}/accept")
async def accept_crew_invitation(
    code: str, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)
):
    """`acceptInvitation`: a Crew code, or a challenge invitation id (uuid) from the Arena list."""
    try:
        inv_id = uuid.UUID(code)
    except ValueError:
        inv_id = None
    if inv_id is not None:
        ch = (
            await s.execute(
                text("select challenge_id from social.invitations where id=:i and kind='CHALLENGE' and invitee_id=:u"),
                {"i": inv_id, "u": u.id},
            )
        ).scalar()
        if ch is None:
            raise ApiError(404, "not_found", "Not found")
        from project_next_api.modules.arena.router import accept_challenge

        return await accept_challenge(s, ch, u)
    inv = await _crew_invite_by_code(s, code)
    if inv.invitee_id is not None and inv.invitee_id != u.id:
        raise ApiError(404, "not_found", "Not found")
    if await svc.active_role(s, inv.crew_id, u.id) is not None:
        return await _crew_out(s, inv.crew_id, u.id)
    members = await svc.active_member_ids(s, inv.crew_id)
    if len(members) >= inv.max_members:
        raise ApiError(409, "crew_full", "This Crew is full")
    if inv.inviter_id and await svc.blocked_either_way(s, u.id, inv.inviter_id):
        raise ApiError(404, "not_found", "Not found")
    await s.execute(
        text("insert into social.crew_members (crew_id, user_id, role) values (:c, :u, 'MEMBER')"),
        {"c": inv.crew_id, "u": u.id},
    )
    await s.execute(
        text(
            "update social.invitations set uses = uses + 1,"
            " status = case when invitee_id is not null then 'ACCEPTED' else status end,"
            " responded_at = now() where id = :i"
        ),
        {"i": inv.id},
    )
    from project_next_api.modules.arena import service as arena

    await arena.on_crew_joined(s, inv.crew_id, u.id)  # P-T1: invitations to joinable challenges
    return await _crew_out(s, inv.crew_id, u.id)


@router.delete("/crews/{crew_id}/invitations/{invitation_id}", status_code=204)
async def revoke_invitation(
    crew_id: uuid.UUID,
    invitation_id: uuid.UUID,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session),
):
    role = await svc.require_member(s, crew_id, u.id)
    res = await s.execute(
        text(
            "update social.invitations set status = 'REVOKED', responded_at = now()"
            " where id = :i and crew_id = :c and kind = 'CREW' and status = 'PENDING'"
            " and (inviter_id = :u or :owner)"
        ),
        {"i": invitation_id, "c": crew_id, "u": u.id, "owner": role == "OWNER"},
    )
    if res.rowcount == 0:
        raise ApiError(404, "not_found", "Not found")
    return Response(status_code=204)


# ---- reactions (fixed set, R-022) ------------------------------------------------
class ReactionIn(BaseModel):
    target_type: Literal["CHALLENGE_PROGRESS", "BADGE", "FEED_EVENT"]
    target_id: uuid.UUID
    kind: Literal["CHEER", "FIRE", "CLAP", "STRONG"]


FEED_NS = uuid.UUID("6f1b7c1e-4a0e-4b8e-9a51-2a3f0c4d5e60")


@router.get("/crews/{crew_id}/feed")
async def crew_feed(crew_id: uuid.UUID, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    """System events only (Brand §6, R-022): joined, challenge started/ended, reached par, Crew Goal reached.
    Derived from existing rows; there is no compose endpoint. Each item carries fixed-set reaction counts."""
    await svc.require_member(s, crew_id, u.id)
    hidden = await svc.hidden_ids_for(s, u.id)
    rows = await s.execute(
        text(
            "select 'JOINED' kind, m.joined_at at, m.user_id who, null::uuid challenge_id, null::text challenge_name"
            " from social.crew_members m where m.crew_id = :c"
            " union all select case e.transition when 'C-T4' then 'CHALLENGE_STARTED' else 'CHALLENGE_ENDED' end,"
            " e.occurred_at, null, ch.id, ch.name from arena.challenge_events e"
            " join arena.challenges ch on ch.id = e.challenge_id where ch.crew_id = :c and e.transition in ('C-T4','C-T13')"
            " union all select case when r.outcome = 'REACHED' then 'CREW_GOAL_REACHED' else 'REACHED_PAR' end,"
            " r.created_at, p.user_id, ch.id, ch.name from arena.results r"
            " join arena.participants p on p.id = r.participant_id join arena.challenges ch on ch.id = r.challenge_id"
            " where ch.crew_id = :c and r.result_kind = 'FINAL' and r.outcome in ('GOAL_MET','ON_TARGET')"
            " union all select 'CREW_GOAL_REACHED', cr.created_at, null, ch.id, ch.name from arena.challenge_results cr"
            " join arena.challenges ch on ch.id = cr.challenge_id"
            " where ch.crew_id = :c and cr.result_kind = 'FINAL' and cr.outcome = 'REACHED'"
            " order by 2 desc limit 50"
        ),
        {"c": crew_id},
    )
    items = [r for r in rows.all() if r.who not in hidden]
    names = {}
    ids = [r.who for r in items if r.who]
    if ids:
        names = {
            r.id: (r.display_name or "").strip()
            for r in await s.execute(text("select id, display_name from identity.users where id = any(:i)"), {"i": ids})
        }
    out = []
    for r in items:
        eid = uuid.uuid5(FEED_NS, f"{crew_id}:{r.kind}:{r.who}:{r.challenge_id}:{r.at.isoformat()}")
        counts = {
            k: n
            for k, n in await s.execute(
                text(
                    "select kind, count(*) from social.reactions where target_type='FEED_EVENT' and target_id=:t"
                    " group by kind"
                ),
                {"t": eid},
            )
        }
        mine = [
            x[0]
            for x in await s.execute(
                text(
                    "select kind from social.reactions where target_type='FEED_EVENT' and target_id=:t and user_id=:u"
                ),
                {"t": eid, "u": u.id},
            )
        ]
        out.append(
            {
                "id": str(eid),
                "kind": r.kind,
                "at": r.at.isoformat(),
                "name": names.get(r.who) if r.who else None,
                "is_me": r.who == u.id,
                "challenge_id": str(r.challenge_id) if r.challenge_id else None,
                "challenge_name": r.challenge_name,
                "reactions": counts,
                "my_reactions": mine,
            }
        )
    return out


@router.post("/crews/{crew_id}/reactions", status_code=201)
async def add_reaction(
    crew_id: uuid.UUID, body: ReactionIn, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)
):
    await svc.require_member(s, crew_id, u.id)
    await s.execute(
        text(
            "insert into social.reactions (id, crew_id, target_type, target_id, user_id, kind)"
            " values (:i, :c, :t, :ti, :u, :k) on conflict do nothing"
        ),
        {"i": uuid.uuid7(), "c": crew_id, "t": body.target_type, "ti": body.target_id, "u": u.id, "k": body.kind},
    )
    return {"target_type": body.target_type, "target_id": str(body.target_id), "kind": body.kind}


# ---- block and report ------------------------------------------------------------
class BlockIn(BaseModel):
    user_id: uuid.UUID


@router.post("/blocks", status_code=204)
async def block_user(body: BlockIn, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    if body.user_id == u.id:
        raise ApiError(422, "invalid_target", "Cannot block yourself")
    await s.execute(
        text("insert into social.blocks (blocker_id, blocked_id) values (:a, :b) on conflict do nothing"),
        {"a": u.id, "b": body.user_id},
    )
    return Response(status_code=204)


@router.delete("/blocks/{user_id}", status_code=204)
async def unblock_user(
    user_id: uuid.UUID, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)
):
    await s.execute(
        text("delete from social.blocks where blocker_id = :a and blocked_id = :b"), {"a": u.id, "b": user_id}
    )
    return Response(status_code=204)


@router.get("/blocks")
async def list_blocks(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    rows = await s.execute(
        text(
            "select b.blocked_id, u.display_name from social.blocks b join identity.users u on u.id = b.blocked_id"
            " where b.blocker_id = :a order by b.created_at"
        ),
        {"a": u.id},
    )
    return [{"user_id": str(r.blocked_id), "display_name": r.display_name} for r in rows]


class ReportIn(BaseModel):
    target_type: Literal["PROFILE", "CREW_NAME", "CHALLENGE_NAME", "DISPUTE_NOTE"]
    target_id: uuid.UUID
    reason: Literal["HARASSMENT", "SPAM", "INAPPROPRIATE", "CHEATING", "OTHER"]
    note: str | None = Field(default=None, max_length=500)  # private to moderation, never shown to members
    anonymous: bool = False


@router.post("/reports", status_code=202)
async def create_report(body: ReportIn, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    """Fixed reasons only, no free text. A repeated report on the same target is a no-op (202 either way)."""
    if body.target_type == "CREW_NAME":
        await svc.require_member(s, body.target_id, u.id)
    elif body.target_type == "PROFILE":
        shared = (
            await s.execute(
                text(
                    "select 1 from social.crew_members a join social.crew_members b on a.crew_id = b.crew_id"
                    " where a.user_id = :me and b.user_id = :t and a.left_at is null and b.left_at is null limit 1"
                ),
                {"me": u.id, "t": body.target_id},
            )
        ).first()
        if not shared:
            raise ApiError(404, "not_found", "Not found")
    await s.execute(
        text(
            "insert into moderation.reports (id, reporter_id, target_type, target_id, reason, note, anonymous)"
            " values (:i, :u, :t, :ti, :r, :n, :a) on conflict do nothing"
        ),
        {
            "i": uuid.uuid7(),
            "u": u.id,
            "t": body.target_type,
            "ti": body.target_id,
            "r": body.reason,
            "n": body.note,
            "a": body.anonymous,
        },
    )
    return Response(status_code=202)
