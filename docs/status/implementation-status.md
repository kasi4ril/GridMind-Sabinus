# SabiGrid EMS — Implementation Status

**Project:** SabiGrid EMS
**Category:** Intelligent Energy Management Systems
**Primary application:** Hybrid Microgrid Monitoring and Optimisation
**Document:** Implementation Status Register  
**Version:** 1.0  
**Latest locally accepted milestone:** T02 — Public and private contracts and code generation

**Status:** COMPLETE

---

## 1. Purpose

This document records the progress of SabiGrid EMS development.

Every task must have an identifiable status and supporting evidence.

A task must not be marked COMPLETE simply because its files have been created.

Completion requires the relevant acceptance criteria and verification tests to pass.

## 2. Status Definitions

| Status | Meaning |
|---|---|
| NOT_STARTED | Work has not commenced |
| READY | Prerequisites have passed and work may begin |
| IN_PROGRESS | Work is underway |
| BLOCKED | A dependency or unresolved issue prevents progress |
| IN_REVIEW | Implementation exists and awaits review |
| COMPLETE | Acceptance criteria have passed and evidence is recorded |
| DEFERRED | Work is scheduled outside the current implementation scope |

## Task register

The order follows [projectplan.md §24.11](../../projectplan.md#2411-final-implementation-order-authoritative).

| Task | Scope | Status |
|---|---|---|
| T00-A | Installation-relative configuration model | COMPLETE |
| T00-B | Synthetic Abuja reference profile | COMPLETE |
| T01 | Repository, toolchain, local infrastructure, and CI | COMPLETE |
| T02 | Public and private contracts and code generation | COMPLETE |
| T03 | Database provider, migrations, extensions, and typed queries | IN_PROGRESS |
| T04 | Domain types, units, and configuration validation | NOT_STARTED |
| T05 | Go application and site configuration service | NOT_STARTED |
| T06 | Reproducible synthetic input generation | NOT_STARTED |
| T07 | Digital twin and state persistence | NOT_STARTED |
| T08 | Rule-based controller and benchmarking | NOT_STARTED |
| T09 | Forecasting and model evaluation | NOT_STARTED |
| T10 | Optimisation formulation | NOT_STARTED |
| T11 | Private SciPy solver | NOT_STARTED |
| T12 | Orchestration, identity, and repositories | NOT_STARTED |
| T13 | Independent safety supervision and fallback | NOT_STARTED |
| T14 | Approvals and durable event streaming | NOT_STARTED |
| T15 | Knowledge ingestion and governance | NOT_STARTED |
| T16 | Retrieval, ranking, and evaluation | NOT_STARTED |
| T17 | Read-only Operations Copilot | NOT_STARTED |
| T18 | Frontend design system and shared layout | NOT_STARTED |
| T19 | Installation configuration UI | NOT_STARTED |
| T20 | Landing page and Operations Dashboard | NOT_STARTED |
| T21 | Knowledge Centre | NOT_STARTED |
| T22 | End-to-end workflows and accessibility | NOT_STARTED |
| T23 | Security, resilience, performance, and backup verification | NOT_STARTED |
| T24 | Release candidate, deployment verification, and handover | NOT_STARTED |

## 3. T01.1 — Repository Governance

Status: COMPLETE

| Item | Status | Evidence |
|---|---|---|
| Project root and documentation folders | COMPLETE | Repository structure and all 11 documentation directories verified |
| AGENTS.md | COMPLETE | Repository governance, source of truth, task sequence and handover requirements reviewed |
| CONTRIBUTING.md | COMPLETE | Development workflow, testing, documentation, commits and security requirements reviewed |
| .editorconfig | COMPLETE | Editor configuration inspected |
| .gitignore | COMPLETE | `.env` ignore rule verified |
| .env.example | COMPLETE | Tracked template; sensitive values use replacement placeholders |
| Local .env | COMPLETE | Confirmed ignored by Git; private values are not committed |
| README.md | COMPLETE | Repository tree corrected; planned capabilities distinguished from implemented functionality |
| First-afternoon handover guide | COMPLETE | `docs/handover/first-afternoon-guide.md` created |
| Implementation status register | COMPLETE | Evidence and completion status recorded |

## 4. T01.2 — Go Backend Foundation

Status: COMPLETE

| Deliverable | Status | Evidence |
|---|---|---|
| Go module and dependencies | COMPLETE | `go.mod`, `go.sum`; Chi v5.5.0 |
| Application entry point | COMPLETE | `cmd/api/main.go` |
| HTTP router and middleware | COMPLETE | Chi router, request IDs, request logging and panic recovery |
| Configuration loader | COMPLETE | Environment configuration and validation tests |
| Structured logging | COMPLETE | Standard library `log/slog` JSON logger |
| Health endpoint | COMPLETE | `/healthz` returns HTTP 200; automated test passes |
| Readiness endpoint | COMPLETE | `/readyz` returns HTTP 200; application-level placeholder |
| Graceful shutdown | COMPLETE | SIGINT/SIGTERM handling and bounded shutdown |
| Package foundations | COMPLETE | 18 internal package directories |
| Lint configuration | COMPLETE | `.golangci.yml`; golangci-lint v2.15.0 |
| Toolchain documentation | COMPLETE | `docs/architecture/toolchain.md` |
| Automated tests | COMPLETE | `go test -count=1 ./...` passed |
| Static analysis | COMPLETE | `go vet ./...` and golangci-lint passed |
| Build | COMPLETE | `go build ./...` passed |
| Runtime verification | COMPLETE | Both HTTP endpoints returned HTTP 200 with request IDs |
| Whitespace validation | COMPLETE | `git diff --check` passed |

T01.2 scope notes:

- Application logging uses the standard library `log/slog`; the separate logging package currently contains documentation only.
- Readiness is an application-level placeholder. PostgreSQL and Python dependency checks belong to later integration work.
- Graceful shutdown is implemented; a dedicated lifecycle test is not a T01.2 completion blocker.
- The validation package and API response envelope are additional foundation code beyond the original minimal skeleton.

## 5. T01.3 — Python Computational Service Foundation

Status: COMPLETE

Verified on 2026-12-10 with CPython 3.14.4.

- The scaffold includes Pydantic environment settings, structured JSON logging,
  and process-level `/healthz` and `/readyz` endpoints.
- The Python runtime and direct and resolved dependencies are pinned in
  `.python-version`, `pyproject.toml`, and `constraints.txt`.
- Built a wheel with `pip wheel` in a fresh virtual environment, installed it
  from the resulting wheel directory with `--no-index`, and ran `pip check`.
- `ruff format --check app tests`, `ruff check app tests`, and
  `mypy app tests` passed for 13 source files. `pytest -q` passed all four
  settings and HTTP endpoint tests with local socket access.
- Service authentication and versioned compute contracts belong to later gates.

## 6. T01.4 — Frontend Foundation

Status: COMPLETE

Verified on 2026-12-10 with Node.js 22.22.1, npm 9.2.0, and Tailwind v4.3.5.

- The existing HTML/CSS and JavaScript shells now have locked formatting,
  linting, CSS build, watch, and asset test commands.
- `npm run format:check` and `npm run lint` passed. All four Node asset
  assertions passed, covering the three pages and the generated stylesheet.
- Two consecutive `npm run css:build` runs produced identical bytes
  (SHA-256 `2f67866b6e0b7870e9b8ee80a21493e086efc41dcfb5f8190f45c74713d68aa4`).
- UI routing, browser workflows, and operational charts are later work.

## 7. T01.5 — Database Foundation

Status: COMPLETE

The pinned Compose service and PostgreSQL initialisation SQL were already in
the working tree. The T01 database query reports the server version and checks
for both extensions in the same database. The local application role receives
schema usage only on newly initialised volumes. T03 owns Goose migrations,
typed queries, and managed-provider compatibility.

- `make validate-configs` verified all six canonical import SHA-256 values,
  the canonical Abuja JSON hash, both schema inputs, and profile references,
  sampling, power and energy reconciliation, and synthetic boundaries.
- Five validator tests passed. They cover the canonical inputs, an accidental
  site default, a missing solar reference, a truncated time series, and
  inconsistent generator kW and kVA.
- Docker Compose configuration parsed successfully, and the public image
  digest resolved to a Linux amd64 manifest.
- On 2026-12-10 the maintainer started the Compose service and Docker reported
  the container healthy. The repository's extension SQL then passed in a
  read-only connection to the same local database as `gridmind_go_app`.
  PostgreSQL 17.12 reported `timescaledb` 2.32.2 and `vector` 0.8.7 in
  `gridmind`. The commands and results are in the
  [database verification record](../database/local-extension-compatibility.md).

## 8. T01.6 — Development Tooling

Status: COMPLETE

On 2026-12-10, `make bootstrap check-offline` passed in a temporary checkout
containing the T01 candidate changes on base commit `e98fbbc`. The bootstrap
installed the constrained Python environment and npm lockfile and preserved
the generated `.env` on rerun. `make check-offline` passed Go, Python and
frontend formatting, lint, tests and builds. The release CSS build matched
byte-for-byte on a repeat run. The local database check remains tracked in T01.5.

Verification used Go 1.26.8, CPython 3.14.4, and Node.js 22.22.1.
A final `go test -json -count=1 ./cmd/... ./internal/...` recorded 27 passing
tests and subtests. GolangCI-Lint reported zero issues. The offline checks
also passed four private service tests, five validator tests and four frontend
asset tests, and produced the Go binary, Python wheel and minified stylesheet.

The reset guard rejected a call without confirmation, and the local socket
guard rejected a remote-style endpoint. The deferred Make targets return
nonzero and state the task that implements them.

## 9. T01.7 — Continuous Integration

Status: COMPLETE

The [T01 workflow](../../.github/workflows/t01.yml) defines clean bootstrap,
quality checks, deterministic CSS generation, PostgreSQL extension checks,
and repository hygiene and history scanning. It uses commit-pinned GitHub
Actions and a checksum-pinned secret scanner.

- `actionlint` v1.7.12 accepted the workflow. Gitleaks v8.30.1 found zero
  leaks in a snapshot of the working tree candidate.
- On 2026-12-10, the maintainer confirmed that the historical
  `PYTHON_COMPUTE_SERVICE_TOKEN` in `.env.example` at `e6e4fbb` was never
  used. `.gitleaksignore` records the exact finding fingerprint, scoped to
  that commit, file, rule, and line. The redacted history scan then passed.
- The maintainer approved publishing T01 on `codex/t01-foundation` in the
  project's GitHub repository. The candidate starts from the public `main`
  commit `0c38c40`.
- On 2026-12-10, GitHub Actions accepted T01 commit
  `ff07ecd51066d41a0bcb9059730585b7afb5da46`. All three jobs passed. The
  toolchain job confirmed clean bootstrap, quality checks, tests, builds and
  byte-identical CSS. The PostgreSQL job ran the extension query against a
  fresh database. The repository job passed hygiene and history scanning.
  [Hosted CI run 48512263227](https://github.com/kasi4ril/GridMind-Sabinus/actions/runs/48512263227)

## T02 contract progress

| Sub-task | Scope | Status |
|---|---|---|
| T02.1 | Public OpenAPI contract | COMPLETE |
| T02.2 | Installation schema and canonical serialisation | COMPLETE |
| T02.3 | Private Python compute schemas | COMPLETE |
| T02.4 | SSE envelope and replay contract | COMPLETE |
| T02.5 | Shared errors, timeouts and idempotency | COMPLETE |
| T02.6 | Go code generation | COMPLETE |
| T02.7 | Cross-language contract fixtures | COMPLETE |

### T02.1 Public API acceptance

- On 2026-12-10, implementation commit `374ac50efd632a31c00deb50ca61bff48639f44f`
  defined 40 HTTP operations across 36 paths. It aligns with the approved route
  lists, includes the deployed T01 probes, and references the approved
  installation schema for configuration payloads.
- Each protected operation identifies the required application permissions.
  R-016 owns the production identity provider and authentication transport.
  The [public API guide](../api/README.md) explains units, version pinning, the
  approval and draft lifecycles, and replay behaviour.
- `make bootstrap check-offline` passed the Go, Python and frontend checks
  and the public API suite. The final `make contracts-check` run validated
  the installation fixtures and passed 16 public contract tests using the
  pinned OpenAPI 3.1 validator. The tests cover draft metadata, retry keys,
  state cursors, approval states, and battery mode and quantity boundaries.

### T02.2 Installation contract acceptance

- On 2026-12-10, implementation commit `f3ca359a42e651893ac0930f96b4b3074678ffa3`
  pinned the canonical JSON byte representation to the approved v1.0
  installation schema. It started from T02.1 commit `f1738ab`, whose
  three hosted CI jobs passed.
  [T02.1 hosted run](https://github.com/kasi4ril/GridMind-Sabinus/actions/runs/48532015712)
- The approved schema, YAML fixtures and T01 manifest matched their committed
  versions. The blank template and Abuja preset validated and reproduced
  their expected canonical byte lengths and SHA-256 digests. The latter
  matches the owner-approved T00 fingerprint.
- `make contracts-check` passed 37 tests, including 21 installation
  and serialisation tests. `make check-offline` passed the Go, Python and
  frontend checks and builds. The portable fixture index covers key and
  array order, null values, Unicode, exact integer and float handling,
  and rejection of ambiguous inputs.
  [Installation contract and fixtures](../../contracts/site-installation/v1/README.md)

### T02.3 Private compute contract acceptance

- On 2026-12-10, implementation commit `47f40d740b302103280d3664027d7a117c1410e4`
  added ten Draft 2020-12 message schemas for the five private endpoints.
  The schemas define versioned bindings, engineering units, solver outcomes,
  document provenance and Copilot evidence identifiers. The public API and
  first-afternoon guides link to the new private contract.
  [Private compute guide](../../contracts/python-compute/v1/README.md)
- `make check-offline` passed formatting, lint, type checks, 99 contract
  tests, Go and Python tests, frontend tests, and the Go, Python and CSS
  builds. The 62 private compute cases cover offline schema references,
  valid exchanges, structured failures and rejection boundaries.
  Review of the synthetic solver example checked interval alignment,
  power balance and battery energy transitions.
  [Private compute tests](../../tests/contract/test_python_compute.py)
- Prettier, Git whitespace checks and the redacted Gitleaks 8.30.1 history
  scan passed. Maintainer review and hosted CI are pending. Runtime
  validation and the Go and Python fixture parity check follow at their
  scheduled integration and T02.7 gates.

### T02.4 SSE contract acceptance

- On 2026-12-10, implementation commit `07654378c489313ff2300896aa127be4ecb29c9b`
  defined nine durable event types and their versioned JSON data in OpenAPI.
  It documents per-event permissions, the site-scoped cursor and
  `Last-Event-ID` precedence. An invalid or expired cursor receives a
  reset frame that leaves the replay position intact.
  [SSE guide](../api/sse.md)
- `make check-offline` passed formatting, lint, type checks, application
  tests and builds, and all 131 contract tests. The 32 new cases verify
  the SSE example frames, cursor syntax and BIGINT precision, event
  payload and permission mappings, and approval lifecycle constraints.
  [Public contract tests](../../tests/contract/test_public_openapi.py)
- Prettier, Git whitespace checks and the redacted Gitleaks 8.30.1
  history scan passed. Maintainer review and hosted CI are pending.
  T03.8 supplies the outbox and cursor tables. T14 verifies transactional
  replay and site authorisation against PostgreSQL.

### T02.5 Shared HTTP contract acceptance

- On 2026-12-10, implementation commit `ba8634a0b94d2d8c0a95d386a7129d606e3c2b18`
  bound public error codes to their HTTP responses and documented
  request and workflow trace identifiers, scoped idempotency, and
  deadline budgeting. Private compute uses UUID correlation headers
  and a versioned error schema with explicit retry eligibility.
  [API reliability guide](../api/reliability.md) · [Private HTTP transport](../../contracts/python-compute/v1/README.md#http-transport)
- `make check-offline` passed formatting, lint, type checks, application
  tests and builds, and all 154 contract tests. The 23 new cases cover
  status and code pairing, idempotency key syntax, correlation IDs and
  retryable private failures. The OpenAPI review verified the existing
  operations, response references and probe responses.
- Prettier, Git whitespace checks and the redacted Gitleaks 8.30.1
  history scan passed. Maintainer review and hosted CI are pending.
  T05.2, T12 and T14 implement and verify the runtime controls.

### T02.6 Go code generation acceptance

- On 2026-12-10, implementation commit `cd85bbc39e042f98dea216f107ffc934470db284`
  pinned oapi-codegen v2.9.0, runtime v1.10.0 and nullable v1.2.0.
  It generated the Go models and strict Chi adapter for all 40
  OpenAPI operations. Distinct response component names resolve Go
  name collisions. The installation documents bind as raw JSON for
  validation against the approved schema and draft constraints.
  [Go API generation guide](../api/README.md#generate-the-go-transport)
- Regeneration from a fresh directory matched the committed artifact
  byte for byte. The check rejected a deliberately stale copy.
  `make check-offline` passed all 154 contract tests, the three new
  Go transport tests, the existing application tests and the builds.
  The Go tests exercised draft JSON, validation error details,
  precision and nullability, and SSE flushing.
  [Generated transport tests](../../internal/api/generated/contract_test.go)
- Prettier, Git whitespace checks and the redacted Gitleaks 8.30.1
  history scan passed. Maintainer review and hosted CI are pending.
  The plan has 151 numbered implementation steps remaining, including
  T02.7 cross-language fixtures.

### T02.7 Shared contract fixture acceptance

- On 2026-12-10, implementation commit `87a59bcc8a73573e11d0ae5366815346b71b436f`
  added 48 shared JSON cases across 21 schema targets. Go and Python both
  accepted 22 cases and rejected 26. The cases cover installation and
  draft validation, public API data, SSE data, and requests, responses and
  HTTP errors for private compute.
  [Shared fixture guide](../../contracts/fixtures/v1/README.md)
- `make check-offline` passed both fixture suites, all 202 Python
  contract tests, the generated Go API freshness check, application
  tests and builds. The focused fixture suites also passed from a fresh
  directory with spaces in its path. `go mod tidy -diff` was clean there.
- Prettier, Git whitespace checks and the redacted Gitleaks 8.30.1
  history scan passed. T02 is complete on the local implementation
  branch. Maintainer review and hosted CI are pending. T03 starts with
  managed PostgreSQL extension preflight. The plan has 150 numbered
  implementation steps remaining.

## T03.1 Managed PostgreSQL preflight

**Status:** DEFERRED for local development under the owner-approved
sequencing exception. The intended managed service still requires its
live acceptance checks.
[T03 database decision](../decisions/T03-local-database-deferral.md)

- On 2026-12-10, documented Tiger Cloud Standard on AWS with the
  Performance plan as the first trial candidate. Provider selection is
  open pending evidence from an actual service.
  [Provider comparison and acceptance checks](../database/managed-provider-preflight.md)
- Added a `psql` probe with an explicit database-name guard, shared extension
  assertions and transactional rollback. It exercises a hypertable write,
  continuous aggregate creation, refresh and retention policy registration,
  cosine search and IVFFlat index creation.
  [Provider probe](../../infra/postgres/preflight/provider-preflight.sql)
- The probe passed on a disposable local PostgreSQL 18.7 database with
  TimescaleDB 2.32.2 and pgvector 0.8.1 as a non-superuser migration login.
  TimescaleDB and pgvector were installed in separate schemas. The test
  verified rollback of the schema and both job registrations. Wrong,
  empty and omitted database names and missing extensions all failed as
  expected. A `NOLOGIN` role was rejected as a background job owner.
- In a separate committed fixture on the disposable local database, workers
  completed both policies. The refresh produced the expected 3 kW hourly
  average. Retention removed the expired chunk and preserved two recent
  samples.
- The isolated driver checks passed against PostgreSQL 18.7 with
  hostname-verified TLS and separate migration, Go and Python logins.
  Goose 3.30.2 applied, recorded and rolled back its fixture. pgxpool
  5.13.0 verified a bound write and denied runtime DDL. Psycopg 3.3.10
  returned the expected nearest vector and was denied operational reads
  and writes. The checks rejected a wrong database, mismatched logins and
  excessive grants. Cleanup succeeded after normal use and after a
  migration failed partway through setup.
  [Driver check instructions](../database/managed-provider-preflight.md#run-the-driver-checks)
- `make check-offline` passed including 202 Python contract tests, Go
  contracts and unit tests, Python service and tooling tests, frontend
  asset tests, and both application builds.
- Runbook formatting, local links and Git whitespace checks passed.
  Redacted Gitleaks 8.30.1 scans found zero leaks in the branch history
  and changed files.
- Managed extension enablement, scheduled policy execution, network and
  connection limits, runtime grants and driver compatibility, storage
  behaviour, and PITR restore require evidence from the intended tier.
  The earlier PostgreSQL 17.12 container result remains the local T01
  compatibility baseline.
  [Local extension evidence](../database/local-extension-compatibility.md)

## T03.2 Local database baseline and managed parity

**Status:** DEFERRED for the managed parity comparison. The digest-pinned
PostgreSQL 17.12, TimescaleDB 2.32.2 and pgvector 0.8.7 image is the
temporary development and CI baseline. On 2026-12-10 the owner authorised
proceeding with local implementation. Record the exact provider differences
when T03.1 closes.
[T03 database decision](../decisions/T03-local-database-deferral.md)

## T03.3 Goose migration foundation

**Status:** COMPLETE locally on 2026-12-10. The plan has **149 of 164**
numbered steps remaining, including the two deferred managed checks.

- Pinned Goose 3.30.2 and pgx 5.13.0 for the migration command. Wired
  `make db-status` and `make db-migrate` to the reviewed `db/migrations`
  path and the dedicated migration connection setting.
  [Migration runbook](../runbooks/database-migrations.md)
- Verified PostgreSQL 17.12, TimescaleDB 2.32.2 and pgvector 0.8.7 in a
  fresh private local cluster. The extension check, rollback preflight
  and both Make commands passed. The built binary applied and reported
  a fixture migration from a path containing spaces.
- `make test-migrations` passed fresh apply and status, retry, concurrent
  upgrade with a preserved synthetic row, and rollback after a failing
  migration. The dedicated test database was clean after the test.
- `make check-offline`, module tidy, workflow lint, runbook link and
  formatting checks, Git whitespace checks and the redacted secret scan
  passed. The PostgreSQL CI job is configured to run the migration
  lifecycle on the pinned image. Hosted execution and maintainer review
  remain pending.
  [PostgreSQL CI job](../../.github/workflows/t01.yml)

## T03.4 Application schemas, extensions and database roles

**Status:** COMPLETE locally. **148 of 164** project steps remain,
including the two deferred managed checks.

- Goose created the five schemas, enabled TimescaleDB and pgvector,
  and granted schema usage according to each named runtime role.
  Database DDL and the migration ledger stay with the migration owner.
  [Database foundation migration](../../db/migrations/00001_database_preflight.sql)
- On local PostgreSQL 17.12, the migration passed on an empty database
  and on a T01 database that retained its existing Go login. A dedicated
  non-superuser migration login passed with the extensions preinstalled
  and pgvector in a restricted schema. An elevated runtime role was
  rejected, with extension and schema DDL rolled back.
- Role tests verified allowed schema usage, denied shared DDL and
  migration ledger access, and absent default table grants. The CI
  workflow lint and Git whitespace checks passed. Hosted verification
  remains pending.
  [Database role tests](../../tests/integration/database/role-boundaries.sql)

## T03.5 Operational tables

**COMPLETE locally.** **147 of 164** project steps and **47 steps** in
the current run remain.

- PostgreSQL rejected the initial unquoted `deferrable` column with
  SQLSTATE `42601`. The failed transaction left the Goose ledger at
  version 1. The revised migration uses `is_deferrable` in PostgreSQL
  and preserves `deferrable` in the installation contract.
  [Operational migration](../../db/migrations/00002_identity_ops_core.sql)
- On PostgreSQL 17.12, fresh install, upgrade from version 1, repeat
  apply and the role and operational integrity fixtures passed. The
  fixtures exercised configuration hashes and immutability, site
  isolation, runtime grants, critical load protection, dispatch and
  approval bindings, and scoped request reservations. All fixture
  writes rolled back.
  [Operational integrity tests](../../tests/integration/database/operational-integrity.sql)
- Offline checks passed for the staged change before the SQL rename.
  Workflow lint and Git whitespace checks passed after it. Hosted
  execution and maintainer review remain pending.

## T03.6 Telemetry storage and hourly rollups

**COMPLETE locally.** **146 of 164** project steps and **46 steps**
in the current run remain.

- The initial upgrade applied version 3 and rolled back version 4 when
  PostgreSQL rejected the aggregate's materialized-view comment. The
  corrected `COMMENT ON VIEW` form applied successfully from version 2
  through version 4.
  [Hourly aggregate migration](../../db/migrations/00004_timescale_aggregates.sql)
- The role and operational fixtures passed. The telemetry fixture
  inserted five readings across multiple chunks and suppressed every
  retry. Its raw storage and privilege assertions passed.
- The initial fixture lookup matched the internal backing relation.
  TimescaleDB 2.32.2 reports the job against the user-facing view. The
  corrected lookup found the hourly policy with its 30-day window and
  one-hour end offset and ran the job. The materialized readings matched
  the expected average, minimum, maximum and count. Replays stayed
  separate and the current hour remained out of the summary.
  [Telemetry integrity fixture](../../tests/integration/database/telemetry-integrity.sql)
- Fresh install, version 2 upgrade, repeat apply, the schema regression
  fixtures and workflow lint passed on the pinned local stack. Raw
  retention is disabled. Hosted CI and managed validation remain pending.

## T03.7 Knowledge catalogue, embeddings and retrieval

**Status:** COMPLETE locally on 2026-12-10. **145 of 164** numbered
project steps remain, including the two deferred managed checks.

- The knowledge migration from checkpoint `706a8f6` passed a fresh apply
  and an upgrade from version 4. The upgrade preserved a synthetic site
  row, recorded version 5 and reported no pending migrations on repeat
  apply. The disposable Unix-socket cluster used PostgreSQL 17.12 from
  the Ubuntu 26.04 packages, with TimescaleDB 2.32.2 and pgvector 0.8.7.
  [Knowledge migration](../../db/migrations/00005_rag_schema.sql)
- The telemetry fixture now queues the hourly policy through the scheduler
  to avoid overlapping a scheduled refresh with a manual one. An advisory
  transaction lock serialises scheduling requests from concurrent fixtures.
  The fixture waits for a successful run started after its readings commit.
  Initial, repeat and concurrent fixtures passed on version 5. The policy
  remained scheduled and reported four successful runs and zero failures.
  [Telemetry integrity fixture](../../tests/integration/database/telemetry-integrity.sql)
- `make test-migrations` passed the lifecycle test. The role, operational
  and knowledge SQL fixtures passed through `psql` on both the fresh and
  upgraded databases. The knowledge fixture verified the publication and
  embedding-profile filters, vector dimensions, collection ownership,
  citation fields, full-text and cosine matching, and append-only retrieval
  privileges.
  [Knowledge integrity fixture](../../tests/integration/database/knowledge-integrity.sql)
- `make check-offline` passed, including Go and Python contract checks,
  service tests, frontend asset checks and builds. Maintainer review,
  hosted CI and managed validation remain pending. The next local step is
  T03.8 for audit, outbox and approval validation records.
  [Migration runbook](../runbooks/database-migrations.md)

## Repository layout maintenance

On 2026-12-10 the repository layout was reorganised from the accepted T03.7
checkpoint `bb366f2`. T03.8 remains the next implementation step.

- The T01 handoff and import manifest were moved into the handover and
  validation directories and compared byte for byte with their originals.
  Validation found all six canonical imports at their approved paths and
  verified their hashes.
  [Documentation index](../README.md)
- Contract tests now live in `tests/contract/` and database regression fixtures
  in `tests/integration/database/`. Provider preflight SQL is beside its Go
  and Python checks in `infra/postgres/preflight/`. The developer runbook
  collects bootstrap and service procedures in one place.
  [Local development](../runbooks/local-development.md)
- `make bootstrap` and `make check-offline` passed from the primary checkout,
  including Go and Python contract tests and generated API verification.
  Local Markdown links and targeted documentation formatting passed.
- On disposable PostgreSQL 17.12 with TimescaleDB 2.32.2 and pgvector 0.8.7,
  `make test-migrations` and the relocated database Make targets passed
  using a native `psql` runner. Fresh version 5 installation, upgrade from
  version 4, concurrent telemetry checks, and the relocated rollback probe
  also passed. Hosted CI and managed-provider verification remain pending.

## Project name update

On 2026-12-10 the project adopted **SabiGrid EMS** in the engineering
documentation, HTML pages and API descriptions. The fixture manifest records
`sha256` for the renamed Abuja decision record and `source_sha256` for the
original import. [Fixture manifest](../validation/T01_FIXTURE_MANIFEST.json)

`make check-offline` passed, including all six fixture checks, generated API
verification, contract and asset tests, and builds. Local documentation links
resolved. Both API titles and all three HTML pages use the new name.

## Pull request #1 reconciliation

The previous `main` tip `3bee657` matched the accepted T01 snapshot
`3b309b4` plus the original import ZIP. The merge combines that history
with checkpoint `40af629` and carries forward T03.7, the reorganised
folders and the SabiGrid EMS display name.
[Pull request #1](https://github.com/kasi4ril/GridMind-Sabinus/pull/1)

The import ZIP was filed byte for byte with the validation evidence.
The six archived files matched their original source digests.
[T01 source archive](../validation/archive/gridmind_t01_canonical_fixtures.zip)

`make check-offline` passed on the reconciled tree. Local database checks
passed for a fresh version 5 install, upgrade from version 4, concurrent
telemetry, role and knowledge integrity, and the provider rollback probe.

## T24 release handover reminder

At release handover, remind the maintainer to replace the development
`PYTHON_COMPUTE_SERVICE_TOKEN` with a fresh value supplied through deployment
secrets.

## 10. Completion Record

Every completed task must record:

- Task identifier.
- Completion date.
- Files created or modified.
- Tests executed.
- Test results.
- Known limitations.
- Reviewer approval.

## 11. Engineering Rule

No milestone may be marked COMPLETE without verifiable evidence.

The implementation status must reflect the actual state of the repository, not intended progress.
