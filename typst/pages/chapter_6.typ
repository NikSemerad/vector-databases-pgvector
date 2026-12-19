= Praktické ukázky

Předchozí kapitoly představily ukládání vektorů, jejich porovnávání a indexování. Následující ukázky tyto možnosti využívají při hledání knih podle popisu, odhalování možných duplicit a sestavování dotazového vektoru z více vstupů. Vycházejí ze SQL skriptů projektu a z jejich výsledků.

== Vyhledávání přirozeným jazykem

Uživatel nemusí znát název knihy ani vybírat předlohu z databáze. Může vlastními slovy popsat, co hledá. Skript `project/scripts/generate_queries.py` převede takový dotaz stejným embeddingovým modelem jako popisy knih a uloží text i vektor do tabulky `search_queries`. Skript `project/sql/08_natural_language.sql` potom porovná tento vektor s embeddingy knih.

Dotaz nejprve vybere dvacet nejbližších popisů podle kosinové vzdálenosti. Z nich následně vrátí pět knih s nejvyšším počtem hodnocení. Výsledné pořadí tedy zohledňuje také tento údaj, nikoli pouze vektorovou podobnost. Následující výpis zachovává způsob výběru a zobrazuje jen text dotazu a název knihy.

#figure(
  [
```sql
SELECT q.prompt, match.title
FROM search_queries q
CROSS JOIN LATERAL (
    SELECT *
    FROM (
        SELECT title,
               embedding <=> q.embedding AS distance,
               rating_count
        FROM books
        WHERE embedding IS NOT NULL
        ORDER BY distance
        LIMIT 20
    ) AS candidates
    ORDER BY rating_count DESC
    LIMIT 5
) AS match
ORDER BY q.prompt, rating_count DESC, match.distance;
```
  ],
  kind: raw,
  supplement: [Výpis],
  caption: [Vyhledávání podle textového dotazu s následným výběrem podle počtu hodnocení.],
)

Pro dotaz „A detective investigates a murder on a train.“ vznikl následující výběr:

#figure(
  table(
    columns: (1.3fr, 2fr),
    [Dotaz], [Název knihy],
    table.cell(rowspan: 5)[A detective investigates a murder on a train.],
    [Murder on the Orient Express],
    [The Kind Worth Killing],
    [4:50 from Paddington],
    [Police],
    [The Suspicions of Mr. Whicher],
  ),
  caption: [Výsledky hledání přirozeným jazykem s následným výběrem podle počtu hodnocení.],
)

Výběr obsahuje například _Murder on the Orient Express_, přestože její název není v dotazu uveden. Tabulka ale sama o sobě nedokládá, že každý vrácený popis splňuje všechny části zadání. Ukazuje výsledky kombinace vektorového hledání a následného řazení podle počtu hodnocení.

== Hledání možných duplicit

Podobnost lze využít také při kontrole dat. Skript `project/sql/07_duplicates.sql` pro každý záznam vyhledá tři nejbližší vektory a mezi nalezenými dvojicemi ponechá ty s kosinovou vzdáleností nejvýše 0,01, tedy s podobností alespoň 0,99. Při hledání používá index HNSW. Podmínka `a.id < b.id` vyřadí porovnání záznamu se sebou samým a zabrání tomu, aby se stejná dvojice zobrazila v opačném pořadí.

#figure(
  [
```sql
SELECT a.title AS first_title,
       b.title AS second_title,
       1 - b.distance AS cosine_similarity,
       a.description = b.description AS identical_text
FROM books a
CROSS JOIN LATERAL (
    SELECT b.id, b.title, b.description,
           b.embedding <=> a.embedding AS distance
    FROM books b
    WHERE b.embedding IS NOT NULL
    ORDER BY b.embedding <=> a.embedding
    LIMIT 3
) b
WHERE a.embedding IS NOT NULL
  AND a.id < b.id
  AND b.distance <= 0.01
ORDER BY identical_text, cosine_similarity DESC,
         a.id, b.id
LIMIT 5;
```
  ],
  kind: raw,
  supplement: [Výpis],
  caption: [Vyhledání dvojic s kosinovou podobností alespoň 0,99.],
)

