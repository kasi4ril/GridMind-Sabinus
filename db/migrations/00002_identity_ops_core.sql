-- Persist application identity, installation versions and simulated workflows.
-- This follows the approved installation-relative model in projectplan §23.12.
-- The migration creates new relations and constraints in one transaction.
-- Down drops the new relations and is only suitable for a disposable database.

-- +goose Up
SET LOCAL search_path TO pg_catalog;

CREATE TABLE identity.app_users (
    id uuid PRIMARY KEY,
    subject_id text NOT NULL UNIQUE CHECK (length(subject_id) > 0),
    email text UNIQUE,
    display_name text,
    status text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'DISABLED')),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE identity.roles (
    role_code text PRIMARY KEY,
    description text NOT NULL
);

CREATE TABLE identity.permissions (
    permission_code text PRIMARY KEY,
    description text NOT NULL
);

CREATE TABLE identity.role_permissions (
    role_code text NOT NULL REFERENCES identity.roles(role_code) ON DELETE CASCADE,
    permission_code text NOT NULL REFERENCES identity.permissions(permission_code) ON DELETE CASCADE,
    PRIMARY KEY (role_code, permission_code)
);

CREATE TABLE identity.user_roles (
    user_id uuid NOT NULL REFERENCES identity.app_users(id),
    role_code text NOT NULL REFERENCES identity.roles(role_code),
    assigned_by uuid REFERENCES identity.app_users(id),
    assigned_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, role_code)
);

COMMENT ON TABLE identity.app_users IS 'GridMind identity linked to an external subject.';
COMMENT ON TABLE identity.roles IS 'The approved MVP application personas.';
COMMENT ON TABLE identity.permissions IS 'Named capabilities checked by the Go application.';
COMMENT ON TABLE identity.role_permissions IS 'Version-controlled application role entitlements.';
COMMENT ON TABLE identity.user_roles IS 'Auditable assignment of an application role to an external identity.';

INSERT INTO identity.roles (role_code, description) VALUES
    ('SYSTEM_ADMIN', 'Full administration of the GridMind MVP'),
    ('ENGINEER_OPERATOR', 'Monitoring and permitted operational workflows');

INSERT INTO identity.permissions (permission_code, description) VALUES
    ('telemetry:read', 'Read site telemetry and status'),
    ('simulation:read', 'Read simulation state and history'),
    ('simulation:control', 'Start, pause, step, reset and inject permitted scenarios'),
    ('dispatch:read', 'Read dispatch plans and history'),
    ('approval:read', 'Read approval requests'),
    ('approval:decide', 'Decide eligible simulated actions'),
    ('knowledge:read', 'Search approved knowledge documents'),
    ('knowledge:upload', 'Upload knowledge documents'),
    ('knowledge:approve', 'Approve or reject knowledge documents'),
    ('knowledge:archive', 'Archive or supersede knowledge documents'),
    ('admin:users', 'Manage application users and role assignments'),
    ('admin:configuration', 'Manage sites, assets and application configuration'),
    ('audit:read', 'Read authorised audit history');

INSERT INTO identity.role_permissions (role_code, permission_code)
SELECT 'SYSTEM_ADMIN', permission_code FROM identity.permissions;

INSERT INTO identity.role_permissions (role_code, permission_code)
VALUES
    ('ENGINEER_OPERATOR', 'telemetry:read'),
    ('ENGINEER_OPERATOR', 'simulation:read'),
    ('ENGINEER_OPERATOR', 'simulation:control'),
    ('ENGINEER_OPERATOR', 'dispatch:read'),
    ('ENGINEER_OPERATOR', 'approval:read'),
    ('ENGINEER_OPERATOR', 'knowledge:read');

