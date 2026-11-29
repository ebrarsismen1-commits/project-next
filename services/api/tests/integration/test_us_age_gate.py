"""D-081 (Founder: "ABD'de 18+"): a US account needs 18+, with the same conservative month rule as the 16+ gate
(born in the current month 18 years ago counts as not yet 18). Other regions keep 16+ (D-027) and R-MIN for 16-17."""

from datetime import date

from tests.conftest import sign_in


def _born_months_ago(months: int) -> str:
    t = date.today()
    total = t.year * 12 + (t.month - 1) - months
    return f"{total // 12:04d}-{total % 12 + 1:02d}"


def _body(subject: str, months: int, region: str) -> dict:
    return {
        "subject": subject,
        "birth_year_month": _born_months_ago(months),
        "locale": "en",
        "timezone": "America/New_York",
        "region": region,
    }


async def test_us_17y11m_refused_and_nothing_stored(client):
    r = await client.post("/auth/dev", json=_body("us-17y11m", 17 * 12 + 11, "US"))
    assert r.status_code == 403 and r.json()["code"] == "age_gate_failed_region"
    r2 = await client.post("/auth/dev", json={"subject": "us-17y11m"})
    assert r2.status_code == 422 and r2.json()["code"] == "age_gate_required"


async def test_us_born_this_month_18_years_ago_still_refused(client):
    r = await client.post("/auth/dev", json=_body("us-18y0m", 18 * 12, "US"))
    assert r.status_code == 403 and r.json()["code"] == "age_gate_failed_region"


async def test_us_18y1m_accepted_as_adult(client):
    r = await client.post("/auth/dev", json=_body("us-18y1m", 18 * 12 + 1, "US"))
    assert r.status_code == 201
    h = {"Authorization": f"Bearer {r.json()['access_token']}"}
    me = (await client.get("/me", headers=h)).json()
    assert me["data_region"] == "US" and me["is_minor"] is False


async def test_us_under_16_also_gets_the_us_code(client):
    r = await client.post("/auth/dev", json=_body("us-15y", 15 * 12, "US"))
    assert r.status_code == 403 and r.json()["code"] == "age_gate_failed_region"


async def test_tr_16_to_17_still_accepted_as_minor(client):
    for subject, months in (("tr-16y1m", 16 * 12 + 1), ("tr-17y11m", 17 * 12 + 11)):
        r = await client.post("/auth/dev", json=_body(subject, months, "TR"))
        assert r.status_code == 201, r.text
        h = {"Authorization": f"Bearer {r.json()['access_token']}"}
        assert (await client.get("/me", headers=h)).json()["is_minor"] is True


async def test_tr_under_16_keeps_the_16_code(client):
    r = await client.post("/auth/dev", json=_body("tr-15y11m", 15 * 12 + 11, "TR"))
    assert r.status_code == 403 and r.json()["code"] == "age_gate_failed"


async def test_region_is_normalised_and_validated(client):
    r = await client.post("/auth/dev", json=_body("us-lower", 30 * 12, " us "))
    assert r.status_code == 201
    h = {"Authorization": f"Bearer {r.json()['access_token']}"}
    assert (await client.get("/me", headers=h)).json()["data_region"] == "US"
    bad = await client.post("/auth/dev", json=_body("mars", 30 * 12, "MARS"))
    assert bad.status_code == 422 and bad.json()["code"] == "validation_failed"


async def test_minor_cannot_switch_to_us(client):
    h = await sign_in(client, "tr-minor-switch", _born_months_ago(17 * 12), consents=False)
    r = await client.patch("/me", headers=h, json={"data_region": "US"})
    assert r.status_code == 403 and r.json()["code"] == "age_gate_failed_region"
    assert (await client.get("/me", headers=h)).json()["data_region"] == "TR"
    # Other regions stay open to a minor.
    r = await client.patch("/me", headers=h, json={"data_region": "EU"})
    assert r.status_code == 200 and r.json()["data_region"] == "EU"


async def test_adult_can_switch_to_us(client):
    h = await sign_in(client, "tr-adult-switch", _born_months_ago(30 * 12), consents=False)
    r = await client.patch("/me", headers=h, json={"data_region": "us"})
    assert r.status_code == 200 and r.json()["data_region"] == "US"
    bad = await client.patch("/me", headers=h, json={"data_region": "XX"})
    assert bad.status_code == 422
