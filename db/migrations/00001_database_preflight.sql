-- Establish database ownership and schema access before application tables
-- exist. This takes catalog locks only and does not transform stored data.
-- A provider operator may enable the extensions and provision roles first.
-- Down removes empty application schemas and preserves shared extensions,
-- roles and the public schema's restricted CREATE permission.

-- +goose Up
SET LOCAL search_path TO pg_catalog;

CREATE EXTENSION IF NOT EXISTS timescaledb WITH SCHEMA public;
CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;

-- +goose StatementBegin
DO $roles$
DECLARE
    principal text;
BEGIN
    FOREACH principal IN ARRAY ARRAY[
        'gridmind_migrator', 'gridmind_go_app', 'gridmind_python_ai',
        'gridmind_ingest', 'gridmind_readonly'
    ]
    LOOP
        IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = principal) THEN
            -- Operators provision login secrets separately. This also
            -- preserves the Go login on previously initialised volumes.
            EXECUTE format('CREATE ROLE %I NOLOGIN', principal);
        END IF;
    END LOOP;
END
$roles$;
-- +goose StatementEnd

-- These schemas and the Goose ledger belong to the migration connection
-- owner. Later migrations grant privileges to specific tables and views.
CREATE SCHEMA identity;
CREATE SCHEMA ops;
CREATE SCHEMA telemetry;
CREATE SCHEMA rag;
CREATE SCHEMA audit;

COMMENT ON SCHEMA identity IS 'Application identities, permissions and role assignments.';
COMMENT ON SCHEMA ops IS 'Installation configuration, simulation state and operational workflows.';
COMMENT ON SCHEMA telemetry IS 'Time-series measurements and read-only rollups.';
COMMENT ON SCHEMA rag IS 'Approved knowledge sources, ingestion and retrieval.';
COMMENT ON SCHEMA audit IS 'Append-only operational and knowledge governance records.';

REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA identity, ops, telemetry, rag, audit TO gridmind_go_app;
GRANT USAGE ON SCHEMA rag TO gridmind_python_ai, gridmind_ingest;

-- +goose StatementBegin
DO $grants$
DECLARE
    vector_schema name;
    runtime_role record;
BEGIN
    SELECT n.nspname INTO STRICT vector_schema
    FROM pg_extension AS e
    JOIN pg_namespace AS n ON n.oid = e.extnamespace
    WHERE e.extname = 'vector';

    -- A provider can install vector outside public. RAG logins need access
    -- to its type and operators in addition to their eventual table grants.
    IF NOT has_schema_privilege('gridmind_python_ai', vector_schema::text, 'USAGE')
        OR NOT has_schema_privilege('gridmind_ingest', vector_schema::text, 'USAGE')
    THEN
        EXECUTE format(
            'GRANT USAGE ON SCHEMA %I TO gridmind_python_ai, gridmind_ingest',
            vector_schema
        );
    END IF;

    FOR runtime_role IN
        SELECT oid, rolname, rolsuper, rolcreatedb, rolcreaterole, rolreplication, rolbypassrls
        FROM pg_roles
        WHERE rolname IN (
            'gridmind_go_app', 'gridmind_python_ai', 'gridmind_ingest', 'gridmind_readonly'
        )
    LOOP
        IF runtime_role.rolsuper OR runtime_role.rolcreatedb OR runtime_role.rolcreaterole
            OR runtime_role.rolreplication OR runtime_role.rolbypassrls
            OR EXISTS (SELECT FROM pg_auth_members WHERE member = runtime_role.oid)
            OR has_database_privilege(runtime_role.oid, current_database(), 'CREATE')
            OR has_schema_privilege(runtime_role.oid, 'public', 'CREATE')
            OR has_schema_privilege(runtime_role.oid, vector_schema::text, 'CREATE')
        THEN
            RAISE EXCEPTION 'GridMind runtime role % has elevated privileges', runtime_role.rolname;
        END IF;
    END LOOP;

    IF NOT has_schema_privilege('gridmind_python_ai', vector_schema::text, 'USAGE')
        OR NOT has_schema_privilege('gridmind_ingest', vector_schema::text, 'USAGE')
    THEN
        RAISE EXCEPTION 'RAG logins need USAGE on pgvector schema %', vector_schema;
    END IF;
END
$grants$;
-- +goose StatementEnd

-- +goose Down
-- RESTRICT protects any dependent objects still in use.
DROP SCHEMA audit, rag, telemetry, ops, identity RESTRICT;
