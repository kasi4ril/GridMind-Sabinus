.DEFAULT_GOAL := check-offline
GO_PACKAGES := ./cmd/... ./internal/...
CONTRACT_TESTS := tests/contract
DATABASE_TESTS := tests/integration/database
OAPI_CODEGEN := go tool oapi-codegen -config api/oapi-codegen.yaml
OPENAPI_SPEC := api/openapi.yaml
GENERATED_GO_API := internal/api/generated/public.gen.go
PYTHON_SERVICE := services/python-compute
PYTHON := $(PYTHON_SERVICE)/.venv/bin/python
PYTHON_CONSTRAINTS := $(PYTHON_SERVICE)/constraints.txt
PYTHON_CONFIG := $(PYTHON_SERVICE)/pyproject.toml
PYTHON_SOURCES := $(PYTHON_SERVICE)/app $(PYTHON_SERVICE)/tests scripts tests/tooling $(CONTRACT_TESTS)
GRIDMIND_PYTHON ?= python3
GRIDMIND_DOCKER ?= docker
GRIDMIND_DOCKER_SOCKET ?= /var/run/docker.sock
export GRIDMIND_DOCKER_SOCKET

# Force a local Unix socket so development commands cannot target a remote context.
COMPOSE = env -u DOCKER_CONTEXT -u DOCKER_HOST $(GRIDMIND_DOCKER) --host "unix://$$GRIDMIND_DOCKER_SOCKET" compose --project-name gridmind-sabinus --file compose.yaml
POSTGRES_PSQL = $(COMPOSE) exec -T postgres sh -ec 'export PGPASSWORD="$$POSTGRES_PASSWORD"; \
	exec psql --no-psqlrc -v ON_ERROR_STOP=1 --host 127.0.0.1 \
	--username "$$POSTGRES_USER" --dbname "$${1:-$$POSTGRES_DB}"' gridmind-psql

.PHONY: bootstrap toolchain local-docker dev-up dev-down dev-reset db-check \
	db-status db-migrate generate generate-check format format-check lint test-unit \
	test-integration test-migrations test-db-roles test-db-schema test-db-telemetry test-e2e validate-configs contracts-check css-build \
	build check check-offline

toolchain:
	@set -eu; gridmind_expected="go$$(awk '$$1 == "go" { print $$2; exit }' go.mod)"; \
		gridmind_actual=$$(go env GOVERSION); \
		test "$$gridmind_actual" = "$$gridmind_expected" || { \
			printf 'Go version %s does not match %s in go.mod\n' "$$gridmind_actual" "$$gridmind_expected" >&2; exit 1; }
	@set -eu; gridmind_expected="Python $$(cat .python-version)"; \
		gridmind_actual=$$("$(GRIDMIND_PYTHON)" --version); \
		test "$$gridmind_actual" = "$$gridmind_expected" || { \
			printf '%s does not match %s in .python-version\n' "$$gridmind_actual" "$$gridmind_expected" >&2; exit 1; }
	@set -eu; gridmind_expected="v$$(cat .node-version)"; \
		gridmind_actual=$$(node --version); \
		test "$$gridmind_actual" = "$$gridmind_expected" || { \
			printf 'Node version %s does not match %s in .node-version\n' "$$gridmind_actual" "$$gridmind_expected" >&2; exit 1; }

bootstrap: toolchain
	go mod download
	@if [ ! -x "$(PYTHON)" ]; then "$(GRIDMIND_PYTHON)" -m venv "$(PYTHON_SERVICE)/.venv"; fi
	@test "$$($(PYTHON) --version)" = "Python $$(cat .python-version)" || { \
		printf 'Recreate %s/.venv with the version in .python-version\n' "$(PYTHON_SERVICE)" >&2; exit 1; }
	$(PYTHON) -m pip --disable-pip-version-check install --constraint "$(PYTHON_CONSTRAINTS)" './$(PYTHON_SERVICE)[dev]' setuptools
	$(PYTHON) -m pip check
	npm ci --ignore-scripts --no-audit --no-fund
	@if [ ! -e .env ]; then (umask 077; set -C; cat .env.example > .env); fi

