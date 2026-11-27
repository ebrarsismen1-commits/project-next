"""Manual activity edits (updateActivity) with an append-only version audit (ANTI_CHEAT Part 5, D-073 G-7/G-14).

Revision ID: 0007
Revises: 0006

track.activity_versions keeps each previous version of an edited manual activity. It is append-only for the
app role, carries user_id so the Part 6 edit limit can be counted, and goes with the activity or the account
(ON DELETE CASCADE, so the account purge still removes it).
"""

from alembic import op

revision = "0007"
down_revision = "0006"
branch_labels = None
depends_on = None

UP = """
CREATE TABLE track.activity_versions (
  activity_id uuid NOT NULL REFERENCES track.activities(id) ON DELETE CASCADE,
  version integer NOT NULL,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  activity_type text NOT NULL,
  activity_family text NOT NULL,
  started_at timestamptz NOT NULL,
  ended_at timestamptz NOT NULL,
  timezone text NOT NULL,
  duration_s integer NOT NULL,
  distance_m numeric,
  changed_at timestamptz NOT NULL DEFAULT now(),
  change_source text NOT NULL CHECK (change_source IN ('USER_EDIT')),
  PRIMARY KEY (activity_id, version)
);
CREATE INDEX ON track.activity_versions (user_id, changed_at);
COMMENT ON TABLE track.activity_versions IS 'Previous versions of edited manual activities (ANTI_CHEAT Part 5); append-only';
GRANT SELECT, INSERT ON track.activity_versions TO pn_app;
"""

DOWN = "DROP TABLE track.activity_versions;"


def upgrade() -> None:
    op.execute(UP)


def downgrade() -> None:
    op.execute(DOWN)
