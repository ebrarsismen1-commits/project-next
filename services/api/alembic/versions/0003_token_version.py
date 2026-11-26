"""D-066: a deletion request revokes every access token on every device.

Access tokens carry `tv` (the user's token_version at issue). A deletion request increments it, so
all tokens issued before it stop working; cancel/restore needs a fresh provider sign-in.
"""

from alembic import op

revision = "0003"
down_revision = "0002"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("ALTER TABLE identity.users ADD COLUMN token_version integer NOT NULL DEFAULT 0")


def downgrade() -> None:
    op.execute("ALTER TABLE identity.users DROP COLUMN token_version")
