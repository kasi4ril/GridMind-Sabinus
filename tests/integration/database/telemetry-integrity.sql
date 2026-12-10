-- Run on the disposable migration test database. Refresh policies operate
-- on committed input, so the synthetic fixture remains in that database.
\set ON_ERROR_STOP on
SET TIME ZONE 'UTC';

DO $guard$
BEGIN
    IF current_database() <> 'gridmind_migration_test' THEN
        RAISE EXCEPTION 'Telemetry rollup tests require the disposable gridmind_migration_test database';
    END IF;
END
$guard$;

SELECT gen_random_uuid() AS site_id, gen_random_uuid() AS version_id, gen_random_uuid() AS asset_id,
       gen_random_uuid() AS first_run, gen_random_uuid() AS second_run,
       date_trunc('hour', now()) - interval '2 hours' AS historical_bucket,
       date_trunc('hour', now()) AS current_bucket,
       encode(sha256(convert_to('{}', 'UTF8')), 'hex') AS digest
\gset fixture_

BEGIN;
SET LOCAL ROLE gridmind_go_app;

INSERT INTO ops.sites (id, site_code, name)
VALUES (:'fixture_site_id', 'telemetry-fixture-' || :'fixture_site_id', 'Synthetic telemetry fixture');
INSERT INTO ops.assets (id, site_id, asset_code, asset_type)
VALUES (:'fixture_asset_id', :'fixture_site_id', 'synthetic-pv', 'PV_ARRAY');
INSERT INTO ops.site_configuration_versions (
    id, site_id, version_number, schema_version, configuration_snapshot, canonical_configuration_json, configuration_hash
) VALUES (:'fixture_version_id', :'fixture_site_id', 1, '1.0', '{}', '{}', :'fixture_digest');
UPDATE ops.site_configuration_versions SET status = 'PENDING_REVIEW' WHERE id = :'fixture_version_id';
UPDATE ops.site_configuration_versions SET status = 'APPROVED' WHERE id = :'fixture_version_id';
UPDATE ops.site_configuration_versions SET status = 'ACTIVE' WHERE id = :'fixture_version_id';
INSERT INTO ops.simulation_runs (
    id, site_id, site_configuration_version_id, configuration_hash, configuration_snapshot,
    schema_version, data_profile_version, random_seed, step_seconds, status, simulation_start, simulation_now
) SELECT run_id, :'fixture_site_id', :'fixture_version_id', :'fixture_digest', '{}'::jsonb,
    '1.0', 'synthetic-telemetry/v1', 1, 900, 'RUNNING',
    :'fixture_historical_bucket'::timestamptz - interval '14 days', :'fixture_current_bucket'::timestamptz
FROM (VALUES (:'fixture_first_run'::uuid), (:'fixture_second_run'::uuid)) AS runs(run_id);

INSERT INTO telemetry.measurements (
    event_time, measurement_id, source_event_id, site_id, site_configuration_version_id,
    asset_id, simulation_run_id, metric_code, value, unit_code, quality_status, time_basis
) SELECT reading_time, gen_random_uuid(), gen_random_uuid(), :'fixture_site_id', :'fixture_version_id',
    :'fixture_asset_id', run_id, 'PV_POWER_KW', kw, 'kW', 'GOOD', 'SIMULATION'
FROM (VALUES
    (:'fixture_first_run'::uuid, :'fixture_historical_bucket'::timestamptz - interval '14 days', 1),
    (:'fixture_first_run'::uuid, :'fixture_historical_bucket'::timestamptz, 2),
    (:'fixture_first_run'::uuid, :'fixture_historical_bucket'::timestamptz + interval '15 minutes', 4),
    (:'fixture_second_run'::uuid, :'fixture_historical_bucket'::timestamptz, 10),
    (:'fixture_first_run'::uuid, :'fixture_current_bucket'::timestamptz, 100)
) AS samples(run_id, reading_time, kw);

-- A retry carries the same source event and timestamp, even if assigned
-- a new measurement ID by the client.
INSERT INTO telemetry.measurements (
    event_time, measurement_id, source_event_id, site_id, site_configuration_version_id,
    asset_id, simulation_run_id, metric_code, value, unit_code, quality_status, time_basis
) SELECT event_time, gen_random_uuid(), source_event_id, site_id, site_configuration_version_id,
    asset_id, simulation_run_id, metric_code, value, unit_code, quality_status, time_basis
FROM telemetry.measurements
WHERE site_id = :'fixture_site_id'
ON CONFLICT (event_time, source_event_id) DO NOTHING;

COMMIT;

SELECT set_config('gridmind.telemetry_test_site', :'fixture_site_id', false) AS site,
    set_config('gridmind.telemetry_test_bucket', :'fixture_historical_bucket', false) AS bucket,
    set_config('gridmind.telemetry_test_current', :'fixture_current_bucket', false) AS current_bucket,
    set_config('gridmind.telemetry_test_run', :'fixture_first_run', false) AS run
\gset fixture_context_

DO $test$
DECLARE
    fixture_site uuid := current_setting('gridmind.telemetry_test_site')::uuid;
