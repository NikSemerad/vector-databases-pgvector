= Využívané indexy

Dotazy z předchozí kapitoly lze provést bez vektorového indexu, databáze porovná dotazový vektor se všemi vyhovujícími záznamy a vybere nejbližší výsledky. S rostoucím objemem dat však může být tento postup příliš pomalý. Pgvector proto nabízí dva indexy pro přibližné hledání nejbližších sousedů: HNSW a IVFFlat. Oba omezují množství prohledávaných dat, ale používají k tomu odlišné struktury @pgvectorPgvector087Opensource2026[oddíl Indexing].

== Rychlost hledání a přesnost výsledků

Použití přibližného indexu může změnit výběr výsledků. Pokud se některý blízký vektor nedostane mezi prohledané kandidáty, nebude ve výsledku, přestože by jej přesné hledání vrátilo. Rychlost proto potřebujeme hodnotit společně se shodou s přesným dotazem @pgvectorPgvector087Opensource2026[oddíly Indexing a Monitoring].

== HNSW: hledání ve vícevrstvém grafu

HNSW (_Hierarchical Navigable Small World_) propojuje vektory do několika vrstev grafu. Každý uzel představuje jeden vektor a hrany vedou k vybraným sousedům. Nejnižší vrstva obsahuje všechny uzly, zatímco vyšší vrstvy tvoří menší podmnožiny. Při vkládání se nejvyšší vrstva nového uzlu určuje náhodně. @malkovEfficientRobustApproximate2020

Vyhledávání začíná v nejvyšší vrstvě a přesouvá se po hranách k uzlům bližším dotazu. Jakmile na dané vrstvě nenajde bližšího souseda, sestoupí níže a pokračuje od nejlepšího dosud nalezeného uzlu. V nejnižší vrstvě prozkoumá širší množinu kandidátů a z ní vybere výsledky @malkovEfficientRobustApproximate2020. Horní vrstvy tak pomáhají najít vhodnou oblast grafu a spodní vrstva umožňuje podrobnější hledání v jejím okolí. Blízký vektor může chybět, pokud se k němu průchod nedostane.

Při tvorbě indexu se nastavuje zejména parametr `m`, který omezuje počet sousedských vazeb, a `ef_construction`, který určuje velikost seznamu kandidátů při stavbě grafu. Výchozí hodnoty jsou 16 a 64. Rozsah hledání při dotazu řídí `hnsw.ef_search`, jehož výchozí hodnota je 40. Vyšší hodnota rozšiřuje hledání a může zlepšit shodu s přesnými výsledky za cenu delšího dotazu @pgvectorPgvector087Opensource2026[oddíl HNSW].

Podle dokumentace nabízí HNSW lepší poměr rychlosti hledání a dosažené přesnosti než IVFFlat, jeho vytvoření však trvá déle a vyžaduje více paměti. Lze jej založit i nad prázdnou tabulkou, protože nepotřebuje předem vypočítat rozdělení dat do skupin @pgvectorPgvector087Opensource2026[oddíl HNSW].

Základní příkaz pro vytvoření indexu nad sloupcem `embedding` tabulky `books` při použití kosinové vzdálenosti:

#figure(
  [
  #set text(size: 9pt)
```sql
CREATE INDEX ON books USING hnsw (embedding vector_cosine_ops);
```
  ],
  kind: raw,
  supplement: [Výpis],
  caption: [Vytvoření indexu HNSW pro kosinovou vzdálenost.],
)

== IVFFlat: hledání ve skupinách vektorů

IVFFlat při vytváření indexu rozdělí vektory do skupin a pro každou určí střed. Ke každému středu patří seznam přiřazených vektorů. Při dotazu se nejprve vyhledají nejbližší středy a potom se porovnávají jednotlivé vektory jen ve vybraných seznamech @pgvectorPgvector087Opensource2026[oddíl IVFFlat]. Zkratka IVF znamená _inverted file_; část Flat označuje přímé porovnávání vektorů uvnitř těchto seznamů @kleppmannDesigningDataintensiveApplications2026[s. 148–149].

Přibližnost vzniká výběrem skupin. Dotazový vektor může ležet blízko hranice dvou skupin a jeho skutečně nejbližší soused může patřit do té, kterou hledání vynechá. Počet seznamů při vytváření indexu určuje parametr `lists`, počet seznamů prohledávaných při dotazu parametr `ivfflat.probes`. Jeho výchozí hodnota je jedna. Prohledání více seznamů zvyšuje šanci nalézt blízké vektory, ale vyžaduje více porovnání @pgvectorPgvector087Opensource2026[oddíl IVFFlat].

IVFFlat se oproti HNSW vytváří rychleji a má nižší paměťové nároky. Protože ale rozdělení do skupin vychází z uložených dat, je vhodné index vytvořit až po naplnění tabulky @pgvectorPgvector087Opensource2026[oddíl IVFFlat].

Základní příkaz pro vytvoření indexu nad sloupcem `embedding` tabulky `books` při použití kosinové vzdálenosti:

#figure(
  [
  #set text(size: 9pt)
```sql
CREATE INDEX ON books USING ivfflat (embedding vector_cosine_ops);
```
  ],
  kind: raw,
  supplement: [Výpis],
  caption: [Vytvoření indexu IVFFlat pro kosinovou vzdálenost.],
)

== Porovnání indexů na datech projektu

Skript `project/sql/03_indexes.sql` porovnává přesné hledání, IVFFlat a HNSW na stejném výběru zhruba 40 000 záznamů z tabulky `books`. Ve všech variantách hledá deset nejbližších popisů k popisu knihy _Dune_ podle kosinové vzdálenosti.