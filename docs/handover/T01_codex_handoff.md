# T01 Codex Handoff — Repository, Toolchain and CI

**Project:** GridMind-Sabinus  
**Project plan:** `projectplan.md`, version 2.4-draft  
**Task:** T01 only  
**Status:** READY  
**Next task after successful acceptance:** T02  
**Important:** T00-A and T00-B are closed owner/design gates. Do not ask the owner to repeat T00 review and do not implement later tasks in this run.

## 1. Mission

T00-A and T00-B are closed. The canonical Abuja fixture is profile v1.1 (reference-integrity/documentation correction only; no engineering input values changed). The profile validation report records 23 passing cross-field checks plus JSON Schema validation for the profile and blank template.


Build the repository and development foundation for GridMind-Sabinus exactly as defined by Sections 24.1–24.8 of `projectplan.md`. Deliver reproducible Go, Python and frontend toolchains; local extension-enabled PostgreSQL; canonical configuration fixtures; CI; contributor rules; and a first-afternoon engineer handover guide.

This is a scaffolding and developer-experience task. It is not permission to implement the simulator, optimisation algorithms, RAG, forecasting, application workflows, final UI or production deployment.

## 2. Mandatory architecture boundaries

- Go is the only public application backend. Use Go `net/http` with Chi v5.
- Public API contracts will be OpenAPI 3.1; code generation is configured/pinned but full API contracts belong to T02.
- Go owns application state, site configuration authority, database writes, authentication integration, business workflows, independent safety validation, approvals and dispatch state.
- Python is a private compute service only. It will later host forecasting/ML, RAG/LLM and SciPy MILP/MPC. It must not become a second public backend or own operational persistence/approval/dispatch execution.
- PostgreSQL is the database platform, with TimescaleDB and pgvector extensions available within the same local database. Provider compatibility remains a T03 gate.
- Go database stack: pgx/pgxpool, sqlc and Goose. Do not add a second ORM, migration engine or database client pattern.
- Frontend: semantic HTML, Tailwind CSS v4 CLI, external compiled CSS and modular JavaScript.
- Site-specific values are supplied through immutable versioned configuration. Do not hard-code Abuja, Lagos, tariff, asset ratings, load proportions or outage assumptions in application code.
- The approved Abuja synthetic site is a data fixture and demo preset only. It is not a physical installation specification.

## 3. Read-first instructions

Before editing:

1. Read `projectplan.md` completely enough to understand Sections 1, 9–10, 23.12–23.13 and 24.1–24.8.
2. Read the current repository `AGENTS.md` if it exists. If it does not exist, create it in T01.1 using Section 24.1–24.4.
3. Inspect the repository tree, current Git status and diff. Do not overwrite user work.
4. Verify the tool versions and existing build commands. Record actual versions in `docs/architecture/toolchain.md`.
5. Implement one T01 sub-task at a time, in the exact sequence below.

## 4. Exact T01 sequence

### T01.1 — Root controls and handover

Create:

- `AGENTS.md`
- `CONTRIBUTING.md`
- `.editorconfig`
- `.gitignore`
- `.env.example` (placeholders only; no secrets)
- `README.md` skeleton
- `docs/status/implementation-status.md`
- the required `docs/` architecture/ADR/API/database/module/runbook/handover/limitations directories
- `docs/handover/first-afternoon-guide.md`

The handover guide must tell a new engineer how to clone, inspect the architecture, install toolchains, configure local environment, start local dependencies, validate configuration fixtures, run tests, inspect logs, stop services and locate module ownership. It must clearly state that T01 has no working dispatch/forecast/RAG business features.

### T01.2 — Go module skeleton

Create:

- `go.mod` and `go.sum`
- `cmd/api/main.go`
- package/documentation skeletons under `internal/` matching the project plan
- pinned tool version record and Go lint/vet configuration

Use `net/http` and Chi v5. Add only a minimal process lifecycle, structured logging, configuration loading and `/healthz`/`/readyz` placeholders. Do not create business APIs, repositories, site workflows, authentication flows or dispatch logic.

### T01.3 — Python private compute skeleton

Create:

- `services/python-compute/pyproject.toml`
- package skeleton and `__init__.py` files
- Pydantic settings skeleton
- structured logging and health/readiness placeholders
- Ruff, pytest and Python type-check configuration

No AI API key may be required for bootstrap, unit tests or basic health checks. Do not implement forecasts, optimisation, RAG ingestion/retrieval, embeddings or LLM calls yet.

### T01.4 — Frontend toolchain skeleton

Create:

- root `package.json` with pinned Tailwind CSS v4 CLI dependency and scripts
- `static/index.html`, `static/dashboard.html`, `static/knowledge.html` page shells
- `static/css/input.css`, `tokens.css`, `components.css`
- generated `static/css/app.css`
- modular JS shells: `app.js`, `api.js`, `dashboard.js`, `charts.js`, `copilot.js`, `knowledge.js`

Run the Tailwind build and prove `app.css` is reproducibly generated. Never hand-edit the generated stylesheet. Do not build the complete screen designs or wire operational interactions in T01.

### T01.5 — Local PostgreSQL and canonical fixtures

Create a local Docker Compose service using a pinned image that demonstrably supports both `timescaledb` and `vector` in the same PostgreSQL database. Do not guess image compatibility: inspect vendor documentation/image metadata, pin the selected version/digest, execute the container and verify:

```sql
SELECT extname, extversion
FROM pg_extension
WHERE extname IN ('timescaledb', 'vector')
ORDER BY extname;
```

