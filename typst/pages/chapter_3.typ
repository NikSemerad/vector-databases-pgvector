= Datové typy

Při ukládání vektorů potřebujeme zvolit datový typ, který odpovídá jejich podobě a požadované přesnosti. Rozhodnutí ovlivňuje velikost uložených dat i možnosti jejich indexování. Pgvector nabízí typy `vector`, `halfvec` a `sparsevec`, pro binární vektory využívá typ `bit`, který je součástí PostgreSQL @pgvectorPgvector087Opensource2026[oddíly Reference a Binary Vectors]. Nejprve si vysvětlíme rozdíly mezi těmito způsoby uložení a potom jejich použití ukážeme na SQL skriptech z praktické části projektu.

== Husté vektory a přesnost souřadnic

Pro textové embeddingy lze použít typ `vector`, který ukládá každou souřadnici jako 32bitové číslo s plovoucí desetinnou čárkou @pgvectorPgvector087Opensource2026[oddíl Vector Type]. Jde o hustý zápis, v uložené hodnotě má místo každá souřadnice, včetně nulových. Deklarací `vector(384)` navíc určíme, že vektory ve sloupci musí mít právě 384 souřadnic @pgvectorPgvector087Opensource2026[oddíl Getting Started]. Tento počet musí odpovídat výstupu použitého embeddingového modelu.

Pokud chceme snížit nároky na místo, nabízí pgvector typ `halfvec`. Jeho zápis je rovněž hustý, ale na jednu souřadnici používá 16 bitů, tedy nižší přesnost než `vector` @pgvectorPgvector087Opensource2026[oddíl Halfvec Type]. Rozdíl lze vyjádřit i číselně: pro $d$ souřadnic zabírá hodnota typu `vector` $4d+8$ bajtů a hodnota typu `halfvec` $2d+8$ bajtů @pgvectorPgvector087Opensource2026[oddíl Reference]. U vektoru s 384 souřadnicemi jde o 1 544 a 776 bajtů. Tato čísla popisují samotnou hodnotu.

Úspornější reprezentaci přitom nemusíme používat pro celý sloupec. Pgvector dovoluje uchovat původní hodnoty jako `vector` a pro index je přetypovat na `halfvec` @pgvectorPgvector087Opensource2026[oddíl Half-Precision Indexing]. Volbu přesnosti uložených dat tak lze oddělit od volby přesnosti použité v indexu.

== Řídké a binární vektory

Hustý zápis ukládá všechny souřadnice, což nemusí být výhodné, pokud většinu z nich tvoří nuly. Pro taková data slouží typ `sparsevec`, který uchovává nenulové hodnoty a jejich pozice spolu s celkovým počtem rozměrů @pgvectorPgvector087Opensource2026[oddíl Sparse Vectors]. Pozice se číslují od jedné. Zápis `'{1:2,5:4}/5'` proto představuje pětisložkový vektor $(2,0,0,0,4)$: uvedeny jsou jen hodnoty na první a páté pozici.

Další možností jsou binární vektory, jejichž souřadnice tvoří pouze nuly a jedničky. Pro ně se používá typ PostgreSQL `bit`. Pgvector k němu přidává operátory pro porovnávání, například Hammingovu vzdálenost, která počítá rozdílné pozice dvou stejně dlouhých bitových řetězců @pgvectorPgvector087Opensource2026[oddíly Binary Vectors a Bit Operators]. Řetězce `10110` a `10000` se například liší na dvou pozicích, takže jejich Hammingova vzdálenost je 2.

== Omezení uložení a indexování

Při výběru typu je potřeba rozlišit, jak velký vektor lze uložit do sloupce a jak velký vektor podporuje zvolený index. Samotný typ `vector` dovoluje až 16 000 souřadnic @pgvectorPgvector087Opensource2026[oddíl Vector Type]. Přibližné indexy HNSW a IVFFlat však u tohoto typu podporují nejvýše 2 000 souřadnic. U ostatních typů se limity liší, jak ukazuje následující tabulka.

#figure(
  table(
    columns: (0.83fr, 1.65fr, 1.35fr, 1.35fr),
    [Typ], [Uložené složky], [Limit HNSW], [Limit IVFFlat],
    [vector], [Husté, 32 bitů], [2 000 rozměrů], [2 000 rozměrů],
    [halfvec], [Husté, 16 bitů], [4 000 rozměrů], [4 000 rozměrů],
    [sparsevec], [Nenulové hodnoty a jejich pozice],
    [1 000 nenulových složek], [Bez podpory],
    [bit], [Jeden bit na složku], [64 000 rozměrů], [64 000 rozměrů],
  ),
  caption: [Omezení indexů pro jednotlivé typy v pgvectoru 0.8.7 @pgvectorPgvector087Opensource2026[oddíly HNSW a IVFFlat].],
)

Počet souřadnic proto nestačí zkontrolovat pouze při vytváření tabulky. Pokud plánujeme přibližné hledání, musí zvolený datový typ a rozměr vyhovovat i zamýšlenému indexu.

== Uložení embeddingů v praktické ukázce

Praktická část projektu pracuje s databází knih. Skript `project/sql/01_schema.sql` zapíná pgvector a vytváří dvě tabulky. V tabulce `books` se spolu s názvem, autorem a dalšími údaji ukládá popis ve sloupci `description` a jeho embedding ve sloupci `embedding`. Tabulka `search_queries` uchovává texty vyhledávacích dotazů a jejich vektory. Oba vektorové sloupce používají stejný typ `vector(384)`.

#figure(
  [
```sql
CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS books (
    id           SERIAL PRIMARY KEY,
    title        TEXT,
    author       TEXT,
    description  TEXT,
    language     TEXT,
    rating       REAL,
    rating_count INTEGER,
    pages        INTEGER,
    embedding    VECTOR(384)
);

CREATE TABLE IF NOT EXISTS search_queries (
    id        SERIAL PRIMARY KEY,
    prompt    TEXT UNIQUE,
    embedding VECTOR(384)
);
```
  ],
  kind: raw,
  supplement: [Výpis],
  caption: [Vytvoření tabulek pro knihy a vyhledávací dotazy s embeddingy.],
)

Schéma tedy připravuje místo pro vektory, ale samo je nevypočítává. Ty doplňují skripty v Pythonu: z popisů získají embeddingy a zapíší je do odpovídajících řádků. Pro tuto tabulku musí mít výstup modelu 384 souřadnic. Při jiném počtu souřadnic by bylo potřeba upravit také deklaraci sloupce.

Datový typ a rozměr vektoru určují, jak embedding uložíme. Následující kapitola ukáže, jak uložené vektory porovnávat pomocí operátorů pgvectoru a jak podle výsledků sestavit vyhledávací dotaz.
