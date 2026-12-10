-- Exercise application writes under the actual Go role. All records are
-- synthetic and discarded even when an assertion rejects a write.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE gridmind_go_app;

DO $test$
DECLARE
    actor uuid := gen_random_uuid();
    installation uuid := gen_random_uuid();
    other_installation uuid := gen_random_uuid();
    revision uuid := gen_random_uuid();
    next_revision uuid := gen_random_uuid();
    asset uuid := gen_random_uuid();
    other_asset uuid := gen_random_uuid();
    run uuid := gen_random_uuid();
    snapshot uuid := gen_random_uuid();
    forecast uuid := gen_random_uuid();
    plan uuid := gen_random_uuid();
    approval uuid := gen_random_uuid();
    fixture_json text := '{"kind":"synthetic","value":-0.0}';
    digest text := encode(sha256(convert_to(fixture_json, 'UTF8')), 'hex');
    event_time timestamptz := '2026-01-01T00:00:00Z';
BEGIN
    IF (SELECT array_agg(role_code ORDER BY role_code) FROM identity.roles)
        IS DISTINCT FROM ARRAY['ENGINEER_OPERATOR', 'SYSTEM_ADMIN']
        OR EXISTS (
            SELECT FROM identity.role_permissions
            WHERE role_code = 'ENGINEER_OPERATOR'
                AND permission_code IN ('approval:decide', 'admin:configuration', 'knowledge:approve')
        )
    THEN
        RAISE EXCEPTION 'Unexpected MVP role entitlements';
    END IF;

    INSERT INTO identity.app_users (id, subject_id) VALUES (actor, 'synthetic-' || actor);
    INSERT INTO identity.user_roles (user_id, role_code) VALUES (actor, 'SYSTEM_ADMIN');
    INSERT INTO ops.sites (id, site_code, name)
    VALUES (installation, 'synthetic-' || installation, 'Synthetic fixture'),
           (other_installation, 'synthetic-' || other_installation, 'Second synthetic fixture');
    INSERT INTO ops.site_configuration_versions (
        id, site_id, version_number, schema_version, configuration_snapshot,
        canonical_configuration_json, configuration_hash, created_by
    )
    VALUES (revision, installation, 1, '1.0', fixture_json::jsonb, fixture_json, digest, actor),
           (next_revision, installation, 2, '1.0', fixture_json::jsonb, fixture_json, digest, actor);

    BEGIN
        UPDATE ops.site_configuration_versions SET configuration_hash = repeat('0', 64) WHERE id = revision;
        RAISE EXCEPTION 'Unmatched JSON digest was accepted';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;

    INSERT INTO ops.assets (id, site_id, asset_code, asset_type)
    VALUES (asset, installation, 'pv', 'PV_ARRAY'), (other_asset, other_installation, 'pv', 'PV_ARRAY');
    INSERT INTO ops.asset_configurations (
        id, site_id, configuration_version_id, asset_id, rated_power_kw, specification_status
    ) VALUES (gen_random_uuid(), installation, revision, asset, 3, 'DESIGN_ASSUMPTION');

    BEGIN
        INSERT INTO ops.asset_configurations (
            id, site_id, configuration_version_id, asset_id, specification_status
        ) VALUES (gen_random_uuid(), installation, revision, other_asset, 'DESIGN_ASSUMPTION');
        RAISE EXCEPTION 'Asset from a different site was accepted';
    EXCEPTION WHEN foreign_key_violation THEN
        NULL;
    END;

    INSERT INTO ops.site_load_groups (
        id, site_id, configuration_version_id, load_code, priority, critical, is_deferrable
    ) VALUES (gen_random_uuid(), installation, revision, 'flexible', 'P4', false, true);

    BEGIN
        INSERT INTO ops.site_load_groups (
            id, site_id, configuration_version_id, load_code, priority, critical, shed_allowed
        ) VALUES (gen_random_uuid(), installation, revision, 'protected', 'P1', true, true);
        RAISE EXCEPTION 'Critical load was marked eligible for shedding';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;

    BEGIN
        INSERT INTO ops.simulation_runs (
            id, site_id, site_configuration_version_id, configuration_hash, configuration_snapshot,
            schema_version, data_profile_version, random_seed, step_seconds, status, simulation_start, simulation_now
        ) VALUES (run, installation, revision, digest, fixture_json::jsonb, '1.0', 'fixture-v1',
            42, 900, 'CREATED', event_time, event_time);
        RAISE EXCEPTION 'Simulation accepted a draft configuration';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;

    UPDATE ops.site_configuration_versions SET status = 'PENDING_REVIEW' WHERE id IN (revision, next_revision);
    UPDATE ops.site_configuration_versions SET status = 'APPROVED' WHERE id IN (revision, next_revision);
    UPDATE ops.site_configuration_versions SET status = 'ACTIVE' WHERE id = revision;
    BEGIN
        UPDATE ops.site_configuration_versions SET status = 'ACTIVE' WHERE id = next_revision;
        RAISE EXCEPTION 'Two active versions were accepted for one site';
    EXCEPTION WHEN unique_violation THEN
        NULL;
    END;
    BEGIN
        UPDATE ops.site_configuration_versions SET configuration_snapshot = '{}' WHERE id = revision;
        RAISE EXCEPTION 'Active configuration content was changed';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;
    BEGIN
        UPDATE ops.asset_configurations SET rated_power_kw = 4 WHERE configuration_version_id = revision;
        RAISE EXCEPTION 'Active equipment specification was changed';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;
    IF (SELECT canonical_configuration_json FROM ops.site_configuration_versions WHERE id = revision) <> fixture_json THEN
        RAISE EXCEPTION 'Canonical numeric spelling was lost';
    END IF;

    INSERT INTO ops.simulation_runs (
        id, site_id, site_configuration_version_id, configuration_hash, configuration_snapshot,
        schema_version, data_profile_version, random_seed, step_seconds, status, simulation_start, simulation_now
    ) VALUES (run, installation, revision, digest, fixture_json::jsonb, '1.0', 'fixture-v1',
        42, 900, 'CREATED', event_time, event_time);
    BEGIN
        UPDATE ops.simulation_runs SET random_seed = 19 WHERE id = run;
        RAISE EXCEPTION 'Runtime role changed the pinned simulation seed';
    EXCEPTION WHEN insufficient_privilege THEN
        NULL;
    END;

    INSERT INTO ops.telemetry_snapshots (
        id, site_id, site_configuration_version_id, simulation_run_id, sequence_no, event_time, quality_status
    ) VALUES (snapshot, installation, revision, run, 0, event_time, 'GOOD');
    INSERT INTO ops.forecast_runs (
        id, site_id, site_configuration_version_id, configuration_hash, simulation_run_id,
        input_snapshot_id, data_profile_version, random_seed, model_name, model_version,
        horizon_start, interval_seconds, horizon_steps, status
    ) VALUES (forecast, installation, revision, digest, run, snapshot, 'fixture-v1', 42,
        'synthetic-baseline', '1', event_time, 900, 1, 'COMPLETED');
    INSERT INTO ops.forecast_values (
        id, forecast_run_id, target_code, forecast_time, step_index, predicted_value, unit_code
    ) VALUES (gen_random_uuid(), forecast, 'FACILITY_DEMAND_KW', event_time, 0, 3, 'kW');

    INSERT INTO ops.dispatch_plans (
        id, site_id, site_configuration_version_id, configuration_hash, simulation_run_id,
        input_snapshot_id, forecast_run_id, plan_version, solver_name, currency_code, feasible, plan_status, safety_status
    ) VALUES (plan, installation, revision, digest, run, snapshot, forecast, 1,
        'fixture-only', 'NGN', true, 'CANDIDATE', 'NOT_CHECKED');
    BEGIN
        UPDATE ops.dispatch_plans SET plan_status = 'APPROVED' WHERE id = plan;
        RAISE EXCEPTION 'Dispatch approval bypassed safety validation status';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;
    BEGIN
        INSERT INTO ops.dispatch_steps (
            id, dispatch_plan_id, step_index, target_time, solar_used_kw, solar_curtailed_kw,
            grid_import_kw, diesel_kw, battery_charge_kw, battery_discharge_kw,
            noncritical_shed_kw, soc_start_pct, soc_end_pct
        ) VALUES (gen_random_uuid(), plan, 0, event_time, 0, 0, 3, 0, 1, 1, 0, 50, 50);
        RAISE EXCEPTION 'Dispatch accepted simultaneous charge and discharge';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;

    INSERT INTO ops.pending_approvals (
        id, dispatch_plan_id, plan_version, telemetry_snapshot_id, configuration_hash,
        action_type, action_payload, reason, expected_impact, status, idempotency_key, expires_at
    ) VALUES (approval, plan, 1, snapshot, digest, 'FIXTURE', '{}',
        'Synthetic approval fixture', '{}', 'PENDING', gen_random_uuid(), now() + interval '1 minute');
    BEGIN
        UPDATE ops.pending_approvals SET status = 'REVALIDATED' WHERE id = approval;
        RAISE EXCEPTION 'Revalidation was persisted as an approval state';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;
    BEGIN
        INSERT INTO ops.pending_approvals (
            id, dispatch_plan_id, plan_version, telemetry_snapshot_id, configuration_hash,
            action_type, action_payload, reason, expected_impact, status, idempotency_key, expires_at
        ) VALUES (gen_random_uuid(), plan, 2, snapshot, digest, 'FIXTURE', '{}',
            'Synthetic approval fixture', '{}', 'PENDING', gen_random_uuid(), now() + interval '1 minute');
        RAISE EXCEPTION 'Approval bound to the wrong dispatch version';
    EXCEPTION WHEN foreign_key_violation THEN
        NULL;
    END;

    INSERT INTO ops.idempotency_records (
        id, actor_id, operation_id, scope_kind, idempotency_key, request_fingerprint, state, expires_at
    ) VALUES (gen_random_uuid(), actor, 'createSite', 'APPLICATION', 'fixture.key', digest,
        'IN_PROGRESS', now() + interval '1 minute');
    BEGIN
        INSERT INTO ops.idempotency_records (
            id, actor_id, operation_id, scope_kind, idempotency_key, request_fingerprint, state, expires_at
        ) VALUES (gen_random_uuid(), actor, 'createSite', 'APPLICATION', 'fixture.key', digest,
            'IN_PROGRESS', now() + interval '1 minute');
        RAISE EXCEPTION 'A second application-scoped reservation was accepted';
    EXCEPTION WHEN unique_violation THEN
        NULL;
    END;

    IF has_table_privilege('gridmind_python_ai', 'ops.pending_approvals', 'SELECT,INSERT,UPDATE,DELETE')
        OR has_table_privilege('gridmind_ingest', 'identity.user_roles', 'SELECT,INSERT,UPDATE,DELETE')
        OR has_table_privilege('gridmind_go_app', 'identity.role_permissions', 'INSERT,UPDATE,DELETE')
    THEN
        RAISE EXCEPTION 'Operational or identity privileges exceed the role boundary';
    END IF;
END
$test$;

ROLLBACK;
