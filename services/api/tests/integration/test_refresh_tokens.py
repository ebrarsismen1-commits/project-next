"""T-15 refresh tokens (ADR-0006, ARCHITECTURE §4): every sign-in returns one; /auth/refresh rotates it; reuse
revokes the family; expiry and a deletion request (D-066) end it; unknown tokens get 401."""

from sqlalchemy import text

from project_next_api.core.db import session_scope

BODY = {"birth_year_month": "1995-06", "locale": "en", "timezone": "UTC", "region": "TR"}


async def _sign_in(client, subject: str) -> dict:
    r = await client.post("/auth/dev", json={"subject": subject, **BODY})
    assert r.status_code in (200, 201), r.text
    return r.json()


async def _refresh(client, token: str):
    return await client.post("/auth/refresh", json={"refresh_token": token})


async def test_new_and_existing_sign_in_return_a_refresh_token_stored_as_hash(client):
    new = await _sign_in(client, "rt-new")
    again = await _sign_in(client, "rt-new")
    assert new["created"] is True and again["created"] is False
    for r in (new, again):
        assert len(r["refresh_token"]) >= 40 and r["refresh_expires_in"] == 30 * 86400
        assert r["expires_in"] == 15 * 60
    async with session_scope() as s:
        rows = (await s.execute(text("select refresh_token_hash from identity.sessions"))).scalars().all()
    assert new["refresh_token"] not in rows and len(rows) == 2 and all(len(h) == 64 for h in rows)


async def test_rotation_gives_new_tokens_that_work(client):
    t = await _sign_in(client, "rt-rotate")
    r = await _refresh(client, t["refresh_token"])
    assert r.status_code == 200
    body = r.json()
    assert body["refresh_token"] != t["refresh_token"]
    me = await client.get("/me", headers={"Authorization": f"Bearer {body['access_token']}"})
    assert me.status_code == 200
    # The new one rotates again; the chain keeps working.
    assert (await _refresh(client, body["refresh_token"])).status_code == 200


async def test_reuse_revokes_the_whole_family(client):
    t = await _sign_in(client, "rt-reuse")
    first = (await _refresh(client, t["refresh_token"])).json()
    stolen = await _refresh(client, t["refresh_token"])  # the old token again
    assert stolen.status_code == 401 and stolen.json()["code"] == "refresh_invalid"
    # The legitimate newer token is revoked too.
    assert (await _refresh(client, first["refresh_token"])).status_code == 401
    # Another sign-in (another family) is unaffected.
    other = await _sign_in(client, "rt-reuse")
    assert (await _refresh(client, other["refresh_token"])).status_code == 200


async def test_expired_token_refused(client):
    t = await _sign_in(client, "rt-expired")
    async with session_scope() as s:
        await s.execute(text("update identity.sessions set expires_at = now() - interval '1 minute'"))
    r = await _refresh(client, t["refresh_token"])
    assert r.status_code == 401 and r.json()["code"] == "refresh_invalid"


async def test_expiry_slides_with_rotation(client):
    t = await _sign_in(client, "rt-slide")
    async with session_scope() as s:
        await s.execute(text("update identity.sessions set expires_at = now() + interval '1 day'"))
    new = (await _refresh(client, t["refresh_token"])).json()
    async with session_scope() as s:
        left = (
            await s.execute(
                text("select extract(epoch from expires_at - now()) from identity.sessions where rotated_at is null")
            )
        ).scalar_one()
    assert left > 29 * 86400 and new["refresh_expires_in"] == 30 * 86400


async def test_deletion_request_revokes_refresh_tokens(client):
    t = await _sign_in(client, "rt-delete")
    h = {"Authorization": f"Bearer {t['access_token']}"}
    r = await client.post("/me/deletion", headers=h, json={"reauth_subject": "rt-delete"})
    assert r.status_code == 202
    assert (await _refresh(client, t["refresh_token"])).status_code == 401


async def test_token_version_bump_alone_revokes(client):
    t = await _sign_in(client, "rt-tv")
    async with session_scope() as s:
        await s.execute(text("update identity.users set token_version = token_version + 1"))
    assert (await _refresh(client, t["refresh_token"])).status_code == 401


async def test_unknown_token_401(client):
    r = await _refresh(client, "x" * 64)
    assert r.status_code == 401 and r.json()["code"] == "refresh_invalid"
    assert (await _refresh(client, "abc")).status_code == 422
