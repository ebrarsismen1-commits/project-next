# Backup and restore notes (T-5)

**Status:** notes for the first production setup. Nothing here is configured yet; that waits on the hosting decision (F-4, ADR-0008).

## What must be backed up

Only the PostgreSQL database. The API is stateless: the image can be rebuilt from git.

Data exports are regenerated on request, and the planned object storage (ADR-0008) gives them a 7-day expiry, so they are not part of the backup.

## Plan

| Item | Proposal | Source |
|---|---|---|
| Method | The managed Postgres provider's daily snapshots plus point-in-time recovery (PITR) | ADR-0008 |
| Retention | Rolling 30 days, then backups expire | PRIVACY_BY_DEFAULT §11 (proposal; counsel to confirm) |
| Encryption | At rest (provider) and in transit (TLS). Nobody reads backups day to day | ADR-0008, PRIVACY §11 |
| Region | The same region as the primary database (EU/TR) | ADR-0008, PRIVACY §8 |
| Logical copy | A weekly `pg_dump --format=custom` of the whole database, kept in a different account or provider, encrypted, with the same 30-day expiry | Proposal |
| Restore drill | Before launch and then quarterly: restore into a scratch database, run `alembic current` and the API's `/health/ready` against it, then delete it | Proposal |

## Restore procedure

1. Stop writes by scaling the API to zero.
2. Restore the snapshot or PITR target into a new database.
3. Point `PN_DATABASE_URL` at it. Start one replica with `PN_MIGRATE_ON_START=true`, so migrations newer than the backup are applied.
4. **Re-apply deletions made after the backup's time (privacy requirement).** The entrypoint does this from the purge ledger file before serving (D-077, below).
5. Check `/api/v1/health/ready` and spot-check one user's data. Then scale up.

## Purge ledger (D-077, built)

PRIVACY_BY_DEFAULT §11 and DATABASE_SCHEMA require that "a restored backup re-applies the purge list". This is now built:

- **What is kept:** `identity.purge_ledger(user_hmac, purged_at)`, and nothing else.
  - `user_hmac` is HMAC-SHA256 of the user id, keyed with `PN_PURGE_LEDGER_KEY`.
  - It can't be turned back into an id or any personal data.
  - Deployed servers must set their own 32+ character key, or Settings refuses to start.
- **When it is written:** every purge (`identity.service.purge_user`) writes the row before deleting the account. When `PN_PURGE_LEDGER_FILE` is set, it also appends the line to that file.
  - The file must live **outside the database and its backups**: a separate volume or bucket, with its own retention that is at least as long as the backup retention.
- **Export:** `python -m project_next_api.modules.identity.purge_ledger export FILE` writes the whole table as JSON lines.
- **Restore:** the container entrypoint runs `… purge_ledger apply $PN_PURGE_LEDGER_FILE` after migrations and before serving. It loads the file into the table and purges again every account whose HMAC is listed. Running it again changes nothing.
- **Key:** keep `PN_PURGE_LEDGER_KEY` in the secret store. Losing it makes the ledger unusable after a restore, so back it up with the other secrets.
- **Tests:** `tests/integration/test_purge_ledger.py`. Purge → export → restore the old rows → apply → the purged user is gone, and the other user stays.

**Still to decide (privacy):** accounts in `PENDING_DELETION` at restore time must keep their original 30-day window. Their `purge_after` is in the restored rows, so this already holds. Only deletions *requested* after the backup are lost, and the user would need to ask again. Counsel should confirm that this is acceptable or ask for a request log too.

## Not covered here

- Failover and high availability (the provider's).
- Secrets backup: the JWT secret and the Apple/Google keys live in the host's secret store. Losing the JWT secret only signs everyone out.
