"""Test setup: real Postgres, migrations applied once, tables truncated between tests.
No SQLite substitute (ARCHITECTURE §8).

Isolation: unless PN_DATABASE_URL is set explicitly, every pytest process gets its own
database `project_next_test_<pid>` (created here, dropped at the end), so parallel runs from
different sessions can't TRUNCATE each other. Databases left by crashed runs are dropped
on the next run once their process is gone."""

import os

import psycopg

os.environ.setdefault("PN_ENVIRONMENT", "test")
os.environ.setdefault("PN_DEV_AUTH_ENABLED", "true")
os.environ.setdefault("PN_JWT_SECRET", "test-only-secret-not-used-anywhere-else-0123456789")

_ADMIN = os.environ.get("PN_TEST_ADMIN_URL", "postgresql://pn:pn_local_only@127.0.0.1:54329/postgres")
_PREFIX = "project_next_test_"
_RUN_DB = None


def _alive(pid: int) -> bool:
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except PermissionError:
        return True
    return True


if "PN_DATABASE_URL" not in os.environ:
    _RUN_DB = f"{_PREFIX}{os.getpid()}"
    with psycopg.connect(_ADMIN, autocommit=True) as _c:
        for (_name,) in _c.execute("SELECT datname FROM pg_database WHERE datname LIKE %s", (_PREFIX + "%",)):
            _tail = _name[len(_PREFIX) :]
            if _tail.isdigit() and int(_tail) != os.getpid() and not _alive(int(_tail)):
                _c.execute(f'DROP DATABASE IF EXISTS "{_name}" WITH (FORCE)')
        _c.execute(f'DROP DATABASE IF EXISTS "{_RUN_DB}" WITH (FORCE)')
        _c.execute(f'CREATE DATABASE "{_RUN_DB}"')
    os.environ["PN_DATABASE_URL"] = (
        _ADMIN.replace("postgresql://", "postgresql+psycopg://").rsplit("/", 1)[0] + "/" + _RUN_DB
    )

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
    if _RUN_DB:
        with psycopg.connect(_ADMIN, autocommit=True) as c:
            c.execute(f'DROP DATABASE IF EXISTS "{_RUN_DB}" WITH (FORCE)')


TRUNCATE = """
TRUNCATE identity.users, identity.user_identities, identity.consents, identity.sessions, identity.purge_ledger,
 track.activities, track.gps_routes, track.step_samples, track.daily_steps,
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
