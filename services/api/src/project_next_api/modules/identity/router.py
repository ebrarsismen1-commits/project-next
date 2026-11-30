"""Identity API: DEV-ONLY sign-in stub, /me, consents, deletion, export."""

import hashlib
import secrets
import uuid
from datetime import UTC, datetime
from typing import Literal

from fastapi import APIRouter, Depends, Response
from pydantic import BaseModel, Field, field_validator
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.config import get_settings
from project_next_api.core.db import get_session
from project_next_api.core.errors import ApiError
from project_next_api.core.security import CurrentUser, current_user, is_minor, issue_access_token
from project_next_api.modules.identity import providers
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


async def _sign_in_or_create(s: AsyncSession, response: Response, provider: str, subject: str, body) -> dict:
    """Shared by the DEV stub and the real providers: existing identity → token; unknown → age gate (D-027)
    first, then the account. Under 16 stores nothing."""
    existing = await svc.find_identity(s, provider, subject)
    if existing:
        response.status_code = 200
        tv = (
            await s.execute(text("select token_version from identity.users where id=:u"), {"u": existing.id})
        ).scalar_one()
        return await _tokens(s, existing.id, tv, created=False)
    if not body.birth_year_month:
        raise ApiError(422, "age_gate_required", "Birth month and year are required to create an account")
    birth = svc.parse_birth_year_month(body.birth_year_month)
    region = svc.normalize_region(body.region)
    years = svc.min_age(region)
    if not svc.passes_age_gate(birth, years=years):
        # Nothing stored. D-081: the US gate (18+) has its own code so the app shows US copy.
        if years != svc.MIN_AGE_YEARS:
            raise ApiError(403, "age_gate_failed_region", f"You must be {years} or older to use this app in {region}")
        raise ApiError(403, "age_gate_failed", "You must be 16 or older to use this app")
    uid = await svc.create_account(
        s,
        provider,
        subject,
        birth,
        region=region,
        locale=body.locale,
        tz=body.timezone,
        display_name=body.display_name,
    )
    response.status_code = 201
    return await _tokens(s, uid, 0, created=True)


async def _tokens(s: AsyncSession, uid, tv: int, created: bool | None = None) -> dict:
    """T-15: every sign-in and refresh returns a short access token and a rotating refresh token."""
    out = {
        "access_token": issue_access_token(uid, tv),
        "expires_in": get_settings().access_token_minutes * 60,
        "refresh_token": await svc.issue_refresh_token(s, uid, tv),
        "refresh_expires_in": get_settings().refresh_token_days * 86400,
    }
    if created is not None:
        out["created"] = created
    return out


class RefreshIn(BaseModel):
    refresh_token: str = Field(min_length=20, max_length=200)


# Mounted with the Profile router (always on): the app refreshes whatever provider it signed in with.
@router.post("/auth/refresh", tags=["Auth"])
async def refresh(body: RefreshIn, s: AsyncSession = Depends(get_session, scope="function")):
    """Exchange a refresh token for a new access token and a new refresh token (the old one stops working).
    Reusing an old token revokes its whole family. Any rejection is 401 `refresh_invalid`: sign in again."""
    try:
        uid, tv, new = await svc.rotate_refresh_token(s, body.refresh_token)
    except svc.RefreshRejected as e:
        if e.family_id is not None:
            # Commit the revocation in its own transaction: the request's own session rolls back on the 401.
            from project_next_api.core.db import session_scope

            async with session_scope() as s2:
                await svc.revoke_family(s2, e.family_id)
        raise ApiError(401, "refresh_invalid", "Please sign in again") from None
    return {
        "access_token": issue_access_token(uid, tv),
        "expires_in": get_settings().access_token_minutes * 60,
        "refresh_token": new,
        "refresh_expires_in": get_settings().refresh_token_days * 86400,
    }


@dev_auth_router.post("/auth/dev")
async def dev_sign_in(body: DevSignIn, response: Response, s: AsyncSession = Depends(get_session, scope="function")):
    return await _sign_in_or_create(s, response, "DEV", body.subject, body)


# ---------------------------------------------------------------------------
# ADR-0006 Sign in with Apple / Google (T-3). Mounted only when a provider is enabled with its audiences
# (PN_AUTH_APPLE_ENABLED / PN_AUTH_GOOGLE_ENABLED). Off until the Founder's Apple / Google setup exists.
# ---------------------------------------------------------------------------
provider_auth_router = APIRouter(tags=["Auth"])
NONCE_TTL_MINUTES = 10


def _hash(v: str) -> str:
    return hashlib.sha256(v.encode()).hexdigest()


class ProviderSignIn(BaseModel):
    id_token: str = Field(min_length=1, max_length=8000)
    nonce: str = Field(min_length=1, max_length=200)  # the raw nonce /auth/nonce issued
    birth_year_month: str | None = None
    display_name: str | None = Field(default=None, max_length=30)
    locale: str = "en"
    timezone: str = "UTC"
    region: str = "TR"


