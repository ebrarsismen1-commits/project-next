"""In-app live GPS recording (D-076; Challenge GPS_RECORDING.md; docs/engineering/GPS_API_DESIGN.md).

Revision ID: 0008
Revises: 0007

- track.activities.source gains 'APP:gps' (trust DEVICE_SOURCED, source_id = the client's recording UUID).
- track.gps_routes keeps the owner's route, trimmed 200 m at each end AFTER the distance is computed (§4.3).
  Owner-only: no Arena, dispute or audit query joins it. Minors' routes are never written (§4.2). It goes with
  the activity (hard delete on activity delete) and with the account (ON DELETE CASCADE).
"""

from alembic import op

revision = "0008"
down_revision = "0007"
branch_labels = None
depends_on = None

UP = """
ALTER TABLE track.activities DROP CONSTRAINT activities_source_check;
ALTER TABLE track.activities ADD CONSTRAINT activities_source_check
  CHECK (source IN ('MANUAL','DEVICE:healthkit','DEVICE:health_connect','APP:gps'));
CREATE TABLE track.gps_routes (
  activity_id uuid PRIMARY KEY REFERENCES track.activities(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  points jsonb NOT NULL,
  point_count integer NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON track.gps_routes (user_id);
COMMENT ON TABLE track.gps_routes IS 'D-076 owner-only GPS route (trimmed); never joined by Arena/dispute/audit; minors never stored';
GRANT SELECT, INSERT, DELETE ON track.gps_routes TO pn_app;
"""

DOWN = """
DROP TABLE track.gps_routes;
ALTER TABLE track.activities DROP CONSTRAINT activities_source_check;
ALTER TABLE track.activities ADD CONSTRAINT activities_source_check
  CHECK (source IN ('MANUAL','DEVICE:healthkit','DEVICE:health_connect'));
"""


def upgrade() -> None:
    op.execute(UP)


def downgrade() -> None:
    op.execute(DOWN)
