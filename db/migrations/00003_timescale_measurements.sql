-- Store raw readings in seven-day time chunks. The extension and
-- operational parent tables must exist before this migration runs.
-- Indexes are built on the new, empty hypertable. Down drops raw readings
-- and is intended only for disposable databases.

-- +goose Up
SET LOCAL search_path TO pg_catalog;

CREATE TABLE telemetry.measurements (
    event_time timestamptz NOT NULL,
    measurement_id uuid NOT NULL,
    source_event_id uuid NOT NULL,
    site_id uuid NOT NULL,
    site_configuration_version_id uuid NOT NULL,
    asset_id uuid NOT NULL,
    simulation_run_id uuid,
    snapshot_id uuid,
    metric_code text NOT NULL CHECK (length(metric_code) > 0),
    value double precision NOT NULL
        CHECK (value > '-Infinity'::double precision AND value < 'Infinity'::double precision),
    unit_code text NOT NULL CHECK (length(unit_code) > 0),
    quality_status text NOT NULL CHECK (quality_status IN ('GOOD', 'ESTIMATED', 'STALE', 'BAD')),
    time_basis text NOT NULL CHECK (time_basis IN ('SIMULATION', 'DEVICE', 'WALL_CLOCK')),
    ingested_at timestamptz NOT NULL DEFAULT now(),
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(metadata) = 'object'),
    PRIMARY KEY (event_time, measurement_id),
    UNIQUE (event_time, source_event_id),
    FOREIGN KEY (site_id, asset_id) REFERENCES ops.assets(site_id, id),
    FOREIGN KEY (site_id, site_configuration_version_id)
        REFERENCES ops.site_configuration_versions(site_id, id),
    FOREIGN KEY (site_id, site_configuration_version_id, simulation_run_id)
        REFERENCES ops.simulation_runs(site_id, site_configuration_version_id, id),
    FOREIGN KEY (site_id, site_configuration_version_id, snapshot_id)
        REFERENCES ops.telemetry_snapshots(site_id, site_configuration_version_id, id),
    FOREIGN KEY (simulation_run_id, snapshot_id)
        REFERENCES ops.telemetry_snapshots(simulation_run_id, id),
    CHECK (time_basis <> 'SIMULATION' OR simulation_run_id IS NOT NULL)
);

-- Use the provider's TimescaleDB function namespace and the interface
-- verified against the pinned extension. The primary key already has
-- event_time as its leading column, so skip the extra default time index.
SELECT set_config('search_path', format('pg_catalog, %I', n.nspname), true)
FROM pg_extension AS e
JOIN pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'timescaledb';

SELECT create_hypertable(
    'telemetry.measurements',
    'event_time',
    chunk_time_interval => interval '7 days',
    create_default_indexes => false
);

CREATE INDEX ix_measurements_site_asset_metric_time
    ON telemetry.measurements (site_id, asset_id, metric_code, event_time DESC);
CREATE INDEX ix_measurements_run_time
    ON telemetry.measurements (simulation_run_id, event_time DESC)
    WHERE simulation_run_id IS NOT NULL;
CREATE INDEX ix_assets_site_type ON ops.assets (site_id, asset_type);
CREATE INDEX ix_simulation_runs_site_created ON ops.simulation_runs (site_id, created_at DESC);

COMMENT ON TABLE telemetry.measurements IS 'Narrow, append-only time series. Each row carries an explicit unit, source event and site configuration.';
COMMENT ON COLUMN telemetry.measurements.event_time IS 'UTC observation or simulation instant used to partition the hypertable.';
COMMENT ON COLUMN telemetry.measurements.source_event_id IS 'Producer idempotency key within the reading timestamp.';
COMMENT ON COLUMN telemetry.measurements.value IS 'Finite reading expressed in unit_code. Metric and unit compatibility is validated by Go.';
COMMENT ON COLUMN telemetry.measurements.time_basis IS 'Clock that supplied event_time. Simulated readings identify their simulation run.';
COMMENT ON COLUMN telemetry.measurements.ingested_at IS 'Database receipt time, independent of the event or simulation clock.';
COMMENT ON INDEX telemetry.ix_measurements_site_asset_metric_time IS 'Supports site and asset history by metric and descending observation time.';
COMMENT ON INDEX telemetry.ix_measurements_run_time IS 'Supports simulation replay and omits readings with no simulation run.';
COMMENT ON INDEX ops.ix_assets_site_type IS 'Supports selecting installed component types within one site.';
COMMENT ON INDEX ops.ix_simulation_runs_site_created IS 'Supports recent simulations for an installation.';

GRANT SELECT, INSERT ON telemetry.measurements TO gridmind_go_app;

-- +goose Down
DROP INDEX ops.ix_simulation_runs_site_created;
DROP INDEX ops.ix_assets_site_type;
DROP TABLE telemetry.measurements;
