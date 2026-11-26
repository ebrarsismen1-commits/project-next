"""Phase 3 slice: identity, track, fuel, progression, arena.scoring_versions (DATABASE_SCHEMA v1 + §12).

Revision ID: 0001
Revises:
"""

import json
from pathlib import Path

from alembic import op

revision = "0001"
down_revision = None
branch_labels = None
depends_on = None

SCHEMAS = ["identity", "social", "track", "fuel", "progression", "arena", "moderation"]

DDL = r"""
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pn_app') THEN CREATE ROLE pn_app NOLOGIN; END IF;
END $$;
GRANT pn_app TO CURRENT_USER;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- identity -------------------------------------------------------------
CREATE TABLE identity.users (
  id uuid PRIMARY KEY,
  email citext,
  display_name text,
  birth_year_month date NOT NULL CHECK (extract(day FROM birth_year_month) = 1),
  data_region text NOT NULL,
  locale text NOT NULL DEFAULT 'en',
  timezone text NOT NULL DEFAULT 'UTC',
  status text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE','PENDING_DELETION','DELETED')),
  deletion_requested_at timestamptz,
  purge_after timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE identity.user_identities (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  provider text NOT NULL CHECK (provider IN ('APPLE','GOOGLE','DEV')),
  provider_subject text NOT NULL,
  email text,
  apple_refresh_token_enc bytea,
  linked_at timestamptz NOT NULL DEFAULT now(),
  last_auth_at timestamptz,
  revoked_at timestamptz,
  UNIQUE (provider, provider_subject),
  UNIQUE (user_id, provider)
);
CREATE TABLE identity.consents (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  purpose text NOT NULL,
  granted boolean NOT NULL,
  notice_version text NOT NULL,
  region text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON identity.consents (user_id, purpose, created_at DESC);
CREATE TABLE identity.sessions (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  refresh_token_hash text NOT NULL,
  family_id uuid NOT NULL,
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- track ----------------------------------------------------------------
CREATE TABLE track.activities (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  source text NOT NULL CHECK (source IN ('MANUAL','DEVICE:healthkit','DEVICE:health_connect')),
  source_id text,
  origin_app text,
  activity_type text NOT NULL,
  activity_family text NOT NULL CHECK (activity_family IN ('WALK_RUN','CYCLE','SWIM','STRENGTH_MOBILITY','OTHER')),
  family_rule_version text NOT NULL,
  started_at timestamptz NOT NULL,
  ended_at timestamptz NOT NULL,
  timezone text NOT NULL,
  duration_s integer NOT NULL,
  distance_m numeric,
  has_workout_summary boolean NOT NULL DEFAULT false,
  first_seen_at timestamptz NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  trust text NOT NULL CHECK (trust IN ('SELF_REPORTED','DEVICE_SOURCED','FLAGGED')),
  merged_into_id uuid REFERENCES track.activities(id) ON DELETE SET NULL,
  overlap_flags text[] NOT NULL DEFAULT '{}',
  hold_reason text,
  same_workout_answer boolean,
  deleted_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ended_at > started_at)
);
CREATE UNIQUE INDEX activities_source_uq ON track.activities (user_id, source, source_id) WHERE source_id IS NOT NULL;
CREATE INDEX ON track.activities (user_id, started_at);
CREATE INDEX activities_range_gist ON track.activities USING gist (user_id, tstzrange(started_at, ended_at));

CREATE TABLE track.step_samples (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  source text NOT NULL,
  source_device_key text NOT NULL,
  source_id text NOT NULL,
  started_at timestamptz NOT NULL,
  ended_at timestamptz NOT NULL,
  steps numeric NOT NULL CHECK (steps >= 0),
  first_seen_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ended_at >= started_at),
  UNIQUE (user_id, source, source_id)
);
CREATE INDEX ON track.step_samples (user_id, source_device_key, started_at);

CREATE TABLE track.daily_steps (
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  source text NOT NULL,
  source_device_key text NOT NULL,
  local_date date NOT NULL,
  timezone text NOT NULL,
  steps_union integer NOT NULL,
  steps_raw numeric NOT NULL,
  overlap_share numeric NOT NULL,
  overlap_corrected boolean NOT NULL,
  algo_version text NOT NULL,
  computed_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, source, source_device_key, local_date)
);

-- fuel -----------------------------------------------------------------
CREATE TABLE fuel.foods (
  id text PRIMARY KEY,
  source text NOT NULL CHECK (source IN ('CURATED','USDA','TURKOMP','SAMPLE')),
  licence text NOT NULL,
  name_en text NOT NULL,
  name_tr text NOT NULL,
  kcal_100 numeric NOT NULL CHECK (kcal_100 >= 0),
  protein_100 numeric NOT NULL CHECK (protein_100 >= 0),
  carb_100 numeric NOT NULL CHECK (carb_100 >= 0),
  fat_100 numeric NOT NULL CHECK (fat_100 >= 0),
  basis text NOT NULL CHECK (basis IN ('G','ML'))
);
CREATE INDEX foods_name_trgm ON fuel.foods USING gin ((name_en || ' ' || name_tr) gin_trgm_ops);
CREATE TABLE fuel.servings (
  id text PRIMARY KEY,
  food_id text NOT NULL REFERENCES fuel.foods(id),
  label_en text NOT NULL,
  label_tr text NOT NULL,
  grams numeric NOT NULL CHECK (grams > 0)
);
CREATE TABLE fuel.food_logs (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  local_date date NOT NULL,
  meal text NOT NULL CHECK (meal IN ('BREAKFAST','LUNCH','DINNER','SNACK')),
  food_id text NOT NULL REFERENCES fuel.foods(id),
  serving_id text REFERENCES fuel.servings(id),
  quantity numeric NOT NULL CHECK (quantity > 0),
  grams numeric NOT NULL CHECK (grams > 0),
  kcal numeric NOT NULL, protein numeric NOT NULL, carb numeric NOT NULL, fat numeric NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON fuel.food_logs (user_id, local_date);
CREATE TABLE fuel.nutrition_log_days (
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  local_date date NOT NULL,
  PRIMARY KEY (user_id, local_date)
);
CREATE TABLE fuel.nutrition_targets (
  user_id uuid PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
  enabled boolean NOT NULL DEFAULT false,
  kcal numeric, protein_g numeric, carb_g numeric, fat_g numeric,
  bound_version text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- arena (scoring constants only in this migration; DATABASE_SCHEMA §12) ----
CREATE TABLE arena.scoring_versions (
  scoring_version text PRIMARY KEY,
  rules_version text NOT NULL,
  constants jsonb NOT NULL,
  released_at timestamptz NOT NULL DEFAULT now()
);

-- progression ------------------------------------------------------------
CREATE TABLE progression.xp_ledger (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  local_date date NOT NULL,
  source text NOT NULL CHECK (source IN ('ACTIVE_DAY','CHALLENGE_FINISHED','PAR_MET','CONSISTENCY_ON_TARGET',
                                          'CREW_GOAL_REACHED','NUTRITION_LOG_DAY','REVERSAL')),
  challenge_id text,
  ref_id text,
  amount integer NOT NULL CHECK (amount <> 0),
  reverses_id uuid UNIQUE REFERENCES progression.xp_ledger(id),
  idempotency_key text NOT NULL UNIQUE,
  scoring_version text NOT NULL REFERENCES arena.scoring_versions(scoring_version),
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((source = 'REVERSAL') = (reverses_id IS NOT NULL))
);
CREATE INDEX ON progression.xp_ledger (user_id, local_date);
CREATE TABLE progression.xp_daily (
  user_id uuid NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
  local_date date NOT NULL,
  total integer NOT NULL DEFAULT 0,
  behaviour_total integer NOT NULL DEFAULT 0,
  nutrition_total integer NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id, local_date)
);
"""

