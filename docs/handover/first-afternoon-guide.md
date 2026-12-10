# GridMind-Sabinus — First-Afternoon Engineer Guide

## 1. Purpose

This guide introduces the repository, development environment, and currently
verified application foundation.

GridMind-Sabinus is implemented incrementally. Planned capabilities must
not be confused with implemented and verified functionality.

## 2. Authoritative project documents

Before making changes, read:

1. `projectplan.md` — authoritative requirements and implementation sequence.
2. `AGENTS.md` — repository-wide engineering rules and architecture.
3. `CONTRIBUTING.md` — contribution, testing, and commit workflow.
4. `T01_codex_handoff.md` — initial foundation requirements.
5. `docs/status/implementation-status.md` — implementation evidence and status.

Trace an operation from its public OpenAPI route and permission to its
payload schema and validation tests. The private compute guide follows
the Go-to-Python handoff for forecasts, solver candidates and knowledge
work. The SSE guide follows a site snapshot through event delivery and
reconnect. Use the reliability guide to trace a request ID, interpret
an error code or recover a keyed action.
[Public API guide](../api/README.md) · [Private compute guide](../../contracts/python-compute/v1/README.md) · [SSE guide](../api/sse.md) · [API reliability guide](../api/reliability.md)

Follow the task sequence in `projectplan.md`. Do not skip tasks or introduce
unapproved scope changes.

## 3. Development environment

Install the runtimes in `go.mod`, `.python-version`, and `.node-version`,
along with GNU Make and npm. See the [toolchain guide](../architecture/toolchain.md)
for the verified versions. Use Docker Engine and Compose v2 for the local
database. The database check runs `psql` inside the container.

## 4. Repository setup

Clone the repository:

    git clone https://github.com/kasi4ril/GridMind-Sabinus.git
    cd GridMind-Sabinus

Install the locked dependencies and initialise a local environment file:

    make bootstrap
    make check-offline

Bootstrap preserves an existing `.env`. Set local database passwords before
starting PostgreSQL. The offline checks cover formatting, lint, schema and
profile validation, unit tests, and the Go, Python, and frontend builds.

Security requirements:

- Never commit `.env`.
- Never put passwords, API keys, or tokens in source code or documentation.
- `.env.example` must contain placeholders, not working credentials.
- Never share the contents of an actual `.env` file.

## 5. Current Go application foundation

The application entry point is `cmd/api/main.go`.

The HTTP router and middleware are in `internal/api/`.
Configuration loading is in `internal/config/`.

The generated Go API models and strict Chi adapter are in
`internal/api/generated/`. Start contract edits in `api/openapi.yaml`
and run `make generate`. [Go API generation guide](../api/README.md#generate-the-go-transport)

The current foundation includes:

- Structured JSON logging using Go's standard `log/slog`.
- HTTP server startup and bounded graceful shutdown.
- Request ID middleware and request logging.
- Panic recovery middleware.
- `GET /healthz`.
- `GET /readyz` as an application-level readiness placeholder.

The readiness endpoint does not yet verify external dependencies such as
PostgreSQL or Python computational services.

## 6. Run Go quality checks

Run these commands from the repository root.

Format Go source:

    gofmt -w ./cmd ./internal

Run tests:

    go test -count=1 ./cmd/... ./internal/...

Run Go static analysis:

    go vet ./cmd/... ./internal/...

Run the configured linter:

    "$(go env GOPATH)/bin/golangci-lint" run ./cmd/... ./internal/...

Build all Go packages:

    go build ./cmd/... ./internal/...

Check patch whitespace:

    git diff --check

Resolve failures before considering a change complete.

## 7. Run the API locally

Start the application:

    go run ./cmd/api

If the default HTTP port is occupied, use an alternate local address:

    HTTP_ADDR=127.0.0.1:8081 go run ./cmd/api

In another terminal, test the endpoints using the selected address:

    curl -i http://127.0.0.1:8081/healthz
    curl -i http://127.0.0.1:8081/readyz

If using the default address, replace port `8081` with the configured port.

Stop the application with `Ctrl+C`. The application handles termination
signals and attempts a bounded graceful shutdown.

## 8. Python and frontend

The private compute service is under `services/python-compute/`. Run it on
loopback after bootstrap:

    cd services/python-compute
    ./.venv/bin/python -m uvicorn app.main:app --host 127.0.0.1 --port 8001

Inspect its process logs in that terminal and check `/healthz` and `/readyz`
on port `8001`. Stop it with `Ctrl+C`. The service's purpose and checks are
described in the [toolchain guide](../architecture/toolchain.md).

The HTML page shells, CSS and JavaScript modules are under `static/`. From the
root, run `npm run css:watch` while editing or `npm run css:build` for a minified
artifact. `npm test` builds and checks the shared assets. The Go application
will serve the integrated frontend in a later milestone.

## 9. Database and local infrastructure

From the repository root, launch PostgreSQL, query both extensions, and run the
offline fixture checks:

    make dev-up db-check
    make validate-configs

On the development machine where Docker uses interactive sudo, pass
`GRIDMIND_DOCKER='sudo docker'` to the Make command. Inspect the database process
with `docker compose logs postgres` using the same Docker access. Run
`make dev-down` to stop the service and preserve its local data volume.

The [database verification record](../database/local-extension-compatibility.md)
contains the image pin and current PostgreSQL and extension evidence. Canonical
site configuration files are under `config/`, the schema is under
`contracts/site-installation/v1/`, and the synthetic profile library is under
`data/synthetic_profiles/`.

## 10. Engineering workflow

For each task:

1. Read the relevant requirements in `projectplan.md`.
2. Check the implementation-status register.
3. Implement only the approved task scope.
4. Keep functions and modules focused on one responsibility.
5. Add or update tests for introduced behaviour.
6. Run relevant formatting, linting, testing, and build checks.
7. Update documentation and implementation evidence.
8. Review `git diff` and run `git diff --check`.
9. Commit using the Conventional Commits convention in `CONTRIBUTING.md`.

Do not mark a task complete without evidence that its acceptance criteria
have been met.

## 11. Reporting a development problem

When reporting an issue, include:

- The task being implemented.
- The command that was executed.
- The complete relevant error output.
- The files changed immediately before the issue appeared.
- The checks already attempted.

Remove credentials and other sensitive values before sharing logs.

## 12. Implementation boundary

The current repository foundation is not a production microgrid energy
management system.

Do not claim that real equipment is connected, live telemetry is available,
or dispatch and optimisation are operational unless a later task implements
and verifies those capabilities.

Use `docs/status/implementation-status.md` as the evidence-based record of
what is complete, in progress, under review, or not yet started.
