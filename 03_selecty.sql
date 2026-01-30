-- 03_selects.sql
-- 4 povinné SELECTy

-- 1) průměrný počet záznamů na tabulku
WITH tab AS (
  SELECT table_schema, table_name
  FROM information_schema.tables
  WHERE table_type = 'BASE TABLE'
    AND table_schema = current_schema()
),
cnt AS (
  SELECT
    (xpath('/row/count/text()',
      query_to_xml(
        format('SELECT count(*) AS count FROM %I.%I', table_schema, table_name),
        false, true, ''
      )
    ))[1]::text::int AS pocet_radku
  FROM tab
)
SELECT AVG(pocet_radku)::numeric(10,2) AS prumer_radku_na_tabulku
FROM cnt;

-- 2) vybere jidla, ktera jsou drazsi nez prumerna cena v jejich kategorii
SELECT j.id_jidlo, j.nazev, j.cena, jk.typ AS kategorie
FROM jidlo j
JOIN jidlo_kategorie jk ON jk.id_kategorie = j.id_kategorie
WHERE j.cena >
  (SELECT AVG(j2.cena)
   FROM jidlo j2
   WHERE j2.id_kategorie = j.id_kategorie)
ORDER BY jk.typ, j.cena DESC;

-- 3) analytická funkce + GROUP BY. pořadí kategorií podle počtu jídel 
SELECT
  jk.typ AS kategorie,
  COUNT(j.id_jidlo) AS pocet_jidel,
  RANK() OVER (ORDER BY COUNT(j.id_jidlo) DESC) AS poradi
FROM jidlo_kategorie jk
LEFT JOIN jidlo j ON j.id_kategorie = jk.id_kategorie
GROUP BY jk.typ
ORDER BY poradi, kategorie;

-- 4)  projde strom kategorii jidla_kategorie podle parent_id a vytvori cestu (napr. "Hlavni jidla > Testoviny")
WITH RECURSIVE kat AS (
  SELECT id_kategorie, typ, parent_id, 0 AS lvl, typ::text AS cesta
  FROM jidlo_kategorie
  WHERE parent_id IS NULL
  UNION ALL
  SELECT k.id_kategorie, k.typ, k.parent_id, kat.lvl + 1,
         kat.cesta || ' > ' || k.typ
  FROM jidlo_kategorie k
  JOIN kat ON kat.id_kategorie = k.parent_id
)
SELECT lvl, id_kategorie, typ, parent_id, cesta
FROM kat
ORDER BY cesta;

