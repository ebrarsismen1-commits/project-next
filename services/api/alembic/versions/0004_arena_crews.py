"""Phase 4: Crews (social), moderation and Arena tables (DATABASE_SCHEMA §3, §6, §8 + §12; DATA_MODEL §1-2).

Revision ID: 0004
Revises: 0003

Invariants enforced in the database (DATA_MODEL §2):
- INV-01 pinned versions immutable after SCHEDULED (trigger)
- INV-02 participant inputs immutable after target_locked_at (trigger)
- INV-03 one participant row per (challenge, user) (unique)
- INV-04 paused day counts nothing (CHECK)
- INV-05 0 <= completion <= 1 (CHECK)
- INV-06 one event per (challenge, transition_key) (unique)
- INV-08 events, audit, results, challenge_results insert-only (grants)
- INV-09 minors' sharing flags false (CHECK)
- INV-15 STEPS needs declared_step_source (CHECK)
- R-MIN-3 w_i <= 5 for minors (trigger)
- R-022 no message tables
"""

import json

from alembic import op

revision = "0004"
down_revision = "0003"
branch_labels = None
depends_on = None

DDL = r"""
-- social (§3; R-022: no message tables) ---------------------------------------
CREATE TABLE social.crews (
  id uuid PRIMARY KEY,
  name text NOT NULL CHECK (char_length(name) BETWEEN 3 AND 40),
  created_by uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  max_members smallint NOT NULL DEFAULT 10 CHECK (max_members BETWEEN 2 AND 10),
  kit_colour text,
  hidden_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE social.crews IS 'class P; name is UGC (reportable)';

CREATE TABLE social.crew_members (
  crew_id uuid NOT NULL REFERENCES social.crews(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  role text NOT NULL CHECK (role IN ('OWNER','MEMBER')),
  joined_at timestamptz NOT NULL DEFAULT now(),
  left_at timestamptz,
  left_reason text CHECK (left_reason IN ('LEFT','REMOVED','ACCOUNT_DELETED')),
  PRIMARY KEY (crew_id, user_id, joined_at)
);
CREATE UNIQUE INDEX crew_members_active_uq ON social.crew_members (crew_id, user_id) WHERE left_at IS NULL;
CREATE UNIQUE INDEX crew_one_owner_uq ON social.crew_members (crew_id) WHERE left_at IS NULL AND role = 'OWNER';
CREATE INDEX ON social.crew_members (user_id) WHERE left_at IS NULL;
COMMENT ON TABLE social.crew_members IS 'class P';

-- Invitation state lives only here (R-10). kind CREW = code/link invite into a Crew;
-- kind CHALLENGE = per-member invitation created on publish (R-INV-1).
CREATE TABLE social.invitations (
  id uuid PRIMARY KEY,
  kind text NOT NULL CHECK (kind IN ('CREW','CHALLENGE')),
  crew_id uuid NOT NULL REFERENCES social.crews(id) ON DELETE CASCADE,
  challenge_id uuid,
  inviter_id uuid REFERENCES identity.users(id) ON DELETE SET NULL,
  invitee_id uuid REFERENCES identity.users(id) ON DELETE CASCADE,
  token_hash text UNIQUE,
  status text NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING','ACCEPTED','DECLINED','EXPIRED','REVOKED')),
  max_uses smallint,
  uses smallint NOT NULL DEFAULT 0,
  expires_at timestamptz NOT NULL,
  responded_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((kind = 'CHALLENGE') = (challenge_id IS NOT NULL)),
  CHECK (kind = 'CREW' OR invitee_id IS NOT NULL),
  CHECK (kind = 'CHALLENGE' OR token_hash IS NOT NULL)
);
CREATE UNIQUE INDEX invitations_challenge_uq ON social.invitations (challenge_id, invitee_id) WHERE kind = 'CHALLENGE';
COMMENT ON TABLE social.invitations IS 'class P';

CREATE TABLE social.reactions (
  id uuid PRIMARY KEY,
  crew_id uuid NOT NULL REFERENCES social.crews(id) ON DELETE CASCADE,
  target_type text NOT NULL CHECK (target_type IN ('CHALLENGE_PROGRESS','BADGE')),
  target_id uuid NOT NULL,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  kind text NOT NULL CHECK (kind IN ('CHEER','FIRE','CLAP','STRONG')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (target_type, target_id, user_id, kind)
);
COMMENT ON TABLE social.reactions IS 'class P; fixed set instead of chat (R-022)';

CREATE TABLE social.blocks (
  blocker_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  blocked_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (blocker_id, blocked_id),
  CHECK (blocker_id <> blocked_id)
);
COMMENT ON TABLE social.blocks IS 'class P; hides both users from each other (service filter)';

-- moderation (§8) ------------------------------------------------------------
CREATE TABLE moderation.reports (
  id uuid PRIMARY KEY,
  reporter_id uuid REFERENCES identity.users(id) ON DELETE SET NULL,
  target_type text NOT NULL CHECK (target_type IN ('PROFILE','CREW_NAME','CHALLENGE_NAME','DISPUTE_NOTE')),
  target_id uuid NOT NULL,
  reason text NOT NULL CHECK (reason IN ('OFFENSIVE','SPAM','IMPERSONATION','UNSAFE','OTHER')),
  status text NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN','ACTIONED','DISMISSED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (reporter_id, target_type, target_id)
);
CREATE TABLE moderation.moderation_actions (
  id uuid PRIMARY KEY,
  report_id uuid REFERENCES moderation.reports(id),
  action text NOT NULL,
  actor text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- arena (§6 + §12) -----------------------------------------------------------
CREATE TABLE arena.templates (
  template_id text NOT NULL,
  template_version text NOT NULL,
  mode text NOT NULL CHECK (mode IN ('PERSONAL_GOAL_RACE','CONSISTENCY','CREW_GOAL')),
  durations smallint[] NOT NULL,
  allowed_metrics text[] NOT NULL,
  defaults jsonb NOT NULL,
  bounds jsonb NOT NULL DEFAULT '{}',
  regions text[] NOT NULL,
  active boolean NOT NULL DEFAULT true,
  PRIMARY KEY (template_id, template_version)
);

CREATE TABLE arena.challenges (
  id uuid PRIMARY KEY,
  crew_id uuid NOT NULL,
  name text NOT NULL CHECK (char_length(name) BETWEEN 3 AND 40),
  template_id text NOT NULL,
  template_version text NOT NULL,
  rule_version text NOT NULL,
  scoring_version text NOT NULL REFERENCES arena.scoring_versions(scoring_version),
  mode text NOT NULL CHECK (mode IN ('PERSONAL_GOAL_RACE','CONSISTENCY','CREW_GOAL')),
  state text NOT NULL CHECK (state IN ('DRAFT','SCHEDULED','ACTIVE','GRACE','PROVISIONAL','FINAL','CANCELLED')),
  start_date date NOT NULL,
  duration_days smallint NOT NULL,
  end_date date NOT NULL,
  reference_tz text NOT NULL,
  late_join_allowed boolean NOT NULL DEFAULT true,
  max_participants smallint NOT NULL CHECK (max_participants BETWEEN 2 AND 10),
  crew_metric text CHECK (crew_metric IN ('ACTIVE_MINUTES','QUALIFYING_DAYS')),
  pledge_per_week numeric,
  default_weekly_target_days smallint CHECK (default_weekly_target_days BETWEEN 1 AND 6),
  created_by uuid NOT NULL REFERENCES identity.users(id),
  cancel_reason text CHECK (cancel_reason IN ('CREATOR_CANCELLED','INSUFFICIENT_PARTICIPANTS','NO_PARTICIPANTS','PLATFORM')),
  active_started_at timestamptz,
  grace_ends_at timestamptz,
  provisional_at timestamptz,
  dispute_window_ends_at timestamptz,
  provisional_revision integer NOT NULL DEFAULT 0,
  result_version integer NOT NULL DEFAULT 0,
  version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (template_id, template_version) REFERENCES arena.templates(template_id, template_version),
  CHECK (duration_days BETWEEN 7 AND 42 AND end_date = start_date + duration_days - 1),
  CHECK ((mode = 'CREW_GOAL') = (crew_metric IS NOT NULL AND pledge_per_week IS NOT NULL))
);
CREATE INDEX ON arena.challenges (crew_id, state);
CREATE INDEX ON arena.challenges (state) WHERE state IN ('SCHEDULED','ACTIVE','GRACE','PROVISIONAL');
COMMENT ON TABLE arena.challenges IS 'class A';

CREATE TABLE arena.participants (
  id uuid PRIMARY KEY,
  challenge_id uuid NOT NULL REFERENCES arena.challenges(id) ON DELETE CASCADE,
  user_id uuid REFERENCES identity.users(id) ON DELETE SET NULL,
  pseudonym text,
  state text NOT NULL CHECK (state IN ('JOINED','READY','ACTIVE','PAUSED','FINISHED','LEFT',
                                       'WITHDRAWN_HEALTH','REMOVED','EXPIRED')),
  state_reason text,
  metric text CHECK (metric IN ('ACTIVE_MINUTES','SESSIONS','STEPS','DISTANCE_WALK_RUN','DISTANCE_CYCLE',
                                'DISTANCE_SWIM','QUALIFYING_DAYS')),
  declared_step_source text,
  planned_active_days smallint CHECK (planned_active_days BETWEEN 2 AND 7),
  -- par snapshot (R-07)
  par_value numeric,
  par_source text,
  par_kind text CHECK (par_kind IN ('HISTORY','STARTER','COMEBACK','RESTORED_D1')),
  starter_level text,
  d1_flagged boolean,
  band_applied boolean,
  bound_clamped boolean,
  target_total numeric,
  cap_day numeric,
  par_inputs jsonb,
  par_scoring_version text,
  par_input_hash text,
  target_locked_at timestamptz,
  timezone text,
  is_minor_at_join boolean NOT NULL,
  comeback_declared_at timestamptz,
  -- R-09
  window_start_date date,
  window_days smallint,
  joined_on_day smallint,
  rules_ack_version text,
  consent_status text NOT NULL DEFAULT 'SATISFIED' CHECK (consent_status IN ('SATISFIED','PENDING')),
  share_activity_list boolean NOT NULL DEFAULT false,
  share_crew_contribution boolean NOT NULL DEFAULT false,
  joined_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (challenge_id, user_id),
  CHECK (NOT is_minor_at_join OR (NOT share_activity_list AND NOT share_crew_contribution)),
  CHECK (metric IS DISTINCT FROM 'STEPS' OR declared_step_source IS NOT NULL),
  CHECK (user_id IS NOT NULL OR pseudonym IS NOT NULL)
);
CREATE INDEX ON arena.participants (user_id, state);
COMMENT ON TABLE arena.participants IS 'class A; par_inputs owner-only';

CREATE TABLE arena.participant_pauses (
  participant_id uuid NOT NULL REFERENCES arena.participants(id) ON DELETE CASCADE,
  local_date date NOT NULL,
  cancelled_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (participant_id, local_date)
);

CREATE TABLE arena.qualifying_rules (
  participant_id uuid PRIMARY KEY REFERENCES arena.participants(id) ON DELETE CASCADE,
  metric text NOT NULL CHECK (metric IN ('ACTIVE_MINUTES','SESSIONS','STEPS','DISTANCE_WALK_RUN',
                                         'DISTANCE_CYCLE','DISTANCE_SWIM')),
  threshold numeric NOT NULL,
  weekly_target_days smallint NOT NULL CHECK (weekly_target_days BETWEEN 1 AND 6),
  w_raw numeric,
  w_floor numeric
);

CREATE TABLE arena.contributions (
  id uuid PRIMARY KEY,
  challenge_id uuid NOT NULL REFERENCES arena.challenges(id) ON DELETE CASCADE,
  participant_id uuid NOT NULL REFERENCES arena.participants(id) ON DELETE CASCADE,
  record_type text NOT NULL CHECK (record_type IN ('ACTIVITY','STEPS_DAY')),
  activity_id uuid,
  steps_day date,
  record_version integer NOT NULL DEFAULT 1,
  challenge_day smallint NOT NULL,
  amount numeric NOT NULL CHECK (amount >= 0),
  status text NOT NULL CHECK (status IN ('COUNTED','HELD','MERGED','PAUSED_DAY','OUT_OF_WINDOW',
                                         'WRONG_FAMILY','REMOVED_IN_DISPUTE')),
  markers text[] NOT NULL DEFAULT '{}',
  rule_version text NOT NULL,
  input_hash text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (challenge_id, participant_id, rule_version, input_hash),
  CHECK ((record_type = 'ACTIVITY') = (activity_id IS NOT NULL)),
  CHECK ((record_type = 'STEPS_DAY') = (steps_day IS NOT NULL))
);
CREATE INDEX ON arena.contributions (participant_id, challenge_day);

CREATE TABLE arena.daily_credits (
  participant_id uuid NOT NULL REFERENCES arena.participants(id) ON DELETE CASCADE,
  challenge_day smallint NOT NULL,
  local_date date NOT NULL,
  raw_amount numeric NOT NULL DEFAULT 0,
  held_amount numeric NOT NULL DEFAULT 0,
  counted_amount numeric NOT NULL DEFAULT 0 CHECK (counted_amount >= 0),
  qualifies boolean NOT NULL DEFAULT false,
  is_paused boolean NOT NULL DEFAULT false,
  steps_overlap_corrected boolean NOT NULL DEFAULT false,
  scoring_version text NOT NULL,
  input_hash text NOT NULL,
  frozen_at timestamptz,
  computed_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (participant_id, challenge_day),
  CHECK ((NOT is_paused) OR (counted_amount = 0 AND NOT qualifies))
);

CREATE TABLE arena.challenge_events (
  id uuid PRIMARY KEY,
  challenge_id uuid NOT NULL REFERENCES arena.challenges(id) ON DELETE CASCADE,
  transition text NOT NULL,
  transition_key text NOT NULL,
  from_state text,
  to_state text NOT NULL,
  reason text,
  actor_type text NOT NULL CHECK (actor_type IN ('USER','SCHEDULER','PLATFORM')),
  occurred_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (challenge_id, transition_key)
);

CREATE TABLE arena.activity_holds (
  id uuid PRIMARY KEY,
  record_type text NOT NULL CHECK (record_type IN ('ACTIVITY','STEPS_DAY')),
  record_id text NOT NULL,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  rule text NOT NULL CHECK (rule IN ('P-1','P-2','P-3','P-4','P-5','P-6','O-5')),
  rule_version text NOT NULL,
  state text NOT NULL DEFAULT 'OPEN' CHECK (state IN ('OPEN','CONFIRMED_BY_OWNER','EDITED','DELETED','RELEASED')),
  opened_at timestamptz NOT NULL DEFAULT now(),
  resolved_at timestamptz,
  resolution text,
  appealed boolean NOT NULL DEFAULT false
);
CREATE UNIQUE INDEX activity_holds_open_uq ON arena.activity_holds (record_type, record_id, rule) WHERE state = 'OPEN';
CREATE INDEX ON arena.activity_holds (user_id, state);

CREATE TABLE arena.appeals (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  object_type text NOT NULL CHECK (object_type IN ('HOLD','PLATFORM_ACTION')),
  object_id uuid NOT NULL,
  state text NOT NULL DEFAULT 'OPEN' CHECK (state IN ('OPEN','UPHELD','REJECTED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  resolved_at timestamptz,
  UNIQUE (user_id, object_type, object_id)
);

CREATE TABLE arena.results (
  challenge_id uuid NOT NULL REFERENCES arena.challenges(id) ON DELETE CASCADE,
  result_kind text NOT NULL CHECK (result_kind IN ('PROVISIONAL','FINAL')),
  revision integer NOT NULL,
  participant_id uuid NOT NULL REFERENCES arena.participants(id) ON DELETE CASCADE,
  completion numeric NOT NULL CHECK (completion >= 0 AND completion <= 1),
  score_rank_value numeric(6,4),
  rankable boolean NOT NULL,
  rank smallint,
  rank_group smallint,
  outcome text NOT NULL,
  markers text[] NOT NULL DEFAULT '{}',
  reason_code text,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (challenge_id, result_kind, revision, participant_id)
);

CREATE TABLE arena.challenge_results (
  challenge_id uuid NOT NULL REFERENCES arena.challenges(id) ON DELETE CASCADE,
  result_kind text NOT NULL CHECK (result_kind IN ('PROVISIONAL','FINAL')),
  revision integer NOT NULL,
  outcome text NOT NULL CHECK (outcome IN ('RANKED','REACHED','NOT_REACHED','NO_RESULT')),
  crew_target_g numeric,
  crew_progress numeric CHECK (crew_progress >= 0 AND crew_progress <= 1),
  reached_on_day smallint,
  reason_code text,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (challenge_id, result_kind, revision)
);

CREATE TABLE arena.disputes (
  id uuid PRIMARY KEY,
  challenge_id uuid NOT NULL REFERENCES arena.challenges(id) ON DELETE CASCADE,
  flagger_participant_id uuid NOT NULL REFERENCES arena.participants(id) ON DELETE CASCADE,
  owner_participant_id uuid NOT NULL REFERENCES arena.participants(id) ON DELETE CASCADE,
  target_type text NOT NULL CHECK (target_type IN ('CONTRIBUTION','PAR')),
  target_ref text NOT NULL,
  reason text NOT NULL,
  note text CHECK (char_length(note) <= 200),
  owner_note text CHECK (char_length(owner_note) <= 200),
  hide_flagger_identity boolean NOT NULL DEFAULT false,
  state text NOT NULL DEFAULT 'OPEN' CHECK (state IN ('OPEN','OWNER_RESPONDED','RESOLVED_WITHDRAWN_BY_OWNER',
                                                      'RESOLVED_KEPT_BY_OWNER','RESOLVED_DISMISSED_BY_FLAGGER',
                                                      'RESOLVED_EXPIRED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (flagger_participant_id <> owner_participant_id)
);
CREATE INDEX ON arena.disputes (challenge_id, state);

CREATE TABLE arena.engine_audit (
  id uuid PRIMARY KEY,
  challenge_id uuid,
  event text NOT NULL,
  actor_type text NOT NULL CHECK (actor_type IN ('USER','SCHEDULER','PLATFORM')),
  actor_ref text,
  object_type text,
  object_id text,
  rule_id text,
  rule_version text,
  decision text,
  payload_hash text,
  created_at timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE arena.engine_audit IS 'class A; hashes and decisions only, no values or notes (ADV-26); 12 months';

CREATE TABLE arena.user_integrity_state (
  user_id uuid PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
  attachment_required_until timestamptz,
  starter_races_used smallint NOT NULL DEFAULT 0,
  starter_first_used_at timestamptz
);

-- INV-01: pinned versions never change after SCHEDULED --------------------------
CREATE FUNCTION arena.challenges_pinned() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.state <> 'DRAFT' AND (NEW.template_version, NEW.rule_version, NEW.scoring_version, NEW.template_id,
      NEW.mode, NEW.start_date, NEW.duration_days)
      IS DISTINCT FROM (OLD.template_version, OLD.rule_version, OLD.scoring_version, OLD.template_id,
      OLD.mode, OLD.start_date, OLD.duration_days) THEN
    RAISE EXCEPTION 'INV-01: pinned challenge fields are immutable after SCHEDULED' USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER challenges_pinned BEFORE UPDATE ON arena.challenges FOR EACH ROW EXECUTE FUNCTION arena.challenges_pinned();

-- INV-02: inputs immutable after target_locked_at ------------------------------
CREATE FUNCTION arena.participants_locked() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.target_locked_at IS NOT NULL AND (NEW.metric, NEW.declared_step_source, NEW.planned_active_days,
      NEW.par_value, NEW.par_kind, NEW.target_total, NEW.cap_day, NEW.timezone, NEW.target_locked_at)
      IS DISTINCT FROM (OLD.metric, OLD.declared_step_source, OLD.planned_active_days,
      OLD.par_value, OLD.par_kind, OLD.target_total, OLD.cap_day, OLD.timezone, OLD.target_locked_at) THEN
    RAISE EXCEPTION 'INV-02: participant inputs are immutable after lock' USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER participants_locked BEFORE UPDATE ON arena.participants FOR EACH ROW EXECUTE FUNCTION arena.participants_locked();

CREATE FUNCTION arena.qualifying_rules_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE p record;
BEGIN
  SELECT is_minor_at_join, target_locked_at INTO p FROM arena.participants WHERE id = NEW.participant_id;
  IF p.is_minor_at_join AND NEW.weekly_target_days > 5 THEN
    RAISE EXCEPTION 'R-MIN-3: weekly_target_days <= 5 for minors' USING ERRCODE = 'check_violation';
  END IF;
  IF TG_OP = 'UPDATE' AND p.target_locked_at IS NOT NULL THEN
    RAISE EXCEPTION 'INV-02: qualifying rule is immutable after lock' USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER qualifying_rules_guard BEFORE INSERT OR UPDATE ON arena.qualifying_rules
  FOR EACH ROW EXECUTE FUNCTION arena.qualifying_rules_guard();
"""

