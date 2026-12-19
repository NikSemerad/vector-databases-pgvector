= Měření vzdálenosti v pgvectoru

Po uložení embeddingů do databáze můžeme jejich podobnost vyhodnocovat přímo v SQL. Matematické principy z první kapitoly zde mají podobu operátorů, které pracují s dvojicí vektorů. Výsledek porovnání lze zobrazit jako sloupec dotazu a současně jej použít pro řazení záznamů.

== Operátory vzdálenosti a podobnosti

Pro vektory typu `vector` nabízí pgvector následující operátory odpovídající čtyřem dříve popsaným způsobům porovnání @pgvectorPgvector087Opensource2026[oddíly Querying a Distances]:

#figure(
  table(
    columns: (0.7fr, 1.8fr, 1.5fr),
    [Operátor], [Vrácená hodnota], [Pořadí nejbližších výsledků],
    [`<->`], [Euklidovská vzdálenost (L2)], [Od nejmenší hodnoty],
    [`<+>`], [Manhattanská vzdálenost (L1)], [Od nejmenší hodnoty],
    [`<=>`], [Kosinová vzdálenost], [Od nejmenší hodnoty],
    [`<#>`], [Záporný skalární součin], [Od nejmenší hodnoty],
  ),
  caption: [Operátory pro porovnání vektorů v pgvectoru @pgvectorPgvector087Opensource2026[oddíl Querying].],
)

U kosinového porovnání je důležité rozlišit podobnost od vzdálenosti. Zatímco v první kapitole jsme počítali kosinovou podobnost, operátor `<=>` vrací kosinovou vzdálenost, tedy $1-s_"cos"(x,y)$. Podobnost pro zobrazení výsledků proto získáme výrazem `1 - (embedding <=> dotaz)` @pgvectorPgvector087Opensource2026[oddíl Distances]. Pro řazení podle samotné vzdálenosti zůstává nejlepší výsledek ten s nejmenší hodnotou.

Také operátor `<#>` vyžaduje pozornost: jeho výsledkem je záporný skalární součin. Pgvector tím umožňuje hledat nejvyšší skalární součin pomocí vzestupného řazení, které používá při průchodu indexem. Pokud chceme zobrazit původní hodnotu skalárního součinu, změníme znaménko výsledku @pgvectorPgvector087Opensource2026[oddíly Getting Started a Distances].

== Porovnání více měr na stejných datech

Skript `project/sql/02_distances.sql` vypočítává všechny čtyři míry vůči popisu knihy _1984_. Společný tabulkový výraz `selected_title` nejprve vybere její uložený embedding. Hlavní dotaz jej pak porovná s embeddingy ostatních knih.

#figure(
  [
```sql
WITH selected_title AS (
    SELECT embedding
    FROM books
    WHERE title = '1984'
      AND embedding IS NOT NULL
    ORDER BY id
    LIMIT 1
)
SELECT b.title,
       b.embedding <=> t.embedding AS cosine_distance,
       b.embedding <-> t.embedding AS euclidean_distance,
       b.embedding <+> t.embedding AS manhattan_distance,
       -(b.embedding <#> t.embedding) AS inner_product
FROM books AS b
CROSS JOIN selected_title AS t
WHERE b.embedding IS NOT NULL
  AND b.title <> '1984'
ORDER BY cosine_distance
LIMIT 10;
```
  ],
  kind: raw,
  supplement: [Výpis],
  caption: [Porovnání čtyř měr vzdálenosti a podobnosti vůči popisu knihy _1984_.],
)

Výpis ukazuje různé hodnoty porovnání pro stejnou dvojici vektorů. Pořadí výsledků však určuje pouze `ORDER BY cosine_distance`: dotaz vrací deset nejbližších knih podle kosinové vzdálenosti a ostatní míry u nich pouze zobrazuje. Nejde tedy o čtyři samostatná hledání. Pokud bychom změnili způsob řazení, mohly by se změnit i vybrané knihy. Při řazení podle zobrazeného sloupce `inner_product` bychom na rozdíl od vzdáleností použili sestupné pořadí, protože obsahuje samotný skalární součin.

Následující tabulka uvádí prvních pět výsledků tohoto dotazu. Číselné hodnoty jsou zaokrouhleny na čtyři desetinná místa.

