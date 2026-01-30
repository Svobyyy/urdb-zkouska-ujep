-- "všechno nebo nic"

-- TRANSACTION A: COMMIT
SELECT COUNT(*) AS pred FROM sleva_jidlo;

BEGIN;
CALL sp_generuj_slevy_jidla(6, 20, 3);
COMMIT;

SELECT COUNT(*) AS po FROM sleva_jidlo;



-- TRANSACTION B: ROLLBACK (schválně chyba)
SELECT COUNT(*) AS pred FROM sleva_jidlo;

BEGIN;
CALL sp_generuj_slevy_jidla(6, 150, 3);  -- musí vyhodit chybu (RAISE EXCEPTION)
COMMIT; -- nedojde sem

ROLLBACK;

SELECT COUNT(*) AS po FROM sleva_jidlo;
SELECT * FROM sleva_jidlo ORDER BY id_sleva DESC LIMIT 10;
