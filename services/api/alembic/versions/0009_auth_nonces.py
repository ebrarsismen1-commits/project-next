"""ADR-0006 sign-in nonces (T-3): single-use, short-lived, stored hashed.

Revision ID: 0009
Revises: 0008

The server issues a random nonce; the app passes SHA-256(nonce) to Apple / Google, whose ID token carries it back.
On sign-in the server checks the token's nonce against the hash and marks the row used (replay protection).
"""

from alembic import op

revision = "0009"
down_revision = "0008"
branch_labels = None
depends_on = None

UP = """
CREATE TABLE identity.auth_nonces (
  nonce_hash text PRIMARY KEY,
  created_at timestamptz NOT NULL DEFAULT now(),
  used_at timestamptz
);
CREATE INDEX ON identity.auth_nonces (created_at);
GRANT SELECT, INSERT, UPDATE, DELETE ON identity.auth_nonces TO pn_app;
"""

DOWN = """
DROP TABLE identity.auth_nonces;
"""


def upgrade() -> None:
    op.execute(UP)


def downgrade() -> None:
    op.execute(DOWN)
