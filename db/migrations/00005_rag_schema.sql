-- Create the knowledge catalogue, embeddings, processing records and
-- retrieval boundary. This builds empty relations and seeds the two
-- approved collections. Down removes the catalogue and stored evidence.

-- +goose Up
SELECT set_config('search_path', format('pg_catalog, %I', n.nspname), true)
FROM pg_extension AS e
JOIN pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'vector';

CREATE TABLE rag.knowledge_collections (
    id uuid PRIMARY KEY,
    slug text NOT NULL UNIQUE CHECK (slug IN ('general_engineering', 'gridmind_project')),
    display_name text NOT NULL CHECK (length(display_name) > 0),
    description text,
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE rag.embedding_profiles (
    id uuid PRIMARY KEY,
    provider text NOT NULL CHECK (length(provider) > 0),
    model_id text NOT NULL CHECK (length(model_id) > 0),
    model_revision text,
    dimensions integer NOT NULL CHECK (dimensions = 768),
    distance_metric text NOT NULL DEFAULT 'cosine' CHECK (distance_metric = 'cosine'),
    normalise boolean NOT NULL,
    is_active boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE NULLS NOT DISTINCT (provider, model_id, model_revision, dimensions)
);

-- The vector column fixes the initial shape. A migration must provision
-- and activate a verified model before ingestion or search uses it.
CREATE UNIQUE INDEX ux_embedding_profiles_one_active
    ON rag.embedding_profiles (is_active) WHERE is_active;

CREATE TABLE rag.knowledge_documents (
    id uuid PRIMARY KEY,
    collection_id uuid NOT NULL REFERENCES rag.knowledge_collections(id),
    title text NOT NULL CHECK (length(title) > 0),
    source_key text NOT NULL CHECK (length(source_key) > 0),
    source_filename text NOT NULL CHECK (length(source_filename) > 0),
    content_type text NOT NULL CHECK (length(content_type) > 0),
    storage_uri text NOT NULL CHECK (length(storage_uri) > 0),
    sha256 text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
    source_type text,
    source_issuer text,
    manufacturer text,
    equipment_model text,
    document_version text NOT NULL CHECK (length(document_version) > 0),
    publication_date date,
    effective_from date,
    effective_to date,
    authority_category text NOT NULL CHECK (authority_category IN (
        'REGULATORY', 'MANUFACTURER', 'APPROVED_PROJECT_POLICY', 'TECHNICAL_RESEARCH', 'DESIGN_ASSUMPTION'
    )),
    approval_status text NOT NULL CHECK (approval_status IN ('PENDING', 'APPROVED', 'REJECTED')),
    lifecycle_status text NOT NULL CHECK (lifecycle_status IN ('PROCESSING', 'ACTIVE', 'SUPERSEDED', 'ARCHIVED', 'FAILED')),
    supersedes_document_id uuid,
    page_count integer CHECK (page_count > 0),
    uploaded_by uuid REFERENCES identity.app_users(id),
    approved_by uuid REFERENCES identity.app_users(id),
    approved_at timestamptz,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(metadata) = 'object'),
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (collection_id, source_key, document_version),
    UNIQUE (collection_id, sha256),
    UNIQUE (id, collection_id),
    FOREIGN KEY (supersedes_document_id, collection_id) REFERENCES rag.knowledge_documents(id, collection_id),
    CHECK (supersedes_document_id <> id),
    CHECK (effective_to >= effective_from),
    CHECK (approval_status <> 'APPROVED' OR (approved_by IS NOT NULL AND approved_at IS NOT NULL))
);

