"""Fuel API: food search, logging (nutrients snapshotted), daily summary with energy split,
optional adult-only target. No deficit / remaining fields anywhere (R-021, D-017)."""

import uuid
from datetime import date, timedelta
from typing import Literal

from fastapi import APIRouter, Depends, Response
from pydantic import BaseModel, Field
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from project_next_api.core.config import get_settings
from project_next_api.core.consent import require_consent
from project_next_api.core.db import get_session
from project_next_api.core.errors import ApiError
from project_next_api.core.security import CurrentUser, current_user
from project_next_api.modules.progression import service as xp

router = APIRouter(prefix="/fuel", tags=["Fuel"])


def _f(v):
    return float(v) if v is not None else None


@router.get("/foods")
async def search_foods(
    q: str = "", u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    rows = (
        await s.execute(
            text(
                "select * from fuel.foods where :q = '' or (name_en || ' ' || name_tr) ilike '%' || :q || '%'"
                " or similarity(name_en || ' ' || name_tr, :q) > 0.2 order by similarity(name_en || ' ' || name_tr, :q) desc,"
                " name_en limit 30"
            ),
            {"q": q.strip()},
        )
    ).all()
    out = []
    for r in rows:
        sv = (
            await s.execute(
                text("select id, label_en, label_tr, grams from fuel.servings where food_id=:f"), {"f": r.id}
            )
        ).all()
        out.append(
            {
                "id": r.id,
                "name_en": r.name_en,
                "name_tr": r.name_tr,
                "kcal_100": _f(r.kcal_100),
                "protein_100": _f(r.protein_100),
                "carb_100": _f(r.carb_100),
                "fat_100": _f(r.fat_100),
                "basis": r.basis,
                "source": r.source,
                "attribution": r.licence,
                "servings": [
                    {"id": x.id, "label_en": x.label_en, "label_tr": x.label_tr, "grams": _f(x.grams)} for x in sv
                ],
            }
        )
    return {"items": out}


class FoodLogInput(BaseModel):
    local_date: date
    meal: Literal["BREAKFAST", "LUNCH", "DINNER", "SNACK"]
    food_id: str
    serving_id: str | None = None
    quantity: float = Field(gt=0, le=50)


def _log_out(r) -> dict:
    return {
        "id": str(r.id),
        "local_date": r.local_date.isoformat(),
        "meal": r.meal,
        "food_id": r.food_id,
        "serving_id": r.serving_id,
        "quantity": _f(r.quantity),
        "grams": _f(r.grams),
        "kcal": _f(r.kcal),
        "protein": _f(r.protein),
        "carb": _f(r.carb),
        "fat": _f(r.fat),
    }


@router.post("/logs", status_code=201)
async def create_log(
    body: FoodLogInput, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    await require_consent(s, u.id, "SENSITIVE_DATA_PROCESSING")
    food = (await s.execute(text("select * from fuel.foods where id=:f"), {"f": body.food_id})).one_or_none()
    if food is None:
        raise ApiError(404, "food_not_found", "Food not found")
    grams = 100.0 * body.quantity
    if body.serving_id:
        g = (
            await s.execute(
                text("select grams from fuel.servings where id=:i and food_id=:f"),
                {"i": body.serving_id, "f": body.food_id},
            )
        ).scalar_one_or_none()
        if g is None:
            raise ApiError(422, "serving_not_found", "Serving not found for this food")
        grams = float(g) * body.quantity
    k = grams / 100.0
    lid = uuid.uuid7()
    await s.execute(
        text(
            "insert into fuel.food_logs (id, user_id, local_date, meal, food_id, serving_id, quantity, grams, kcal, protein,"
            " carb, fat) values (:i,:u,:d,:m,:f,:sv,:q,:g,:k,:p,:c,:fat)"
        ),
        {
            "i": lid,
            "u": u.id,
            "d": body.local_date,
            "m": body.meal,
            "f": body.food_id,
            "sv": body.serving_id,
            "q": body.quantity,
            "g": grams,
            "k": float(food.kcal_100) * k,
            "p": float(food.protein_100) * k,
            "c": float(food.carb_100) * k,
            "fat": float(food.fat_100) * k,
        },
    )
    await s.execute(
        text("insert into fuel.nutrition_log_days values (:u,:d) on conflict do nothing"),
        {"u": u.id, "d": body.local_date},
    )
    # Personal, non-competitive XP only (D-017); none for minors (R-MIN-4).
    await xp.award(s, u.id, "NUTRITION_LOG_DAY", body.local_date, is_minor=u.is_minor)
    r = (await s.execute(text("select * from fuel.food_logs where id=:i"), {"i": lid})).one()
    return _log_out(r)


@router.get("/logs")
async def list_logs(
    date: date, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    await require_consent(s, u.id, "SENSITIVE_DATA_PROCESSING")
    rows = (
        await s.execute(
            text("select * from fuel.food_logs where user_id=:u and local_date=:d order by created_at"),
            {"u": u.id, "d": date},
        )
    ).all()
    return [_log_out(r) for r in rows]


@router.delete("/logs/{log_id}", status_code=204)
async def delete_log(
    log_id: str, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    r = (
        await s.execute(
            text("delete from fuel.food_logs where id=:i and user_id=:u returning local_date"), {"i": log_id, "u": u.id}
        )
    ).one_or_none()
    if r is None:
        raise ApiError(404, "not_found", "Log not found")
    left = (
        await s.execute(
            text("select 1 from fuel.food_logs where user_id=:u and local_date=:d"), {"u": u.id, "d": r.local_date}
        )
    ).first()
    if not left:
        await s.execute(
            text("delete from fuel.nutrition_log_days where user_id=:u and local_date=:d"),
            {"u": u.id, "d": r.local_date},
        )
        award = await xp.active_award_for(s, u.id, "NUTRITION_LOG_DAY", r.local_date)
        if award:
            await xp.reverse(s, award)
    return Response(status_code=204)


@router.get("/summary")
async def summary(
    from_date: date,
    to_date: date,
    u: CurrentUser = Depends(current_user),
    s: AsyncSession = Depends(get_session, scope="function"),
):
    await require_consent(s, u.id, "SENSITIVE_DATA_PROCESSING")
    rows = {
        r.local_date: r
        for r in (
            await s.execute(
                text(
                    "select local_date, sum(kcal) kcal, sum(protein) protein, sum(carb) carb, sum(fat) fat, count(*) n"
                    " from fuel.food_logs where user_id=:u and local_date between :a and :b group by local_date"
                ),
                {"u": u.id, "a": from_date, "b": to_date},
            )
        ).all()
    }
    out = []
    d = from_date
    while d <= to_date:
        r = rows.get(d)
        p, c, f = (float(r.protein), float(r.carb), float(r.fat)) if r else (0.0, 0.0, 0.0)
        energy = p * 4 + c * 4 + f * 9
        split = (
            {"protein": p * 4 / energy, "carb": c * 4 / energy, "fat": f * 9 / energy}
            if energy
            else {"protein": 0.0, "carb": 0.0, "fat": 0.0}
        )
        out.append(
            {
                "local_date": d.isoformat(),
                "kcal": round(float(r.kcal), 1) if r else 0.0,
                "protein": round(p, 1),
                "carb": round(c, 1),
                "fat": round(f, 1),
                "entries": int(r.n) if r else 0,
                "energy_split": split,
            }
        )
        d += timedelta(days=1)
    return out


class TargetIn(BaseModel):
    enabled: bool = False
    kcal: float | None = Field(default=None, gt=0)
    protein_g: float | None = Field(default=None, ge=0)
    carb_g: float | None = Field(default=None, ge=0)
    fat_g: float | None = Field(default=None, ge=0)


@router.get("/targets")
async def get_target(u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")):
    r = (await s.execute(text("select * from fuel.nutrition_targets where user_id=:u"), {"u": u.id})).one_or_none()
    if r is None:
        return {"enabled": False, "kcal": None, "protein_g": None, "carb_g": None, "fat_g": None}
    return {
        "enabled": r.enabled,
        "kcal": _f(r.kcal),
        "protein_g": _f(r.protein_g),
        "carb_g": _f(r.carb_g),
        "fat_g": _f(r.fat_g),
    }


@router.put("/targets")
async def set_target(
    body: TargetIn, u: CurrentUser = Depends(current_user), s: AsyncSession = Depends(get_session, scope="function")
):
    if not get_settings().feature_fuel_reference:
        raise ApiError(404, "feature_disabled", "Not available yet")
    if u.is_minor:
        raise ApiError(403, "target_not_available_for_minors", "Targets are not available for this account")
    c = await xp.constants(s)
    minimum = c.get("fuel_target_kcal_min")
    if minimum is None:  # D-059/D-060: no reviewed value exists yet → refuse neutrally
        raise ApiError(409, "target_unavailable", "Not available yet")
    if body.enabled and body.kcal is not None and body.kcal < float(minimum):
        raise ApiError(422, "target_below_minimum", "This target is below the supported range")
    await s.execute(
        text(
            "insert into fuel.nutrition_targets (user_id, enabled, kcal, protein_g, carb_g, fat_g, bound_version)"
            " values (:u,:e,:k,:p,:c,:f,:bv) on conflict (user_id) do update set enabled=excluded.enabled,"
            " kcal=excluded.kcal, protein_g=excluded.protein_g, carb_g=excluded.carb_g, fat_g=excluded.fat_g,"
            " bound_version=excluded.bound_version, updated_at=now()"
        ),
        {
            "u": u.id,
            "e": body.enabled,
            "k": body.kcal,
            "p": body.protein_g,
            "c": body.carb_g,
            "f": body.fat_g,
            "bv": xp.SCORING_VERSION,
        },
    )
    return await get_target(u, s)