CREATE TABLE ops.sites (
    id uuid PRIMARY KEY,
    site_code text NOT NULL UNIQUE CHECK (length(site_code) > 0),
    name text NOT NULL CHECK (length(name) > 0),
    timezone_name text,
    currency_code text CHECK (currency_code ~ '^[A-Z]{3}$'),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE ops.assets (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL REFERENCES ops.sites(id),
    asset_code text NOT NULL CHECK (length(asset_code) > 0),
    asset_type text NOT NULL CHECK (asset_type IN (
        'PV_ARRAY', 'PV_INVERTER', 'BATTERY', 'BATTERY_PCS', 'DIESEL_GENERATOR',
        'GRID_CONNECTION', 'TRANSFORMER', 'UPS', 'METER', 'OTHER'
    )),
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (site_id, id),
    UNIQUE (site_id, asset_code)
);

CREATE TABLE ops.site_configuration_versions (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL REFERENCES ops.sites(id),
    version_number integer NOT NULL CHECK (version_number > 0),
    status text NOT NULL DEFAULT 'DRAFT' CHECK (status IN (
        'DRAFT', 'PENDING_REVIEW', 'APPROVED', 'ACTIVE', 'SUPERSEDED', 'REJECTED'
    )),
    schema_version text NOT NULL CHECK (length(schema_version) > 0),
    configuration_snapshot jsonb NOT NULL CHECK (jsonb_typeof(configuration_snapshot) = 'object'),
    canonical_configuration_json text NOT NULL,
    configuration_hash text NOT NULL CHECK (configuration_hash ~ '^[0-9a-f]{64}$'),
    created_by uuid REFERENCES identity.app_users(id),
    reviewed_by uuid REFERENCES identity.app_users(id),
    approved_by uuid REFERENCES identity.app_users(id),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    submitted_at timestamptz,
    reviewed_at timestamptz,
    approved_at timestamptz,
    activated_at timestamptz,
    UNIQUE (site_id, version_number),
    UNIQUE (site_id, id),
    UNIQUE (site_id, id, configuration_hash),
    CHECK (canonical_configuration_json::jsonb = configuration_snapshot),
    CHECK (encode(sha256(convert_to(canonical_configuration_json, 'UTF8')), 'hex') = configuration_hash)
);

-- The unique partial index also arbitrates competing activations.
CREATE UNIQUE INDEX ux_site_configuration_versions_active
    ON ops.site_configuration_versions (site_id) WHERE status = 'ACTIVE';

CREATE TABLE ops.asset_configurations (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    configuration_version_id uuid NOT NULL,
    asset_id uuid NOT NULL,
    manufacturer text,
    model text,
    quantity integer CHECK (quantity > 0),
    rated_power_kw numeric(14,4) CHECK (rated_power_kw >= 0 AND rated_power_kw <> 'NaN'::numeric),
    rated_energy_kwh numeric(14,4) CHECK (rated_energy_kwh >= 0 AND rated_energy_kwh <> 'NaN'::numeric),
    rated_apparent_power_kva numeric(14,4)
        CHECK (rated_apparent_power_kva >= 0 AND rated_apparent_power_kva <> 'NaN'::numeric),
    assumed_power_factor numeric(6,5) CHECK (assumed_power_factor > 0 AND assumed_power_factor <= 1),
    specification_status text NOT NULL CHECK (specification_status IN (
        'OWNER_INPUT', 'DESIGN_ASSUMPTION', 'SOURCED_CANDIDATE', 'VERIFIED', 'UNKNOWN'
    )),
    configuration jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(configuration) = 'object'),
    FOREIGN KEY (site_id, configuration_version_id) REFERENCES ops.site_configuration_versions(site_id, id),
    FOREIGN KEY (site_id, asset_id) REFERENCES ops.assets(site_id, id),
    UNIQUE (configuration_version_id, asset_id)
);

CREATE TABLE ops.site_load_groups (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    configuration_version_id uuid NOT NULL,
    load_code text NOT NULL CHECK (length(load_code) > 0),
    display_name text,
    priority text NOT NULL CHECK (priority IN ('P1', 'P2', 'P3', 'P4', 'P5')),
    critical boolean NOT NULL,
    peak_demand_kw numeric(14,4) CHECK (peak_demand_kw >= 0 AND peak_demand_kw <> 'NaN'::numeric),
    average_demand_kw numeric(14,4) CHECK (average_demand_kw >= 0 AND average_demand_kw <> 'NaN'::numeric),
    shed_allowed boolean,
    is_deferrable boolean,
    profile_id text,
    FOREIGN KEY (site_id, configuration_version_id) REFERENCES ops.site_configuration_versions(site_id, id),
    UNIQUE (configuration_version_id, load_code),
    CHECK (average_demand_kw <= peak_demand_kw),
    CHECK (NOT critical OR shed_allowed IS DISTINCT FROM true)
);

CREATE TABLE ops.site_tariff_schedules (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    configuration_version_id uuid NOT NULL,
    provider text,
    customer_category text,
    tariff_type text NOT NULL CHECK (tariff_type IN ('FLAT', 'TIME_OF_USE', 'TIERED', 'DEMAND_CHARGE', 'CUSTOM')),
    currency_code text NOT NULL CHECK (currency_code ~ '^[A-Z]{3}$'),
    effective_from date NOT NULL,
    effective_to date,
    rate_periods jsonb NOT NULL CHECK (jsonb_typeof(rate_periods) = 'array'),
    source_reference text,
    FOREIGN KEY (site_id, configuration_version_id) REFERENCES ops.site_configuration_versions(site_id, id),
    CHECK (effective_to >= effective_from)
);

