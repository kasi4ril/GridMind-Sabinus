# CONTRIBUTING.md

# GridMind-Sabinus Contribution and Development Guide

**Project:** GridMind-Sabinus  
**Document:** Engineering Contribution Guide  
**Status:** Active development standard  
**Governing document:** `AGENTS.md`  
**Project specification:** `projectplan.md`

---

## 1. Purpose

This document defines the procedures and engineering standards for contributing to GridMind-Sabinus.

It is intended for:

- Backend engineers.
- Python and AI engineers.
- Database engineers.
- Frontend developers.
- Test engineers.
- Technical reviewers.
- Future maintainers.

Every contributor must understand the project architecture and the responsibilities of the module being modified before making changes.

The objective is to maintain a codebase that is understandable, secure, testable and maintainable by engineers who were not involved in its original development.

## 2. Before Starting Work

Every contributor must:

1. Read `AGENTS.md`.
2. Read the relevant sections of `projectplan.md`.
3. Inspect the existing repository structure.
4. Review related Architecture Decision Records in `docs/adr/`.
5. Understand the module's dependencies.
6. Check existing tests.
7. Confirm the task's acceptance criteria.

Do not begin implementation based solely on a short task description.

## 3. Development Workflow

Follow this sequence:

1. Identify the authorised task.
2. Understand its requirements.
3. Inspect existing implementation.
4. Identify affected files.
5. Confirm architectural boundaries.
6. Implement the smallest logical change.
7. Format the code.
8. Run relevant tests.
9. Review errors and warnings.
10. Update documentation.
11. Inspect the Git diff.
12. Commit the completed change.

Do not proceed to dependent tasks when required acceptance tests have failed.

## 4. Branch Management

Use descriptive Git branches.

Examples:

- `main` — stable integration branch.
- `feature/installation-config`
- `feature/telemetry`
- `feature/demand-forecast`
- `feature/rag-retrieval`
- `fix/battery-soc-calculation`
- `test/dispatch-constraints`
- `docs/database-architecture`

Avoid implementing unrelated features in the same branch.

## 5. Commit Message Convention

Use Conventional Commits.

Format:

`type(scope): description`

Examples:

- `feat(installation): add configuration validation`
- `feat(telemetry): implement measurement ingestion`
- `fix(optimizer): correct battery energy calculation`
- `test(dispatch): add power balance tests`
- `docs(rag): document hybrid retrieval`
- `refactor(api): separate routing and business logic`
- `chore(database): add migration tooling`

Commit messages must describe the actual change.

## 6. Go Backend Contributions

Go owns the authoritative application backend.

Contributors must:

- Follow the Go standard formatting conventions.
- Use meaningful package names.
- Document exported functions and types.
- Use context.Context for cancellable operations.
- Return errors explicitly.
- Wrap errors with useful context.
- Avoid unnecessary global state.
- Use dependency injection where appropriate.
- Keep handlers separate from business logic.
- Use parameterised SQL.
- Respect application authentication and authorisation.
- Write unit and integration tests.

Run formatting:

`gofmt -w .`

Run tests:

`go test ./...`

Run static analysis:

`go vet ./...`

Do not suppress errors simply to obtain passing tests.

## 7. Python Computational Service Contributions

Python is restricted to:

- Forecasting.
- Machine learning.
- Numerical optimisation.
- RAG.
- Embeddings.
- Retrieval and ranking.
- LLM integration.

Contributors must:

- Use type annotations.
- Write descriptive docstrings.
- Use explicit input and output models.
- Validate all external service inputs.
- Document engineering assumptions.
- Document physical units.
- Handle numerical failures.
- Avoid silently changing optimisation constraints.
- Keep provider-specific integrations isolated.
- Maintain testable and deterministic functions where possible.

Run formatting and tests using the approved project tooling.

The baseline test command is:

`python -m pytest`

## 8. Database Contributions

