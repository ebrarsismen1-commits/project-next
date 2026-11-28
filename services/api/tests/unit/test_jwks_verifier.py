"""ADR-0006: the real RS256 verifier (JwksVerifier) against a locally generated RSA key. No network: a stand-in
JWKS client serves the local public key, as Apple's / Google's JWKS endpoints would."""

from datetime import UTC, datetime, timedelta

import jwt
import pytest
from cryptography.hazmat.primitives.asymmetric import rsa

from project_next_api.core.config import get_settings
from project_next_api.modules.identity import providers

KID = "test-kid-1"


class _LocalJwks:
    """Stands in for jwt.PyJWKClient: returns our public key for our kid only."""

    def __init__(self, public_key):
        self.key = jwt.PyJWK.from_dict({**jwt.algorithms.RSAAlgorithm.to_jwk(public_key, as_dict=True), "kid": KID})

    def get_signing_key_from_jwt(self, token):
        if jwt.get_unverified_header(token).get("kid") != KID:
            raise jwt.PyJWKClientError("unknown kid")
        return self.key


@pytest.fixture
def keys():
    return rsa.generate_private_key(public_exponent=65537, key_size=2048)


@pytest.fixture
def verifier(keys, monkeypatch):
    monkeypatch.setenv("PN_AUTH_APPLE_ENABLED", "true")
    monkeypatch.setenv("PN_AUTH_APPLE_AUDIENCES", '["dev.projectnext.app"]')
    monkeypatch.setenv("PN_AUTH_GOOGLE_ENABLED", "true")
    monkeypatch.setenv("PN_AUTH_GOOGLE_AUDIENCES", '["cid.apps.googleusercontent.com"]')
    get_settings.cache_clear()
    jwks = _LocalJwks(keys.public_key())
    monkeypatch.setitem(providers.JwksVerifier._clients, "apple", jwks)
    monkeypatch.setitem(providers.JwksVerifier._clients, "google", jwks)
    yield providers.JwksVerifier()
    get_settings.cache_clear()


def _token(key, **claims):
    now = datetime.now(UTC)
    body = {
        "iss": "https://appleid.apple.com",
        "aud": "dev.projectnext.app",
        "sub": "001.apple-user",
        "iat": int(now.timestamp()),
        "exp": int((now + timedelta(minutes=5)).timestamp()),
        "nonce": "abc123",
        **claims,
    }
    return jwt.encode(body, key, algorithm="RS256", headers={"kid": KID})


def test_valid_apple_token_is_accepted(verifier, keys):
    c = verifier.verify("apple", _token(keys))
    assert c.sub == "001.apple-user" and c.nonce == "abc123"


def test_valid_google_token_with_either_issuer_spelling(verifier, keys):
    for iss in ("https://accounts.google.com", "accounts.google.com"):
        t = _token(keys, iss=iss, aud="cid.apps.googleusercontent.com", sub="g-1")
        assert verifier.verify("google", t).sub == "g-1"


def test_signature_from_another_key_is_rejected(verifier):
    other = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    with pytest.raises(providers.InvalidIdToken):
        verifier.verify("apple", _token(other))


def test_wrong_audience_expired_and_wrong_issuer_are_rejected(verifier, keys):
    past = int((datetime.now(UTC) - timedelta(minutes=10)).timestamp())
    for bad in ({"aud": "someone.else"}, {"exp": past}, {"iss": "https://evil.example"}):
        with pytest.raises(providers.InvalidIdToken):
            verifier.verify("apple", _token(keys, **bad))


def test_algorithm_confusion_is_rejected(verifier, keys):
    """A token "signed" with HS256 using the public key as the secret, or with alg=none, must fail."""
    from cryptography.hazmat.primitives import serialization

    pem = keys.public_key().public_bytes(serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo)
    now = datetime.now(UTC)
    claims = {
        "iss": "https://appleid.apple.com",
        "aud": "dev.projectnext.app",
        "sub": "x",
        "exp": int((now + timedelta(minutes=5)).timestamp()),
    }
    unsigned = jwt.encode(claims, None, algorithm="none", headers={"kid": KID})
    with pytest.raises(providers.InvalidIdToken):
        verifier.verify("apple", unsigned)
    try:
        hs = jwt.encode(claims, pem, algorithm="HS256", headers={"kid": KID})
    except jwt.exceptions.InvalidKeyError:
        return  # PyJWT refuses a PEM key as an HMAC secret: the confusion can't even be built
    with pytest.raises(providers.InvalidIdToken):
        verifier.verify("apple", hs)


def test_unknown_kid_is_rejected(verifier, keys):
    t = jwt.encode({"sub": "x"}, keys, algorithm="RS256", headers={"kid": "other"})
    with pytest.raises(providers.InvalidIdToken):
        verifier.verify("apple", t)
