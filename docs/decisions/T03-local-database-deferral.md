# T03 Local Database Development Decision

On 2026-12-10 the project owner approved using a temporary local baseline
to continue T03 while the managed database checks are deferred. The approved
architecture remains one PostgreSQL database with TimescaleDB and pgvector.
The plan allows an owner-approved exception to the implementation sequence.
[Implementation gate rules](../../projectplan.md#2382-codex-task-backlog--strict-dependency-order)

| Item               | Temporary local baseline                              | Managed evidence                                                                              |
| ------------------ | ----------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| Database           | The digest-pinned Compose service at `127.0.0.1:5434` | Provider, tier, region and endpoint pending                                                   |
| PostgreSQL         | 17.12                                                 | Version pending                                                                               |
| TimescaleDB        | 2.32.2                                                | Version, extension enablement and policy execution pending                                    |
| pgvector           | 0.8.7                                                 | Version, extension enablement and query/index support pending                                 |
| Operational limits | Disposable local development and CI databases         | TLS, connectivity, roles, drivers, pool limits, storage, backups and restore evidence pending |

The local values come from the verified development image. Record the
managed versions separately when a disposable staging database is available.
[Verified local baseline](../database/local-extension-compatibility.md)

| Follow-up               | Status   | Close when                                                                                                                                                 |
| ----------------------- | -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| T03.1 managed preflight | Deferred | A named disposable service passes the provider capability, privilege, driver, network and recovery checks.                                                 |
| T03.2 managed parity    | Deferred | Compare the verified service with the local pin. Match the supported versions or record the exact differences and test migrations on the managed versions. |

Use T03.1 evidence to select the managed service. Close both follow-ups
before persistent deployment. Use the local baseline for subsequent
development and keep synthetic test data in disposable fixtures.
[Managed preflight runbook](../database/managed-provider-preflight.md)
