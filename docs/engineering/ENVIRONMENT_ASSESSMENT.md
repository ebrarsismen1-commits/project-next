# Environment Assessment

- **Observed:** 2026-11-24, by the Engineering session, using read-only commands (`sw_vers`, `flutter doctor`, `--version` checks).
- **Status:** Observed facts. Not a decision.

## Machine

| Item | Value |
|---|---|
| OS | macOS 27.0.1 (26A434) |
| CPU / RAM | Apple M5 (arm64) / 16 GB |
| Free disk | ~456 GB |

## Toolchain

| Tool | Observed | Notes |
|---|---|---|
| Flutter / Dart | 3.47.2 stable / Dart 3.13.2 | `flutter` reports a newer version is available |
| Xcode | 27.2 (27B52), CocoaPods present | `flutter doctor` iOS check passes |
| Android SDK | Platforms android-36, android-37.0; build-tools 36.0.0; NDK; emulator; Android Studio | `flutter doctor`: **Android licenses not accepted**. Founder must run `flutter doctor --android-licenses` (licence acceptance is the Founder's action) |
| Java | No system JDK | Android Studio's bundled JDK is expected to be used by Flutter; confirm on first Android build |
| Python | 3.9.6 (system), 3.12.16, 3.14.10 (Homebrew) | |
| uv | 0.13.9 (Homebrew) | Installed 2026-11-24 with Founder approval |
| gitleaks | 8.30.1 (Homebrew) | Installed 2026-11-24 with Founder approval |
| pre-commit | 4.7.0 (Homebrew) | Installed 2026-11-24 with Founder approval |
| Docker | CLI 29.7.2, Docker Desktop installed | Daemon was not running at inspection; Docker Desktop launched 2026-11-24. `postgres:18` image not yet pulled |
| PostgreSQL | Not installed locally | Planned via Docker (ADR-0005) |
| git / gh | git 2.54.0; gh authenticated | |

## Upstream versions checked (2026-11-24)

Snapshot from official release pages and package indexes. Exact versions are pinned by lockfiles at implementation time; any conflict found then is recorded here.

| Component | Latest seen | Source |
|---|---|---|
| Flutter | 3.47 series (stable) | [docs.flutter.dev/release/whats-new](https://docs.flutter.dev/release/whats-new) |
| FastAPI | 0.163.0 (2026-11-14) | [FastAPI release notes](https://fastapi.tiangolo.com/release-notes/) |
| SQLAlchemy | 2.1.x (2.1.6 announced 2026-10-21); download page still shows older data | [sqlalchemy.org/blog](https://www.sqlalchemy.org/blog/) — **verify on PyPI** |
| Alembic | Possibly 1.20.1 (Debian tracker) | **verify on PyPI** |
| PostgreSQL | 18.7 (2026-11-12); 19 at RC stage | [postgresql.org release notes](https://www.postgresql.org/docs/18/release-18-7.html) |
| Python | 3.14.x bugfix series (3.14.10 installed locally); 3.15 recently released | [devguide.python.org/versions](https://devguide.python.org/versions/) |
| flutter_riverpod | 3.x (3.4.1 seen; sources disagree); 4.0 announced | [pub.dev](https://pub.dev/packages/flutter_riverpod/versions) — **verify** |
| uv | 0.13.x | [github.com/astral-sh/uv/releases](https://github.com/astral-sh/uv/releases) |
