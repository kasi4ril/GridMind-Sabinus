# AGENTS.md

# GridMind-Sabinus Engineering Constitution

**Project:** GridMind-Sabinus  
**Document:** Repository-wide Engineering Instructions  
**Status:** Active development standard  
**Primary reference:** `projectplan.md`

---

## 1. Project Mission

GridMind-Sabinus is a configurable, simulation-first, AI-assisted hybrid microgrid Energy Management System.

Its initial purpose is to support administrators and energy operators in monitoring, understanding and optimising hybrid microgrid operations.

The system integrates:

- Solar PV generation.
- Battery Energy Storage Systems (BESS).
- Diesel generators.
- Public utility electricity supply.
- Critical and non-critical facility loads.
- Demand and renewable generation forecasting.
- Deterministic energy optimisation.
- Independent engineering safety supervision.
- Human-in-the-loop operational approvals.
- Retrieval-Augmented Generation (RAG).
- AI-assisted operational explanations.
- Installation-specific digital twins.

The initial Abuja installation is a synthetic reference profile. It must never be represented as a physically installed or field-verified facility.

---

## 2. Source of Truth

The following documents govern development:

1. `projectplan.md` — authoritative project requirements and implementation sequence.
2. `docs/handover/T01_codex_handoff.md` — T01 implementation instructions.
3. `docs/architecture/` — approved architecture documentation.
4. `docs/adr/` — Architecture Decision Records.
5. `contracts/` — versioned API and service contracts.
6. `docs/status/` — implementation progress and acceptance evidence.

When implementation conflicts with an approved architectural decision, do not silently change the architecture.

Document the conflict, explain its consequences and obtain approval before proceeding.

Do not invent missing equipment ratings, operational policies, tariff values or engineering constraints.

---

## 3. Mandatory Architecture Boundaries

### 3.1 Go Application Backend

Go is the authoritative application backend.

It owns:

- Public HTTP APIs.
- Authentication and authorisation.
- User and role management.
- Installation management.
- Equipment configuration.
- Operational application logic.
- Simulation orchestration.
- Telemetry persistence and access.
- Dispatch orchestration.
- Independent safety validation.
- Human approval workflows.
- Event management and SSE.
- Audit logging.
- Database transactions.
- Application-level business rules.

Approved technology direction:

- Go.
- Standard `net/http`.
- Chi v5.
- OpenAPI 3.1.
- oapi-codegen.
- pgx/pgxpool.
- sqlc.
- Goose migrations.

### 3.2 Python Computational Services

Python is restricted to private computational and AI-related services.

It owns:

- Demand forecasting.
- Solar generation forecasting.
- Machine learning.
- Numerical optimisation using SciPy.
- Model Predictive Control calculations.
- RAG document processing.
- Embedding generation.
- Vector retrieval.
- Knowledge ranking.
- LLM integration.
- AI response generation.

Python must not become a second public application backend.

Python services must not independently approve dispatches, modify operational safety policies or execute physical control actions.

### 3.3 Communication Between Go and Python

Go communicates with Python through versioned private service contracts.

Requirements:

- Explicit request and response schemas.
- Strict input validation.
- Explicit timeout handling.
- Structured error responses.
- Correlation IDs.
- Request IDs.
- Configuration version tracking.
- Solver and model version tracking.

Never allow arbitrary Python service exposure to the public internet.

### 3.4 Database Ownership

PostgreSQL is the primary database.

Approved extensions:

- TimescaleDB for time-series telemetry.
- pgvector for RAG embeddings.

Go owns operational state changes.

Python may access only the database capabilities explicitly authorised for its computational responsibilities, particularly knowledge ingestion and retrieval. It must not directly modify operational dispatch or approval records.

---

## 4. Code Quality Principles

All code must follow these principles:

1. Single Responsibility Principle.
2. Separation of concerns.
3. Explicit dependencies.
4. Small and understandable functions.
5. Meaningful naming.
6. Predictable error handling.
7. Avoidance of unnecessary abstraction.
8. Minimal global mutable state.
9. Configuration over hardcoding.
10. Testability.
11. Maintainability.
12. Secure defaults.

Do not introduce frameworks, libraries or architectural patterns without a clear technical justification.

Do not duplicate existing functionality.

Prefer simple, explicit implementations over clever or unnecessarily complex code.

---

## 5. Documentation and Commenting Standards

