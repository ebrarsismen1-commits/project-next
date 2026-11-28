"""Brand / S-535: the data export promises "recorded routes (GPX)". Each stored route is in the export as GPX 1.1,
owner-only, one trkpt per stored (trimmed) point."""

import xml.etree.ElementTree as ET

from tests.integration.test_gps_activities import body, gps_sign_in, post

NS = {"g": "http://www.topografix.com/GPX/1/1"}


async def test_export_includes_routes_as_gpx(client):
    h = await gps_sign_in(client, subject="gpx-owner")
    a = (await post(client, h, body())).json()
    route = (await client.get(f"/track/gps-activities/{a['id']}/route", headers=h)).json()["points"]

    other = await gps_sign_in(client, subject="gpx-other")
    await post(client, other, body())

    export = (await client.post("/me/exports", headers=h)).json()
    assert len(export["routes"]) == 1  # mine only
    r = export["routes"][0]
    assert r["activity_id"] == a["id"] and r["activity_type"] == "running"
    gpx = r["gpx"]
    assert gpx.startswith('<?xml version="1.0" encoding="UTF-8"?>')
    root = ET.fromstring(gpx.encode())
    assert root.tag == "{http://www.topografix.com/GPX/1/1}gpx" and root.get("version") == "1.1"
    pts = root.findall(".//g:trk/g:trkseg/g:trkpt", NS)
    assert len(pts) == len(route)
    first = pts[0]
    assert abs(float(first.get("lat")) - route[0]["lat"]) < 1e-9
    assert abs(float(first.get("lon")) - route[0]["lon"]) < 1e-9
    assert first.find("g:time", NS).text.endswith("Z")


async def test_export_without_routes_has_an_empty_list(client):
    h = await gps_sign_in(client, subject="gpx-none")
    assert (await client.post("/me/exports", headers=h)).json()["routes"] == []