CREATE TABLE rag.knowledge_chunks (
    id uuid PRIMARY KEY,
    document_id uuid NOT NULL,
    collection_id uuid NOT NULL,
    chunk_index integer NOT NULL CHECK (chunk_index >= 0),
    content text NOT NULL CHECK (length(content) > 0),
    page_start integer CHECK (page_start > 0),
    page_end integer CHECK (page_end > 0),
    section_path text,
    token_count integer CHECK (token_count >= 0),
    content_hash text CHECK (content_hash ~ '^[0-9a-f]{64}$'),
    embedding_profile_id uuid NOT NULL REFERENCES rag.embedding_profiles(id),
    embedding_status text NOT NULL CHECK (embedding_status IN ('PENDING', 'READY', 'FAILED')),
    embedding vector(768),
    search_vector tsvector GENERATED ALWAYS AS (to_tsvector('pg_catalog.simple'::regconfig, content)) STORED,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(metadata) = 'object'),
    created_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (document_id, collection_id) REFERENCES rag.knowledge_documents(id, collection_id) ON DELETE CASCADE,
    UNIQUE (document_id, chunk_index),
    CHECK (page_end >= page_start),
    CHECK ((embedding_status = 'READY') = (embedding IS NOT NULL)),
    CHECK (embedding IS NULL OR vector_norm(embedding) > 0)
);

CREATE TABLE rag.ingestion_jobs (
    id uuid PRIMARY KEY,
    document_id uuid NOT NULL REFERENCES rag.knowledge_documents(id) ON DELETE CASCADE,
    status text NOT NULL CHECK (status IN (
        'QUEUED', 'VALIDATING', 'EXTRACTING', 'CHUNKING', 'EMBEDDING',
        'AWAITING_APPROVAL', 'COMPLETED', 'FAILED', 'CANCELLED'
    )),
    attempt_count integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    started_at timestamptz,
    completed_at timestamptz,
    error_code text,
    error_message_redacted text,
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (completed_at >= started_at)
);

CREATE TABLE rag.retrieval_logs (
    id uuid PRIMARY KEY,
    trace_id uuid NOT NULL,
    requested_scope text NOT NULL CHECK (requested_scope IN ('GENERAL', 'PROJECT', 'BOTH')),
    query_hash text NOT NULL CHECK (query_hash ~ '^[0-9a-f]{64}$'),
    redacted_query text,
    embedding_profile_id uuid REFERENCES rag.embedding_profiles(id),
    retrieved_evidence jsonb NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(retrieved_evidence) = 'array'),
    evidence_status text NOT NULL CHECK (evidence_status IN (
        'SUPPORTED', 'PARTIALLY_SUPPORTED', 'CONFLICTING', 'INSUFFICIENT_EVIDENCE', 'NOT_APPLICABLE'
    )),
    latency_ms integer CHECK (latency_ms >= 0),
    created_at timestamptz NOT NULL DEFAULT now()
);

-- +goose StatementBegin
CREATE FUNCTION rag.guard_chunk_publication()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path TO pg_catalog AS $guard$
DECLARE
    parent_id uuid;
BEGIN
    IF TG_OP = 'DELETE' THEN
        parent_id := OLD.document_id;
    ELSE
        parent_id := NEW.document_id;
        IF TG_OP = 'UPDATE' AND (NEW.id, NEW.document_id, NEW.collection_id, NEW.created_at)
            IS DISTINCT FROM (OLD.id, OLD.document_id, OLD.collection_id, OLD.created_at)
        THEN
            RAISE EXCEPTION 'knowledge chunk identity cannot change' USING ERRCODE = '23514';
        END IF;
    END IF;

    -- The lock serializes content writes with Go's approval update.
    -- The owner supplies the lock privilege while ingestion receives
    -- no permission to update or approve the parent document.
    PERFORM FROM rag.knowledge_documents
    WHERE id = parent_id AND approval_status = 'PENDING' AND lifecycle_status = 'PROCESSING'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'knowledge chunk changes require an unapproved processing document'
            USING ERRCODE = '23514';
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END
$guard$;
-- +goose StatementEnd
REVOKE ALL ON FUNCTION rag.guard_chunk_publication() FROM PUBLIC;

CREATE TRIGGER knowledge_chunk_publication_guard
BEFORE INSERT OR UPDATE OR DELETE ON rag.knowledge_chunks
FOR EACH ROW EXECUTE FUNCTION rag.guard_chunk_publication();

-- Python retrieval receives the publication boundary and citation fields.
-- Go still authorises the caller's requested collection on every search.
CREATE VIEW rag.approved_knowledge_chunks WITH (security_barrier = true) AS
SELECT c.id AS chunk_id, c.document_id, c.collection_id, k.slug AS collection_slug,
    d.title, d.document_version, d.authority_category, d.source_issuer,
    d.manufacturer, d.equipment_model, d.publication_date, d.effective_from, d.effective_to,
    c.chunk_index, c.content, c.page_start, c.page_end, c.section_path, c.token_count,
    c.content_hash, c.embedding_profile_id, c.embedding_status, c.embedding, c.search_vector