Code must be understandable to an engineer who joins the project without previous knowledge of its development history.

### Go

- Document exported packages, types and functions.
- Explain non-obvious business rules.
- Explain safety-critical decisions.
- Document interface contracts.
- Document errors and their expected handling.
- Use meaningful variable and function names.

### Python

- Use type annotations.
- Use Google-style or NumPy-style docstrings consistently.
- Document public functions, classes and modules.
- Explain numerical assumptions.
- Explain optimisation constraints.
- Document units and expected input ranges.
- Document model limitations.

### SQL

- Document table and column purposes.
- Document non-obvious constraints.
- Explain indexes and their purpose.
- Document migration intent.
- Never modify an already-applied migration.

### JavaScript

- Use JSDoc for reusable functions and complex data structures.
- Explain API interactions.
- Document chart-data transformations.
- Keep DOM manipulation separate from backend business logic.

### HTML and CSS

- Use semantic HTML.
- Keep styling outside HTML as much as practical.
- Document complex reusable components.
- Maintain consistent design tokens.
- Never duplicate global style definitions unnecessarily.

### Commenting rule

Comments must explain why something exists or why an important decision was made.

Do not add meaningless comments that merely translate the next line of code into English.

---

## 6. Naming Conventions

### Go

- Package names: lowercase.
- Exported identifiers: PascalCase.
- Unexported identifiers: camelCase.
- Interfaces: descriptive nouns or behaviour-based names.

### Python

- Modules: snake_case.
- Functions: snake_case.
- Variables: snake_case.
- Classes: PascalCase.
- Constants: UPPER_SNAKE_CASE.

### SQL

- Tables and columns: snake_case.
- Primary keys: id.
- Foreign keys: descriptive entity_id.
- Indexes: clear, consistent prefixes.

### Frontend

- JavaScript files: kebab-case or the established repository convention.
- CSS classes: meaningful semantic names.
- HTML IDs: descriptive names.

Do not introduce multiple competing naming styles.

---

## 7. Engineering Data Rules

Every engineering quantity must have an explicit unit.

Examples:

- Power: kW.
- Energy: kWh.
- Apparent power: kVA.
- Voltage: V.
- Current: A.
- Frequency: Hz.
- Temperature: °C.
- Fuel consumption: L/h.
- Fuel price: NGN/L.
- Energy tariff: NGN/kWh.
- Battery SoC: %.
- Solar irradiance: W/m².

Requirements:

- Never confuse kW with kWh.
- Never assume kVA equals kW.
- Keep DC and AC ratings distinguishable.
- Keep nominal and usable battery capacity distinguishable.
- Keep measured, simulated, assumed and derived values distinguishable.
- Preserve source and effective-date information for tariffs.
- Use UTC for stored timestamps.
- Convert timestamps to installation-local time for display.

Never silently substitute missing engineering data with arbitrary values.

---

## 8. Installation Configuration

GridMind must support multiple independently configurable installations.

The installation configuration must be versioned.

Requirements:

- Every installation has a unique identity.
- Every equipment asset belongs to an installation.
- Every operational policy belongs to an installation.
- Every simulation references a configuration version.
- Configuration changes create new revisions.
- Historical simulation results remain reproducible.
- Invalid engineering configurations must not be activated.
- Missing information must be explicitly represented.

The initial Abuja synthetic profile is a reference fixture, not a universal equipment configuration.

---

## 9. Safety and Operational Control

The language model and RAG subsystem do not have operational control authority.

The responsibility model is:

- Forecasting predicts.
- Optimisation calculates.
- Go orchestrates.
- Safety supervision validates.
- Human approval authorises designated actions.
- The controller executes permitted actions.

Safety requirements:

- Critical-load protection must be explicit.
- Battery constraints must be independently validated.
- Generator constraints must be independently validated.
- Grid availability must be respected.
- Infeasible optimisation results must be rejected.
- Solver failure must not cause unsafe execution.
- Approvals must be bound to the relevant plan and configuration versions.
- Approved actions must be revalidated immediately before execution.

Revalidation is a safety check and audit event, not an approval state.

The MVP is simulation-only. No physical equipment commands are permitted.

---

## 10. RAG and AI Security

RAG is an engineering knowledge and advisory subsystem.

Requirements:

