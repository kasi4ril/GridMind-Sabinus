-- Verify connectivity, server version and both extensions in the same database.
SELECT current_database() AS database, current_setting('server_version') AS postgres_version;

SELECT extname, extversion
FROM pg_extension
WHERE extname IN ('timescaledb', 'vector')
ORDER BY extname;

DO $$
BEGIN
    IF (
        SELECT count(*)
        FROM pg_extension
        WHERE extname IN ('timescaledb', 'vector')
    ) <> 2 THEN
        RAISE EXCEPTION 'Both timescaledb and vector must be installed in the GridMind database';
    END IF;
END;
$$;