CREATE TABLE ops.configuration_parameter_evidence (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    configuration_version_id uuid NOT NULL,
    field_path text NOT NULL CHECK (length(field_path) > 0),
    parameter_value jsonb,
    unit_code text,
    provenance_type text NOT NULL CHECK (provenance_type IN (
        'OWNER_INPUT', 'MANUFACTURER_DATASHEET', 'SITE_SURVEY', 'UTILITY_BILL',
        'REGULATORY_REFERENCE', 'ENGINEER_MEASUREMENT', 'SYNTHETIC_ASSUMPTION', 'DERIVED'
    )),
    verification_status text NOT NULL CHECK (verification_status IN ('UNVERIFIED', 'REVIEWED', 'VERIFIED', 'UNKNOWN')),
    source_reference text,
    document_id text,
    page_or_section text,
    entered_by text,
    verified_by text,
    recorded_at timestamptz NOT NULL DEFAULT now(),
    verified_at timestamptz,
    effective_from date,
    sensitivity_min numeric,
    sensitivity_max numeric,
    FOREIGN KEY (site_id, configuration_version_id) REFERENCES ops.site_configuration_versions(site_id, id),
    CHECK (sensitivity_min <= sensitivity_max)
);

CREATE TABLE ops.configuration_validation_results (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    configuration_version_id uuid NOT NULL,
    configuration_hash text NOT NULL CHECK (configuration_hash ~ '^[0-9a-f]{64}$'),
    validator_version text NOT NULL,
    schema_version text NOT NULL,
    capability_readiness jsonb NOT NULL CHECK (jsonb_typeof(capability_readiness) = 'object'),
    blocking_errors jsonb NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(blocking_errors) = 'array'),
    warnings jsonb NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(warnings) = 'array'),
    checked_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (site_id, configuration_version_id) REFERENCES ops.site_configuration_versions(site_id, id)
);

COMMENT ON TABLE ops.sites IS 'Stable installation identity with explicitly configured timezone and currency.';
COMMENT ON TABLE ops.assets IS 'Stable identity of an asset within a single installation.';
COMMENT ON TABLE ops.site_configuration_versions IS 'Versioned draft and immutable reviewed installation configurations.';
COMMENT ON COLUMN ops.site_configuration_versions.canonical_configuration_json IS 'Exact UTF-8 input to SHA-256, preserving numeric kinds and spellings absent from JSONB rendering.';
COMMENT ON COLUMN ops.site_configuration_versions.configuration_hash IS 'Lower-case SHA-256 of the canonical installation JSON.';
COMMENT ON TABLE ops.asset_configurations IS 'Version-scoped asset specifications, including kW, kWh and kVA on their respective engineering bases.';
COMMENT ON TABLE ops.site_load_groups IS 'Versioned load priorities and flexibility, with power in kW.';
COMMENT ON COLUMN ops.site_load_groups.is_deferrable IS 'Deferral capability from the installation contract. NULL denotes an unknown capability.';
COMMENT ON TABLE ops.site_tariff_schedules IS 'Effective-dated rate periods with their stated currency and source.';
COMMENT ON TABLE ops.configuration_parameter_evidence IS 'Value provenance and verification evidence for a field in a configuration version.';
COMMENT ON TABLE ops.configuration_validation_results IS 'Append-only Go validation reports bound to the hash checked at the time.';

-- +goose StatementBegin
CREATE FUNCTION ops.guard_configuration_version()
RETURNS trigger LANGUAGE plpgsql SET search_path TO pg_catalog AS $guard$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.status <> 'DRAFT' THEN
            RAISE EXCEPTION 'configuration version must start as DRAFT' USING ERRCODE = '23514';
        END IF;
        RETURN NEW;
    END IF;

    IF TG_OP = 'DELETE' THEN
        IF OLD.status <> 'DRAFT' THEN
            RAISE EXCEPTION 'reviewed configuration versions are retained' USING ERRCODE = '23514';
        END IF;
        RETURN OLD;
    END IF;

    IF (NEW.id, NEW.site_id, NEW.version_number, NEW.created_at, NEW.created_by)
        IS DISTINCT FROM (OLD.id, OLD.site_id, OLD.version_number, OLD.created_at, OLD.created_by)
    THEN
        RAISE EXCEPTION 'configuration version identity cannot change' USING ERRCODE = '23514';
    END IF;

    IF NEW.status <> OLD.status AND NOT (
        (OLD.status = 'DRAFT' AND NEW.status = 'PENDING_REVIEW')
        OR (OLD.status = 'PENDING_REVIEW' AND NEW.status IN ('APPROVED', 'REJECTED'))
        OR (OLD.status = 'APPROVED' AND NEW.status = 'ACTIVE')
        OR (OLD.status = 'ACTIVE' AND NEW.status = 'SUPERSEDED')
    ) THEN
        RAISE EXCEPTION 'invalid configuration status transition from % to %', OLD.status, NEW.status
            USING ERRCODE = '23514';
    END IF;

    -- Freeze the content used for validation on submission. Subsequent
    -- review and activation write lifecycle metadata only.
    IF (OLD.status <> 'DRAFT' OR NEW.status <> 'DRAFT')
        AND (NEW.schema_version, NEW.configuration_snapshot, NEW.canonical_configuration_json, NEW.configuration_hash)
            IS DISTINCT FROM (
                OLD.schema_version, OLD.configuration_snapshot, OLD.canonical_configuration_json, OLD.configuration_hash
            )
    THEN
        RAISE EXCEPTION 'configuration content can only change in a draft' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END
