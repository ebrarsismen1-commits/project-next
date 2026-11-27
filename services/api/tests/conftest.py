"""Test setup: real Postgres (project_next_test), migrations applied once, tables
truncated between tests. No SQLite substitute (ARCHITECTURE §8)."""

import os

os.environ.setdefault("PN_ENVIRONMENT", "test")
os.environ.setdefault("PN_DEV_AUTH_ENABLED", "true")
os.environ.setdefault("PN_DATABASE_URL", "postgresql+psycopg://pn:pn_local_only@127.0.0.1:54329/project_next_test")
os.environ.setdefault("PN_JWT_SECRET", "test-only-secret-not-used-anywhere-else-0123456789")

import pytest  # noqa: E402
from alembic.config import Config  # noqa: E402
from httpx import ASGITransport, AsyncClient  # noqa: E402
from sqlalchemy import create_engine, text  # noqa: E402

from alembic import command  # noqa: E402
from project_next_api.core.config import get_settings  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(__file__))


def _sync_url() -> str:
    return get_settings().database_url


@pytest.fixture(scope="session", autouse=True)
def migrated_db():
    eng = create_engine(_sync_url())
    with eng.begin() as c:
        for s in ["identity", "social", "track", "fuel", "progression", "arena", "moderation"]:
            c.execute(text(f"DROP SCHEMA IF EXISTS {s} CASCADE"))
        c.execute(text("DROP TABLE IF EXISTS public.alembic_version"))
    cfg = Config(os.path.join(ROOT, "alembic.ini"))
    cfg.set_main_option("script_location", os.path.join(ROOT, "alembic"))
    command.upgrade(cfg, "head")
    yield
    eng.dispose()


TRUNCATE = """
TRUNCATE identity.users, identity.user_identities, identity.consents, identity.sessions,
 track.activities, track.step_samples, track.daily_steps,
 fuel.food_logs, fuel.nutrition_log_days, fuel.nutrition_targets,
 progression.xp_ledger, progression.xp_daily,
 social.crews, social.crew_members, social.invitations, social.reactions, social.blocks,
 moderation.reports, moderation.moderation_actions,
 arena.challenges, arena.engine_audit, arena.user_integrity_state, arena.activity_holds, arena.appeals CASCADE
"""


@pytest.fixture(autouse=True)
def clean_tables(migrated_db):
    eng = create_engine(_sync_url())
    with eng.begin() as c:
        c.execute(text(TRUNCATE))
    eng.dispose()
    yield


@pytest.fixture
async def client():
    from project_next_api.core.db import dispose_engine
    from project_next_api.main import create_app

    app = create_app()
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test/api/v1") as c:
        yield c
    await dispose_engine()


ALL_CONSENTS = ("SENSITIVE_DATA_PROCESSING", "HEALTH_STEPS", "HEALTH_WORKOUTS", "HEALTH_DISTANCE")


async def sign_in(client, subject="dev-user-1", birth="1995-06", consents=True, **extra) -> dict:
    body = {
        "subject": subject,
        "birth_year_month": birth,
        "locale": "en",
        "timezone": "Europe/Istanbul",
        "region": "TR",
        **extra,
    }
    r = await client.post("/auth/dev", json=body)
    assert r.status_code in (200, 201), r.text
    tok = r.json()["access_token"]
    h = {"Authorization": f"Bearer {tok}"}
    if consents:
        for p in ALL_CONSENTS:
            await client.post("/me/consents", headers=h, json={"purpose": p, "granted": True, "notice_version": "test"})
    return h