BEGIN
    IF (SELECT count(*) FROM telemetry.measurements WHERE site_id = fixture_site) <> 5
        OR (SELECT count(DISTINCT tableoid) FROM telemetry.measurements WHERE site_id = fixture_site) < 2
    THEN
        RAISE EXCEPTION 'Raw telemetry retry or multi-chunk read did not match the fixture';
    END IF;
    IF NOT EXISTS (
        SELECT FROM timescaledb_information.dimensions
        WHERE hypertable_schema = 'telemetry' AND hypertable_name = 'measurements'
            AND column_name = 'event_time' AND time_interval = interval '7 days'
    ) THEN
        RAISE EXCEPTION 'Expected seven-day chunks on event_time';
    END IF;
    IF to_regclass('telemetry.ix_measurements_site_asset_metric_time') IS NULL
        OR to_regclass('telemetry.ix_measurements_run_time') IS NULL
    THEN
        RAISE EXCEPTION 'Required telemetry history indexes are missing';
    END IF;
    IF EXISTS (SELECT FROM timescaledb_information.jobs WHERE proc_name = 'policy_retention') THEN
        RAISE EXCEPTION 'Local telemetry retention must be disabled';
    END IF;
    IF has_table_privilege('gridmind_go_app', 'telemetry.measurements', 'UPDATE,DELETE,TRUNCATE')
        OR has_table_privilege('gridmind_python_ai', 'telemetry.measurements', 'SELECT,INSERT')
    THEN
        RAISE EXCEPTION 'Unexpected runtime telemetry privilege';
    END IF;
END
$test$;

-- The jobs view names the public aggregate, whose backing relation is an
-- internal implementation detail.
SELECT set_config('gridmind.telemetry_test_job', j.job_id::text, false) AS job_id,
       set_config('gridmind.telemetry_test_requested_at', clock_timestamp()::text, false) AS requested_at
FROM timescaledb_information.jobs AS j
JOIN timescaledb_information.continuous_aggregates AS cagg
  ON j.hypertable_schema = cagg.view_schema
 AND j.hypertable_name = cagg.view_name
WHERE cagg.view_schema = 'telemetry' AND cagg.view_name = 'measurements_hourly'
  AND j.proc_name = 'policy_refresh_continuous_aggregate' AND j.scheduled
  AND j.schedule_interval = interval '1 hour'
  AND (j.config->>'start_offset')::interval = interval '30 days'
  AND (j.config->>'end_offset')::interval = interval '1 hour'
\gset fixture_

SELECT format('%I.alter_job', n.nspname) AS alter_job
FROM pg_extension AS e JOIN pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'timescaledb'
\gset fixture_

-- Queue the policy through the scheduler so refreshes for this job are
-- serialised. Lock the scheduling request so concurrent fixture sessions
-- cannot update the job definition at the same time.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('gridmind.telemetry-integrity'), :fixture_job_id);
SELECT job_id
FROM :fixture_alter_job(:fixture_job_id, next_start => :'fixture_requested_at'::timestamptz);
COMMIT;

DO $wait$
DECLARE
    refresh_job_id integer := current_setting('gridmind.telemetry_test_job')::integer;
    requested_at timestamptz := current_setting('gridmind.telemetry_test_requested_at')::timestamptz;
    deadline timestamptz := clock_timestamp() + interval '30 seconds';
BEGIN
    WHILE NOT EXISTS (
        SELECT FROM timescaledb_information.job_stats
        WHERE job_id = refresh_job_id
          AND last_run_started_at >= requested_at
          AND last_successful_finish >= last_run_started_at
    ) LOOP
        IF clock_timestamp() >= deadline THEN
            RAISE EXCEPTION 'Hourly telemetry refresh job % did not succeed within 30 seconds', refresh_job_id;
        END IF;
        PERFORM pg_sleep(0.1);
    END LOOP;
END
$wait$;

BEGIN;
SET LOCAL ROLE gridmind_go_app;
DO $test$
DECLARE
    fixture_site uuid := current_setting('gridmind.telemetry_test_site')::uuid;
    fixture_bucket timestamptz := current_setting('gridmind.telemetry_test_bucket')::timestamptz;
    fixture_current timestamptz := current_setting('gridmind.telemetry_test_current')::timestamptz;
    fixture_run uuid := current_setting('gridmind.telemetry_test_run')::uuid;
BEGIN
    IF (SELECT count(*) FROM telemetry.measurements_hourly
        WHERE site_id = fixture_site AND bucket = fixture_bucket) <> 2
        OR NOT EXISTS (
            SELECT FROM telemetry.measurements_hourly
            WHERE site_id = fixture_site AND bucket = fixture_bucket AND simulation_run_id = fixture_run
                AND avg_value = 3 AND min_value = 2 AND max_value = 4 AND sample_count = 2
        )
        OR EXISTS (
            SELECT FROM telemetry.measurements_hourly
            WHERE site_id = fixture_site AND bucket = fixture_current
        )
    THEN
        RAISE EXCEPTION 'Hourly rollup values, simulation isolation or current bucket exclusion did not match the fixture';
    END IF;
END
$test$;
ROLLBACK;
