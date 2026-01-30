-- spojuje podstatne informace z vice tabulek, aby byly uzitecne pro prehled objednavek

CREATE OR REPLACE VIEW v_objednavka_prehlad AS
SELECT
  o.id_objednavka AS objednavka,
  o.datum,
  s.cislo_stolu AS stul,
  s.kapacita,
  (z.jmeno || ' ' || z.prijmeni) AS obsluha,
  p.nazev AS pozice,
  COALESCE(ft.polozek_jidla, 0) AS polozek_jidla,
  COALESCE(nt.polozek_napoju, 0) AS polozek_napoju,
  fn_cena_objednavky(o.id_objednavka) AS celkova_cena
FROM
  (SELECT id_objednavka, SUM(kus) AS polozek_jidla
   FROM jidlo_menu
   GROUP BY id_objednavka) ft
RIGHT JOIN objednavka o ON o.id_objednavka = ft.id_objednavka
INNER JOIN stul s ON s.cislo_stolu = o.cislo_stolu
LEFT JOIN zamestnanec z ON z.id_zamestnanec = o.id_zamestnanec
LEFT JOIN pozice_zam p ON p.id_pozice = z.id_pozice
LEFT JOIN (
  SELECT id_objednavka, SUM(kus) AS polozek_napoju
  FROM napoj_menu
  GROUP BY id_objednavka
) nt ON nt.id_objednavka = o.id_objednavka;

-- TEST: ukázat view
SELECT * FROM v_objednavka_prehlad ORDER BY objednavka LIMIT 10;