local-docker:
	@case "$$GRIDMIND_DOCKER_SOCKET" in /*) ;; *) \
		printf 'GRIDMIND_DOCKER_SOCKET must be an absolute local socket path\n' >&2; exit 1;; esac
	@test -S "$$GRIDMIND_DOCKER_SOCKET" || { \
		printf 'No Docker socket found at %s\n' "$$GRIDMIND_DOCKER_SOCKET" >&2; exit 1; }

dev-up: local-docker
	$(COMPOSE) up --detach --wait --wait-timeout 120 postgres

dev-down: local-docker
	$(COMPOSE) down

dev-reset: local-docker
	@test "$${GRIDMIND_CONFIRM_RESET:-}" = gridmind-sabinus || { \
		printf 'This deletes local GridMind database data. Set GRIDMIND_CONFIRM_RESET=gridmind-sabinus to continue.\n' >&2; exit 1; }
	$(COMPOSE) down --volumes

db-check: local-docker
	@$(POSTGRES_PSQL) < infra/postgres/check-extensions.sql

db-status:
	@go run ./cmd/migrate status

db-migrate:
	@go run ./cmd/migrate up

# Replace the generated file only after the generator succeeds.
generate:
	@set -eu; gridmind_generated=$$(mktemp "$(GENERATED_GO_API).XXXXXX"); \
		trap 'rm -f -- "$$gridmind_generated"' EXIT; \
		$(OAPI_CODEGEN) -o "$$gridmind_generated" "$(OPENAPI_SPEC)"; \
		chmod 0644 "$$gridmind_generated"; \
		mv -- "$$gridmind_generated" "$(GENERATED_GO_API)"

# Generate into a temporary file so the check can run on a clean checkout.
generate-check:
	@set -eu; gridmind_generated=$$(mktemp); \
		trap 'rm -f -- "$$gridmind_generated"' EXIT; \
		$(OAPI_CODEGEN) -o "$$gridmind_generated" "$(OPENAPI_SPEC)"; \
		if ! cmp -s "$(GENERATED_GO_API)" "$$gridmind_generated"; then \
			printf 'Generated Go API differs from the pinned contract. Run make generate.\n' >&2; \
			exit 1; \
		fi

format:
	gofmt -w cmd internal $(CONTRACT_TESTS)
	$(PYTHON) -m ruff format --config "$(PYTHON_CONFIG)" $(PYTHON_SOURCES)
	npm run format

format-check:
	@set -eu; gridmind_unformatted=$$(gofmt -l cmd internal $(CONTRACT_TESTS)); \
		test -z "$$gridmind_unformatted" || { printf '%s\n' "$$gridmind_unformatted" >&2; exit 1; }
	$(PYTHON) -m ruff format --check --config "$(PYTHON_CONFIG)" $(PYTHON_SOURCES)
	npm run format:check

lint:
	go vet $(GO_PACKAGES) ./$(CONTRACT_TESTS)
	$(PYTHON) -m ruff check --config "$(PYTHON_CONFIG)" $(PYTHON_SOURCES)
	cd "$(PYTHON_SERVICE)" && ./.venv/bin/python -m mypy app tests
	npm run lint

css-build:
	npm run css:build
	test -s static/css/app.css

test-unit: css-build
	go test -count=1 $(GO_PACKAGES)
	cd "$(PYTHON_SERVICE)" && ./.venv/bin/python -m pytest -q
	$(PYTHON) -m pytest -q tests/tooling
	npm run test:assets

test-integration: db-check

test-migrations:
	@test -n "$$GRIDMIND_MIGRATION_TEST_DSN" || { \
		printf 'Set GRIDMIND_MIGRATION_TEST_DSN for a disposable gridmind_migration_test database.\n' >&2; exit 1; }
	go test -v -count=1 -run '^TestMigrationLifecycle$$' ./cmd/migrate

test-db-roles: local-docker
	@$(POSTGRES_PSQL) < $(DATABASE_TESTS)/role-boundaries.sql

test-db-schema: test-db-roles
	@$(POSTGRES_PSQL) < $(DATABASE_TESTS)/operational-integrity.sql
	@$(POSTGRES_PSQL) < $(DATABASE_TESTS)/knowledge-integrity.sql

test-db-telemetry: local-docker
	@$(POSTGRES_PSQL) gridmind_migration_test < $(DATABASE_TESTS)/telemetry-integrity.sql

test-e2e:
	@printf 'End-to-end workflows become available in T22.\n' >&2; exit 1

validate-configs:
	$(PYTHON) scripts/validate_configs.py

contracts-check: validate-configs
	go test -count=1 ./$(CONTRACT_TESTS)
	$(PYTHON) -m pytest -q $(CONTRACT_TESTS)

build: css-build
	mkdir -p build/go build/python
	go build -trimpath -o build/go/gridmind-api ./cmd/api
	go build -trimpath -o build/go/gridmind-migrate ./cmd/migrate
	$(PYTHON) -m pip --disable-pip-version-check wheel --no-deps --no-build-isolation --wheel-dir build/python "$(PYTHON_SERVICE)"

check-offline: format-check generate-check lint contracts-check test-unit build

check: check-offline test-integration
