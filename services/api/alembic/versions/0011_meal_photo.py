"""D-084 photo meal analysis: confirmed estimates are Fuel logs with source PHOTO_ESTIMATE; a per-user daily counter.

Revision ID: 0011
Revises: 0010

- fuel.food_logs.source: MANUAL (default, every existing row) or PHOTO_ESTIMATE.
- A photo estimate may not match a catalogue food: then food_id is NULL and the row keeps the (user-edited)
  name and the nutrients the user confirmed. Manual logs still need a food_id.
- fuel.photo_analysis_usage: one counter per user and UTC day for the daily cap (D-084 rule 7). It holds a count
  only; no image, hash or result is stored anywhere (rule 2).
Plain Postgres (Supabase too): run as the owner role, request sessions use SET ROLE pn_app.
"""

from alembic import op

revision = "0011"
down_revision = "0010"
branch_labels = None
depends_on = None

UP = """
ALTER TABLE fuel.food_logs
  ADD COLUMN source text NOT NULL DEFAULT 'MANUAL' CHECK (source IN ('MANUAL','PHOTO_ESTIMATE')),
  ADD COLUMN name text CHECK (char_length(name) BETWEEN 1 AND 80),
  ALTER COLUMN food_id DROP NOT NULL;
ALTER TABLE fuel.food_logs ADD CONSTRAINT food_logs_food_or_photo_name
  CHECK (food_id IS NOT NULL OR (source = 'PHOTO_ESTIMATE' AND name IS NOT NULL));
CREATE TABLE fuel.photo_analysis_usage (
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  day date NOT NULL,
  analyses integer NOT NULL CHECK (analyses >= 0),
  PRIMARY KEY (user_id, day)
);
COMMENT ON TABLE fuel.photo_analysis_usage IS 'D-084: daily analysis count per user for the cap; never image data';
GRANT SELECT, INSERT, UPDATE, DELETE ON fuel.photo_analysis_usage TO pn_app;
"""

DOWN = """
DROP TABLE fuel.photo_analysis_usage;
DELETE FROM fuel.food_logs WHERE food_id IS NULL;
ALTER TABLE fuel.food_logs DROP CONSTRAINT food_logs_food_or_photo_name;
ALTER TABLE fuel.food_logs ALTER COLUMN food_id SET NOT NULL, DROP COLUMN name, DROP COLUMN source;
"""


def upgrade() -> None:
    op.execute(UP)


def downgrade() -> None:
    op.execute(DOWN)
