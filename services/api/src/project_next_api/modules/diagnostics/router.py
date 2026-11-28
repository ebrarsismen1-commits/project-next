"""T-6: crash reports the user chose to send from the app (opt-in, off by default). No vendor, no table: each
entry becomes one scrubbed structured log line, kept for the host's log retention (ADR-0008: 30 days).

Not logged: the user id, emails, or digits in messages (weights, dates, counts). Stack frames are kept only
from our own package (file:line), which carry no user values.
"""

import logging
import re

from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field

from project_next_api.core.security import CurrentUser, current_user

router = APIRouter(tags=["Diagnostics"])
log = logging.getLogger("project_next_api.crash")

_EMAIL = re.compile(r"[\w.+-]+@[\w-]+(\.[\w-]+)+")
_DIGITS = re.compile(r"\d+(?:[.,]\d+)?")
OWN_FRAME = "package:project_next/"


class CrashEntry(BaseModel):
    at: str = Field(max_length=40)
    type: str = Field(max_length=80)
    message: str = Field(default="", max_length=500)
    stack: list[str] = Field(default_factory=list, max_length=30)


class CrashReport(BaseModel):
    app_version: str = Field(max_length=40)
    platform: str = Field(max_length=40)
    entries: list[CrashEntry] = Field(max_length=20)


def scrub(message: str) -> str:
    return _DIGITS.sub("#", _EMAIL.sub("[email]", message))


@router.post("/diagnostics/crash-reports", status_code=202)
async def crash_reports(body: CrashReport, u: CurrentUser = Depends(current_user)):
    for e in body.entries:
        log.warning(
            "crash_report",
            extra={
                "app_version": body.app_version,
                "platform": body.platform,
                "at": e.at,
                "error_type": e.type,
                "crash_message": scrub(e.message),
                "stack": [f[:300] for f in e.stack if OWN_FRAME in f][:15],
            },
        )
    return {"accepted": len(body.entries)}
