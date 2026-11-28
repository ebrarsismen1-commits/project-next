"""D-077 purge ledger: restored backups must not bring back purged accounts.

Revision ID: 0010
Revises: 0009

identity.purge_ledger keeps HMAC(user id, PN_PURGE_LEDGER_KEY) and purged_at, nothing else: it can't be read back
into an id or any personal data. Every purge writes a row (and appends to PN_PURGE_LEDGER_FILE outside the DB when
set); after a restore, `purge_ledger apply` deletes again every account whose HMAC is listed.
"""

from alembic import op

revision = "0010"
down_revision = "0009"
branch_labels = None
depends_on = None

UP = """
CREATE TABLE identity.purge_ledger (
  user_hmac text PRIMARY KEY,
  purged_at timestamptz NOT NULL
);
COMMENT ON TABLE identity.purge_ledger IS 'D-077: HMAC of purged user ids + time only; re-applied after a restore';
GRANT SELECT, INSERT ON identity.purge_ledger TO pn_app;
"""

DOWN = """
DROP TABLE identity.purge_ledger;
"""


def upgrade() -> None:
    op.execute(UP)


def downgrade() -> None:
    op.execute(DOWN)