FROM rag.knowledge_chunks AS c
JOIN rag.knowledge_documents AS d ON (d.id, d.collection_id) = (c.document_id, c.collection_id)
JOIN rag.knowledge_collections AS k ON k.id = c.collection_id
JOIN rag.embedding_profiles AS p ON p.id = c.embedding_profile_id
WHERE d.approval_status = 'APPROVED' AND d.lifecycle_status = 'ACTIVE'
  AND k.is_active AND p.is_active;

CREATE VIEW rag.active_embedding_profiles AS
SELECT id, provider, model_id, model_revision, dimensions, distance_metric, normalise
FROM rag.embedding_profiles WHERE is_active;

INSERT INTO rag.knowledge_collections (id, slug, display_name, description)
VALUES
    (gen_random_uuid(), 'general_engineering', 'General engineering', 'Reviewed engineering knowledge'),
    (gen_random_uuid(), 'gridmind_project', 'GridMind project', 'Reviewed installation and project knowledge')
ON CONFLICT (slug) DO NOTHING;

COMMENT ON TABLE rag.knowledge_collections IS 'Separate general engineering and project-specific knowledge catalogues.';
COMMENT ON TABLE rag.embedding_profiles IS 'Versioned embedding spaces. One active profile covers both collections.';
COMMENT ON INDEX rag.ux_embedding_profiles_one_active IS 'Prevents retrieval across concurrently active model spaces.';
COMMENT ON TABLE rag.knowledge_documents IS 'Versioned source and approval metadata for originals held in persistent storage.';
COMMENT ON COLUMN rag.knowledge_documents.storage_uri IS 'Private object storage reference for Go and the ingestion worker.';
COMMENT ON TABLE rag.knowledge_chunks IS 'Source passages with page and section attribution, embedding state and technical text tokens.';
COMMENT ON COLUMN rag.knowledge_chunks.embedding IS '768-dimensional cosine embedding from the linked model profile.';
COMMENT ON TABLE rag.ingestion_jobs IS 'Document processing state, retries and sanitised errors.';
COMMENT ON TABLE rag.retrieval_logs IS 'Append-only knowledge retrieval evidence and latency, scoped by trace and collection request.';
COMMENT ON COLUMN rag.retrieval_logs.latency_ms IS 'End-to-end retrieval duration in milliseconds.';
COMMENT ON VIEW rag.approved_knowledge_chunks IS 'Retrieval surface for published documents in active collections and the active embedding space.';

GRANT SELECT ON rag.knowledge_collections, rag.embedding_profiles, rag.knowledge_chunks TO gridmind_go_app;
GRANT SELECT, INSERT ON rag.knowledge_documents, rag.ingestion_jobs, rag.retrieval_logs TO gridmind_go_app;
GRANT UPDATE (approval_status, lifecycle_status, approved_by, approved_at, page_count)
    ON rag.knowledge_documents TO gridmind_go_app;
GRANT UPDATE (status, attempt_count, started_at, completed_at, error_code, error_message_redacted)
    ON rag.ingestion_jobs TO gridmind_go_app, gridmind_ingest;
GRANT SELECT ON rag.knowledge_documents, rag.embedding_profiles TO gridmind_ingest;
GRANT SELECT, INSERT ON rag.ingestion_jobs TO gridmind_ingest;
GRANT SELECT, INSERT, UPDATE ON rag.knowledge_chunks TO gridmind_ingest;
GRANT SELECT ON rag.approved_knowledge_chunks, rag.active_embedding_profiles TO gridmind_python_ai;
GRANT INSERT ON rag.retrieval_logs TO gridmind_python_ai;

-- +goose Down
DROP VIEW rag.approved_knowledge_chunks, rag.active_embedding_profiles;
DROP TABLE rag.retrieval_logs, rag.ingestion_jobs, rag.knowledge_chunks,
    rag.knowledge_documents, rag.embedding_profiles, rag.knowledge_collections;
DROP FUNCTION rag.guard_chunk_publication();
