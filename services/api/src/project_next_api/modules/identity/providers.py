"""ADR-0006: Sign in with Apple / Google ID-token verification.

Off until the Founder creates the Apple Services ID / key and the Google OAuth clients (F-1, F-5): the routes are
mounted only when `PN_AUTH_APPLE_ENABLED` / `PN_AUTH_GOOGLE_ENABLED` are set with their audiences.

Signature checking uses the provider's published JWKS (RS256) through PyJWT's `crypto` extra (`cryptography`,
in the lockfile). If that backend is ever missing, `JwksVerifier` raises `InvalidIdToken("crypto_unavailable")`, so
an enabled provider fails closed. Tested against a locally generated key: tests/unit/test_jwks_verifier.py.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import UTC, datetime
from typing import Protocol

import jwt

from project_next_api.core.config import get_settings

ISSUERS = {
    "apple": {"https://appleid.apple.com"},
    "google": {"https://accounts.google.com", "accounts.google.com"},
}
JWKS_URLS = {
    "apple": "https://appleid.apple.com/auth/keys",
    "google": "https://www.googleapis.com/oauth2/v3/certs",
}
CLOCK_SKEW_S = 60


class InvalidIdToken(Exception):
    pass


@dataclass(frozen=True)
class IdClaims:
    sub: str
    nonce: str | None = None
    email: str | None = None


class IdTokenVerifier(Protocol):
    def verify(self, provider: str, token: str) -> IdClaims: ...


def check_claims(provider: str, claims: dict, audiences: list[str], now: datetime | None = None) -> IdClaims:
    """Issuer, audience, expiry and subject checks (ADR-0006 §2), after the signature has been verified."""
    t = (now or datetime.now(UTC)).timestamp()
    if claims.get("iss") not in ISSUERS[provider]:
        raise InvalidIdToken("iss")
    aud = claims.get("aud")
    auds = aud if isinstance(aud, list) else [aud]
    if not any(a in audiences for a in auds):
        raise InvalidIdToken("aud")
    exp = claims.get("exp")
    if not isinstance(exp, int | float) or exp + CLOCK_SKEW_S < t:
        raise InvalidIdToken("exp")
    iat = claims.get("iat")
    if isinstance(iat, int | float) and iat - CLOCK_SKEW_S > t:
        raise InvalidIdToken("iat")
    sub = claims.get("sub")
    if not isinstance(sub, str) or not sub:
        raise InvalidIdToken("sub")
    email = claims.get("email") if isinstance(claims.get("email"), str) else None
    return IdClaims(sub=sub, nonce=claims.get("nonce"), email=email)


class JwksVerifier:
    """Production verifier: RS256 signature against the provider's JWKS (cached by PyJWKClient), then claims."""

    _clients: dict[str, object] = {}

    def verify(self, provider: str, token: str) -> IdClaims:
        s = get_settings()
        audiences = s.auth_apple_audiences if provider == "apple" else s.auth_google_audiences
        try:
            import cryptography  # noqa: F401  (PyJWT's RS256 backend)
        except ImportError as e:
            raise InvalidIdToken("crypto_unavailable") from e
        client = self._clients.get(provider)
        if client is None:
            client = jwt.PyJWKClient(JWKS_URLS[provider], cache_keys=True, lifespan=3600)
            self._clients[provider] = client
        try:
            key = client.get_signing_key_from_jwt(token)  # type: ignore[attr-defined]
            claims = jwt.decode(
                token,
                key.key,
                algorithms=["RS256"],
                audience=audiences,
                options={"verify_iss": False},  # several Google issuer spellings: checked below
            )
        except jwt.PyJWTError as e:
            raise InvalidIdToken("signature") from e
        return check_claims(provider, claims, audiences)


def get_verifier() -> IdTokenVerifier:
    """FastAPI dependency; tests override it with a local double."""
    return JwksVerifier()
