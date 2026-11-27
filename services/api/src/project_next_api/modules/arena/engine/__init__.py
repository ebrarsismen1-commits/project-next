"""Challenge Engine rules (C4, Phase 4, D-067).

Pure functions only: no database, clock or network access. Every function takes
its inputs and an `EngineConstants` built from the pinned `arena.scoring_versions`
row, and returns plain dataclasses that the arena service persists.

Rule references point to docs/challenge (CHALLENGE_RULES rules-1.1.0,
SCORING_SPEC, STATE_MACHINE, PAR_BASELINE_PROPOSAL, ANTI_CHEAT, TEST_MATRIX).
"""

from .errors import EngineError

__all__ = ["EngineError"]
