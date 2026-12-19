= Vektorové databáze

Vektorová databáze umožňuje ukládat vektory a vyhledávat mezi nimi ty, které jsou nejblíže zadanému dotazovému vektoru @borwankarVectorDatabasesPractical2026[s. 2–3]. Vektor je uspořádaná posloupnost čísel, kterou si lze představit jako souřadnice bodu v prostoru. Při hledání tedy porovnáváme polohu bodu představujícího dotaz s polohou uložených bodů.

Aby se tento princip dal využít například při práci s textem, potřebujeme texty nejprve převést na vektory. Převod musí zachovat vztahy, podle kterých chceme texty vyhledávat: podobným textům by měly odpovídat blízké vektory @kleppmannDesigningDataintensiveApplications2026[s. 147–148]. K uloženému vektoru pak může patřit samotný text nebo odkaz na něj, aby aplikace mohla nalezený výsledek zobrazit čtenáři.

Fungování vektorového vyhledávání tak stojí na dvou souvisejících otázkách: jak získat vhodnou číselnou reprezentaci dat a jak určit, které reprezentace jsou si blízké.

== Jak vzniká vektorová reprezentace

Vektor nemusí být vždy výstupem naučeného modelu. Lze jej sestavit i přímo z vlastností uložených v databázi. V katalogu vín bychom například mohli jako souřadnice použít číselně vyjádřené složky chuti a cenu. Před porovnáváním by bylo vhodné upravit měřítka těchto hodnot, aby například cena v korunách nepřevážila nad hodnocením chuti na malé číselné stupnici. Zemi původu bychom mohli ponechat jako filtr nebo ji vhodně zakódovat. Pouhé přiřazení čísel zemím by totiž vytvářelo umělé vzdálenosti mezi nimi.

Pokud zvolíme jen několik číselných vlastností, získáme vektor s malým počtem souřadnic. Jeho porovnání vyžaduje méně výpočtů než porovnání vektorů se stovkami či tisíci souřadnic. U menšího katalogu proto může stačit projít všechny záznamy bez speciálního vektorového indexu.

U textů potřebujeme získat číselnou reprezentaci jejich obsahu. K tomu slouží modely vytvářející _embeddingy_, jejichž cílem je zachytit vztahy původního objektu k jiným objektům pomocí polohy ve vektorovém prostoru @kleppmannDesigningDataintensiveApplications2026[s. 147–148]. U textu může jít o vztahy mezi jednotlivými slovy i mezi delšími úseky, například větami.

Známým příkladem tvorby embeddingů slov je Word2Vec, představený Tomášem Mikolovem a jeho spoluautory v roce 2013 @mikolovEfficientEstimationWord2013. Dnešní embedding modely často fungují na základě velkých jazykových modelů a jsou multimodální – dokáží zpracovat nejen jednotlivá slova, ale i delší texty, obrázky nebo zvuk. 

Příprava dokumentů pro hledání proto začíná volbou textových úseků, které chceme vracet jako výsledky. Delší dokument lze rozdělit na pasáže a pro každou vytvořit vlastní embedding @borwankarVectorDatabasesPractical2026[s. 27].

Vektory uložených pasáží lze vypočítat předem. Když uživatel zadá otázku, aplikace vytvoří její embedding a vyhledá nejbližší uložené vektory @kleppmannDesigningDataintensiveApplications2026[s. 147–149]. Dotaz i pasáže přitom musí být převedeny do společného vektorového prostoru. Nestačí, že mají stejný počet souřadnic, pokud tyto souřadnice u různých modelů vyjadřují odlišné vztahy. Při změně textu pasáže je také potřeba aktualizovat její embedding, aby vyhledávání pracovalo s reprezentací aktuálního obsahu.

== Měření vzdálenosti a podobnosti

Samotné převedení textu na vektor ještě neurčuje pořadí výsledků. Potřebujeme také pravidlo, podle kterého dva vektory porovnáme. Při použití vzdálenosti hledáme nejmenší hodnoty, při použití podobnosti naopak největší @borwankarVectorDatabasesPractical2026[s. 56–57]. Následující čtyři způsoby porovnání používají různá pravidla pro výpočet vzdálenosti či podobnosti. Ve vzorcích označme dva stejně dlouhé vektory $x$ a $y$, jejich souřadnice $x_i$ a $y_i$ a počet souřadnic $d$.

#block(sticky: true)[
  *Euklidovská vzdálenost* odpovídá délce úsečky mezi dvěma body. Sečteme druhé mocniny rozdílů odpovídajících souřadnic a výsledek odmocníme @borwankarVectorDatabasesPractical2026[s. 56]:
]

$ d_(x,y) = sqrt(sum_(i=1)^d (x_i-y_i)^2). $

Stejné vektory mají vzdálenost nula. Dva vektory, které ukazují stejným směrem, ale mají různou délku, mohou mít koncové body daleko od sebe. Euklidovská vzdálenost tedy zohledňuje i rozdíl v jejich délce.

#block(sticky: true)[
  *Manhattanská vzdálenost*, označovaná také jako L1, se vypočítá součtem absolutních rozdílů odpovídajících souřadnic.
]

$ d_1(x,y) = sum_(i=1)^d abs(x_i-y_i). $