$guard$;
-- +goose StatementEnd

CREATE TRIGGER configuration_version_guard
BEFORE INSERT OR UPDATE OR DELETE ON ops.site_configuration_versions
FOR EACH ROW EXECUTE FUNCTION ops.guard_configuration_version();

-- +goose StatementBegin
CREATE FUNCTION ops.guard_draft_configuration_child()
RETURNS trigger LANGUAGE plpgsql SET search_path TO pg_catalog AS $guard$
DECLARE
    parent_site_id uuid;
    parent_version_id uuid;
    parent_status text;
BEGIN
    IF TG_OP = 'DELETE' THEN
        parent_site_id := OLD.site_id;
        parent_version_id := OLD.configuration_version_id;
    ELSE
        parent_site_id := NEW.site_id;
        parent_version_id := NEW.configuration_version_id;
        IF TG_OP = 'UPDATE' AND (NEW.site_id, NEW.configuration_version_id)
            IS DISTINCT FROM (OLD.site_id, OLD.configuration_version_id)
        THEN
            RAISE EXCEPTION 'configuration child cannot move between versions' USING ERRCODE = '23514';
        END IF;
    END IF;

    -- Share the parent lock with other draft edits and wait for any
    -- concurrent submission before deciding whether writes are allowed.
    SELECT status INTO parent_status
    FROM ops.site_configuration_versions
    WHERE site_id = parent_site_id AND id = parent_version_id
    FOR SHARE;

    IF FOUND AND parent_status <> 'DRAFT' THEN
        RAISE EXCEPTION 'configuration details can only change in a draft' USING ERRCODE = '23514';
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END
$guard$;
-- +goose StatementEnd

CREATE TRIGGER draft_asset_configuration_guard
BEFORE INSERT OR UPDATE OR DELETE ON ops.asset_configurations
FOR EACH ROW EXECUTE FUNCTION ops.guard_draft_configuration_child();
CREATE TRIGGER draft_load_group_guard
BEFORE INSERT OR UPDATE OR DELETE ON ops.site_load_groups
FOR EACH ROW EXECUTE FUNCTION ops.guard_draft_configuration_child();
CREATE TRIGGER draft_tariff_schedule_guard
BEFORE INSERT OR UPDATE OR DELETE ON ops.site_tariff_schedules
FOR EACH ROW EXECUTE FUNCTION ops.guard_draft_configuration_child();
CREATE TRIGGER draft_parameter_evidence_guard
BEFORE INSERT OR UPDATE OR DELETE ON ops.configuration_parameter_evidence
FOR EACH ROW EXECUTE FUNCTION ops.guard_draft_configuration_child();

CREATE TABLE ops.simulation_runs (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    site_configuration_version_id uuid NOT NULL,
    configuration_hash text NOT NULL,
    configuration_snapshot jsonb NOT NULL,
    schema_version text NOT NULL,
    data_profile_version text NOT NULL CHECK (length(data_profile_version) > 0),
    random_seed bigint NOT NULL,
    step_seconds integer NOT NULL CHECK (step_seconds > 0),
    status text NOT NULL CHECK (status IN ('CREATED', 'RUNNING', 'PAUSED', 'COMPLETED', 'FAILED', 'CANCELLED')),
    simulation_start timestamptz NOT NULL,
    simulation_now timestamptz NOT NULL,
    created_by uuid REFERENCES identity.app_users(id),
    created_at timestamptz NOT NULL DEFAULT now(),
    started_at timestamptz,
    ended_at timestamptz,
    FOREIGN KEY (site_id, site_configuration_version_id, configuration_hash)
        REFERENCES ops.site_configuration_versions(site_id, id, configuration_hash),
    UNIQUE (site_id, site_configuration_version_id, id),
    CHECK (simulation_now >= simulation_start),
    CHECK (ended_at >= started_at)
);

