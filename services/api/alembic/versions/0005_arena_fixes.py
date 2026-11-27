"""Phase 4: C's 0004 re-check (PHASE4_ENGINE §5, M-1…M-6) and Brand's Crew report / feed changes.

Revision ID: 0005
Revises: 0004

- M-1 contributions.challenge_day nullable for OUT_OF_WINDOW rows only.
- M-2 INV-02 trigger covers the window, par trace and comeback columns.
- M-3 qualifying_rules: no INSERT/UPDATE/DELETE after lock (delete + insert can't bypass INV-02).
- M-4 participant_pauses: no DELETE grant; past/today pauses can't be cancelled or changed (R-PAUSE-1, ADV-15).
- M-5 challenge_results.reached_on_day stays the 1-based challenge day (engine date − start_date + 1).
- M-6 CHECKs on results.outcome and Crew Goal pledge bounds (§9.2).
- Brand ARENA_CREWS_V1_2 §6: report reasons + private note + anonymous; reactions on feed events.
"""

from alembic import op

revision = "0005"
down_revision = "0004"
branch_labels = None
depends_on = None

UP = r"""
-- M-1 --------------------------------------------------------------------------
ALTER TABLE arena.contributions ALTER COLUMN challenge_day DROP NOT NULL;
ALTER TABLE arena.contributions ADD CONSTRAINT contributions_day_unless_out_of_window
  CHECK (status = 'OUT_OF_WINDOW' OR challenge_day IS NOT NULL);

-- M-2 --------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION arena.participants_locked() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.target_locked_at IS NOT NULL AND (
      NEW.metric, NEW.declared_step_source, NEW.planned_active_days, NEW.par_value, NEW.par_kind,
      NEW.target_total, NEW.cap_day, NEW.timezone, NEW.target_locked_at, NEW.window_start_date, NEW.window_days,
      NEW.starter_level, NEW.d1_flagged, NEW.band_applied, NEW.bound_clamped, NEW.par_inputs, NEW.par_input_hash,
      NEW.par_scoring_version, NEW.comeback_declared_at)
    IS DISTINCT FROM (
      OLD.metric, OLD.declared_step_source, OLD.planned_active_days, OLD.par_value, OLD.par_kind,
      OLD.target_total, OLD.cap_day, OLD.timezone, OLD.target_locked_at, OLD.window_start_date, OLD.window_days,
      OLD.starter_level, OLD.d1_flagged, OLD.band_applied, OLD.bound_clamped, OLD.par_inputs, OLD.par_input_hash,
      OLD.par_scoring_version, OLD.comeback_declared_at) THEN
    RAISE EXCEPTION 'INV-02: participant inputs are immutable after lock' USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;

-- M-3 --------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION arena.qualifying_rules_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE p record;
BEGIN
  SELECT is_minor_at_join, target_locked_at INTO p FROM arena.participants
   WHERE id = (CASE WHEN TG_OP = 'DELETE' THEN OLD.participant_id ELSE NEW.participant_id END);
  IF p.target_locked_at IS NOT NULL THEN
    RAISE EXCEPTION 'INV-02: qualifying rule is immutable after lock' USING ERRCODE = 'check_violation';
  END IF;
  IF TG_OP <> 'DELETE' AND p.is_minor_at_join AND NEW.weekly_target_days > 5 THEN
    RAISE EXCEPTION 'R-MIN-3: weekly_target_days <= 5 for minors' USING ERRCODE = 'check_violation';
  END IF;
  RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END $$;
DROP TRIGGER qualifying_rules_guard ON arena.qualifying_rules;
CREATE TRIGGER qualifying_rules_guard BEFORE INSERT OR UPDATE OR DELETE ON arena.qualifying_rules
  FOR EACH ROW EXECUTE FUNCTION arena.qualifying_rules_guard();

-- M-4 --------------------------------------------------------------------------
REVOKE DELETE ON arena.participant_pauses FROM pn_app;
CREATE FUNCTION arena.participant_pauses_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE today date;
BEGIN
  SELECT (now() AT TIME ZONE coalesce(timezone, 'UTC'))::date INTO today
    FROM arena.participants WHERE id = NEW.participant_id;
  IF NEW.local_date < today THEN  -- no retroactive pause, by insert or by moving a date (ADV-15)
    RAISE EXCEPTION 'R-PAUSE-1: no retroactive pause' USING ERRCODE = 'check_violation';
  END IF;
  IF TG_OP = 'INSERT' THEN
    RETURN NEW;
  END IF;
  IF NEW.local_date <> OLD.local_date OR NEW.participant_id <> OLD.participant_id THEN
    RAISE EXCEPTION 'R-PAUSE-1: a pause date cannot be moved' USING ERRCODE = 'check_violation';
  END IF;
  IF OLD.local_date < today THEN
    RAISE EXCEPTION 'R-PAUSE-1: past pauses are immutable' USING ERRCODE = 'check_violation';
  END IF;
  IF OLD.local_date = today AND OLD.cancelled_at IS NULL AND NEW.cancelled_at IS NOT NULL THEN
    RAISE EXCEPTION 'R-PAUSE-1: only future pauses can be cancelled' USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER participant_pauses_guard BEFORE INSERT OR UPDATE ON arena.participant_pauses
  FOR EACH ROW EXECUTE FUNCTION arena.participant_pauses_guard();

-- M-5 --------------------------------------------------------------------------
COMMENT ON COLUMN arena.challenge_results.reached_on_day IS
  '1-based challenge day: (engine CrewResult.reached_on - challenges.start_date) + 1';

-- M-6 --------------------------------------------------------------------------
ALTER TABLE arena.results ADD CONSTRAINT results_outcome_values CHECK (outcome IN (
  'GOAL_MET','GOAL_PARTIAL','NO_ACTIVITY','ON_TARGET','PARTIAL','NOT_RANKABLE','STEPPED_BACK',
  'REACHED','NOT_REACHED','NO_RESULT','LEFT','REMOVED','WITHDRAWN_HEALTH'));
ALTER TABLE arena.challenges ADD CONSTRAINT challenges_pledge_bounds CHECK (
  crew_metric IS NULL
  OR (crew_metric = 'QUALIFYING_DAYS' AND pledge_per_week BETWEEN 1 AND 6)
  OR (crew_metric = 'ACTIVE_MINUTES' AND pledge_per_week BETWEEN 30 AND 420));

-- Brand §6: reports and feed reactions -----------------------------------------
ALTER TABLE moderation.reports DROP CONSTRAINT reports_reason_check;
ALTER TABLE moderation.reports ADD CONSTRAINT reports_reason_check
  CHECK (reason IN ('HARASSMENT','SPAM','INAPPROPRIATE','CHEATING','OTHER'));
ALTER TABLE moderation.reports ADD COLUMN IF NOT EXISTS note text CHECK (char_length(note) <= 500);
ALTER TABLE moderation.reports ADD COLUMN IF NOT EXISTS anonymous boolean NOT NULL DEFAULT false;
COMMENT ON COLUMN moderation.reports.note IS 'private to moderation; never shown to members';
ALTER TABLE social.reactions DROP CONSTRAINT reactions_target_type_check;
ALTER TABLE social.reactions ADD CONSTRAINT reactions_target_type_check
  CHECK (target_type IN ('CHALLENGE_PROGRESS','BADGE','FEED_EVENT'));
"""

