"""T-15 refresh tokens (ADR-0006, ARCHITECTURE §4): rotation with reuse detection on identity.sessions.

Revision ID: 0012
Revises: 0011

identity.sessions already holds the SHA-256 of each opaque refresh token, its family and expiry. Added:
- rotated_at: set when the token was exchanged for a new one; presenting it again is reuse and revokes the family.
- token_version: the user's token_version at issue (D-066); a deletion request bumps it, so old refresh tokens die.
- a unique index on the hash for the lookup, and one on the family for revocation.
Plain Postgres (Supabase too): run as the owner role, request sessions use SET ROLE pn_app (grants from 0001).
"""

from alembic import op

revision = "0012"
down_revision = "0011"
branch_labels = None
depends_on = None

UP = """
ALTER TABLE identity.sessions
  ADD COLUMN rotated_at timestamptz,
  ADD COLUMN token_version integer NOT NULL DEFAULT 0;
CREATE UNIQUE INDEX sessions_refresh_token_hash ON identity.sessions (refresh_token_hash);
CREATE INDEX sessions_family ON identity.sessions (family_id);
"""

DOWN = """
DROP INDEX identity.sessions_family;
DROP INDEX identity.sessions_refresh_token_hash;
ALTER TABLE identity.sessions DROP COLUMN token_version, DROP COLUMN rotated_at;
"""


def upgrade() -> None:
    op.execute(UP)


def downgrade() -> None:
    op.execute(DOWN)