All database changes must follow the approved database architecture.

The database stack consists of:

- PostgreSQL.
- TimescaleDB.
- pgvector.

Requirements:

1. Every schema modification must have a Goose migration.
2. Migrations must be reversible where technically practical.
3. Never edit migrations already applied to a shared environment.
4. Test migrations against a clean database.
5. Preserve foreign-key integrity.
6. Document non-obvious indexes.
7. Consider TimescaleDB hypertable restrictions.
8. Preserve pgvector embedding dimensions.
9. Never store credentials in migration files.
10. Document data retention and archival changes.

Review SQL changes before committing them.

## 9. API and Service Contracts

Public application APIs must follow the approved OpenAPI specification.

Go-to-Python communication must follow versioned private service contracts.

Requirements:

- Explicit request schemas.
- Explicit response schemas.
- Validated data types.
- Documented units.
- Structured error responses.
- Request identifiers.
- Correlation identifiers.
- Timeout handling.
- Contract tests.

Never change an API contract without considering backward compatibility.

Update the relevant OpenAPI or JSON Schema files whenever a contract changes.

## 10. Frontend Contributions

The frontend uses:

- HTML5.
- Tailwind CSS v4.
- External compiled CSS.
- Vanilla JavaScript.
- Chart.js.

Requirements:

- Separate structure, presentation and behaviour.
- Use semantic HTML.
- Maintain the approved design tokens.
- Build reusable components.
- Support desktop, tablet and mobile.
- Handle API errors visibly.
- Do not fabricate operational measurements.
- Distinguish simulation data from physical telemetry.
- Ensure operational interactions have appropriate validation.
- Preserve keyboard accessibility.

Never place backend business rules or optimisation calculations in JavaScript.

## 11. Testing and Quality Assurance

Every feature must include appropriate tests.

Testing responsibilities include:

- Unit tests.
- Integration tests.
- API contract tests.
- Database migration tests.
- Security tests.
- Frontend interaction tests.
- End-to-end tests.
- Engineering validation tests.

Engineering calculations must be tested against independently verified expected results.

Do not report tests that were not executed.

Document skipped tests and their reasons.

## 12. Documentation Requirements

Every new module must include appropriate documentation covering:

- Purpose.
- Responsibilities.
- Dependencies.
- Public interfaces.
- Inputs and outputs.
- Configuration.
- Error handling.
- Testing instructions.
- Known limitations.

Update:

- `README.md` where setup or project usage changes.
- Relevant files under `docs/`.
- Architecture Decision Records where architecture changes.
- `docs/status/` when implementation milestones change.

Write documentation for an engineer who has never worked on GridMind before.

## 13. Security Requirements

Contributors must:

- Never commit API keys or passwords.
- Validate user-controlled input.
- Enforce role-based permissions.
- Protect administrative endpoints.
- Avoid unsafe SQL construction.
- Avoid logging credentials or secrets.
- Preserve auditability of sensitive operations.
- Treat uploaded documents as untrusted.
- Never expose private Python services directly to public clients.

## 14. Pull Request / Change Review

Before integrating a change:

1. Inspect all modified files.
2. Confirm that the change follows the approved specification.
3. Run relevant formatting checks.
4. Run relevant automated tests.
5. Inspect the Git diff.
6. Review security implications.
7. Update documentation.
8. Record remaining limitations.

A change must not be considered complete simply because the application starts.

## 15. Definition of Done

A contribution is complete when:

- The approved requirement is implemented.
- The correct files have been modified.
- Code is formatted.
- Relevant tests pass.
- Errors are handled.
- Security implications have been reviewed.
- Documentation is updated.
- No secrets are committed.
- Acceptance criteria are satisfied.
- The implementation status is recorded.

## 16. Engineering Principle

Every contribution must improve the system without compromising its architecture, safety or maintainability.

**Understand before modifying.**

**Test before accepting.**

**Document before handing over.**