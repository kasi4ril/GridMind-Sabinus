-- Exercise the knowledge privileges and publication filter with
-- synthetic sources. The transaction discards every fixture row.
\set ON_ERROR_STOP on
BEGIN;

SELECT set_config('search_path', format('pg_catalog, %I', n.nspname), true)
FROM pg_extension AS e JOIN pg_namespace AS n ON n.oid = e.extnamespace
WHERE e.extname = 'vector';

DO $test$
DECLARE
    general_collection uuid;
    project_collection uuid;
    actor uuid := gen_random_uuid();
    active_profile uuid := gen_random_uuid();
    other_profile uuid := gen_random_uuid();
    published_general uuid := gen_random_uuid();
    published_project uuid := gen_random_uuid();
    pending_document uuid := gen_random_uuid();
    rejected_document uuid := gen_random_uuid();
    archived_document uuid := gen_random_uuid();
    superseded_document uuid := gen_random_uuid();
    other_space_document uuid := gen_random_uuid();
    query_vector vector(768) := ('[1,' || repeat('0,', 766) || '0]')::vector;
BEGIN
    IF (SELECT array_agg(slug ORDER BY slug) FROM rag.knowledge_collections)
        IS DISTINCT FROM ARRAY['general_engineering', 'gridmind_project'] THEN
        RAISE EXCEPTION 'Expected exactly two approved collection definitions';
    END IF;
    SELECT id INTO STRICT general_collection FROM rag.knowledge_collections WHERE slug = 'general_engineering';
    SELECT id INTO STRICT project_collection FROM rag.knowledge_collections WHERE slug = 'gridmind_project';

    INSERT INTO rag.embedding_profiles (id, provider, model_id, dimensions, normalise, is_active)
    VALUES (active_profile, 'synthetic', 'test-v1', 768, false, true),
           (other_profile, 'synthetic', 'test-v2', 768, false, false);
    BEGIN
        UPDATE rag.embedding_profiles SET is_active = true WHERE id = other_profile;
        RAISE EXCEPTION 'A second active embedding profile was accepted';
    EXCEPTION WHEN unique_violation THEN
        NULL;
    END;

    SET LOCAL ROLE gridmind_go_app;
    INSERT INTO identity.app_users (id, subject_id) VALUES (actor, 'knowledge-fixture-' || actor);
    INSERT INTO rag.knowledge_documents (
        id, collection_id, title, source_key, source_filename, content_type, storage_uri,
        sha256, document_version, authority_category, approval_status, lifecycle_status, uploaded_by
    )
    SELECT document_id, collection_id, 'Synthetic source', document_id::text, 'source.txt', 'text/plain',
        'fixture://source/' || document_id, encode(sha256(convert_to(document_id::text, 'UTF8')), 'hex'),
        'v1', 'DESIGN_ASSUMPTION', 'PENDING', 'PROCESSING', actor
    FROM (VALUES
        (published_general, general_collection), (published_project, project_collection),
        (pending_document, general_collection), (rejected_document, general_collection),
        (archived_document, general_collection), (superseded_document, general_collection),
        (other_space_document, general_collection)
    ) AS docs(document_id, collection_id);

    RESET ROLE;
    SET LOCAL ROLE gridmind_ingest;
    INSERT INTO rag.knowledge_chunks (
        id, document_id, collection_id, chunk_index, content, page_start, page_end,
        section_path, embedding_profile_id, embedding_status, embedding
    )
    SELECT gen_random_uuid(), id, collection_id, 0, 'Synthetic SoC passage.', 2, 2,
        'Fixture section', CASE WHEN id = other_space_document THEN other_profile ELSE active_profile END,
        'READY', query_vector
    FROM rag.knowledge_documents
    WHERE id IN (published_general, published_project, pending_document, rejected_document,
        archived_document, superseded_document, other_space_document);

    BEGIN
        INSERT INTO rag.knowledge_chunks (
            id, document_id, collection_id, chunk_index, content, embedding_profile_id, embedding_status, embedding
        ) VALUES (gen_random_uuid(), pending_document, general_collection, 1, 'Wrong dimensions',
            active_profile, 'READY', '[1,0]');
        RAISE EXCEPTION 'A two-dimensional vector was accepted';
    EXCEPTION WHEN data_exception THEN
        NULL;
    END;
    BEGIN
        INSERT INTO rag.knowledge_chunks (
            id, document_id, collection_id, chunk_index, content, embedding_profile_id, embedding_status
        ) VALUES (gen_random_uuid(), pending_document, project_collection, 1, 'Wrong collection',
            active_profile, 'PENDING');
        RAISE EXCEPTION 'A chunk was accepted into a different collection from its source';
    EXCEPTION WHEN foreign_key_violation THEN
        NULL;
    END;
    BEGIN
        UPDATE rag.knowledge_documents SET approval_status = 'APPROVED' WHERE id = pending_document;
        RAISE EXCEPTION 'Ingestion could approve its own output';
    EXCEPTION WHEN insufficient_privilege THEN
        NULL;
    END;

    RESET ROLE;
    SET LOCAL ROLE gridmind_go_app;
    UPDATE rag.knowledge_documents
    SET approval_status = 'APPROVED', lifecycle_status = 'ACTIVE', approved_by = actor, approved_at = now()
    WHERE id IN (published_general, published_project, other_space_document, archived_document, superseded_document);
    UPDATE rag.knowledge_documents SET lifecycle_status = 'ARCHIVED' WHERE id = archived_document;
    UPDATE rag.knowledge_documents SET lifecycle_status = 'SUPERSEDED' WHERE id = superseded_document;
    UPDATE rag.knowledge_documents SET approval_status = 'REJECTED', lifecycle_status = 'FAILED' WHERE id = rejected_document;

    RESET ROLE;
    SET LOCAL ROLE gridmind_ingest;
    BEGIN
        UPDATE rag.knowledge_chunks SET content = 'Replacement' WHERE document_id = published_general;
        RAISE EXCEPTION 'Ingestion could rewrite published evidence';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;

    RESET ROLE;
    SET LOCAL ROLE gridmind_python_ai;
    IF (SELECT array_agg(DISTINCT collection_slug ORDER BY collection_slug)
        FROM rag.approved_knowledge_chunks
        WHERE document_id IN (published_general, published_project, pending_document, rejected_document,
            archived_document, superseded_document, other_space_document))
        IS DISTINCT FROM ARRAY['general_engineering', 'gridmind_project']
        OR (SELECT count(*) FROM rag.approved_knowledge_chunks
            WHERE document_id IN (published_general, published_project)) <> 2
        OR EXISTS (
            SELECT FROM rag.approved_knowledge_chunks
            WHERE document_id IN (pending_document, rejected_document, archived_document, superseded_document, other_space_document)
        )
    THEN
        RAISE EXCEPTION 'Publication or embedding-space filter returned the wrong documents';
    END IF;

    IF NOT EXISTS (
        SELECT FROM rag.approved_knowledge_chunks
        WHERE document_id = published_general AND collection_slug = 'general_engineering'
          AND page_start = 2 AND section_path = 'Fixture section'
          AND embedding <=> query_vector = 0
          AND search_vector @@ plainto_tsquery('pg_catalog.simple'::regconfig, 'SoC')
    ) THEN
        RAISE EXCEPTION 'Expected attributed cosine and full-text fixture';
    END IF;
    BEGIN
        PERFORM FROM rag.knowledge_chunks WHERE document_id = pending_document;
        RAISE EXCEPTION 'Retrieval could bypass the publication view';
    EXCEPTION WHEN insufficient_privilege THEN
        NULL;
    END;

    INSERT INTO rag.retrieval_logs (
        id, trace_id, requested_scope, query_hash, embedding_profile_id, evidence_status, latency_ms
    ) VALUES (gen_random_uuid(), gen_random_uuid(), 'GENERAL', repeat('a', 64), active_profile, 'SUPPORTED', 1);
    IF has_table_privilege('gridmind_python_ai', 'rag.retrieval_logs', 'UPDATE,DELETE,TRUNCATE')
        OR has_table_privilege('gridmind_go_app', 'rag.retrieval_logs', 'UPDATE,DELETE,TRUNCATE') THEN
        RAISE EXCEPTION 'Retrieval evidence is not append-only';
    END IF;
    RESET ROLE;
END
$test$;

ROLLBACK;
