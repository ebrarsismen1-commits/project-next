"""The par week is the server's ISO week (Mon..Sun), independent of the client's locale."""

from datetime import date

from project_next_api.modules.home.router import par_week_bounds


def test_saturday_belongs_to_the_week_that_started_on_monday():
    # 2026-11-28 is a Saturday: an ar device (Saturday week start) must still see Mon 23 .. Sun 29.
    assert par_week_bounds(date(2026, 11, 28)) == (date(2026, 11, 23), date(2026, 11, 29))


def test_monday_and_sunday_edges():
    assert par_week_bounds(date(2026, 11, 23)) == (date(2026, 11, 23), date(2026, 11, 29))
    assert par_week_bounds(date(2026, 11, 29)) == (date(2026, 11, 23), date(2026, 11, 29))
    assert par_week_bounds(date(2026, 11, 30)) == (date(2026, 11, 30), date(2026, 12, 6))
