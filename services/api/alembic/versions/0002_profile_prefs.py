"""Profile preferences for onboarding S-015/S-016: units, digit style, sport shortcuts.

S-015 collects no weight, height or body goals (FLUTTER_COMPONENT_SPECS §4.1). Shortcuts only
order the log sheet; they never affect scoring or par.
"""

from alembic import op

revision = "0002"
down_revision = "0001"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        """
ALTER TABLE identity.users
  ADD COLUMN units text NOT NULL DEFAULT 'metric' CHECK (units IN ('metric','imperial')),
  ADD COLUMN digit_style text NOT NULL DEFAULT 'western' CHECK (digit_style IN ('western','eastern')),
  ADD COLUMN sport_shortcuts text[] NOT NULL DEFAULT '{}'
    CHECK (sport_shortcuts <@ ARRAY['walking','running','cycling','swimming','strength','pilates_yoga','team','other']::text[]),
  ADD COLUMN onboarding_done boolean NOT NULL DEFAULT false;
-- Accounts created before S-015..S-018 existed already finished onboarding.
UPDATE identity.users SET onboarding_done = true;
"""
    )


def downgrade() -> None:
    op.execute(
        "ALTER TABLE identity.users DROP COLUMN onboarding_done, DROP COLUMN sport_shortcuts,"
        " DROP COLUMN digit_style, DROP COLUMN units"
    )
