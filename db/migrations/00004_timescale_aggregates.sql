-- Add materialized hourly telemetry for historical queries. The initial
-- view has no data so the migration does not scan or lock older chunks
-- for backfill. Down drops the view, its stored rollups and refresh job.

-- +goose Up
SELECT set_config('search_path', format('pg_catalog, %I', n.nspname), true)
FROM pg_extension AS e
JOIN pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'timescaledb';

-- Separate simulation runs and clock bases to prevent replayed timestamps
-- from being combined with another run or with wall-clock readings.
CREATE MATERIALIZED VIEW telemetry.measurements_hourly
WITH (timescaledb.continuous, timescaledb.materialized_only = true) AS
SELECT
    time_bucket(interval '1 hour', event_time) AS bucket,
    site_id,
    site_configuration_version_id,
    asset_id,
    simulation_run_id,
    metric_code,
    unit_code,
    time_basis,
    avg(value) AS avg_value,
    min(value) AS min_value,
    max(value) AS max_value,
    count(*) AS sample_count
FROM telemetry.measurements
GROUP BY bucket, site_id, site_configuration_version_id, asset_id, simulation_run_id,
    metric_code, unit_code, time_basis
WITH NO DATA;

SELECT add_continuous_aggregate_policy(
    'telemetry.measurements_hourly',
    start_offset => interval '30 days',
    end_offset => interval '1 hour',
    schedule_interval => interval '1 hour'
);

-- TimescaleDB exposes the aggregate through a PostgreSQL view, with its
-- materialization stored in an internal hypertable.
COMMENT ON VIEW telemetry.measurements_hourly IS
    'Materialized UTC hourly summaries in each metric unit, isolated by site, configuration and simulation run.';
COMMENT ON COLUMN telemetry.measurements_hourly.avg_value IS 'Arithmetic mean of the readings in unit_code.';
GRANT SELECT ON telemetry.measurements_hourly TO gridmind_go_app;

-- Raw retention requires the owner-approved retention policy and restore
-- evidence. Refresh every hour without scheduling automatic raw deletion.

-- +goose Down
DROP MATERIALIZED VIEW telemetry.measurements_hourly;
