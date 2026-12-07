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

Follow the task sequence in `projectplan.md`. Do not skip tasks or introduce
unapproved scope changes.

## 3. Verified development environment

Versions observed during the original environment review:

| Tool | Observed version |
|---|---|
| Go | 1.26.8 |
| Python | 3.14.4 |
| Node.js | 22.23.2 |
| npm | 10.9.8 |
| Docker | 29.10.0 |
| pip | 25.1.1 |
| PostgreSQL client (`psql`) | Not installed |

These are environment observations. Dependency compatibility must be
verified when each task introduces its dependencies.

Docker commands on the original development machine currently require
`sudo`. This may differ on other machines.

## 4. Repository setup

Clone the repository:

    git clone https://github.com/kasi4ril/GridMind-Sabinus.git
    cd GridMind-Sabinus

Create local configuration:

    cp .env.example .env

Replace placeholder values in `.env` with credentials generated for the
local environment.

Security requirements:

- Never commit `.env`.
- Never put passwords, API keys, or tokens in source code or documentation.
- `.env.example` must contain placeholders, not working credentials.
- Never share the contents of an actual `.env` file.

## 5. Current Go application foundation

The application entry point is `cmd/api/main.go`.

The HTTP router and middleware are in `internal/api/`.
Configuration loading is in `internal/config/`.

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

    go test -count=1 ./...

Run Go static analysis:

    go vet ./...

Run the configured linter:

    "$(go env GOPATH)/bin/golangci-lint" run

Build all Go packages:

    go build ./...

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

The Python computational service and frontend are separate foundation
tasks. Their setup and execution instructions will be documented after
those tasks have been implemented and verified.

Do not assume forecasting, optimisation, RAG, LLM integration, or interactive
frontend features are available merely because their planned package
directories or architectural descriptions exist.

## 9. Database and local infrastructure

Local PostgreSQL infrastructure, including compatibility checks for
TimescaleDB and pgvector, belongs to T01.5.

The PostgreSQL command-line client (`psql`) was not installed during the
original environment review. Database setup and verification instructions
will be added when the local infrastructure task is completed.

Do not assume a database is running or invent database setup commands.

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
