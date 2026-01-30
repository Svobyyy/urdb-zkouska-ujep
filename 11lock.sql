-- ve DVOU oknech Query Tool

-- SESSION A
BEGIN;
LOCK TABLE jidlo IN SHARE ROW EXCLUSIVE MODE;

-- SESSION B
BEGIN;
UPDATE jidlo SET cena = cena + 1 WHERE id_jidlo = 2;  -- bude čekat

-- SESSION A
COMMIT;

-- SESSION B
ROLLBACK;