DOWN = r"""
ALTER TABLE social.reactions DROP CONSTRAINT reactions_target_type_check;
ALTER TABLE social.reactions ADD CONSTRAINT reactions_target_type_check
  CHECK (target_type IN ('CHALLENGE_PROGRESS','BADGE'));
ALTER TABLE moderation.reports DROP COLUMN anonymous, DROP COLUMN note;
ALTER TABLE moderation.reports DROP CONSTRAINT reports_reason_check;
ALTER TABLE moderation.reports ADD CONSTRAINT reports_reason_check
  CHECK (reason IN ('OFFENSIVE','SPAM','IMPERSONATION','UNSAFE','OTHER'));
ALTER TABLE arena.challenges DROP CONSTRAINT challenges_pledge_bounds;
ALTER TABLE arena.results DROP CONSTRAINT results_outcome_values;
DROP TRIGGER participant_pauses_guard ON arena.participant_pauses;
DROP FUNCTION arena.participant_pauses_guard();
GRANT DELETE ON arena.participant_pauses TO pn_app;
DROP TRIGGER qualifying_rules_guard ON arena.qualifying_rules;
CREATE TRIGGER qualifying_rules_guard BEFORE INSERT OR UPDATE ON arena.qualifying_rules
  FOR EACH ROW EXECUTE FUNCTION arena.qualifying_rules_guard();
ALTER TABLE arena.contributions DROP CONSTRAINT contributions_day_unless_out_of_window;
DELETE FROM arena.contributions WHERE challenge_day IS NULL;
ALTER TABLE arena.contributions ALTER COLUMN challenge_day SET NOT NULL;
"""


def upgrade() -> None:
    op.execute(UP)


def downgrade() -> None:
    op.execute(DOWN)
