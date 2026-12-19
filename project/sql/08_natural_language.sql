-- Find five books per English prompt saved by scripts/generate_queries.py
SELECT q.prompt, match.title, match.author, 1 - match.distance AS cosine_similarity, rating_count
FROM search_queries q
         CROSS JOIN LATERAL (
    SELECT *
    FROM (SELECT title, author, embedding <=> q.embedding AS distance, rating_count
          FROM books
          WHERE embedding IS NOT NULL
          ORDER BY distance
          LIMIT 20)
    ORDER BY rating_count DESC
    LIMIT 5
    ) AS match
ORDER BY q.prompt, rating_count DESC, match.distance;