#figure(
  table(
    columns: (2.1fr, 2.1fr, 0.8fr, 0.9fr),
    [První název], [Druhý název], [Kosinová podobnost], [Shodný text],
    [The Way of Kings], [The Way of Kings], [1], [Ne],
    [Asyri: The Wrath of the Fire Stone], [The Wrath of the Fire Stone (Asyri, \#1)], [1], [Ne],
    [Spiritus Mundi], [Spiritus Mundi - The Romance], [1], [Ne],
    [God made my Butt Big], [Where are my socks?], [1], [Ne],
    [The Complete Works: The Revised Oxford Translation, Vol. 1], [The Complete Works of Aristotle: The Revised Oxford Translation, Volume 2], [1], [Ne],
  ),
  caption: [Pět dvojic s vysokou vektorovou podobností určených k další kontrole.],
)

U všech pěti dvojic má vrácená kosinová podobnost hodnotu 1, ale texty popisů se neshodují. Ani vysoká podobnost tedy sama o sobě nepotvrzuje duplicitu. Výsledky navíc zahrnují i dvojici označenou jako první a druhý svazek stejného díla. Před případným slučováním záznamů je proto nutné posoudit původní údaje. Protože skript prohledává jen omezený počet sousedů pomocí přibližného indexu, nejde ani o úplný seznam všech možných duplicit.

== Kombinování vektorů

Předchozí ukázky získávaly dotazový vektor přímo z jednoho textu. Skript `project/sql/06_blend.sql` místo toho sestaví nový vektor odečtením dvou již uložených embeddingů. Jako první použije vektor popisu knihy _The Martian_ a jako druhý vektor textu „Science fiction“ z tabulky `search_queries`. Záměrem je hledat podobné knihy s potlačením tohoto tématu.

#figure(
  [
```sql
WITH seeds AS (
    SELECT (
        SELECT embedding
        FROM books
        WHERE title = 'The Martian'
          AND embedding IS NOT NULL
        ORDER BY id
        LIMIT 1
    ) AS a,
    (
        SELECT embedding
        FROM search_queries
        WHERE prompt = 'Science fiction'
          AND embedding IS NOT NULL
        ORDER BY id
        LIMIT 1
    ) AS b
)
SELECT title, author, embedding <=> (a - b) AS distance
FROM books
CROSS JOIN seeds
WHERE embedding IS NOT NULL
  AND title NOT IN ('The Martian')
ORDER BY distance
LIMIT 5;
```
  ],
  kind: raw,
  supplement: [Výpis],
  caption: [Vyhledávání podle rozdílu vektoru popisu knihy a vektoru tématu.],
)

#figure(
  table(
    columns: (1.8fr, 2fr, 0.9fr),
    [Název knihy], [Autor], [Kosinová vzdálenost],
    [Wasted], [Mark Johnson], [0,7662],
    [The Death: Quarantine], [John W. Vance, G. Michael Hopf (Goodreads Author) (Foreword)], [0,7828],
    [Killing Mr. Griffin], [Lois Duncan], [0,7944],
    [Dick Francis's Bloodline], [Felix Francis (Goodreads Author)], [0,7961],
    [An Unsuitable Job for a Woman], [P.D. James], [0,8055],
  ),
  caption: [Výsledky hledání podle rozdílu vektoru popisu knihy _The Martian_ a vektoru textu „Science fiction“.],
)

Jde o experiment s vektorovou reprezentací, nikoli o spolehlivý filtr žánru. Odečtení embeddingu nezaručuje, že výsledky nebudou obsahovat science fiction ani že zachovají ostatní vlastnosti původní knihy.

#pagebreak()
= Závěr

Rozšíření pgvector umožňuje propojit běžná relační data s vektorovým vyhledáváním přímo v PostgreSQL. Výběr datového typu, způsobu porovnání a indexu přitom ovlivňuje nároky na uložení, rychlost hledání i podobu výsledků. Přibližné indexy HNSW a IVFFlat mohou hledání urychlit, jejich nastavení je však potřeba ověřit na konkrétních datech. Praktické ukázky předvedly hledání podle přirozeně formulovaného dotazu, výběr možných duplicit a kombinování vektorů.
