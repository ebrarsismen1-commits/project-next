"""T-3 / ADR-0006: Sign in with Apple and Google behind config, against local doubles (no provider accounts)."""

import hashlib
import json
from datetime import UTC, datetime, timedelta

import pytest
from httpx import ASGITransport, AsyncClient

from project_next_api.core.config import Settings, get_settings
from project_next_api.modules.identity import providers


class FakeVerifier:
    """Local double for the provider's signed ID token: the 'token' is the JSON of its claims."""

    def verify(self, provider: str, token: str) -> providers.IdClaims:
        c = json.loads(token)
        if c.get("bad"):
            raise providers.InvalidIdToken("signature")
        return providers.IdClaims(sub=c["sub"], nonce=c.get("nonce"), email=c.get("email"))


@pytest.fixture
async def pclient(monkeypatch):
    from project_next_api.core.db import dispose_engine
    from project_next_api.main import create_app

    monkeypatch.setenv("PN_DEV_AUTH_ENABLED", "false")  # what production looks like: no DEV stub
    monkeypatch.setenv("PN_AUTH_APPLE_ENABLED", "true")
    monkeypatch.setenv("PN_AUTH_APPLE_AUDIENCES", '["dev.projectnext.app"]')
    monkeypatch.setenv("PN_AUTH_GOOGLE_ENABLED", "true")
    monkeypatch.setenv("PN_AUTH_GOOGLE_AUDIENCES", '["test-client.apps.googleusercontent.com"]')
    get_settings.cache_clear()
    app = create_app()
    app.dependency_overrides[providers.get_verifier] = FakeVerifier
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test/api/v1") as c:
        yield c
    await dispose_engine()
    get_settings.cache_clear()


async def _nonce(c) -> str:
    r = await c.post("/auth/nonce")
    assert r.status_code == 201, r.text
    return r.json()["nonce"]


def _token(sub: str, raw_nonce: str, **kw) -> str:
    return json.dumps({"sub": sub, "nonce": hashlib.sha256(raw_nonce.encode()).hexdigest(), **kw})


async def test_provider_sign_in_is_off_by_default(client):
    for p in ("apple", "google"):
        r = await client.post(f"/auth/{p}", json={"id_token": "x", "nonce": "y"})
        assert r.status_code == 404


@pytest.mark.parametrize("provider", ["apple", "google"])
async def test_new_user_needs_the_age_gate_then_signs_in(pclient, provider):
    n = await _nonce(pclient)
    r = await pclient.post(f"/auth/{provider}", json={"id_token": _token("s-1", n), "nonce": n})
    assert r.status_code == 422 and r.json()["code"] == "age_gate_required"
    n = await _nonce(pclient)
    body = {"id_token": _token("s-1", n), "nonce": n, "birth_year_month": "1995-06", "region": "TR", "locale": "tr"}
    r = await pclient.post(f"/auth/{provider}", json=body)
    assert r.status_code == 201, r.text
    first = r.json()
    me = await pclient.get("/me", headers={"Authorization": f"Bearer {first['access_token']}"})
    assert me.status_code == 200
    n = await _nonce(pclient)
    again = await pclient.post(f"/auth/{provider}", json={"id_token": _token("s-1", n), "nonce": n})
    assert again.status_code == 200 and again.json()["created"] is False


async def test_under_16_stores_nothing(pclient):
    n = await _nonce(pclient)
    year = datetime.now(UTC).year - 15
    r = await pclient.post(
        "/auth/apple", json={"id_token": _token("kid", n), "nonce": n, "birth_year_month": f"{year}-01"}
    )
    assert r.status_code == 403 and r.json()["code"] == "age_gate_failed"
    n = await _nonce(pclient)
    r = await pclient.post("/auth/apple", json={"id_token": _token("kid", n), "nonce": n})
    assert r.json()["code"] == "age_gate_required"  # no account was created


async def test_nonce_is_single_use_and_must_match(pclient):
    n = await _nonce(pclient)
    body = {"id_token": _token("s-2", n), "nonce": n, "birth_year_month": "1990-01"}
    assert (await pclient.post("/auth/google", json=body)).status_code == 201
    replay = await pclient.post("/auth/google", json=body)
    assert replay.status_code == 401 and replay.json()["code"] == "invalid_nonce"
    n2 = await _nonce(pclient)
    wrong = await pclient.post("/auth/google", json={"id_token": _token("s-2", "other"), "nonce": n2})
    assert wrong.status_code == 401 and wrong.json()["code"] == "invalid_nonce"
    unknown = await pclient.post(
        "/auth/google", json={"id_token": _token("s-2", "never-issued"), "nonce": "never-issued"}
    )
    assert unknown.status_code == 401


