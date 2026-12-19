= Rozšíření pgvector pro PostgreSQL

Podporu ukládání a porovnávání vektorů popsanou v předchozí kapitole lze do PostgreSQL doplnit rozšířením pgvector. To přidává datové typy pro vektory, operátory pro výpočet vzdálenosti či podobnosti a indexy pro přibližné hledání nejbližších sousedů @pgvectorPgvector087Opensource2026. Firma, která PostgreSQL již používá, tak může pracovat s vektory ve stejné databázi jako s ostatními daty své aplikace.

Po instalaci rozšíření na serveru se pgvector zapíná příkazem `CREATE EXTENSION vector` v každé databázi, ve které ho chceme používat @pgvectorPgvector087Opensource2026. Výpočet embeddingů přitom zůstává samostatným krokem: aplikace získá vektory z embeddingového modelu a uloží je do databáze, která mezi nimi následně vyhledává @kleppmannDesigningDataintensiveApplications2026[s. 147–149]. Technické údaje a ukázky v této práci se vztahují k PostgreSQL 19 a pgvectoru 0.8.7.

== Dokumenty a vektory v jedné databázi

Při vyhledávání dokumentů obvykle potřebujeme znát i jejich název, kategorii nebo stav zveřejnění. Tato data lze uložit do tabulky dokumentů a jednotlivé textové pasáže s embeddingy do navazující tabulky. Každá pasáž odkazuje na původní dokument. Pomocí `JOIN` lze obě tabulky propojit a k nalezenému textu získat také údaje o jeho zdroji.

Vektorové hledání pak může využívat běžné podmínky SQL. Filtr `WHERE` omezí hledání například na zveřejněné dokumenty určité kategorie a řazení podle vektorové vzdálenosti určí pořadí výsledků @pgvectorPgvector087Opensource2026[oddíl Filtering]. Aplikace tak může v jednom dotazu vyjádřit jak požadovanou podobnost, tak podmínky, které musí nalezené dokumenty splňovat.

Ve stejné databázi lze také využít plnotextové hledání a jeho výsledky spojit s výsledky vektorového hledání do společného pořadí. Tím vzniká hybridní vyhledávání @pgvectorPgvector087Opensource2026[oddíl Hybrid Search]. Společné uložení tedy umožňuje pracovat s textem, jeho vektorovou reprezentací i doprovodnými údaji bez nutnosti udržovat jejich kopii v samostatném vyhledávacím systému.

== Aktualizace textu a jeho vektorové reprezentace

Společné uložení je užitečné také při změnách dokumentů. Pokud se upraví text pasáže, musí se aktualizovat i její embedding, aby vyhledávání odpovídalo aktuálnímu obsahu. Aplikace může nejprve nechat vypočítat nový vektor a potom uložit text i vektor v jedné transakci. Transakce spojí několik zápisů do jedné operace, jejíž změny se po potvrzení zpřístupní společně @kleppmannDesigningDataintensiveApplications2026[s. 278 a 290–291]. Vyhledávací dotaz tak nemusí pracovat s novým textem a dosud neaktualizovaným vektorem.

Za přípravu odpovídajícího embeddingu ale nadále odpovídá aplikace. Společná databáze usnadňuje uložení souvisejících změn; jejich správné provedení musí být součástí postupu, kterým aplikace dokumenty aktualizuje.

== Výkon a omezení společného řešení

Uložení vektorů do stávající databáze znamená, že vektorové vyhledávání sdílí výpočetní prostředky s ostatními dotazy aplikace. Při návrhu je proto potřeba zohlednit počet a rozměr vektorů, četnost změn i souběh vyhledávání s běžnými databázovými operacemi. Dokumentace pgvectoru uvádí jako možnosti pro větší objemy dat úspornější reprezentace vektorů, navýšení paměti, procesorového výkonu a úložiště nebo rozdělení zátěže mezi více instancí @pgvectorPgvector087Opensource2026.

Samotný počet dokumentů neurčuje, kdy je nutné přejít na jiné řešení. Pro konkrétní aplikaci je vhodné měřit dobu odezvy, spotřebu prostředků a shodu přibližných výsledků s přesným hledáním @pgvectorPgvector087Opensource2026. Pokud má mít vyhledávání vlastní prostředky a být provozováno odděleně od hlavní databáze, lze zvážit samostatnou službu. 

Pro návrh řešení s pgvectorem je tak nejprve potřeba zvolit vhodný způsob uložení vektorů a poté způsob jejich vyhledávání. Následující kapitola se proto věnuje dostupným datovým typům, na které naváže popis indexů.
