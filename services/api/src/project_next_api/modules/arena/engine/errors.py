"""Engine rule violations. `code` is the lowercase snake API code (API_CONTRACT §4, ADR-0004)."""

from __future__ import annotations


class EngineError(Exception):
    def __init__(self, code: str, detail: str = "") -> None:
        super().__init__(f"{code}: {detail}" if detail else code)
        self.code = code
        self.detail = detail
