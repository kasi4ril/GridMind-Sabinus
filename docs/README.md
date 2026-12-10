# SabiGrid EMS engineering documentation

## Orientation

- Project requirements, architecture boundaries and implementation order. [Project plan](../projectplan.md)
- Repository orientation, component ownership and contribution workflow. [First-afternoon engineer guide](handover/first-afternoon-guide.md)
- Milestone progress, acceptance results and pending checks. [Implementation status](status/implementation-status.md)

## Development and database

- Tool installation, bootstrap, local services and quality checks. [Local development](runbooks/local-development.md)
- Pinned versions and language-specific verification commands. [Toolchains and dependencies](architecture/toolchain.md)
- Goose migrations, database roles and integration fixtures. [Database migrations](runbooks/database-migrations.md)
- Local PostgreSQL image pin and extension evidence. [Local extension verification](database/local-extension-compatibility.md)
- Managed provider candidates and capability checks. [Managed provider preflight](database/managed-provider-preflight.md)

## Contracts

- Public OpenAPI, generated Go transport and route validation. [Public API](api/README.md)
- Versioned Go-to-Python request and response schemas. [Private compute](../contracts/python-compute/v1/README.md)
- Event delivery and replay, error handling and idempotency. [Site events](api/sse.md) · [API reliability](api/reliability.md)
- Installation schema, canonical serialisation and test cases. [Installation contract](../contracts/site-installation/v1/README.md) · [Shared fixtures](../contracts/fixtures/v1/README.md)

## Decisions and evidence

- Installation assumptions and managed database sequencing approvals. [Synthetic Abuja decision](decisions/T00_abuja_synthetic_profile_decision_record_v1.1.md) · [T03 local database decision](decisions/T03-local-database-deferral.md)
- Canonical import checksums and synthetic profile verification. [Fixture manifest](validation/T01_FIXTURE_MANIFEST.json) · [Abuja validation report](validation/T00_abuja_profile_validation_v1.1.md)
- Original T01 import bundle with the approved source files and manifest. [T01 source archive](validation/archive/gridmind_t01_canonical_fixtures.zip)
- Original requirements for the repository and toolchain foundation. [T01 handoff](handover/T01_codex_handoff.md)