Ve dvou rozměrech si ji lze představit jako délku cesty po pravoúhlé síti ulic: mezi body se pohybujeme ve směru jednotlivých os. Například pro body $(0,0)$ a $(3,4)$ vyjde manhattanská vzdálenost $3+4=7$, zatímco euklidovská vzdálenost po přímé spojnici je $sqrt(3^2+4^2)=5$.

#block(sticky: true)[
  *Skalární součin* získáme součtem součinů odpovídajících souřadnic @borwankarVectorDatabasesPractical2026[s. 57]:
]

$ x dot y = sum_(i=1)^d x_i y_i. $

Při vyhledávání podle skalárního součinu upřednostňujeme vyšší hodnoty. I zde záleží na délce vektorů: pokud dva kandidáti ukazují stejným směrem jako dotazový vektor, vyšší hodnotu získá delší z nich.

*Kosinová podobnost* vliv délky odstraňuje tím, že skalární součin vydělí součinem délek obou vektorů. Výsledek pak závisí na úhlu mezi nimi @borwankarVectorDatabasesPractical2026[s. 56–57]:

$ s_"cos"(x,y) = (x dot y)/(norm(x) norm(y)), quad norm(x) = sqrt(sum_(i=1)^d x_i^2). $

Hodnota $1$ označuje stejný směr, $0$ pravý úhel a $-1$ opačný směr. Pro nulový vektor nelze kosinovou podobnost spočítat, protože ve jmenovateli by byla nula. Pokud každý nenulový vektor předem vydělíme jeho délkou, získáme vektory o délce jedna. Této úpravě se říká normalizace. Ze vzorce je vidět, že u takto upravených vektorů vyjde skalární součin stejně jako kosinová podobnost.

== Využití vektorového vyhledávání

Dosud popsaný postup převádí hledání v datech na porovnávání vektorů. Podle toho, co vektory představují a jak aplikace nalezené výsledky zpracuje, jej lze využít k vyhledávání textů, přípravě podkladů pro jazykový model nebo výběru doporučení.

=== Sémantické vyhledávání

Sémantické vyhledávání hledá informace podle významu dotazu @borwankarVectorDatabasesPractical2026[s. 3–4]. Embeddingy zde slouží k zachycení významových vztahů mezi texty, takže se při porovnání nemusíme omezovat na shodu použitých slov.

=== Podklady pro jazykové modely a agenty

Nalezené pasáže nemusí aplikace pouze zobrazit. Může je také předat jazykovému modelu, který je využije při sestavování odpovědi. Toto propojení vyhledávání a generování textu se označuje jako RAG (_retrieval-augmented generation_) @huyenAIEngineeringBuilding2024[s. 253].

Pokud otázka vyžaduje více dílčích hledání, může aplikace vyhledávání zpřístupnit agentovi jako nástroj. Agent podle průběžných výsledků rozhoduje, zda dotaz upřesní nebo prohledá další zdroj.

=== Doporučovací systémy

U doporučování nemusí být vstupem otázka zadaná uživatelem. Jeho úlohu může převzít vektor představující uživatele a jeho dosavadní chování, který systém porovná s vektory nabízených položek.

Takový postup popisují autoři doporučovacího systému YouTube z roku 2016: z historie uživatele získají jeho reprezentaci a hledáním nejbližších sousedů podle skalárního součinu vyberou kandidátní videa @covingtonDeepNeuralNetworks2016[§ 3.1].
Vektorové hledání zde zužuje velkou nabídku na menší množinu položek, se kterou systém dále pracuje.

== Datové typy a indexy pro práci s vektory

Uvedená využití vycházejí ze stejného základu: uložit vektory, porovnat je s dotazem a vrátit nejbližší výsledky. Databáze proto potřebuje datový typ pro jejich uložení a operace, kterými lze vektory porovnávat v dotazech.

Co se týče datového typu, embeddingy jsou vektory celých nebo floating point čísel. Počet souřadnic závisí na využitém embedding modelu. Například model od OpenAI `text-embedding-3-small` produkuje vektory se 1536 souřadnicemi, `text-embedding-3-large` poté s 3072 @VectorEmbeddingsOpenAI.

S rostoucím počtem záznamů pak záleží také na tom, kolik práce vyhledání výsledků vyžaduje. Přesné hledání $k$ nejbližších sousedů lze provést výpočtem vzdálenosti ke každému vyhovujícímu záznamu (_Flat Indexes_) @kleppmannDesigningDataintensiveApplications2026[s. 148]. U $N$ záznamů po $d$ souřadnicích vyžaduje samotný výpočet euklidovských vzdáleností práci úměrnou $N d$. U malého souboru dat může být tento přímý průchod dostačující.

Pokud je však procházení všech záznamů příliš pomalé, lze použít index pro _přibližné hledání nejbližších sousedů_ (ANN, _approximate nearest neighbor search_). Index omezí hledání na slibnější kandidáty, ale může při tom vynechat některý ze skutečně nejbližších záznamů @kleppmannDesigningDataintensiveApplications2026[s. 148–149]. Při jeho použití tak vedle rychlosti sledujeme i to, jak se výsledky liší od přesného hledání.

Na tyto požadavky navazuje rozšíření pgvector pro PostgreSQL. Následující kapitoly představí jeho zapojení do relační databáze, datové typy a indexy, které pro práci s vektory nabízí.
