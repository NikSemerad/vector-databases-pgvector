-- Find the ten closest descriptions to the first Harry Potter book by cosine distance.
SELECT title,
       author,
       embedding <=> (SELECT embedding
                      FROM books
                      WHERE title = 'Harry Potter and the Sorcerer''s Stone'
                        AND embedding IS NOT NULL
                      ORDER BY id
                      LIMIT 1) AS distance
FROM books
WHERE embedding IS NOT NULL
  AND title <> 'Harry Potter and the Sorcerer''s Stone'
ORDER BY distance
LIMIT 10;
