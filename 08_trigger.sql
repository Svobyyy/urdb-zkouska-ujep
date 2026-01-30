-- trigger: log změny ceny do audit tabulky
-- Když někdo změní cenu jídla, trigger automaticky zapíše do audit tabulky

CREATE OR REPLACE FUNCTION tg_jidlo_cena_audit()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.cena IS DISTINCT FROM OLD.cena THEN
    INSERT INTO jidlo_cena_audit (id_jidlo, old_cena, new_cena, zmena_kdy, zmena_kdo)
    VALUES (OLD.id_jidlo, OLD.cena, NEW.cena, now(), current_user);
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tr_jidlo_cena_audit ON jidlo;

CREATE TRIGGER tr_jidlo_cena_audit
AFTER UPDATE OF cena ON jidlo
FOR EACH ROW
EXECUTE FUNCTION tg_jidlo_cena_audit();

-- TEST: změna ceny -> audit
UPDATE jidlo SET cena = cena + 1 WHERE id_jidlo = 1;
SELECT * FROM jidlo_cena_audit ORDER BY id_audit DESC LIMIT 5;
