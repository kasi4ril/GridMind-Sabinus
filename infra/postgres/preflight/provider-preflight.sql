-- Exercise both extensions together in a disposable staging database.
-- The operator enables the extensions first using the provider's staging
-- controls. All probe objects and policy registrations roll back together.
\set ON_ERROR_STOP on

-- Use the same database guard for omitted and explicitly empty names.
\if :{?preflight_database}
\else
\set preflight_database ''
\endif

BEGIN;
SET LOCAL search_path TO pg_catalog;
SET LOCAL statement_timeout TO '30s';
SET LOCAL lock_timeout TO '5s';
SET LOCAL gridmind.preflight_database TO :'preflight_database';

DO $$
BEGIN
    IF current_database() IS DISTINCT FROM current_setting('gridmind.preflight_database') THEN
        RAISE EXCEPTION 'Connect to the disposable database named by preflight_database';
    END IF;
END;
$$;

\ir ../check-extensions.sql

-- The engine setting counts reserved slots. The provider's usable direct and
-- pooled connection budgets must also be checked for the selected service size.
SELECT current_setting('server_version_num')::integer / 10000 AS postgres_major,
       current_setting('max_connections')::integer AS max_connections,
       current_setting('superuser_reserved_connections')::integer AS superuser_reserved,
       current_setting('reserved_connections', true)::integer AS other_reserved,
       current_setting('timescaledb.license', true) AS timescaledb_license,
       current_setting('timescaledb.max_background_workers', true)::integer AS timescaledb_workers,
       pg_is_in_recovery() AS is_replica,
       has_database_privilege(current_user, current_database(), 'CREATE') AS can_create_schema;

SELECT ssl AS encrypted_session, version AS tls_version
FROM pg_stat_ssl
WHERE pid = pg_backend_pid();

-- Resolve the extension functions and vector operators in the schemas where
-- this provider installed them. Probe tables have an explicit schema.
SELECT set_config('search_path', format(
    'pg_catalog, %I, %I',
    (SELECT n.nspname FROM pg_extension AS e JOIN pg_namespace AS n ON n.oid = e.extnamespace
     WHERE e.extname = 'timescaledb'),
    (SELECT n.nspname FROM pg_extension AS e JOIN pg_namespace AS n ON n.oid = e.extnamespace
     WHERE e.extname = 'vector')
), true) AS extension_search_path;

CREATE SCHEMA gridmind_provider_probe;

-- Use a two-sample power series so the probe also exercises chunk creation.
CREATE TABLE gridmind_provider_probe.measurements (
    event_time TIMESTAMPTZ NOT NULL,
    power_kw DOUBLE PRECISION NOT NULL
);

-- Use the same compatibility form specified for the telemetry hypertable.
SELECT create_hypertable(
    'gridmind_provider_probe.measurements',
    'event_time',
    chunk_time_interval => INTERVAL '7 days'
);

INSERT INTO gridmind_provider_probe.measurements (event_time, power_kw)
VALUES (TIMESTAMPTZ '2026-01-01 12:00:00+00', 2),
       (TIMESTAMPTZ '2026-01-01 12:30:00+00', 4);

CREATE MATERIALIZED VIEW gridmind_provider_probe.hourly_power
WITH (timescaledb.continuous) AS
SELECT time_bucket(INTERVAL '1 hour', event_time) AS bucket,
       AVG(power_kw) AS average_power_kw
FROM gridmind_provider_probe.measurements
GROUP BY 1
WITH NO DATA;

-- These calls verify registration support. Rolling back the transaction keeps
-- both test jobs invisible to the scheduler.
SELECT add_continuous_aggregate_policy(
    'gridmind_provider_probe.hourly_power',
    start_offset => INTERVAL '30 days',
    end_offset => INTERVAL '1 hour',
    schedule_interval => INTERVAL '1 hour'
) AS refresh_job_id;

SELECT add_retention_policy(
    'gridmind_provider_probe.measurements',
    drop_after => INTERVAL '400 days'
) AS retention_job_id;

-- Three dimensions suffice to check cosine search independently of the
-- embedding model and dimension chosen for the application.
CREATE TABLE gridmind_provider_probe.embeddings (
    id INTEGER PRIMARY KEY,
    embedding vector(3) NOT NULL
);

INSERT INTO gridmind_provider_probe.embeddings (id, embedding)
VALUES (1, '[1,0,0]'), (2, '[0,1,0]');

DO $$
BEGIN
    IF (
        SELECT id
        FROM gridmind_provider_probe.embeddings
        ORDER BY embedding <=> '[1,0,0]'::vector
        LIMIT 1
    ) IS DISTINCT FROM 1 THEN
        RAISE EXCEPTION 'Unexpected nearest result from the pgvector cosine probe';
    END IF;
END;
$$;

-- A small index verifies that extension index DDL is available on this tier.
-- The production index choice follows the retrieval benchmark.
CREATE INDEX probe_embedding_index
    ON gridmind_provider_probe.embeddings
    USING ivfflat (embedding vector_cosine_ops)
    WITH (lists = 1);

ROLLBACK;
\echo Provider capability checks passed and the probe transaction rolled back.
