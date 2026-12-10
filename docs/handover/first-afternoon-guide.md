# GridMind-Sabinus — First-Afternoon Engineer Guide

## 1. Purpose

This guide introduces the repository, development environment, and currently
verified application foundation.

GridMind-Sabinus is implemented incrementally. Planned capabilities must
not be confused with implemented and verified functionality.

## 2. Authoritative project documents

Read the current plan and task evidence before making changes.

1. Authoritative requirements and implementation sequence. [Project plan](../../projectplan.md)
2. Repository-wide engineering rules and architecture. [Engineering constitution](../../AGENTS.md)
3. Contribution, testing and commit workflow. [Contributing guide](../../CONTRIBUTING.md)
4. Current milestone and recorded acceptance evidence. [Implementation status](../status/implementation-status.md)

Trace an operation from its public OpenAPI route and permission to its
payload schema and validation tests. The private compute guide follows
the Go-to-Python handoff for forecasts, solver candidates and knowledge
work. The SSE guide follows a site snapshot through event delivery and
reconnect. Use the reliability guide to trace a request ID, interpret
an error code or recover a keyed action.
[Public API guide](../api/README.md) · [Private compute guide](../../contracts/python-compute/v1/README.md) · [SSE guide](../api/sse.md) · [API reliability guide](../api/reliability.md)

Follow the task sequence in `projectplan.md`. Do not skip tasks or introduce
unapproved scope changes.

## 3. Set up local development

Follow the runbook to clone, install the pinned toolchains, bootstrap the
workspace and run the offline checks. It includes service startup, health
requests, database logs and shutdown commands. [Local development](../runbooks/local-development.md)

Keep the actual `.env` and credentials out of Git and shared logs. Use
`.env.example` for placeholder values.

## 4. Current Go application foundation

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

## 5. Find local services and fixtures

The private compute service is under `services/python-compute/`. The HTML page
shells, CSS and JavaScript modules are under `static/`. The Go application will
serve the integrated frontend in a later milestone.

Goose migrations live under `db/migrations/`, database integration fixtures
under `tests/integration/database/` and provider checks under
`infra/postgres/preflight/`. [Database migrations](../runbooks/database-migrations.md)

Canonical site configuration files are under `config/`, the schema is under
`contracts/site-installation/v1/` and the synthetic profile library is under
`data/synthetic_profiles/`. [Fixture validation](../README.md#decisions-and-evidence)

## 6. Engineering workflow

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

## 7. Reporting a development problem

When reporting an issue, include:

- The task being implemented.
- The command that was executed.
- The complete relevant error output.
- The files changed immediately before the issue appeared.
- The checks already attempted.

Remove credentials and other sensitive values before sharing logs.

## 8. Implementation boundary

The current repository foundation is not a production microgrid energy
management system.

Do not claim that real equipment is connected, live telemetry is available,
or dispatch and optimisation are operational unless a later task implements
and verifies those capabilities.

Use `docs/status/implementation-status.md` as the evidence-based record of
what is complete, in progress, under review, or not yet started.