GRANTS = r"""
GRANT SELECT, INSERT, UPDATE ON social.crews, social.crew_members, social.invitations TO pn_app;
GRANT SELECT, INSERT, DELETE ON social.reactions, social.blocks TO pn_app;
GRANT SELECT, INSERT ON moderation.reports, moderation.moderation_actions TO pn_app;
GRANT SELECT ON arena.templates TO pn_app;
GRANT SELECT, INSERT, UPDATE ON arena.challenges, arena.participants, arena.activity_holds, arena.appeals,
  arena.disputes, arena.user_integrity_state TO pn_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON arena.participant_pauses, arena.qualifying_rules,
  arena.contributions, arena.daily_credits TO pn_app;
-- INV-08: insert-only
GRANT SELECT, INSERT ON arena.challenge_events, arena.engine_audit, arena.results, arena.challenge_results TO pn_app;
"""

TEMPLATES = [
    (
        "pgr.move_your_way",
        "PERSONAL_GOAL_RACE",
        [7, 14, 21, 28],
        ["ACTIVE_MINUTES", "SESSIONS", "STEPS", "DISTANCE_WALK_RUN", "DISTANCE_CYCLE", "DISTANCE_SWIM"],
        {"duration_days": 14},
    ),
    ("pgr.minutes_only", "PERSONAL_GOAL_RACE", [7, 14, 21, 28], ["ACTIVE_MINUTES"], {"duration_days": 14}),
    (
        "cons.active_days",
        "CONSISTENCY",
        [14, 21, 28, 42],
        ["ACTIVE_MINUTES", "SESSIONS", "STEPS", "DISTANCE_WALK_RUN", "DISTANCE_CYCLE", "DISTANCE_SWIM"],
        {"duration_days": 28, "weekly_target_days": 3},
    ),
    ("crew.active_days_together", "CREW_GOAL", [14, 21, 28], ["QUALIFYING_DAYS"], {"duration_days": 28}),
    ("crew.minutes_together", "CREW_GOAL", [7, 14, 21, 28], ["ACTIVE_MINUTES"], {"duration_days": 14}),
]
REGIONS = ["TR", "EU", "AMERICAS", "ARAB"]