-- +goose StatementBegin
CREATE FUNCTION ops.guard_simulation_configuration()
RETURNS trigger LANGUAGE plpgsql SET search_path TO pg_catalog AS $guard$
BEGIN
    -- A new run binds to the reviewed artifact under the same lock that
    -- serialises activation and supersession. Existing runs retain it.
    PERFORM FROM ops.site_configuration_versions
    WHERE site_id = NEW.site_id AND id = NEW.site_configuration_version_id
      AND configuration_hash = NEW.configuration_hash
      AND configuration_snapshot = NEW.configuration_snapshot
      AND schema_version = NEW.schema_version AND status = 'ACTIVE'
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'new simulation run requires its matching active configuration' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END
$guard$;
-- +goose StatementEnd

CREATE TRIGGER simulation_configuration_guard
BEFORE INSERT ON ops.simulation_runs
FOR EACH ROW EXECUTE FUNCTION ops.guard_simulation_configuration();

CREATE TABLE ops.telemetry_snapshots (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    site_configuration_version_id uuid NOT NULL,
    simulation_run_id uuid,
    sequence_no bigint NOT NULL CHECK (sequence_no >= 0),
    event_time timestamptz NOT NULL,
    quality_status text NOT NULL CHECK (quality_status IN ('GOOD', 'ESTIMATED', 'STALE', 'BAD')),
    captured_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (site_id, site_configuration_version_id)
        REFERENCES ops.site_configuration_versions(site_id, id),
    FOREIGN KEY (site_id, site_configuration_version_id, simulation_run_id)
        REFERENCES ops.simulation_runs(site_id, site_configuration_version_id, id),
    UNIQUE (simulation_run_id, sequence_no),
    UNIQUE (simulation_run_id, id),
    UNIQUE (site_id, site_configuration_version_id, id)
);

CREATE TABLE ops.simulation_events (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    site_configuration_version_id uuid NOT NULL,
    simulation_run_id uuid NOT NULL,
    event_type text NOT NULL CHECK (length(event_type) > 0),
    simulation_time timestamptz NOT NULL,
    event_state text NOT NULL CHECK (event_state IN ('SCHEDULED', 'APPLIED', 'REJECTED', 'CANCELLED')),
    parameters jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(parameters) = 'object'),
    triggered_by uuid REFERENCES identity.app_users(id),
    created_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (site_id, site_configuration_version_id, simulation_run_id)
        REFERENCES ops.simulation_runs(site_id, site_configuration_version_id, id)
);

CREATE TABLE ops.forecast_runs (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    site_configuration_version_id uuid NOT NULL,
    configuration_hash text NOT NULL,
    simulation_run_id uuid,
    input_snapshot_id uuid NOT NULL,
    data_profile_version text NOT NULL CHECK (length(data_profile_version) > 0),
    random_seed bigint NOT NULL,
    model_name text NOT NULL CHECK (length(model_name) > 0),
    model_version text NOT NULL CHECK (length(model_version) > 0),
    horizon_start timestamptz NOT NULL,
    interval_seconds integer NOT NULL CHECK (interval_seconds > 0),
    horizon_steps integer NOT NULL CHECK (horizon_steps > 0),
    status text NOT NULL CHECK (status IN ('RUNNING', 'COMPLETED', 'FAILED')),
    metrics jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(metrics) = 'object'),
    created_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (site_id, site_configuration_version_id, configuration_hash)
        REFERENCES ops.site_configuration_versions(site_id, id, configuration_hash),
    FOREIGN KEY (site_id, site_configuration_version_id, simulation_run_id)
        REFERENCES ops.simulation_runs(site_id, site_configuration_version_id, id),
    FOREIGN KEY (site_id, site_configuration_version_id, input_snapshot_id)
        REFERENCES ops.telemetry_snapshots(site_id, site_configuration_version_id, id),
    FOREIGN KEY (simulation_run_id, input_snapshot_id)
        REFERENCES ops.telemetry_snapshots(simulation_run_id, id),
    UNIQUE (simulation_run_id, id)
);

CREATE TABLE ops.forecast_values (
    id uuid PRIMARY KEY,
    forecast_run_id uuid NOT NULL REFERENCES ops.forecast_runs(id) ON DELETE CASCADE,
    target_code text NOT NULL CHECK (target_code IN ('FACILITY_DEMAND_KW', 'PV_AVAILABLE_KW')),
    forecast_time timestamptz NOT NULL,
    step_index integer NOT NULL CHECK (step_index >= 0),
    predicted_value double precision NOT NULL CHECK (predicted_value >= 0 AND predicted_value < 'Infinity'::double precision),
    unit_code text NOT NULL CHECK (unit_code = 'kW'),
    lower_bound double precision CHECK (lower_bound >= 0 AND lower_bound <= predicted_value),
    upper_bound double precision CHECK (upper_bound >= predicted_value AND upper_bound < 'Infinity'::double precision),
    UNIQUE (forecast_run_id, target_code, forecast_time),
    UNIQUE (forecast_run_id, target_code, step_index)
);

