-- Flag pairs with at least 99% cosine similarity for review.
CREATE INDEX books_embedding_temp_idx ON books USING hnsw (embedding vector_cosine_ops);
SET hnsw.ef_search = 5;

SELECT a.id                          AS first_id,
       b.id                          AS second_id,
       a.author                      AS first_author,
       b.author                      AS second_author,
       a.title                       AS first_title,
       b.title                       AS second_title,
       a.description                 AS first_description,
       b.description                 AS second_description,
       1 - b.distance                AS cosine_similarity,
       a.description = b.description AS identical_text
FROM books a
         CROSS JOIN LATERAL (
    SELECT b.id,
           b.author,
           b.title,
           b.description,
           b.embedding <=> a.embedding AS distance
    FROM books b
    WHERE b.embedding IS NOT NULL
    ORDER BY b.embedding <=> a.embedding
    LIMIT 3
    ) b
WHERE a.embedding IS NOT NULL
  AND a.id < b.id
  AND b.distance <= 0.01
ORDER BY identical_text, cosine_similarity DESC, a.id, b.id
LIMIT 20;

DROP INDEX books_embedding_temp_idx;
RESET hnsw.ef_search;