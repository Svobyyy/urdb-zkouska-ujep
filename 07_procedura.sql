-- procedura: procedura + cursor + exception
-- generuje nahodne slevy pro jidla z vybrane kategorie.

CREATE OR REPLACE PROCEDURE sp_generuj_slevy_jidla(
  p_id_kategorie INT,
  p_sleva_pct INT,
  p_pocet INT
)
LANGUAGE plpgsql
AS $$
DECLARE
  v_id_jidlo INT;
  cur CURSOR FOR
    SELECT id_jidlo
    FROM jidlo
    WHERE id_kategorie = p_id_kategorie
    ORDER BY random()
    LIMIT p_pocet;
BEGIN
  IF p_sleva_pct < 1 OR p_sleva_pct > 90 THEN
    RAISE EXCEPTION 'sleva_pct musí být 1..90 (dostal jsem %)', p_sleva_pct;
  END IF;

  OPEN cur;
  LOOP
    FETCH cur INTO v_id_jidlo;
    EXIT WHEN NOT FOUND;

    BEGIN
      INSERT INTO sleva_jidlo (id_jidlo, sleva_pct, platnost_od, platnost_do, vytvoreno)
      VALUES (v_id_jidlo, p_sleva_pct, now(), now() + interval '7 days', now());
    EXCEPTION
      WHEN others THEN
        RAISE;
    END;
  END LOOP;
  CLOSE cur;
END;
$$;

-- TEST 1: úspěšná transakce
CALL sp_generuj_slevy_jidla(6, 20, 3);

SELECT * FROM sleva_jidlo ORDER BY id_sleva DESC LIMIT 10;

-- TEST 2: chyba 
CALL sp_generuj_slevy_jidla(6, 150, 3);