CREATE TABLE ops.dispatch_plans (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    site_configuration_version_id uuid NOT NULL,
    configuration_hash text NOT NULL,
    simulation_run_id uuid NOT NULL,
    input_snapshot_id uuid NOT NULL,
    forecast_run_id uuid,
    plan_version integer NOT NULL CHECK (plan_version > 0),
    solver_name text NOT NULL CHECK (length(solver_name) > 0),
    solver_version text,
    objective_value numeric(20,6) CHECK (objective_value <> 'NaN'::numeric),
    currency_code text NOT NULL CHECK (currency_code ~ '^[A-Z]{3}$'),
    feasible boolean NOT NULL,
    plan_status text NOT NULL CHECK (plan_status IN (
        'CANDIDATE', 'VALIDATED', 'PENDING_APPROVAL', 'APPROVED',
        'REJECTED', 'EXECUTED', 'SUPERSEDED', 'INFEASIBLE'
    )),
    safety_status text NOT NULL CHECK (safety_status IN ('NOT_CHECKED', 'PASSED', 'FAILED')),
    diagnostic jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(diagnostic) = 'object'),
    created_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (site_id, site_configuration_version_id, configuration_hash)
        REFERENCES ops.site_configuration_versions(site_id, id, configuration_hash),
    FOREIGN KEY (site_id, site_configuration_version_id, simulation_run_id)
        REFERENCES ops.simulation_runs(site_id, site_configuration_version_id, id),
    FOREIGN KEY (simulation_run_id, input_snapshot_id)
        REFERENCES ops.telemetry_snapshots(simulation_run_id, id),
    FOREIGN KEY (simulation_run_id, forecast_run_id)
        REFERENCES ops.forecast_runs(simulation_run_id, id),
    UNIQUE (simulation_run_id, plan_version),
    UNIQUE (id, plan_version, input_snapshot_id, configuration_hash),
    CHECK (plan_status NOT IN ('VALIDATED', 'PENDING_APPROVAL', 'APPROVED', 'EXECUTED')
        OR (feasible AND safety_status = 'PASSED'))
);

CREATE TABLE ops.dispatch_steps (
    id uuid PRIMARY KEY,
    dispatch_plan_id uuid NOT NULL REFERENCES ops.dispatch_plans(id) ON DELETE CASCADE,
    step_index integer NOT NULL CHECK (step_index >= 0),
    target_time timestamptz NOT NULL,
    solar_used_kw numeric(14,4) NOT NULL CHECK (solar_used_kw >= 0 AND solar_used_kw <> 'NaN'::numeric),
    solar_curtailed_kw numeric(14,4) NOT NULL CHECK (solar_curtailed_kw >= 0 AND solar_curtailed_kw <> 'NaN'::numeric),
    grid_import_kw numeric(14,4) NOT NULL CHECK (grid_import_kw >= 0 AND grid_import_kw <> 'NaN'::numeric),
    diesel_kw numeric(14,4) NOT NULL CHECK (diesel_kw >= 0 AND diesel_kw <> 'NaN'::numeric),
    battery_charge_kw numeric(14,4) NOT NULL CHECK (battery_charge_kw >= 0 AND battery_charge_kw <> 'NaN'::numeric),
    battery_discharge_kw numeric(14,4) NOT NULL CHECK (battery_discharge_kw >= 0 AND battery_discharge_kw <> 'NaN'::numeric),
    noncritical_shed_kw numeric(14,4) NOT NULL CHECK (noncritical_shed_kw >= 0 AND noncritical_shed_kw <> 'NaN'::numeric),
    soc_start_pct numeric(7,4) NOT NULL CHECK (soc_start_pct BETWEEN 0 AND 100),
    soc_end_pct numeric(7,4) NOT NULL CHECK (soc_end_pct BETWEEN 0 AND 100),
    expected_step_cost numeric(20,6) CHECK (expected_step_cost <> 'NaN'::numeric),
    diagnostics jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(diagnostics) = 'object'),
    UNIQUE (dispatch_plan_id, step_index),
    UNIQUE (dispatch_plan_id, id),
    CHECK (battery_charge_kw = 0 OR battery_discharge_kw = 0)
);

