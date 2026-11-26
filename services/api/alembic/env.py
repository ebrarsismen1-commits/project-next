"""Alembic runs as the database owner (not the app role). URL from PN_DATABASE_URL."""

from alembic import context
from sqlalchemy import create_engine

from project_next_api.core.config import get_settings


def run_migrations_online() -> None:
    engine = create_engine(get_settings().database_url)
    with engine.connect() as conn:
        context.configure(connection=conn, target_metadata=None)
        with context.begin_transaction():
            context.run_migrations()
    engine.dispose()


run_migrations_online()
