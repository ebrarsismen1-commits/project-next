"""Phase 5 privacy re-check (D-070): account purge must not break or take down other people's data.

Revision ID: 0006
Revises: 0005

- arena.challenges.created_by had no ON DELETE action, so purging anyone who had created a challenge
  failed with a foreign-key error. It now becomes NULL; the challenge, its results and other people's
  rows stay (E-CREW-5, OD-10).
- social.crews.created_by was ON DELETE CASCADE, so purging a Crew's creator deleted the whole Crew for
  every member. Ownership lives in crew_members.role (handed over on leave), so the creator link is now
  only history and becomes NULL.
"""

from alembic import op

revision = "0006"
down_revision = "0005"
branch_labels = None
depends_on = None

UP = """
ALTER TABLE arena.challenges ALTER COLUMN created_by DROP NOT NULL;
ALTER TABLE arena.challenges DROP CONSTRAINT challenges_created_by_fkey;
ALTER TABLE arena.challenges ADD CONSTRAINT challenges_created_by_fkey
  FOREIGN KEY (created_by) REFERENCES identity.users(id) ON DELETE SET NULL;
COMMENT ON COLUMN arena.challenges.created_by IS 'NULL after the creator''s account is purged (E-CREW-5)';

ALTER TABLE social.crews ALTER COLUMN created_by DROP NOT NULL;
ALTER TABLE social.crews DROP CONSTRAINT crews_created_by_fkey;
ALTER TABLE social.crews ADD CONSTRAINT crews_created_by_fkey
  FOREIGN KEY (created_by) REFERENCES identity.users(id) ON DELETE SET NULL;
COMMENT ON COLUMN social.crews.created_by IS 'History only; ownership is crew_members.role. NULL after purge';
"""

DOWN = """
DELETE FROM social.crews WHERE created_by IS NULL;
ALTER TABLE social.crews DROP CONSTRAINT crews_created_by_fkey;
ALTER TABLE social.crews ADD CONSTRAINT crews_created_by_fkey
  FOREIGN KEY (created_by) REFERENCES identity.users(id) ON DELETE CASCADE;
ALTER TABLE social.crews ALTER COLUMN created_by SET NOT NULL;

DELETE FROM arena.challenges WHERE created_by IS NULL;
ALTER TABLE arena.challenges DROP CONSTRAINT challenges_created_by_fkey;
ALTER TABLE arena.challenges ADD CONSTRAINT challenges_created_by_fkey
  FOREIGN KEY (created_by) REFERENCES identity.users(id);
ALTER TABLE arena.challenges ALTER COLUMN created_by SET NOT NULL;
"""


def upgrade() -> None:
    op.execute(UP)


def downgrade() -> None:
    op.execute(DOWN)
