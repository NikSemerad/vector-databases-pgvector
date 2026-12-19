-- Compare the same top-10 cosine search with no index, IVFFlat and HNSW.
-- Run the whole script in one session. All demo objects are temporary.
BEGIN;

CREATE TEMP TABLE demo_books AS
SELECT id, title, embedding
FROM books
WHERE embedding IS NOT NULL
ORDER BY id
LIMIT 50000;

ANALYZE demo_books;

CREATE TEMP TABLE demo_target AS
SELECT embedding
FROM books
WHERE title = 'Dune' AND embedding IS NOT NULL
ORDER BY id
LIMIT 1;

CREATE TEMP VIEW nearest_books AS
SELECT id, title, embedding <=> (SELECT embedding FROM demo_target) AS distance
FROM demo_books
WHERE title <> 'Dune'
ORDER BY distance
LIMIT 10;

-- Exact search scans all candidates and sorts the closest ten.
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM nearest_books;
CREATE TEMP TABLE exact_hits AS SELECT * FROM nearest_books;

-- IVFFlat groups vectors into lists. Search 5 of the 40 lists.
CREATE INDEX demo_ivfflat ON demo_books USING ivfflat (embedding vector_cosine_ops)
    WITH (lists = 40);
SET LOCAL ivfflat.probes = 5;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM nearest_books;
CREATE TEMP TABLE ivfflat_hits AS SELECT * FROM nearest_books;
DROP INDEX pg_temp.demo_ivfflat;

-- HNSW traverses a graph. Increase ef_search to consider more candidates.
CREATE INDEX demo_hnsw ON demo_books USING hnsw (embedding vector_cosine_ops);
SET LOCAL hnsw.ef_search = 40;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM nearest_books;
CREATE TEMP TABLE hnsw_hits AS SELECT * FROM nearest_books;

-- Each true value marks an exact top-10 result recovered by that index.
SELECT e.title, e.distance, i.id IS NOT NULL AS found_by_ivfflat,
       h.id IS NOT NULL AS found_by_hnsw
FROM exact_hits e
LEFT JOIN ivfflat_hits i USING (id)
LEFT JOIN hnsw_hits h USING (id)
ORDER BY e.distance;

ROLLBACK;
