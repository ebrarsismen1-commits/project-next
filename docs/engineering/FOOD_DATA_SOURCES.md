# Food Data Sources — Evaluation (RK-006)

- **Maintainer:** Engineering workstream
- **Status:** `Proposed`. Desk research on 2026-11-24. Licence statements below come from the providers' public pages and **must be re-read in full (terms of use) before any data is ingested**. No provider has been contacted, signed up for or paid.
- **Constraint:** no paid provider without Founder approval.

## 1. Requirements

- Calories, protein, carbohydrate, fat per 100 g / 100 ml, plus serving sizes (R-001, R-002).
- Good coverage of Turkish generic foods and dishes (e.g. mercimek çorbası, simit, lahmacun) and Turkish packaged products.
- Licence allows commercial use in a closed-source app; obligations (attribution, share-alike) must be acceptable.
- Data quality can be traced: source and confidence stored per food item.

## 2. Candidates

| Source | Licence / terms (as published) | Turkish coverage | Cost / limits | Assessment |
|---|---|---|---|---|
| **TürKomp** (Turkish national food composition database; built under TÜBİTAK, now run by the Ministry of Agriculture and Forestry / TAGEM) | **No public licence or API terms found.** Older project documents mention data-set sales and memberships | Best coverage of Turkish generic foods; lab-analysed | Website search is free; no API found | Most valuable for Turkish generic foods, but **reuse rights are unknown**. Needs written permission or a licence from the operator (external contact → governance/Founder) |
| **Open Food Facts** | Database under ODbL (share-alike for derived databases made public), contents under DbCL, images under CC BY-SA | Crowd-sourced packaged products; Turkish coverage unmeasured | Free; API and bulk dumps | Usable for barcode/packaged foods. ODbL share-alike applies if we publicly use a derived database. Store OFF data separately from our own data and attribute it. Data quality varies |
| **USDA FoodData Central** | US government data; generally described as public domain — confirm in the official "Licensing" section of the API guide | US foods; useful only as fallback for generic ingredients | Free key; documented default 1,000 requests/hour per IP | Good quality and permissive licence; weak for Turkish dishes |
| **FatSecret Platform API** | Free Basic and Premier Free tiers need attribution, and attribution must be kept even after leaving the service | Turkey/Turkish localization exists but is a **premium feature for select accounts**; free tiers are US-only | Free tiers US only; localized data needs a paid or approved account | Turkish data not available for free → **needs Founder approval** before any further step |
| Other commercial APIs (e.g. Edamam, Nutritionix) | Commercial terms | Unverified | Paid | Not evaluated further (paid; constraint) |
| **Own curated dataset** | Ours | Built for TR dishes from recipes and permissively licensed ingredient data | Editorial effort | Needed anyway for common Turkish dishes and portions |

## 3. Recommendation (Proposed)

A layered approach where every food item stores `source`, `source_id`, `licence` and `last_verified_at`:

1. **Curated core (own data):** the 300–500 most common Turkish foods and dishes. Built from permissively licensed ingredient data (USDA, and TürKomp if permission is granted) and standard recipes. Each entry cites its source and recipe assumptions. A dietitian panel is out of v1 scope (D-020), so accuracy depends on documented sources and a second-person review.
2. **Packaged products:** Open Food Facts, queried live by barcode or text and cached with attribution, kept in a separate table to keep ODbL obligations contained. A legal check of the ODbL implications is recommended before launch.
3. **User custom foods:** private to the user by default. Never merged into the shared database without review.
4. **Search:** PostgreSQL full-text search with a Turkish dictionary plus `pg_trgm` for typos and diacritics (ç/c, ğ/g, ı/i, ö/o, ş/s, ü/u). No external search service.

## 4. Nutrient calculation rules

- Store nutrients per 100 g (or 100 ml) as `numeric` (exact decimals), not float.
- Servings map to grams (`serving_g`). Logged quantity × serving grams / 100 × nutrient value, rounded only for display.
- Energy is stored as given by the source; if missing, derived with the 4/4/9 kcal factors and flagged `derived=true`.
- Unit conversion table (g, ml, piece, tablespoon, cup, portion) per food. Volume → mass needs a per-food density; no generic density is assumed.

## 5. Actions needing governance / Founder

| # | Action | Type |
|---|---|---|
| 1 | Contact TAGEM / TürKomp to ask about reuse and licensing for a commercial app | External communication |
| 2 | Decide whether to request FatSecret Turkish-data pricing | External communication; possible spending |
| 3 | Legal review of ODbL obligations | Possible spending |
| 4 | Confirm that a non-dietitian review of the curated core is acceptable for v1 (D-020 excludes a dietitian panel; accuracy risk stays with RK-006) | Founder decision |
