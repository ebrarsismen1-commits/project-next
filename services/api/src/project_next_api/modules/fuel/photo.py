"""D-084 photo meal analysis: provider-agnostic analyzer interface and the deterministic fake.

The real provider is chosen later by the Founder (DPA, region, no-training terms, F-3); its adapter implements
`MealPhotoAnalyzer` and its key lives only in server secrets. Image bytes stay in memory for the call: nothing
here writes or logs the image.
"""

import hashlib
from dataclasses import asdict, dataclass
from typing import Protocol


@dataclass(frozen=True)
class Candidate:
    name: str
    food_id: str | None  # a catalogue match, or None
    grams: float
    kcal: float
    protein: float
    carb: float
    fat: float
    confidence: float  # 0..1

    def as_dict(self) -> dict:
        return asdict(self)


class MealPhotoAnalyzer(Protocol):
    async def analyze(self, image: bytes, locale: str) -> list[Candidate]: ...


# The fake's pool: catalogue foods (the router recomputes their nutrients from the catalogue) and one unmatched
# dish, so the app's "no catalogue match" path is exercised too. Nutrients are for the typical grams.
_POOL: tuple[tuple[str | None, dict[str, str], float, tuple[float, float, float, float]], ...] = (
    ("lentil-soup", {"en": "Lentil soup", "tr": "Mercimek çorbası"}, 250, (0, 0, 0, 0)),
    ("bulgur-pilaf", {"en": "Bulgur pilaf", "tr": "Bulgur pilavı"}, 180, (0, 0, 0, 0)),
    ("chicken-breast-grilled", {"en": "Grilled chicken breast", "tr": "Izgara tavuk göğsü"}, 150, (0, 0, 0, 0)),
    ("plain-yogurt", {"en": "Plain yogurt", "tr": "Sade yoğurt"}, 150, (0, 0, 0, 0)),
    ("banana", {"en": "Banana", "tr": "Muz"}, 120, (0, 0, 0, 0)),
    (None, {"en": "Mixed green salad", "tr": "Karışık yeşil salata"}, 120, (40, 2, 6, 1.5)),
)


class FakeAnalyzer:
    """Deterministic: the same bytes always give the same candidates (dev and tests only)."""

    async def analyze(self, image: bytes, locale: str) -> list[Candidate]:
        d = hashlib.sha256(image).digest()  # in memory only, never stored
        lang = "tr" if locale.lower().startswith("tr") else "en"
        out: list[Candidate] = []
        for i in range(1 + d[0] % 3):
            food_id, names, grams, (k, p, c, f) = _POOL[(d[1] + i * 2) % len(_POOL)]
            if any(x.name == names[lang] for x in out):
                continue
            g = round(grams * (0.8 + (d[2 + i] % 41) / 100))  # 0.80..1.20 of the typical portion
            out.append(
                Candidate(
                    name=names[lang],
                    food_id=food_id,
                    grams=float(g),
                    kcal=round(k * g / grams, 1),
                    protein=round(p * g / grams, 1),
                    carb=round(c * g / grams, 1),
                    fat=round(f * g / grams, 1),
                    confidence=round(0.45 + (d[8 + i] % 50) / 100, 2),  # 0.45..0.94
                )
            )
        return out


def get_analyzer(provider: str) -> MealPhotoAnalyzer | None:
    """PN_MEAL_PHOTO_PROVIDER: none (feature off) | fake. A real adapter slot is added with the Founder's choice."""
    if provider == "fake":
        return FakeAnalyzer()
    return None