async def test_bad_signature_is_rejected(pclient):
    n = await _nonce(pclient)
    r = await pclient.post("/auth/apple", json={"id_token": _token("s-3", n, bad=True), "nonce": n})
    assert r.status_code == 401 and r.json()["code"] == "invalid_id_token"


async def test_apple_and_google_identities_are_separate_accounts(pclient):
    """No merge by email (ADR-0006 §4): the same email under two providers is two identities."""
    n = await _nonce(pclient)
    a = await pclient.post(
        "/auth/apple",
        json={"id_token": _token("a-1", n, email="x@example.com"), "nonce": n, "birth_year_month": "1990-01"},
    )
    n = await _nonce(pclient)
    g = await pclient.post(
        "/auth/google",
        json={"id_token": _token("g-1", n, email="x@example.com"), "nonce": n, "birth_year_month": "1990-01"},
    )
    assert a.status_code == 201 and g.status_code == 201
    ida = (await pclient.get("/me", headers={"Authorization": f"Bearer {a.json()['access_token']}"})).json()["id"]
    idg = (await pclient.get("/me", headers={"Authorization": f"Bearer {g.json()['access_token']}"})).json()["id"]
    assert ida != idg


async def test_deletion_reauth_needs_a_fresh_provider_token(pclient):
    """ADR-0006 §5: re-authentication is a fresh provider sign-in; the DEV subject shortcut is off."""
    assert (await pclient.post("/auth/dev", json={"subject": "x"})).status_code == 404
    n = await _nonce(pclient)
    r = await pclient.post(
        "/auth/apple", json={"id_token": _token("del-1", n), "nonce": n, "birth_year_month": "1990-01"}
    )
    h = {"Authorization": f"Bearer {r.json()['access_token']}"}
    bare = await pclient.post("/me/deletion", headers=h, json={"reauth_subject": "del-1"})
    assert bare.status_code == 401 and bare.json()["code"] == "reauth_failed"
    n = await _nonce(pclient)
    other = await pclient.post(
        "/me/deletion", headers=h, json={"provider": "apple", "id_token": _token("someone-else", n), "nonce": n}
    )
    assert other.status_code == 401
    n = await _nonce(pclient)
    ok = await pclient.post(
        "/me/deletion", headers=h, json={"provider": "apple", "id_token": _token("del-1", n), "nonce": n}
    )
    assert ok.status_code == 202, ok.text


# --- claim checks of the real verifier (signature checking needs the provider's JWKS; see providers.py) ---


def _claims(**kw):
    now = datetime.now(UTC)
    return {
        "iss": "https://appleid.apple.com",
        "aud": "dev.projectnext.app",
        "sub": "001",
        "iat": int(now.timestamp()),
        "exp": int((now + timedelta(minutes=5)).timestamp()),
        "nonce": "abc",
        **kw,
    }


def test_claims_accepted_when_issuer_and_audience_match():
    c = providers.check_claims("apple", _claims(), ["dev.projectnext.app"])
    assert c.sub == "001" and c.nonce == "abc"
    g = providers.check_claims(
        "google",
        _claims(iss="accounts.google.com", aud="cid.apps.googleusercontent.com"),
        ["cid.apps.googleusercontent.com"],
    )
    assert g.sub == "001"


@pytest.mark.parametrize(
    "bad",
    [
        {"iss": "https://evil.example"},
        {"aud": "someone-else"},
        {"exp": int((datetime.now(UTC) - timedelta(minutes=10)).timestamp())},
        {"sub": ""},
    ],
)
def test_claims_rejected(bad):
    with pytest.raises(providers.InvalidIdToken):
        providers.check_claims("apple", _claims(**bad), ["dev.projectnext.app"])


def test_enabled_provider_needs_audiences():
    with pytest.raises(ValueError):
        Settings(jwt_secret="x" * 40, auth_apple_enabled=True)


def test_dev_auth_is_impossible_outside_local_and_test():
    for env in ("staging", "production"):
        with pytest.raises(ValueError):
            Settings(jwt_secret="x" * 40, environment=env, dev_auth_enabled=True)
