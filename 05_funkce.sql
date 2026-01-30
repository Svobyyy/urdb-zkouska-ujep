-- 05_function.sql
-- funkce: celková cena objednávky (jídlo se slevou + nápoje)

CREATE OR REPLACE FUNCTION fn_cena_objednavky(p_id_objednavka INT)
RETURNS numeric
LANGUAGE plpgsql
AS $$
DECLARE
  v_suma_jidlo numeric := 0;
  v_suma_napoj numeric := 0;
BEGIN
  SELECT COALESCE(SUM(
    jm.kus * j.cena *
    (1 - COALESCE(sd.max_sleva, 0) / 100.0)
  ),0)
  INTO v_suma_jidlo
  FROM jidlo_menu jm
  JOIN jidlo j ON j.id_jidlo = jm.id_jidlo
  LEFT JOIN LATERAL (
    SELECT MAX(sleva_pct) AS max_sleva
    FROM sleva_jidlo s
    WHERE s.id_jidlo = j.id_jidlo
      AND now() >= s.platnost_od
      AND (s.platnost_do IS NULL OR now() <= s.platnost_do)
  ) sd ON true
  WHERE jm.id_objednavka = p_id_objednavka;

  SELECT COALESCE(SUM(nm.kus * n.cena),0)
  INTO v_suma_napoj
  FROM napoj_menu nm
  JOIN napoj n ON n.id_napoj = nm.id_napoj
  WHERE nm.id_objednavka = p_id_objednavka;

  RETURN ROUND(v_suma_jidlo + v_suma_napoj, 2);
END;
$$;

-- TEST: 5 objednávek s cenou
SELECT id_objednavka, fn_cena_objednavky(id_objednavka) AS cena
FROM objednavka
ORDER BY id_objednavka
LIMIT 5;
