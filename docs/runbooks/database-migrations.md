# Database Migrations

The Go migration command uses the pinned Goose library and pgx PostgreSQL
driver. It reads reviewed SQL from [db/migrations](../../db/migrations/README.md)
and keeps migration history in `public.goose_db_version`. The API starts
independently of this command.

## Connect the migration login

Start the local database and verify both extensions from the repository root.

```sh
make dev-up db-check
```

Create a private PostgreSQL service profile for the local database. With the
current Compose bootstrap, the migration login is `gridmind_admin`.

```ini
[gridmind_local_migrator]
host=127.0.0.1
port=5434
dbname=gridmind
user=gridmind_admin
sslmode=disable
```

Store the local password in a private PostgreSQL password file. Export
`DB_URL_MIGRATOR` in the calling shell as a service reference or supply it
through your secret store. The migration command reads this setting
separately from the API's `DATABASE_URL`. For a managed deployment, use a
direct endpoint, a dedicated migration login and hostname-verified TLS.
[Database role policy](../../projectplan.md#10210-database-security-and-roles)

## Database ownership and grants

The first migration creates `identity`, `ops`, `telemetry`, `rag` and
`audit` under the migration connection owner and verifies the database
roles. Existing local databases retain the Go runtime login created by
Compose. Missing role names are created without login access. Provision
the required service logins and credentials through the database operator
or provider controls.

- `gridmind_go_app` has schema usage across the application boundary.
  Individual migrations grant the required table and view privileges.
- `gridmind_python_ai` and `gridmind_ingest` can resolve `rag` and the
  installed pgvector schema. Knowledge migrations grant their individual
  query and ingestion privileges.
- `gridmind_readonly` receives access only when a reviewed diagnostic
  view is granted.
- The migration connection owns the five schemas and Goose ledger. For
  managed staging, provision `gridmind_migrator` as this login before the
  first migration. The provider operator can enable both extensions and
  grant RAG logins access to a restricted pgvector schema in advance.

The migration rejects runtime principals with elevated privileges or
role memberships and restricts public schema creation. Its Goose down
section only removes empty application schemas and preserves shared
roles and extensions.

## Inspect and apply reviewed migrations

Run these commands from the repository root. The second applies pending
migrations in order. The third reports their recorded state.

```sh
export DB_URL_MIGRATOR='service=gridmind_local_migrator'
make db-status
make db-migrate
make db-status
```

The binary from `make build` also accepts `status` and `up` from the
repository root. Both commands have a five-minute deadline. Goose uses a
PostgreSQL session lock to serialize concurrent migration runners. A new
database gets its version ledger on the first status or apply with SQL
migrations present. When the directory contains only its guide, both
commands check connectivity and report that there are no migrations.

For changes that need a rollback, review data impact and the restore plan
before running a corrective migration or a database restore. Preserve
applied migrations and put corrections in a new reviewed version.
[Migration and recovery requirements](../../projectplan.md#1028-go-owned-sql-migration-plan)

## Run the migration integration test

Create a disposable database named `gridmind_migration_test` on the local
server. It needs an empty migration ledger and no fixture tables. With the
PostgreSQL client installed, the local profile can create and select it.

```sh
PGSERVICE=gridmind_local_migrator createdb gridmind_migration_test
GRIDMIND_MIGRATION_TEST_DSN='service=gridmind_local_migrator dbname=gridmind_migration_test' \
  make test-migrations
```

CI runs this test on a fresh server from the pinned local image. The test
exercises status, a fresh apply, a retry, a concurrent upgrade that
preserves a synthetic row, and rollback after a failing SQL statement.
It removes the test tables and ledger on exit. CI also applies the
application migrations and runs `make test-db-schema` against the local
Compose database.

`make test-db-schema` runs the role, operational and knowledge integrity
fixtures after `make db-migrate`. The operational fixture uses the Go
runtime role to test installation isolation, immutable reviewed versions,
approval bindings and scoped request reservations. The knowledge fixture
checks vector dimensions, collection ownership, publication rules, citation
metadata, cosine distance, full-text matching and access through the
restricted retrieval role. The schema fixtures roll back their writes.

Apply the application migrations to the disposable
`gridmind_migration_test` database before running `make test-db-telemetry`.
The fixture commits synthetic readings there and queues the hourly policy
through the TimescaleDB scheduler. It waits up to 30 seconds for a
successful run that started after the readings were committed, then checks
the hourly rollups. The test also checks seven-day chunks, duplicate
suppression and separate rollups for replays. It leaves its synthetic rows
in the test database.

Use `telemetry.measurements` for latest readings and
`telemetry.measurements_hourly` for materialized history. The hourly
policy refreshes the preceding 30-day window, excluding the most recent
hour. Backfill older rollups by explicitly refreshing the required range
on an approved connection while the raw readings still exist. Raw
retention requires the approved deployment policy and restore evidence.
[PostgreSQL CI job](../../.github/workflows/t01.yml)

The managed provider and exact parity checks are tracked for completion
before persistent deployment.
[T03 database decision](../decisions/T03-local-database-deferral.md)
