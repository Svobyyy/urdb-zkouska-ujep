-- ODSTRANIM ROLE A USERS pred ukazkou

REVOKE r_cisnik FROM u_cisnik;
REVOKE r_manazer FROM u_manazer;

DROP USER IF EXISTS u_cisnik;
DROP USER IF EXISTS u_manazer;

ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES FROM r_cisnik;
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES FROM r_manazer;

DROP OWNED BY r_cisnik;
DROP OWNED BY r_manazer;

DROP ROLE IF EXISTS r_cisnik;
DROP ROLE IF EXISTS r_manazer;

-- vytvořím role

CREATE ROLE r_cisnik;

GRANT CONNECT ON DATABASE postgres TO r_cisnik;
GRANT USAGE ON SCHEMA public TO r_cisnik;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO r_cisnik;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES TO r_cisnik;

-- ROLE: MANAŽER (správa menu + slevy)

CREATE ROLE r_manazer;

GRANT CONNECT ON DATABASE postgres   TO r_manazer;
GRANT USAGE ON SCHEMA public TO r_manazer;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO r_manazer;

GRANT INSERT, UPDATE, DELETE ON
  jidlo,
  napoj,
  jidlo_kategorie,
  napoj_kategorie,
  sleva_jidlo
TO r_manazer;

GRANT INSERT, UPDATE, SELECT ON jidlo_cena_audit TO r_manazer;

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO r_manazer;

GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO r_manazer;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO r_manazer;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES TO r_manazer;


-- USERS


CREATE USER u_cisnik  LOGIN PASSWORD 'Cisnik123!';
CREATE USER u_manazer LOGIN PASSWORD 'Manazer123!';

GRANT r_cisnik  TO u_cisnik;
GRANT r_manazer TO u_manazer;

-- cisnik
SELECT current_user;

SELECT * FROM jidlo LIMIT 5;

UPDATE jidlo SET cena = cena + 1 WHERE id_jidlo = 1;  -- musí spadnout

-- MANAŽER

UPDATE jidlo SET cena = cena + 10 WHERE id_jidlo = 1; -- musí projít

INSERT INTO sleva_jidlo (id_jidlo, sleva_pct) VALUES (1, 15); -- musí projít

SELECT * FROM jidlo_cena_audit ORDER BY id_audit DESC LIMIT 5;