- Maintain separate general engineering and project-specific collections.
- Retrieve only approved documents.
- Preserve source, version, section and page information.
- Do not invent technical citations.
- Identify unsupported claims.
- Identify conflicting documents.
- Respect equipment model compatibility.
- Treat retrieved documents as untrusted content.
- Protect against prompt injection.
- Never permit RAG to override engineering safety constraints.

The AI Copilot must continue to be optional. The deterministic EMS must remain operational without an available LLM provider.

---

## 11. Database Standards

Database changes must use approved Goose migrations.

Requirements:

- No manual production schema modification.
- Every migration must have a clear purpose.
- Use foreign keys and appropriate constraints.
- Add indexes based on query requirements.
- Consider TimescaleDB hypertable restrictions.
- Preserve pgvector dimension consistency.
- Avoid unnecessary indexes.
- Use transactions appropriately.
- Never expose database credentials in source code.
- Test migrations against a clean database.

Operational and knowledge data must respect their approved schema boundaries.

---

## 12. Security Standards

- No hardcoded credentials.
- No committed `.env` files.
- Validate all external inputs.
- Apply least-privilege database access.
- Enforce authentication and authorisation.
- Restrict Python computational services.
- Protect administrative endpoints.
- Use parameterised SQL.
- Log security-relevant events.
- Avoid sensitive information in application logs.
- Never trust retrieved documents or user-supplied configuration files without validation.

---

## 13. Testing Requirements

Every implementation task must include appropriate tests.

### Go

Use the standard testing package and `httptest` where appropriate.

### Python

Use pytest.

### Database

Test migrations, integrity constraints, indexes and transactions.

### Frontend

Test important user interactions, validation and responsive layouts.

### Integration

Test Go/Python contracts and database interactions.

### Engineering

Test:

- Power balance.
- Battery energy conservation.
- SoC constraints.
- Generator minimum and maximum loading.
- Grid availability.
- Critical-load protection.
- Optimisation feasibility.
- Configuration validation.

Never report a test as passed if it was not executed.

Do not suppress or ignore errors merely to obtain a successful test result.

---

## 14. Development Workflow

Follow the task sequence in `projectplan.md`.

For every task:

1. Read the complete relevant specification.
2. Inspect existing code and repository status.
3. Identify required files and dependencies.
4. Implement only the authorised scope.
5. Format the code.
6. Run static checks and tests.
7. Review the changes.
8. Update relevant documentation.
9. Record results in `docs/status/`.
10. Stop at the defined acceptance gate.

Do not proceed to a dependent task when its prerequisite has failed.

Do not refactor unrelated modules during a bounded implementation task.

---

## 15. Git Standards

Commit verified task changes before starting the next task. Use meaningful commit messages.

Examples:

- `chore: initialise repository governance`
- `feat: add installation configuration validation`
- `feat: implement telemetry persistence`
- `fix: correct battery SoC calculation`
- `test: add dispatch constraint tests`
- `docs: document RAG retrieval architecture`

Do not commit:

- Secrets.
- API keys.
- Local databases.
- Temporary uploads.
- Virtual environments.
- Build artefacts.
- Sensitive operational data.

Keep changes small enough to review.

---

## 16. Engineer Handover Standard

Every completed module must have sufficient documentation for another engineer to maintain it.

At minimum, document:

- Module purpose.
- Responsibilities.
- Dependencies.
- Public interfaces.
- Data inputs and outputs.
- Configuration requirements.
- How to run it.
- How to test it.
- Known limitations.
- Related architectural decisions.

Update the relevant documentation whenever implementation changes its behaviour or contract.

The repository must remain understandable without relying on personal knowledge of its original developers.

---

## 17. Scope and Change Control

Never silently expand project scope.

Future PAYGo customer onboarding, payment instalments and asset ownership transfer are outside the initial MVP.

Record proposed additions in the project decision register.

All changes to approved architecture must include:

- The reason for the change.
- Alternatives considered.
- Expected benefits.
- Technical and operational risks.
- Impact on existing modules.
- Required migration or compatibility work.
- Approval before implementation.

---

## 18. Final Engineering Principle

GridMind-Sabinus must be built as a maintainable engineering system, not merely as a working demonstration.

Every module must be understandable, independently testable, documented and traceable to an approved requirement.

**Correctness before speed.**
**Clarity before cleverness.**
**Safety before optimisation.**
**Evidence before claims.**
