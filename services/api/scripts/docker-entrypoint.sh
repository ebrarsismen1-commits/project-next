#!/bin/sh
# T-5: migrate, then serve. Settings validate first (core/config.py): a deployed container refuses the DEV stub,
# local/test secrets and a local database, and never reads a .env file.
set -eu

python -c "from project_next_api.core.config import get_settings; s = get_settings(); print(f'environment={s.environment}')"

# Migrate on deploy. Alembic does not lock against concurrent runs, so with more than one replica run this once
# as a release step (PN_MIGRATE_ON_START=true) and start the replicas with PN_MIGRATE_ON_START=false.
if [ "${PN_MIGRATE_ON_START:-true}" = "true" ]; then
  alembic upgrade head
fi

# D-077: before serving, purge again any account in the purge ledger file (kept outside the DB and its backups).
# After a restore this removes accounts that were purged after the backup was taken; otherwise it changes nothing.
if [ -n "${PN_PURGE_LEDGER_FILE:-}" ] && [ -f "${PN_PURGE_LEDGER_FILE}" ]; then
  python -m project_next_api.modules.identity.purge_ledger apply "${PN_PURGE_LEDGER_FILE}"
fi

exec uvicorn --factory project_next_api.main:create_app \
  --host 0.0.0.0 --port "${PORT:-8000}" \
  --workers "${WEB_CONCURRENCY:-2}" \
  --proxy-headers --forwarded-allow-ips "${FORWARDED_ALLOW_IPS:-127.0.0.1}" \
  --no-server-header --no-access-log
