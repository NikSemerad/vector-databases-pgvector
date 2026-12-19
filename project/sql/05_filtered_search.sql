-- Find highly rated, shorter alternatives to Dune by other authors.
SELECT title,
       author,
       pages,
       rating,
       rating_count,
       embedding <=> (SELECT embedding
                      FROM books
                      WHERE title = 'Dune'
                        AND embedding IS NOT NULL
                      ORDER BY id
                      LIMIT 1) AS distance
FROM books
WHERE embedding IS NOT NULL
  AND language = 'English'
  AND author NOT LIKE 'Frank Herbert%'
  AND pages BETWEEN 100 AND 350
  AND rating >= 4
  AND rating_count >= 10000
ORDER BY distance
LIMIT 10;