#figure(
  table(
    columns: (2.6fr, 1.15fr, 1.15fr, 1.15fr, 1.15fr),
    [Název knihy], [Kosinová vzdálenost], [Euklidovská (L2)], [Manhattanská (L1)], [Skalární součin],
    [The Ministry of Truth: The Biography of George Orwell's "1984"], [0,2163], [0,6577], [10,3594], [0,7837],
    [Animal Farm / 1984], [0,2844], [0,7542], [11,6208], [0,7156],
    [A Collection of Essays], [0,2904], [0,7621], [11,4564], [0,7096],
    [Keep the Aspidistra Flying], [0,2921], [0,7644], [11,7127], [0,7079],
    [Swastika Night], [0,3109], [0,7885], [12,2974], [0,6891],
  ),
  caption: [Prvních pět výsledků porovnání s popisem knihy _1984_ z výstupu skriptu. Pořadí určuje kosinová vzdálenost.],
)

Na těchto výsledcích je vidět, že různé míry nemusí vést ke stejnému pořadí: _A Collection of Essays_ má menší manhattanskou vzdálenost než _Animal Farm / 1984_, přesto je podle kosinové vzdálenosti až za ní.

== Porovnání uložených vektorů v SQL

Dotazovým vektorem nemusí být pouze embedding nově zadané otázky. Lze použít také vektor některého uloženého záznamu a hledat záznamy, které jsou mu blízké. To ukazuje skript `project/sql/04_most_similar.sql`, který vybírá deset knih s popisy nejbližšími popisu knihy _Harry Potter and the Sorcerer's Stone_ podle kosinové vzdálenosti.

#figure(
  [
```sql
SELECT title,
       author,
       embedding <=> (
           SELECT embedding
           FROM books
           WHERE title =
               'Harry Potter and the Sorcerer''s Stone'
             AND embedding IS NOT NULL
           ORDER BY id
           LIMIT 1
       ) AS distance
FROM books
WHERE embedding IS NOT NULL
  AND title <>
      'Harry Potter and the Sorcerer''s Stone'
ORDER BY distance
LIMIT 10;
```
  ],
  kind: raw,
  supplement: [Výpis],
  caption: [Vyhledání deseti popisů nejbližších vybrané knize podle kosinové vzdálenosti.],
)

Vnitřní dotaz nejprve získá embedding vybrané knihy. Podmínka `embedding IS NOT NULL` zajistí, že se použije záznam s vyplněným vektorem. Operátor `<=>` potom vypočítá kosinovou vzdálenost mezi tímto vektorem a vektory ostatních záznamů. Podmínky vnějšího dotazu vyřadí řádky bez embeddingu i knihy se stejným názvem, jako má hledaná předloha. `ORDER BY distance` seřadí výsledky od nejmenší vzdálenosti a `LIMIT 10` omezí jejich počet.

Tabulka zachycuje deset nalezených knih z výstupu dotazu. Vzdálenosti jsou opět zaokrouhleny na čtyři desetinná místa, pořadí odpovídá původním nezaokrouhleným hodnotám.

#figure(
  table(
    columns: (2.4fr, 1.8fr, 0.9fr),
    [Název knihy], [Autor], [Kosinová vzdálenost],
    [Harry Potter and the Prisoner of Azkaban], [J.K. Rowling, Mary GrandPré (Illustrator)], [0,2244],
    [Harry Potter and the Goblet of Fire], [J.K. Rowling, Mary GrandPré (Illustrator)], [0,2244],
    [James Potter and the Hall of Elders' Crossing], [G. Norman Lippert (Goodreads Author)], [0,2347],
    [Harry Potter and the Half-Blood Prince], [J.K. Rowling], [0,2395],
    [Harry Potter and the Order of the Phoenix], [J.K. Rowling, Mary GrandPré (Illustrator)], [0,2438],
  ),
  caption: [Výsledky hledání popisů podobných knize _Harry Potter and the Sorcerer's Stone_ podle kosinové vzdálenosti.],
)

Datový typ tak určuje podobu uloženého vektoru, zatímco operátor určuje způsob jeho porovnání. Pokud chceme hledání urychlit přibližným indexem, musí jeho nastavení odpovídat typu i operátoru použitému v dotazu. Těmto indexům se věnuje následující kapitola.