The result must contain both extensions. Record the exact image, versions, verification date, command and query result in `docs/database/local-extension-compatibility.md`. Local container compatibility does not satisfy the managed-provider T03 gate.

Copy these reviewed files to canonical paths without modifying their content:

| Source | Canonical repository destination |
|---|---|
| `site_installation_configuration.schema.json` | `contracts/site-installation/v1/schema.json` |
| `T00_installation_profile_template_v1.0.yaml` | `config/site-installation.template.yaml` |
| `T00_abuja_synthetic_site_profile_v1.1.yaml` | `config/presets/abuja-synthetic-demo.yaml` |
| `T00_abuja_synthetic_profiles_v1.0.json` | `data/synthetic_profiles/abuja_commercial_v1.json` |
| `T00_abuja_synthetic_profile_decision_record_v1.1.md` | `docs/decisions/T00_abuja_synthetic_profile_decision_record_v1.1.md` |
| `T00_abuja_profile_validation_v1.1.md` | `docs/validation/T00_abuja_profile_validation_v1.1.md` |

Do not import the historical Lagos candidate as an active preset. Keep it outside active fixtures or in clearly labelled archive-only documentation if the owner elects to retain it.

Add a deterministic, offline configuration validation script and command. It must validate the canonical blank template, Abuja YAML against JSON Schema, profile-library JSON syntax, profile references, expected sample counts and cross-field invariants. It must not mark the imported site ACTIVE or claim Go runtime readiness; that belongs to later Go tasks.

### T01.6 — Makefile and standard commands

Provide stable project commands in the Makefile and document each one. At minimum:

- `make bootstrap`
- `make dev-up`, `make dev-down`, `make dev-reset`
- `make db-check`, `make db-status`, `make db-migrate`
- `make generate`
- `make format`, `make lint`
- `make test-unit`, `make test-integration`, `make test-e2e`
- `make contracts-check`
- `make validate-configs`
- `make build`, `make check`

Commands whose real implementation depends on T02/T03 must fail clearly with a helpful message or explicitly report `NOT AVAILABLE UNTIL T02/T03`; they must never return success while doing nothing. `make dev-reset` must be restricted to local development and require an explicit destructive confirmation.

### T01.7 — CI

Add CI jobs for:

- Go format check, vet, tests and build;
- Python format/lint/type-check/tests;
- frontend dependency install, Tailwind build, lint and tests;
- schema and Abuja fixture validation;
- secret scanning and repository hygiene;
- local PostgreSQL extension check where feasible using the verified pinned local image.

A check that cannot run in CI must be clearly recorded as a separate manual preflight with an owner and task gate. Never call a skipped test passed.

## 5. Explicitly out of scope

Do not start T02 or later. In particular, do not implement:

- complete OpenAPI or private compute contracts;
- Goose migrations, sqlc query generation or production provider selection;
- Go domain logic, site configuration validation/hash/activation;
- synthetic profile generation or microgrid simulation;
- baseline controller, forecasting or ML models;
- MILP/MPC formulation or SciPy solver;
- safety supervisor, approval workflows or dispatch execution;
- RAG ingestion/retrieval, embedding or LLM functionality;
- final UI/UX components or frontend API integration;
- production deployment, PAYGo or physical equipment control.

## 6. Acceptance criteria

T01 can be marked `COMPLETE` only if:

1. A clean checkout can follow the README and first-afternoon guide without undocumented steps.
2. Go, Python and Node versions are pinned and recorded; all skeletons format, lint, test and build.
3. Tailwind CSS compiles an external `app.css` deterministically.
4. The local PostgreSQL service starts and both required extensions are available in the same database.
5. All six configuration/schema/profile/reference artifacts are copied to the canonical paths.
6. Blank installation profile contains no Abuja, Lagos or demo-specific site/asset/load/tariff values.
7. Abuja demo profile passes JSON Schema and documented cross-field validation.
8. Profile library JSON parses, all demand, weekend-demand, load-group, PV, alternative-PV and outage references resolve; `weather_profile_id` is explicitly null because the MVP has no independent weather time-series library and all profile data is explicitly synthetic.
9. No Abuja equipment/tariff/load/outage values appear as Go/Python application constants.
10. No credentials or API keys are required for offline bootstrap/tests, and no secrets enter Git.
11. CI passes all enabled T01 jobs; skipped/environment-blocked jobs are visible and explained.
12. `docs/status/implementation-status.md` records each T01 sub-task, commands executed, output/evidence and any limitation.
13. The completion report explicitly states that simulation, RAG, forecasting, optimisation, application workflows and physical control are not implemented.

## 7. Stop conditions

Stop the affected sub-task and report a precise blocker if:

- one local database image cannot provide both extensions together;
- schema validation fails on the approved profile/template;
- profile references or engineering invariants conflict;
- pinned tool versions cannot coexist;
- a task requires an owner decision or site value not present in the approved plan;
- a required secret or paid API is unexpectedly needed;
- the current repository contains user changes that would be overwritten;
- implementation would require changing an approved architecture boundary.

Do not edit the approved Abuja profile to make tooling pass. Raise an ADR/change request instead. Continue unrelated T01 sub-tasks only if they do not depend on the blocker.

## 8. Required completion report

Use the completion report format in Section 24.9 of `projectplan.md`. Include exact versions, exact commands, test counts/results, database extension query output, configuration validation results, files created/changed, Git status and the next unblocked task.

After T01 is accepted, stop. Report T02 as the next task; do not start it in the same run.
