"""Settings from environment variables (prefix PN_). No secrets in code or git."""

import hashlib
import os
from functools import lru_cache
from typing import Literal
from urllib.parse import urlsplit

from pydantic import model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

Environment = Literal["local", "test", "staging", "production"]


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_prefix="PN_", env_file=".env", extra="ignore")

    environment: Environment = "local"
    database_url: str = "postgresql+psycopg://pn:pn_local_only@127.0.0.1:54329/project_next"
    db_app_role: str = "pn_app"  # sessions run as this least-privilege role (XP-13)
    jwt_secret: str  # required; the local value comes from .env (see .env.example)
    access_token_minutes: int = 15
    # T-15: opaque refresh tokens, rotated on every use; the 30-day expiry slides with each rotation.
    refresh_token_days: int = 30
    # DEV-ONLY sign-in stub (ADR-0006 is pending; Apple/Google setup is a Founder action).
    dev_auth_enabled: bool = False
    # ADR-0006 real sign-in (T-3). Off until the Founder's Apple / Google setup exists (F-1, F-5). Audiences: the
    # bundle ID / Services ID for Apple, the OAuth client IDs for Google (JSON lists in the environment).
    auth_apple_enabled: bool = False
    auth_apple_audiences: list[str] = []
    auth_google_enabled: bool = False
    auth_google_audiences: list[str] = []
    # S-431 optional adult nutrition reference: OFF until the RK-026 review sets the minimum (D-059, RV-2).
    feature_fuel_reference: bool = False
    # D-084 photo meal analysis: "none" (off; the endpoint answers 404 feature_disabled) or "fake" (deterministic,
    # dev/test/staging). A real provider adapter is added once the Founder picks one (F-3); its key is a secret.
    meal_photo_provider: Literal["none", "fake"] = "none"
    meal_photo_daily_cap: int = 20
    # Arena scheduler: seconds between ticks (0 = off; tests drive `arena.service.tick` directly).
    arena_tick_seconds: int = 60
    # D-077 purge ledger: HMAC key for user ids (required when deployed; never the JWT secret there), and an
    # optional file outside the database that every purge appends to (restored backups re-apply it).
    purge_ledger_key: str | None = None
    purge_ledger_file: str | None = None

    @model_validator(mode="after")
    def _guard_dev_auth(self) -> Settings:
        if self.dev_auth_enabled and self.environment not in ("local", "test"):
            raise ValueError("dev auth stub may only be enabled in local or test environments")
        if self.auth_apple_enabled and not self.auth_apple_audiences:
            raise ValueError("auth_apple_enabled needs auth_apple_audiences")
        if self.auth_google_enabled and not self.auth_google_audiences:
            raise ValueError("auth_google_enabled needs auth_google_audiences")
        if self.environment == "production" and self.meal_photo_provider == "fake":
            raise ValueError("the fake meal photo analyzer may not run in production (D-084)")
        if len(self.jwt_secret) < 32:
            raise ValueError("jwt_secret must be at least 32 characters")
        if self.deployed:
            # T-5: a deployed server never runs with a local or test secret, or against a local database.
            low = self.jwt_secret.lower()
            if any(w in low for w in ("local", "test", "change-me", "changeme", "example")):
                raise ValueError("jwt_secret looks like a local/test value; set a generated secret in the environment")
            host = urlsplit(self.database_url).hostname or ""
            if host in ("127.0.0.1", "localhost", "::1"):
                raise ValueError("database_url points at a local database")
            if not self.purge_ledger_key or len(self.purge_ledger_key) < 32:
                raise ValueError("purge_ledger_key (32+ characters) is required on a deployed server (D-077)")
            if self.environment == "production" and not self.purge_ledger_file:
                raise ValueError("purge_ledger_file (outside the database and its backups) is required in production")
        return self

    @property
    def deployed(self) -> bool:
        return self.environment in ("staging", "production")

    @property
    def purge_key(self) -> str:
        """D-077 HMAC key. Local/test derive one from the JWT secret; deployed servers must set their own."""
        if self.purge_ledger_key:
            return self.purge_ledger_key
        return hashlib.sha256(f"purge-ledger:{self.jwt_secret}".encode()).hexdigest()

    @property
    def async_database_url(self) -> str:
        return self.database_url


@lru_cache
def get_settings() -> Settings:
    # T-5: staging/production take secrets only from the process environment, never from a .env file.
    env = os.environ.get("PN_ENVIRONMENT", "local")
    return Settings(_env_file=None if env in ("staging", "production") else ".env")  # type: ignore[call-arg]
