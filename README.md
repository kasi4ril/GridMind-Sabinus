# GridMind-Sabinus


### Intelligent, Predictive and Safety-Constrained Energy Management for Hybrid Microgrids

**GridMind-Sabinus** is a configurable, simulation-first Energy Management System (EMS) designed to monitor, analyse and optimise hybrid microgrid operations.

It combines deterministic energy optimisation, renewable generation forecasting, battery energy management, diesel generator coordination, operational safety supervision and Retrieval-Augmented Generation (RAG) to support informed energy management decisions.

> **Development status** by milestone, with acceptance evidence and the next implementation gate. [Implementation status](docs/status/implementation-status.md)

> **Initial operating environment:** Synthetic Abuja commercial microgrid. The initial profile is for simulation and engineering validation only. It does not represent a physically installed facility.

---

## 1. Project Overview

GridMind-Sabinus is designed to support installations incorporating:

- Solar photovoltaic generation.
- Lithium-ion battery energy storage.
- Diesel generators.
- Public utility electricity supply.
- Critical and non-critical facility loads.

The platform is intended to provide operators and administrators with visibility into energy generation, consumption, storage, equipment availability, operational costs and proposed dispatch decisions.

Its architecture is designed to support multiple independently configured installations.

## 2. Core Capabilities

The capabilities below describe the intended product scope. They are not claims that these functions are already implemented in the current development foundation.

### Energy Monitoring

Monitor solar generation, battery state of charge, grid availability, generator output and facility demand.

### Demand and Solar Forecasting

Predict future facility demand and renewable generation using appropriate physical and data-driven models.

### Energy Optimisation

Use deterministic mathematical optimisation and Model Predictive Control to calculate economical, physically feasible energy dispatch schedules.

### Safety Supervision

Independently validate proposed operating decisions against equipment constraints, battery limits, generator restrictions and critical-load priorities.

### Human-in-the-Loop Operations

Provide controlled approval workflows for designated operational decisions.

### AI Operations Copilot

Provide engineering explanations and operational assistance using retrieved technical documentation, project-specific knowledge and authorised operational data.

### Installation-Specific Configuration

Support different equipment configurations, operating policies, tariffs and load profiles without hardcoding installation parameters into application logic.

## 3. System Architecture

The platform follows a modular architecture with clearly separated responsibilities.

| Component | Technology | Responsibility |
|---|---|---|
| Application backend | Go | APIs, authentication, orchestration and business logic |
| Computational services | Python | Forecasting, SciPy optimisation, ML and RAG |
| Relational database | PostgreSQL | Operational and application records |
| Time-series database | TimescaleDB | Historical energy telemetry |
| Vector search | pgvector | Technical knowledge retrieval |
| Frontend | HTML, Tailwind CSS, JavaScript | User interface |
| Visualisation | Chart.js | Energy and performance charts |

Go remains the authoritative application backend. Python services operate privately and perform explicitly authorised computational tasks.

The LLM and RAG subsystem do not have independent authority to execute energy dispatch decisions.

## 4. Engineering Architecture Principles

GridMind-Sabinus follows these principles:

1. Physical engineering constraints take precedence over economic optimisation.
2. Deterministic calculations must not be delegated to LLM reasoning.
3. Critical-load protection must be explicitly modelled.
4. Installation configurations must be validated and versioned.
5. Every operational decision must be traceable.
6. The energy management core must remain functional when AI providers are unavailable.
7. Simulated measurements must never be presented as verified physical telemetry.
8. Every module must be independently testable and documented.

## 5. Initial Development Scope

The initial MVP focuses on administrators and energy operators.

It includes:

- Installation configuration.
- Synthetic microgrid simulation.
- Energy telemetry management.
- Demand and solar forecasting.
- Mathematical dispatch optimisation.
- Safety supervision.
- Human approval management.
- Engineering knowledge retrieval.
- AI operational assistance.
- Operations dashboard.

Customer onboarding, PAYGo instalments and asset ownership transfer are reserved for future development phases.

## 6. Repository Structure

