"""T-5 (RELEASE_READINESS): production settings and the deploy package.

Production must be impossible to start with the DEV stub, local secrets or a local database, and must take its
secrets only from the environment (never a .env file baked into or mounted next to the app).
"""

import os
from pathlib import Path

import pytest
from httpx import ASGITransport, AsyncClient

from project_next_api.core.config import Settings, get_settings

ROOT = Path(__file__).resolve().parents[2]
STRONG = "s" * 48
PROD_DB = "postgresql+psycopg://pn_owner:x@db.internal:5432/project_next"


@pytest.fixture(autouse=True)
def _no_dev_stub(monkeypatch):
    """conftest turns the DEV stub on for the test process; a deployed environment never has it."""
    monkeypatch.setenv("PN_DEV_AUTH_ENABLED", "false")
    monkeypatch.setenv("PN_PURGE_LEDGER_KEY", "k" * 48)  # D-077: required when deployed
    monkeypatch.setenv("PN_PURGE_LEDGER_FILE", "/var/lib/pn-ledger/purge_ledger.jsonl")  # D-077


@pytest.mark.parametrize("env", ["staging", "production"])
def test_dev_auth_is_impossible(env):
    with pytest.raises(ValueError, match="dev auth"):
        Settings(environment=env, jwt_secret=STRONG, database_url=PROD_DB, dev_auth_enabled=True)


@pytest.mark.parametrize(
    "secret", ["local-only-change-me-0123456789abcdef", "test-only-secret-not-used-anywhere-else-0123456789"]
)
def test_known_local_secrets_are_refused(secret):
    with pytest.raises(ValueError, match="jwt_secret"):
        Settings(environment="production", jwt_secret=secret, database_url=PROD_DB)


@pytest.mark.parametrize("host", ["127.0.0.1", "localhost"])
def test_local_database_is_refused(host):
    with pytest.raises(ValueError, match="database_url"):
        Settings(
            environment="production",
            jwt_secret=STRONG,
            database_url=f"postgresql+psycopg://pn:x@{host}:5432/project_next",
        )


def test_valid_production_settings():
    s = Settings(environment="production", jwt_secret=STRONG, database_url=PROD_DB)
    assert s.dev_auth_enabled is False


def test_production_never_reads_a_dotenv_file(tmp_path, monkeypatch):
    (tmp_path / ".env").write_text(f"PN_JWT_SECRET={STRONG}\nPN_DEV_AUTH_ENABLED=true\n")
    monkeypatch.chdir(tmp_path)
    monkeypatch.setenv("PN_ENVIRONMENT", "production")
    monkeypatch.setenv("PN_DATABASE_URL", PROD_DB)
    monkeypatch.delenv("PN_JWT_SECRET", raising=False)
    monkeypatch.delenv("PN_DEV_AUTH_ENABLED", raising=False)
    get_settings.cache_clear()
    try:
        with pytest.raises(ValueError):  # jwt_secret missing: the .env file was not read
            get_settings()
    finally:
        get_settings.cache_clear()


async def test_production_app_hides_api_docs_and_keeps_health(monkeypatch):
    monkeypatch.setenv("PN_ENVIRONMENT", "production")
    monkeypatch.setenv("PN_DATABASE_URL", PROD_DB)
    monkeypatch.setenv("PN_JWT_SECRET", STRONG)
    monkeypatch.setenv("PN_DEV_AUTH_ENABLED", "false")
    get_settings.cache_clear()
    try:
        from project_next_api.main import create_app

        app = create_app()
        async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as c:
            assert (await c.get("/docs")).status_code == 404
            assert (await c.get("/openapi.json")).status_code == 404
            assert (await c.get("/api/v1/health")).json() == {"status": "ok"}
            assert (await c.post("/api/v1/auth/dev", json={"subject": "x"})).status_code == 404
    finally:
        get_settings.cache_clear()


def test_deploy_package_files():
    docker = (ROOT / "Dockerfile").read_text()
    assert "USER app" in docker  # never root
    assert "HEALTHCHECK" in docker and "/api/v1/health" in docker
    copies = [ln for ln in docker.splitlines() if ln.strip().startswith("COPY")]
    assert not any(".env" in ln for ln in copies)  # no env file copied into the image
    assert "uv sync --frozen --no-dev" in docker  # the locked dependency set only
    ignore = (ROOT / ".dockerignore").read_text().split()
    for p in (".env", ".venv", "tests"):
        assert p in ignore
    entry = (ROOT / "scripts" / "docker-entrypoint.sh").read_text()
    assert entry.index("alembic upgrade head") < entry.index("exec uvicorn")
    assert "PN_MIGRATE_ON_START" in entry
    assert os.access(ROOT / "scripts" / "docker-entrypoint.sh", os.X_OK)