@provider_auth_router.post("/auth/nonce", status_code=201)
async def issue_nonce(s: AsyncSession = Depends(get_session, scope="function")):
    """Single-use, 10 minutes. The app passes SHA-256(nonce) to Apple / Google; only that hash is stored."""
    raw = secrets.token_urlsafe(32)
    await s.execute(
        text("delete from identity.auth_nonces where created_at < now() - make_interval(mins => :m)"),
        {"m": NONCE_TTL_MINUTES * 6},
    )
    await s.execute(text("insert into identity.auth_nonces (nonce_hash) values (:h)"), {"h": _hash(raw)})
    return {"nonce": raw, "expires_in": NONCE_TTL_MINUTES * 60}


async def _provider_sign_in(provider: str, body: ProviderSignIn, response: Response, s, verifier) -> dict:
    claims = await verify_provider_token(s, verifier, provider, body.id_token, body.nonce)
    # Identity is the provider's stable subject, never the email (ADR-0006 §4: no merge by email).
    return await _sign_in_or_create(s, response, provider.upper(), claims.sub, body)


# Two explicit paths (not /auth/{provider}), so /auth/dev can never be matched here.
@provider_auth_router.post("/auth/apple")
async def apple_sign_in(
    body: ProviderSignIn,
    response: Response,
    s: AsyncSession = Depends(get_session, scope="function"),
    verifier: providers.IdTokenVerifier = Depends(providers.get_verifier),
):
    return await _provider_sign_in("apple", body, response, s, verifier)


@provider_auth_router.post("/auth/google")
async def google_sign_in(
    body: ProviderSignIn,
    response: Response,
    s: AsyncSession = Depends(get_session, scope="function"),
    verifier: providers.IdTokenVerifier = Depends(providers.get_verifier),
):
    return await _provider_sign_in("google", body, response, s, verifier)


def provider_enabled(provider: str) -> bool:
    settings = get_settings()
    return settings.auth_apple_enabled if provider == "apple" else settings.auth_google_enabled


async def verify_provider_token(
    s: AsyncSession, verifier: providers.IdTokenVerifier, provider: str, id_token: str, nonce: str
) -> providers.IdClaims:
    """Signature + claims (verifier), then the single-use nonce we issued (replay protection)."""
    if not provider_enabled(provider):
        raise ApiError(404, "not_found", "Not found")
    try:
        claims = verifier.verify(provider, id_token)
    except providers.InvalidIdToken as e:
        raise ApiError(401, "invalid_id_token", "Sign-in could not be verified") from e
    nonce_hash = _hash(nonce)
    if claims.nonce != nonce_hash:
        raise ApiError(401, "invalid_nonce", "Sign-in could not be verified")
    used = (
        await s.execute(
            text(
                "update identity.auth_nonces set used_at=now() where nonce_hash=:h and used_at is null"
                " and created_at > now() - make_interval(mins => :m) returning nonce_hash"
            ),
            {"h": nonce_hash, "m": NONCE_TTL_MINUTES},
        )
    ).scalar_one_or_none()
    if used is None:  # unknown, expired or already used
        raise ApiError(401, "invalid_nonce", "Sign-in could not be verified")
    return claims


@router.get("/me")
async def get_me(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")):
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
async def update_me(
    body: MeUpdate, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    fields = body.model_dump(exclude_none=True)
    if "data_region" in fields:
        fields["data_region"] = region = svc.normalize_region(fields["data_region"])
        # D-081: a 16-17 account cannot move into a region with a higher minimum age (US 18+).
        birth = (
            await s.execute(text("select birth_year_month from identity.users where id=:u"), {"u": u.id})
        ).scalar_one()
        if not svc.passes_age_gate(birth, years=svc.min_age(region)):
            raise ApiError(403, "age_gate_failed_region", f"You must be {svc.min_age(region)} or older in {region}")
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
async def list_consents(
    u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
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
    body: ConsentChange,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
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
async def export(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")):
    return await svc.export_user(s, u.id)


class DeletionRequest(BaseModel):
    # ADR-0006 §5 re-authentication: a fresh provider sign-in (provider + id_token + the nonce /auth/nonce issued).
    provider: Literal["apple", "google"] | None = None
    id_token: str | None = Field(default=None, max_length=8000)
    nonce: str | None = Field(default=None, max_length=200)
    # DEV stub only (local/test with PN_DEV_AUTH_ENABLED): the DEV subject stands in for the provider sign-in.
    reauth_subject: str | None = None
    export_requested: bool = False


@router.post("/me/deletion", status_code=202)
async def request_deletion(
    body: DeletionRequest,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
    verifier: providers.IdTokenVerifier = Depends(providers.get_verifier),
):
    if body.provider and body.id_token and body.nonce:
        claims = await verify_provider_token(s, verifier, body.provider, body.id_token, body.nonce)
        provider, subject = body.provider.upper(), claims.sub
    elif body.reauth_subject and get_settings().dev_auth_enabled:
        provider, subject = "DEV", body.reauth_subject
    else:
        raise ApiError(401, "reauth_failed", "Please sign in again to confirm")
    ok = (
        await s.execute(
            text("select 1 from identity.user_identities where user_id=:u and provider=:p and provider_subject=:sub"),
            {"u": u.id, "p": provider, "sub": subject},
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
async def cancel_deletion(
    u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    if u.status != "PENDING_DELETION":
        raise ApiError(409, "invalid_state", "No deletion in progress")
    await s.execute(
        text("update identity.users set status='ACTIVE', deletion_requested_at=null, purge_after=null where id=:u"),
        {"u": u.id},
    )
    return Response(status_code=204)