GRANTS = r"""
GRANT USAGE ON SCHEMA identity, social, track, fuel, progression, arena, moderation TO pn_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA identity, track, fuel TO pn_app;
REVOKE INSERT, UPDATE, DELETE ON fuel.foods, fuel.servings FROM pn_app;
GRANT SELECT ON arena.scoring_versions TO pn_app;
GRANT SELECT, INSERT ON progression.xp_ledger TO pn_app;  -- append-only (D-040, XP-13)
GRANT SELECT, INSERT, UPDATE, DELETE ON progression.xp_daily TO pn_app;
"""

SCORING_V1 = {
    "xp": {
        "ACTIVE_DAY": 10,
        "NUTRITION_LOG_DAY": 5,
        "CHALLENGE_FINISHED": 30,
        "PAR_MET": 30,
        "CONSISTENCY_ON_TARGET": 30,
        "CREW_GOAL_REACHED": 30,
    },
    "behaviour_sources": ["ACTIVE_DAY", "NUTRITION_LOG_DAY"],
    "behaviour_daily_cap": 50,
    "challenge_xp_cap": 60,
    "active_day_min_minutes": 10,  # confirmed by C (RV-1)
    "active_day_min_steps": 2000,  # SCORING_SPEC §10.1 (RV-1)
    "backdate_hours": 48,  # D-059, rolling from entry time
    "fuel_target_kcal_min": None,  # D-059/D-060: no uncited value; refused while NULL
}


def upgrade() -> None:
    for s in SCHEMAS:
        op.execute(f"CREATE SCHEMA IF NOT EXISTS {s}")
    op.execute(DDL)
    op.execute(GRANTS)
    op.execute(
        "INSERT INTO arena.scoring_versions (scoring_version, rules_version, constants) "
        f"VALUES ('sv-1.0.0', 'rules-1.1.0', '{json.dumps(SCORING_V1)}'::jsonb)"
    )
    foods = json.loads((Path(__file__).parents[2] / "src/project_next_api/modules/fuel/sample_foods.json").read_text())
    for f in foods:
        op.execute(
            "INSERT INTO fuel.foods VALUES ("
            + ", ".join(
                _q(f[k])
                for k in [
                    "id",
                    "source",
                    "licence",
                    "name_en",
                    "name_tr",
                    "kcal_100",
                    "protein_100",
                    "carb_100",
                    "fat_100",
                    "basis",
                ]
            )
            + ")"
        )
        for sv in f["servings"]:
            op.execute(
                f"INSERT INTO fuel.servings VALUES ({_q(sv['id'])}, {_q(f['id'])}, {_q(sv['label_en'])}, "
                f"{_q(sv['label_tr'])}, {sv['grams']})"
            )


def _q(v) -> str:
    if isinstance(v, (int, float)):
        return str(v)
    return "'" + str(v).replace("'", "''") + "'"


def downgrade() -> None:
    for s in reversed(SCHEMAS):
        op.execute(f"DROP SCHEMA IF EXISTS {s} CASCADE")
