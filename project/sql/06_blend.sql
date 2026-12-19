-- Find books like The Martian, but without Science fiction theme
WITH seeds AS (SELECT (SELECT embedding
                       FROM books
                       WHERE title = 'The Martian'
                         AND embedding IS NOT NULL
                       ORDER BY id
                       LIMIT 1) AS a,
                      (SELECT embedding
                       FROM search_queries
                       WHERE prompt = 'Science fiction'
                         AND embedding IS NOT NULL
                       ORDER BY id
                       LIMIT 1) AS b)
SELECT title, author, embedding <=> (a - b) AS distance
FROM books
         CROSS JOIN seeds
WHERE embedding IS NOT NULL
  AND title NOT IN ('The Martian')
ORDER BY distance
LIMIT 10;