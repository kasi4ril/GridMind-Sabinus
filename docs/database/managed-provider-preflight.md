# Managed PostgreSQL Preflight

T03.1 verifies that one managed PostgreSQL database can serve SabiGrid EMS's
relational, telemetry and vector workloads. Provider selection stays open
until a disposable database on the intended tier passes the checks below.
[Provider go/no-go criteria](../../projectplan.md#1021-architecture-decision)

The local development baseline and deferred managed checks are recorded in
the [T03 database decision](../decisions/T03-local-database-deferral.md).

## Provider comparison

Documentation reviewed on 2026-12-10.

- **Tiger Cloud Standard on AWS, Performance plan** is the first candidate
  for a disposable trial. TimescaleDB is enabled by default and pgvector
  is available. Standard services support continuous aggregates and vector
  search. Performance lists up to 16 TB per service and three days of
  point-in-time recovery (PITR). AWS pooler client limits depend on
  `max_connections` and pool mode.
  [Extensions](https://www.tigerdata.com/docs/deploy/tiger-cloud/tiger-cloud-aws/tiger-cloud-extensions) ·
  [Service types](https://www.tigerdata.com/docs/get-started/quickstart/create-service) ·
  [Plan limits](https://www.tigerdata.com/pricing) ·
  [Connection pooling](https://www.tigerdata.com/docs/deploy/tiger-cloud/tiger-cloud-aws/service-management/connection-pooling) ·
  [Regions](https://www.tigerdata.com/docs/get-started/supported-regions) ·
  [Backup and restore](https://www.tigerdata.com/docs/deploy/tiger-cloud/tiger-cloud-aws/high-availability/backup-restore)
- **Aiven for PostgreSQL** lists both extensions and documents
  `ApacheOnly` restrictions on Timescale License features. That edition
  lacks continuous aggregates and the automated retention policies required
  for SabiGrid EMS.
  [Aiven TimescaleDB](https://aiven.io/docs/products/postgresql/concepts/timescaledb) ·
  [Aiven extensions](https://aiven.io/docs/products/postgresql/reference/list-of-extensions) ·
  [TimescaleDB editions](https://www.tigerdata.com/docs/get-started/choose-your-path/timescaledb-editions)
- **Supabase** documents TimescaleDB deprecation for PostgreSQL 17.
  PostgreSQL 15 projects offer TimescaleDB Apache 2 Edition, which lacks
  the required continuous aggregates and automated retention policies.
  [Supabase TimescaleDB](https://supabase.com/docs/guides/database/extensions/timescaledb) ·
  [TimescaleDB editions](https://www.tigerdata.com/docs/get-started/choose-your-path/timescaledb-editions)

## Run the rollback probe

1. Identify a disposable database on the intended provider, tier and
   PostgreSQL major. Record its service type, compute size and region. Enable
   `timescaledb` and `vector` with the provider's controls or privileged
   migration login. Record which extension the provider preinstalls and
   which the operator can enable.
2. Configure a private libpq service profile such as `gridmind_preflight_admin`
   with the direct endpoint, database name, migration login and
   `sslmode=verify-full`. Use the provider's root certificate where required.
   Supply the password through a protected credential file or an interactive
   prompt. Use a login that can create schemas and own TimescaleDB jobs.
   TimescaleDB requires the policy owner to have `LOGIN` so that background
   workers can run as that owner.
3. From the repository root, run the probe with `psql`. Replace
   `staging_db_name` with the exact database name and set `PGSERVICE` to
   your profile name.

   ```sh
   PGSERVICE=gridmind_preflight_admin PGCONNECT_TIMEOUT=10 \
     psql -X --set=preflight_database=staging_db_name \
     --file=infra/postgres/preflight/provider-preflight.sql
   ```

4. Record the redacted results and exit status. Confirm the version output,
   TLS session and both policy job IDs. From a fresh session, verify that
   `to_regnamespace('gridmind_provider_probe')` returns null and that the
   reported job IDs are absent from `timescaledb_information.jobs`.

The [probe](../../infra/postgres/preflight/provider-preflight.sql) exits on the first
error and requires a matching database name before running DDL. It inserts
synthetic power samples into a hypertable, creates an hourly continuous
aggregate, registers its refresh policy and a hypertable retention policy,
checks the nearest vector by cosine distance, and creates an IVFFlat index.
The transaction rolls back the schema, data and jobs. T03.9 will establish
the production index choice through benchmarks.

## Run the driver checks

Use the same disposable database on the direct endpoint. In the provider's
role controls, create the disposable logins `gridmind_preflight_go` and
`gridmind_preflight_python` with database connection access. The migration
login needs permission to create schemas. If pgvector lives in a restricted
schema, give the migration and Python logins `USAGE` on that schema
so they can resolve its type and operators. The fixture migration
supplies the table grants. Create separate private service profiles for
the two runtime logins and the migration login.

From the repository root, prepare the isolated Python driver environment.
The preflight directory has its own pinned Go module for pgxpool and Goose.

```sh
gridmind_probe_venv=$(mktemp -d)
python3 -m venv "$gridmind_probe_venv"
"$gridmind_probe_venv/bin/python" -m pip install 'psycopg[binary]==3.3.10'
```

From `infra/postgres/preflight`, set the database and migration role to
the actual values. Update the profile names in these commands as needed.

```sh
gridmind_probe_db=staging_db_name
gridmind_probe_migrator=migration_login

PGSERVICE=gridmind_preflight_admin go run . -mode setup \
  -database "$gridmind_probe_db" -role "$gridmind_probe_migrator"
PGSERVICE=gridmind_preflight_go go run . -mode runtime \
  -database "$gridmind_probe_db"
PGSERVICE=gridmind_preflight_python "$gridmind_probe_venv/bin/python" rag_check.py \
  --database "$gridmind_probe_db"
```

Both clients verify the TLS hostname and check the connected database,
login and encrypted session. Setup applies and records Goose fixture
migration version 1. The Go check binds a power value in a rolled-back
write and verifies that the runtime login lacks database `CREATE` and
cannot alter the table. The Python check binds a vector in a cosine query
and verifies that reads and writes to the operational fixture are denied.
Run setup, checks and cleanup serially for each disposable database.

Run cleanup using the migration login after collecting results, including
after a partially failed setup. It rolls back the fixture migration and
removes the fixture schema and ledger. Remove the disposable logins using
the provider's controls after all fixture and pooler tests are finished.

```sh
PGSERVICE=gridmind_preflight_admin go run . -mode cleanup \
  -database "$gridmind_probe_db" -role "$gridmind_probe_migrator"
```

## Evidence for accepting the managed service

1. Record the PostgreSQL major and patch, installed extension versions and
   schemas, license mode, provider upgrade policy and which role or provider
   action enabled each extension. Attach the rollback probe output.
2. Verify both scheduled policies with a separate disposable fixture. Commit
   two power samples in one hour inside the refresh window and a third
   sample in a chunk wholly outside the retention window. Check the expected
   hourly average and confirm that retention removed only the expired
   chunk. Record `timescaledb_information.job_stats` for both jobs and
   remove the fixtures.
3. Record the direct-endpoint driver, migration and privilege results.
   Exercise prepared statements and session settings on any intended
   pooler and record the driver versions.
   [Driver checks](#run-the-driver-checks)
4. Record verified TLS for each endpoint, private access or IP controls,
   direct and pooled limits, pool mode, and observed latency from the
   intended application region. Compare the usable server budget against
   the Go and Python pool maxima across all replicas plus migration and
   operator reserves.
   [Connection sizing](../../projectplan.md#1029-go-database-access-and-python-service-access)
5. Record storage limits, scaling and behaviour at the limit, backup
   encryption, retention, PITR window and restore permissions. Restore
   to a disposable service using a UTC timestamp between two marker
   writes. Verify the earlier marker is present and the later one is
   absent. Check extension versions, the hypertable, the aggregate policy
   and a vector query. Record elapsed restore time and the last recovered
   marker.
   [Recovery requirements](../../projectplan.md#10212-backup-recovery-and-database-availability)

T03.2 uses the verified managed versions to pin or document local parity.
Test fixtures are disposable. Persistent application schema and role
definitions belong to the Goose migrations in subsequent T03 tasks.
[T03 implementation order](../../projectplan.md#gate-3--database-provider-migrations-and-typed-query-layer-t03)
