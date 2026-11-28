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
4. **Re-apply deletions made after the backup's time (privacy requirement).** Accounts purged after that time come back with a restore. See the gap below.
5. Check `/api/v1/health/ready` and spot-check one user's data. Then scale up.

## Gap: the purge list does not exist yet

PRIVACY_BY_DEFAULT §11 and DATABASE_SCHEMA both say that "a restored backup re-applies the purge list". **No such list is stored today.** `identity.service.purge_due` hard-deletes the account and keeps no record. So a restore would bring back accounts deleted after the backup was taken.

Proposed fix (not built; needs a privacy check):
- A minimal `identity.purge_ledger(user_id uuid, purged_at timestamptz)` that keeps only the id and the date. It needs to be stored outside the restored database too: for example, a copy in the logical-backup location written on every purge.
- A restore step that deletes those ids again before the API goes live.
- The same applies to accounts in `PENDING_DELETION`: their 30-day window must keep running from the original request date.

## Not covered here

- Failover and high availability (the provider's).
- Secrets backup: the JWT secret and the Apple/Google keys live in the host's secret store. Losing the JWT secret only signs everyone out.