ARENA_SCORING_VERSION = "sv-1.1.0"


def upgrade() -> None:
    from project_next_api.modules.arena.engine.constants import ARENA_SEED

    op.execute(DDL)
    op.execute(GRANTS)
    # R-16: released rows are immutable, so the engine constants go into a new version that keeps the
    # sv-1.0.0 XP section and adds C's arena section. New challenges pin this version (R-VER-1).
    op.execute(
        "INSERT INTO arena.scoring_versions (scoring_version, rules_version, constants) "
        f"SELECT '{ARENA_SCORING_VERSION}', rules_version, constants || '{json.dumps(ARENA_SEED)}'::jsonb "
        "FROM arena.scoring_versions WHERE scoring_version = 'sv-1.0.0'"
    )
    for tid, mode, durations, metrics, defaults in TEMPLATES:
        op.execute(
            "INSERT INTO arena.templates (template_id, template_version, mode, durations, allowed_metrics, defaults, "
            f"regions) VALUES ('{tid}', '1.0.0', '{mode}', ARRAY{durations}::smallint[], ARRAY{metrics}::text[], "
            f"'{json.dumps(defaults)}'::jsonb, ARRAY{REGIONS}::text[])"
        )


def downgrade() -> None:
    op.execute("""
DROP TABLE IF EXISTS arena.user_integrity_state, arena.engine_audit, arena.disputes, arena.challenge_results,
  arena.results, arena.appeals, arena.activity_holds, arena.challenge_events, arena.daily_credits,
  arena.contributions, arena.qualifying_rules, arena.participant_pauses, arena.participants, arena.challenges,
  arena.templates CASCADE;
DROP FUNCTION IF EXISTS arena.challenges_pinned(), arena.participants_locked(), arena.qualifying_rules_guard();
DROP TABLE IF EXISTS moderation.moderation_actions, moderation.reports CASCADE;
DROP TABLE IF EXISTS social.blocks, social.reactions, social.invitations, social.crew_members, social.crews CASCADE;
""")
    op.execute(f"DELETE FROM arena.scoring_versions WHERE scoring_version = '{ARENA_SCORING_VERSION}'")
