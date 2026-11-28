# Project Next — local development (ADR-0005). No paid services.
API_DIR := services/api
APP_DIR := app
COMPOSE := docker compose -f infra/local/docker-compose.yml

.PHONY: help setup db-up db-down db-reset migrate api dev test lint seed-demo seed-review seed-store app-get app-test app-run app-ipa

help:
	@echo "make dev        # Postgres + migrations + API on http://127.0.0.1:8000"
	@echo "make test       # backend tests (needs Docker)"
	@echo "make seed-demo  # demo user + sample data via the running API"
	@echo "make app-run    # Flutter app on the booted iOS simulator"
	@echo "make app-ipa    # unsigned release build (FLAVOR=prod|staging) + DEV-stub check"

setup:
	@test -f $(API_DIR)/.env || cp $(API_DIR)/.env.example $(API_DIR)/.env
	cd $(API_DIR) && uv sync

db-up:
	$(COMPOSE) up -d --wait

db-down:
	$(COMPOSE) down

db-reset:
	$(COMPOSE) down -v && $(COMPOSE) up -d --wait

migrate: setup
	cd $(API_DIR) && uv run alembic upgrade head

api: setup
	cd $(API_DIR) && uv run uvicorn --factory project_next_api.main:create_app --host 127.0.0.1 --port 8000 --reload

dev: db-up migrate api

test: setup db-up
	cd $(API_DIR) && uv run pytest -q

lint:
	cd $(API_DIR) && uv run ruff check src tests && uv run ruff format --check src tests

seed-demo:
	cd $(API_DIR) && uv run python scripts/seed_demo.py

# T-11: App Review account (local, DEV stub): Crew, invite code, ACTIVE mixed-sport challenge. Safe to re-run.
seed-review:
	cd $(API_DIR) && uv run python scripts/seed_review.py --locale $${LOCALE:-en}

# Store screenshots (local, DEV stub): store-safe names, never the review account. Safe to re-run.
seed-store:
	cd $(API_DIR) && uv run python scripts/seed_store.py --locale $${LOCALE:-en}

app-get:
	cd $(APP_DIR) && flutter pub get

app-test:
	cd $(APP_DIR) && flutter analyze && flutter test

app-run:
	cd $(APP_DIR) && flutter run -d "$${SIMULATOR:-iPhone 18 Pro}" --dart-define-from-file=config/dev.json

# T-2 release smoke: unsigned build for a flavor (default prod: https API, no DEV stub), then check that the
# DEV sign-in endpoint is not in the compiled app.
app-ipa:
	cd $(APP_DIR) && flutter build ipa --no-codesign --dart-define-from-file=config/$${FLAVOR:-prod}.json
	cd $(APP_DIR) && ! strings build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app/Frameworks/App.framework/App | grep -q "/auth/dev" && echo "OK: release binary has no /auth/dev"