CREATE TABLE ops.pending_approvals (
    id uuid PRIMARY KEY,
    dispatch_plan_id uuid NOT NULL,
    dispatch_step_id uuid,
    plan_version integer NOT NULL,
    telemetry_snapshot_id uuid NOT NULL,
    configuration_hash text NOT NULL,
    action_type text NOT NULL CHECK (length(action_type) > 0),
    action_payload jsonb NOT NULL CHECK (jsonb_typeof(action_payload) = 'object'),
    reason text NOT NULL CHECK (length(reason) > 0),
    expected_impact jsonb NOT NULL CHECK (jsonb_typeof(expected_impact) = 'object'),
    status text NOT NULL CHECK (status IN (
        'PENDING', 'APPROVED', 'REJECTED', 'EXPIRED', 'EXECUTED', 'CANCELLED', 'INVALIDATED', 'EXECUTION_FAILED'
    )),
    idempotency_key uuid NOT NULL UNIQUE,
    requested_by uuid REFERENCES identity.app_users(id),
    decided_by uuid REFERENCES identity.app_users(id),
    requested_at timestamptz NOT NULL DEFAULT now(),
    expires_at timestamptz NOT NULL,
    decided_at timestamptz,
    executed_at timestamptz,
    FOREIGN KEY (dispatch_plan_id, plan_version, telemetry_snapshot_id, configuration_hash)
        REFERENCES ops.dispatch_plans(id, plan_version, input_snapshot_id, configuration_hash),
    FOREIGN KEY (dispatch_plan_id, dispatch_step_id)
        REFERENCES ops.dispatch_steps(dispatch_plan_id, id),
    CHECK (expires_at > requested_at),
    CHECK (decided_at >= requested_at),
    CHECK (executed_at >= decided_at)
);

CREATE TABLE ops.idempotency_records (
    id uuid PRIMARY KEY,
    actor_id uuid NOT NULL REFERENCES identity.app_users(id),
    operation_id text NOT NULL CHECK (length(operation_id) > 0),
    scope_kind text NOT NULL CHECK (scope_kind IN ('APPLICATION', 'SITE', 'COLLECTION')),
    scope_id uuid,
    idempotency_key text NOT NULL CHECK (idempotency_key ~ '^[A-Za-z0-9._~-]{1,128}$'),
    request_fingerprint text NOT NULL CHECK (request_fingerprint ~ '^[0-9a-f]{64}$'),
    selected_inputs jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(selected_inputs) = 'object'),
    state text NOT NULL CHECK (state IN ('IN_PROGRESS', 'COMPLETED')),
    response_status integer CHECK (response_status BETWEEN 200 AND 599),
    response_body jsonb,
    response_headers jsonb CHECK (jsonb_typeof(response_headers) = 'object'),
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    expires_at timestamptz NOT NULL,
    UNIQUE NULLS NOT DISTINCT (actor_id, operation_id, scope_kind, scope_id, idempotency_key),
    CHECK ((scope_kind = 'APPLICATION') = (scope_id IS NULL)),
    CHECK (expires_at > created_at),
    CHECK (completed_at >= created_at),
    CHECK ((state = 'COMPLETED' AND response_status IS NOT NULL AND completed_at IS NOT NULL)
        OR (state = 'IN_PROGRESS' AND response_status IS NULL AND response_body IS NULL
            AND response_headers IS NULL AND completed_at IS NULL))
);

CREATE TABLE ops.benchmark_runs (
    id uuid PRIMARY KEY,
    site_id uuid NOT NULL,
    site_configuration_version_id uuid NOT NULL,
    configuration_hash text NOT NULL,
    scenario_name text NOT NULL,
    dataset_version text NOT NULL,
    random_seed bigint NOT NULL,
    controller_name text NOT NULL,
    controller_version text NOT NULL,
    started_at timestamptz,
    ended_at timestamptz,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(metadata) = 'object'),
    created_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (site_id, site_configuration_version_id, configuration_hash)
        REFERENCES ops.site_configuration_versions(site_id, id, configuration_hash),
    CHECK (ended_at >= started_at)
);

CREATE TABLE ops.benchmark_metrics (
    id uuid PRIMARY KEY,
    benchmark_run_id uuid NOT NULL REFERENCES ops.benchmark_runs(id) ON DELETE CASCADE,
    metric_code text NOT NULL,
    numeric_value numeric(22,8) NOT NULL CHECK (numeric_value <> 'NaN'::numeric),
    unit_code text NOT NULL,
    comparison_group text NOT NULL,
    calculation_metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
    UNIQUE (benchmark_run_id, metric_code, comparison_group)
);

