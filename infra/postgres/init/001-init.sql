\set ON_ERROR_STOP on

\getenv app_password GRIDMIND_APP_PASSWORD

SELECT format(
    'CREATE ROLE gridmind_go_app WITH LOGIN PASSWORD %L',
    :'app_password'
) \gexec

GRANT CONNECT, TEMPORARY ON DATABASE gridmind TO gridmind_go_app;
-- The runtime role can use existing objects. A privileged migration role owns DDL.
GRANT USAGE ON SCHEMA public TO gridmind_go_app;

CREATE EXTENSION IF NOT EXISTS timescaledb;
CREATE EXTENSION IF NOT EXISTS vector;
