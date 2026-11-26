"""Identity API: DEV-ONLY sign-in stub, /me, consents, deletion, export."""

import uuid
from datetime import UTC, datetime
from typing import Literal

from fastapi import APIRouter, Depends, Response
from pydantic import BaseModel, Field, field_validator
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.db import get_session
from project_next_api.core.errors import ApiError
from project_next_api.core.security import CurrentUser, current_user, is_minor, issue_access_token
from project_next_api.modules.identity import service as svc

router = APIRouter(tags=["Profile"])

# ---------------------------------------------------------------------------
# DEV-ONLY sign-in stub. Stands in for Sign in with Apple / Google until
# ADR-0006 is approved and the provider consoles are configured (Founder action).
# Mounted only when PN_DEV_AUTH_ENABLED=true AND environment is local/test
# (Settings refuses any other combination at startup).
# ---------------------------------------------------------------------------
dev_auth_router = APIRouter(tags=["Auth (DEV ONLY)"])


class DevSignIn(BaseModel):
    subject: str = Field(min_length=1, max_length=64)
    birth_year_month: str | None = None
    display_name: str | None = Field(default=None, max_length=30)
    locale: str = "en"
    timezone: str = "UTC"
    region: str = "TR"


@dev_auth_router.post("/auth/dev")
async def dev_sign_in(body: DevSignIn, response: Response, s: AsyncSession = Depends(get_session)):
    existing = await svc.find_identity(s, "DEV", body.subject)
    if existing:
        response.status_code = 200
        tv = (
            await s.execute(text("select token_version from identity.users where id=:u"), {"u": existing.id})
        ).scalar_one()
        return {"access_token": issue_access_token(existing.id, tv), "expires_in": 900, "created": False}
    if not body.birth_year_month:
        raise ApiError(422, "age_gate_required", "Birth month and year are required to create an account")
    birth = svc.parse_birth_year_month(body.birth_year_month)
    if not svc.passes_age_gate(birth):
        raise ApiError(403, "age_gate_failed", "You must be 16 or older to use this app")  # nothing stored
    uid = await svc.create_account(
        s,
        "DEV",
        body.subject,
        birth,
        region=body.region,
        locale=body.locale,
        tz=body.timezone,
        display_name=body.display_name,
    )
    response.status_code = 201
    return {"access_token": issue_access_token(uid), "expires_in": 900, "created": True}


@router.get("/me")
async def get_me(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    r = (await s.execute(text("select * from identity.users where id=:u"), {"u": u.id})).one()
    name = (r.display_name or "").strip()
    initials = "".join(w[0] for w in name.split()[:2]).upper() or None
    return {
        "id": str(r.id),
        "display_name": r.display_name,
        "initials": initials,
        "locale": r.locale,
        "timezone": r.timezone,
        "data_region": r.data_region,
        "is_minor": is_minor(r.birth_year_month),
        "status": r.status,
        "purge_after": r.purge_after.isoformat() if r.purge_after else None,
        "member_since": r.created_at.date().isoformat(),
        "units": r.units,
        "digit_style": r.digit_style,
        "sport_shortcuts": list(r.sport_shortcuts),
        "onboarding_done": r.onboarding_done,
    }


Sport = Literal["walking", "running", "cycling", "swimming", "strength", "pilates_yoga", "team", "other"]


class MeUpdate(BaseModel):
    display_name: str | None = Field(default=None, min_length=1, max_length=30)
    locale: str | None = None
    timezone: str | None = None
    data_region: str | None = None
    # S-015 / S-016 (no weight, height or body goals by design)
    units: Literal["metric", "imperial"] | None = None
    digit_style: Literal["western", "eastern"] | None = None
    sport_shortcuts: list[Sport] | None = Field(default=None, max_length=8)
    onboarding_done: bool | None = None

    @field_validator("display_name")
    @classmethod
    def _strip(cls, v: str | None) -> str | None:
        if v is not None and not v.strip():
            raise ValueError("display_name must not be blank")
        return v.strip() if v is not None else v


@router.patch("/me")
async def update_me(body: MeUpdate, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    fields = body.model_dump(exclude_none=True)
    for k, v in fields.items():
        if k == "sport_shortcuts":
            v = sorted(set(v))
        # k is one of MeUpdate's declared fields, never user input.
        await s.execute(text(f"update identity.users set {k}=:v, updated_at=now() where id=:u"), {"v": v, "u": u.id})
    return await get_me(u, s)


class ConsentChange(BaseModel):
    purpose: str
    granted: bool
    notice_version: str


@router.get("/me/consents")
async def list_consents(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    rows = (
        await s.execute(
            text(
                "select distinct on (purpose) purpose, granted, notice_version, created_at from identity.consents"
                " where user_id=:u order by purpose, created_at desc"
            ),
            {"u": u.id},
        )
    ).all()
    return [
        {
            "purpose": r.purpose,
            "granted": r.granted,
            "notice_version": r.notice_version,
            "changed_at": r.created_at.isoformat(),
        }
        for r in rows
    ]


@router.post("/me/consents", status_code=201)
async def record_consent(
    body: ConsentChange, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)
):
    region = (await s.execute(text("select data_region from identity.users where id=:u"), {"u": u.id})).scalar_one()
    await s.execute(
        text(
            "insert into identity.consents (id, user_id, purpose, granted, notice_version, region)"
            " values (:i,:u,:p,:g,:v,:r)"
        ),
        {"i": uuid.uuid7(), "u": u.id, "p": body.purpose, "g": body.granted, "v": body.notice_version, "r": region},
    )
    return {"purpose": body.purpose, "granted": body.granted}


@router.post("/me/exports")
async def export(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    return await svc.export_user(s, u.id)


class DeletionRequest(BaseModel):
    reauth_subject: str  # DEV stub re-auth; real flow uses a fresh provider token (ADR-0006 §5)
    export_requested: bool = False


@router.post("/me/deletion", status_code=202)
async def request_deletion(
    body: DeletionRequest, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)
):
    ok = (
        await s.execute(
            text("select 1 from identity.user_identities where user_id=:u and provider_subject=:sub"),
            {"u": u.id, "sub": body.reauth_subject},
        )
    ).first()
    if not ok:
        raise ApiError(401, "reauth_failed", "Please sign in again to confirm")
    exported = await svc.export_user(s, u.id) if body.export_requested else None
    purge_after = datetime.now(UTC) + svc.DELETION_WINDOW
    await s.execute(
        text(
            "update identity.users set status='PENDING_DELETION', deletion_requested_at=now(), purge_after=:p,"
            " token_version = token_version + 1 where id=:u"
        ),
        {"p": purge_after, "u": u.id},
    )
    await s.execute(
        text("update identity.sessions set revoked_at=now() where user_id=:u and revoked_at is null"), {"u": u.id}
    )
    return {"purge_after": purge_after.isoformat(), "export": exported}


@router.delete("/me/deletion", status_code=204)
async def cancel_deletion(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session)):
    if u.status != "PENDING_DELETION":
        raise ApiError(409, "invalid_state", "No deletion in progress")
    await s.execute(
        text("update identity.users set status='ACTIVE', deletion_requested_at=null, purge_after=null where id=:u"),
        {"u": u.id},
    )
    return Response(status_code=204)
