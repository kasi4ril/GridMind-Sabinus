-- +goose Up
-- The driver probe creates gridmind_preflight_ops to keep its Goose ledger
-- away from application migrations. These grants target disposable logins.
CREATE TABLE gridmind_preflight_ops.samples (
    power_kw INTEGER NOT NULL
);

GRANT USAGE ON SCHEMA gridmind_preflight_ops TO gridmind_preflight_go;
GRANT SELECT, INSERT ON gridmind_preflight_ops.samples TO gridmind_preflight_go;

CREATE SCHEMA gridmind_preflight_rag;

-- A provider may install pgvector outside public. Limit the search path
-- change to this migration transaction and use the installed type.
SELECT set_config('search_path', format('pg_catalog, %I', n.nspname), true)
FROM pg_extension AS e
JOIN pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'vector';

CREATE TABLE gridmind_preflight_rag.embeddings (
    id INTEGER PRIMARY KEY,
    embedding vector(3) NOT NULL
);

INSERT INTO gridmind_preflight_rag.embeddings (id, embedding)
VALUES (1, '[1,0,0]'), (2, '[0,1,0]');

GRANT USAGE ON SCHEMA gridmind_preflight_rag TO gridmind_preflight_python;
GRANT SELECT ON gridmind_preflight_rag.embeddings TO gridmind_preflight_python;

-- +goose Down
DROP TABLE gridmind_preflight_rag.embeddings;
DROP SCHEMA gridmind_preflight_rag;
DROP TABLE gridmind_preflight_ops.samples;
