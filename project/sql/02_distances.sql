-- Compare four measures on the ten closest books to 1984 by cosine distance.
WITH selected_title AS (SELECT embedding
                        FROM books
                        WHERE title = '1984'
                          AND embedding IS NOT NULL
                        ORDER BY id
                        LIMIT 1)
SELECT books.title,
       books.embedding <=> selected_title.embedding    AS cosine_distance,
       books.embedding <-> selected_title.embedding    AS euclidean_distance,
       books.embedding <+> selected_title.embedding    AS manhattan_distance,
       -(books.embedding <#> selected_title.embedding) AS inner_product
FROM books
         CROSS JOIN selected_title
WHERE books.embedding IS NOT NULL
  AND books.title <> '1984'
ORDER BY cosine_distance
LIMIT 10;