COMMENT ON TABLE ops.simulation_runs IS 'Simulation state bound to immutable configuration, schema, profile and seed.';
COMMENT ON COLUMN ops.simulation_runs.step_seconds IS 'Duration of each simulation interval in seconds.';
COMMENT ON TABLE ops.telemetry_snapshots IS 'Immutable source IDs for telemetry used by forecasts, dispatch and approvals.';
COMMENT ON COLUMN ops.telemetry_snapshots.event_time IS 'UTC instant on the event or simulation clock.';
COMMENT ON COLUMN ops.telemetry_snapshots.captured_at IS 'UTC wall-clock timestamp when the snapshot was recorded.';
COMMENT ON TABLE ops.simulation_events IS 'Scheduled or applied disturbances on a simulation clock.';
COMMENT ON TABLE ops.forecast_runs IS 'Forecast artefact provenance, input snapshot and model version.';
COMMENT ON TABLE ops.forecast_values IS 'Point and interval forecasts in kW by horizon step and target.';
COMMENT ON TABLE ops.dispatch_plans IS 'Candidate schedules with independent Go safety status and pinned inputs.';
COMMENT ON TABLE ops.dispatch_steps IS 'Scheduled kW, battery SoC percent and cost by dispatch interval.';
COMMENT ON COLUMN ops.dispatch_steps.expected_step_cost IS 'Predicted interval operating cost in the parent dispatch plan currency.';
COMMENT ON TABLE ops.pending_approvals IS 'Persisted decisions bound to a plan revision, configuration hash and telemetry snapshot.';
COMMENT ON COLUMN ops.pending_approvals.idempotency_key IS 'Internal action reservation UUID, separate from the scoped HTTP replay key.';
COMMENT ON TABLE ops.idempotency_records IS 'Durable HTTP request reservations and replay records scoped to one authenticated operation.';
COMMENT ON TABLE ops.benchmark_runs IS 'Reproducibility metadata for one controller evaluation of a versioned scenario.';
COMMENT ON TABLE ops.benchmark_metrics IS 'Unit-labelled measurements for reproducible paired controller comparisons.';

-- Grant by operation so runtime data writes cannot change provisioned
-- entitlements or rewrite a run's, plan's or approval's bound inputs.
GRANT SELECT ON identity.roles, identity.permissions, identity.role_permissions TO gridmind_go_app;
GRANT SELECT, INSERT, UPDATE ON identity.app_users TO gridmind_go_app;
GRANT SELECT, INSERT, DELETE ON identity.user_roles TO gridmind_go_app;

GRANT SELECT, INSERT, UPDATE ON ops.sites, ops.assets, ops.site_configuration_versions TO gridmind_go_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ops.asset_configurations, ops.site_load_groups,
    ops.site_tariff_schedules, ops.configuration_parameter_evidence TO gridmind_go_app;
GRANT SELECT, INSERT ON ops.configuration_validation_results, ops.simulation_runs, ops.telemetry_snapshots,
    ops.simulation_events, ops.forecast_runs, ops.forecast_values, ops.dispatch_plans, ops.dispatch_steps,
    ops.pending_approvals, ops.benchmark_runs, ops.benchmark_metrics TO gridmind_go_app;
GRANT UPDATE (status, simulation_now, started_at, ended_at) ON ops.simulation_runs TO gridmind_go_app;
GRANT UPDATE (event_state) ON ops.simulation_events TO gridmind_go_app;
GRANT UPDATE (status, metrics) ON ops.forecast_runs TO gridmind_go_app;
GRANT UPDATE (plan_status, safety_status, diagnostic) ON ops.dispatch_plans TO gridmind_go_app;
GRANT UPDATE (status, decided_by, decided_at, executed_at) ON ops.pending_approvals TO gridmind_go_app;
GRANT UPDATE (started_at, ended_at, metadata) ON ops.benchmark_runs TO gridmind_go_app;
GRANT SELECT, INSERT, DELETE ON ops.idempotency_records TO gridmind_go_app;
GRANT UPDATE (state, selected_inputs, response_status, response_body, response_headers, completed_at)
    ON ops.idempotency_records TO gridmind_go_app;

-- +goose Down
DROP TABLE ops.benchmark_metrics, ops.benchmark_runs, ops.idempotency_records,
    ops.pending_approvals, ops.dispatch_steps, ops.dispatch_plans, ops.forecast_values,
    ops.forecast_runs, ops.simulation_events, ops.telemetry_snapshots, ops.simulation_runs,
    ops.configuration_validation_results, ops.configuration_parameter_evidence, ops.site_tariff_schedules,
    ops.site_load_groups, ops.asset_configurations, ops.site_configuration_versions, ops.assets, ops.sites,
    identity.user_roles, identity.role_permissions, identity.permissions, identity.roles, identity.app_users;

DROP FUNCTION ops.guard_simulation_configuration(), ops.guard_draft_configuration_child(), ops.guard_configuration_version();
