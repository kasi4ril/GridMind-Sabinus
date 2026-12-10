-- Inspect effective privileges on the migrated application database.
\set ON_ERROR_STOP on

BEGIN;

-- These ungranted relations expose inherited default privileges without
-- changing the application schema after the transaction rolls back.
CREATE TABLE ops.role_boundary_fixture (id integer);
CREATE TABLE rag.role_boundary_fixture (id integer);
CREATE TABLE audit.role_boundary_fixture (id integer);

DO $test$
DECLARE
    principal text;
    namespace text;
    object_name text;
BEGIN
    FOREACH principal IN ARRAY ARRAY[
        'gridmind_go_app', 'gridmind_python_ai', 'gridmind_ingest', 'gridmind_readonly'
    ]
    LOOP
        IF has_database_privilege(principal, current_database(), 'CREATE')
            OR has_schema_privilege(principal, 'public', 'CREATE')
            OR has_table_privilege(principal, 'public.goose_db_version', 'SELECT,INSERT,UPDATE,DELETE')
        THEN
            RAISE EXCEPTION '% can create database objects or access the migration ledger', principal;
        END IF;

        FOREACH namespace IN ARRAY ARRAY['identity', 'ops', 'telemetry', 'rag', 'audit']
        LOOP
            IF has_schema_privilege(principal, namespace, 'CREATE') THEN
                RAISE EXCEPTION '% can create objects in %', principal, namespace;
            END IF;
            IF has_schema_privilege(principal, namespace, 'USAGE') <>
                (principal = 'gridmind_go_app'
                 OR (namespace = 'rag' AND principal IN ('gridmind_python_ai', 'gridmind_ingest')))
            THEN
                RAISE EXCEPTION 'Unexpected schema access for % in %', principal, namespace;
            END IF;
        END LOOP;

        FOREACH object_name IN ARRAY ARRAY[
            'ops.role_boundary_fixture', 'rag.role_boundary_fixture', 'audit.role_boundary_fixture'
        ]
        LOOP
            IF has_table_privilege(principal, object_name, 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE') THEN
                RAISE EXCEPTION '% can access ungranted table %', principal, object_name;
            END IF;
        END LOOP;
    END LOOP;

    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'gridmind_migrator')
        OR (SELECT count(*) FROM pg_extension WHERE extname IN ('timescaledb', 'vector')) <> 2
    THEN
        RAISE EXCEPTION 'Migration principal and both extensions are required';
    END IF;
END
$test$;

ROLLBACK;