| Path | Contents |
| --- | --- |
| `cmd/`, `internal/` | Go API and migration entry points, application packages and generated Go API code |
| `services/python-compute/` | Private Python service, dependencies and service tests |
| `static/` | HTML pages, Tailwind CSS sources and JavaScript modules |
| `api/`, `contracts/` | Public OpenAPI specification, versioned schemas and shared fixtures |
| `config/`, `data/synthetic_profiles/` | Installation template, synthetic preset and time-series data |
| `db/migrations/` | Reviewed Goose migrations |
| `infra/postgres/` | Local PostgreSQL initialisation, extension checks and provider preflight |
| `tests/contract/` | Go and Python contract validation |
| `tests/integration/database/` | Database role, operational, telemetry and knowledge integrity fixtures |
| `tests/frontend/`, `tests/tooling/` | Frontend asset checks and configuration-validator tests |
| `scripts/` | Repository tooling |
| `docs/` | Architecture, runbooks, handover, decisions and acceptance evidence |

Find the guide or evidence for a particular task in the documentation index. [Documentation](docs/README.md)

## 7. Development Requirements

Before contributing, read:

- [AGENTS.md](AGENTS.md) — Engineering constitution.
- [CONTRIBUTING.md](CONTRIBUTING.md) — Development and contribution standards.
- [projectplan.md](projectplan.md) — Master project specification.
- [First-afternoon engineer guide](docs/handover/first-afternoon-guide.md) — Repository orientation and development workflow.

Do not introduce changes that violate approved architectural boundaries.

### Local quickstart

Install the pinned runtimes, GNU Make and npm, then run these commands from the
repository root. [Local development runbook](docs/runbooks/local-development.md)

```sh
make bootstrap
make check-offline
```

Bootstrap installs the pinned dependencies and creates `.env` from
`.env.example` if absent. The offline checks run without an AI provider, Docker
or database credentials.

| Command | Purpose |
|---|---|
| `make bootstrap` | Check tool versions, install dependencies, and initialise missing local environment configuration. |
| `make dev-up`, `make dev-down` | Start and stop the local PostgreSQL service. |
| `make dev-reset` | Delete the local database volume. Requires `GRIDMIND_CONFIRM_RESET=gridmind-sabinus` and a local Unix Docker socket. |
| `make db-check`, `make test-integration` | Check connectivity, PostgreSQL version, TimescaleDB, and pgvector. |
| `make db-status`, `make db-migrate` | Inspect and apply reviewed Goose migrations. |
| `make test-migrations` | Exercise the migration lifecycle in a disposable database. |
| `make validate-configs` | Validate canonical fixture hashes, installation JSON Schema, profile references, and engineering invariants. |
| `make contracts-check` | Check OpenAPI, installation hashes and shared Go and Python contract fixtures. See the [API guide](docs/api/README.md). |
| `make generate`, `make generate-check` | Generate or verify the pinned Go API source. |
| `make format`, `make format-check`, `make lint` | Format and check Go, Python, and frontend sources. |
| `make test-unit` | Run Go, Python, fixture validator, and frontend asset tests. |
| `make build` | Build the Go binary, Python wheel, and compiled frontend CSS. |
| `make check-offline`, `make check` | Run formatting, generation, lint, tests and builds. `make check` also queries the running local database. |

Connection setup and database test commands are in the migration runbook. [Database migrations](docs/runbooks/database-migrations.md)
Browser workflow tests under `make test-e2e` follow in T22.

## 8. Development Status

The project is being implemented through controlled, testable development milestones.

No production deployment, real equipment integration or field-validated performance claims are being made at this development stage.

## 9. Engineering Philosophy

GridMind-Sabinus is being developed as a maintainable engineering platform rather than merely an AI demonstration.

**Correctness before speed.**

**Clarity before cleverness.**

**Safety before optimisation.**

**Evidence before claims.**

---

- **Project:** GridMind-Sabinus
- **Category:** Intelligent Energy Management Systems
- **Primary application:** Hybrid Microgrid Monitoring and Optimisation
**Development approach:** Modular, test-driven and documentation-led engineering.
