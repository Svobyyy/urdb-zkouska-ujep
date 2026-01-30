DROP TABLE IF EXISTS Jidlo_cena_audit CASCADE;
DROP TABLE IF EXISTS Sleva_jidlo CASCADE;
DROP TABLE IF EXISTS Napoj_menu CASCADE;
DROP TABLE IF EXISTS Jidlo_menu CASCADE;
DROP TABLE IF EXISTS Objednavka CASCADE;
DROP TABLE IF EXISTS Napoj CASCADE;
DROP TABLE IF EXISTS Jidlo CASCADE;
DROP TABLE IF EXISTS Napoj_kategorie CASCADE;
DROP TABLE IF EXISTS Jidlo_kategorie CASCADE;
DROP TABLE IF EXISTS Zamestnanec CASCADE;
DROP TABLE IF EXISTS Pozice_zam CASCADE;
DROP TABLE IF EXISTS Stul CASCADE;

CREATE TABLE Stul (
    cislo_stolu INTEGER PRIMARY KEY,
    kapacita INTEGER
);

CREATE TABLE Pozice_zam (
    ID_pozice INTEGER PRIMARY KEY,
    nazev VARCHAR,
    plat DECIMAL
);

CREATE TABLE Zamestnanec (
    ID_zamestnanec INTEGER PRIMARY KEY,
    jmeno VARCHAR,
    prijmeni VARCHAR,
    ID_pozice INTEGER REFERENCES Pozice_zam(ID_pozice)
);

CREATE TABLE Jidlo_kategorie (
    ID_kategorie INTEGER PRIMARY KEY,
    typ VARCHAR,
    parent_id INTEGER REFERENCES Jidlo_kategorie(ID_kategorie)
);

CREATE TABLE Napoj_kategorie (
    ID_kategorie INTEGER PRIMARY KEY,
    typ_napoje VARCHAR
);

CREATE TABLE Jidlo (
    ID_jidlo INTEGER PRIMARY KEY,
    nazev VARCHAR,
    popis TEXT,
    cena DECIMAL,
    ID_kategorie INTEGER REFERENCES Jidlo_kategorie(ID_kategorie)
);

CREATE TABLE Napoj (
    ID_napoj INTEGER PRIMARY KEY,
    nazev VARCHAR,
    cena DECIMAL,
    ID_kategorie INTEGER REFERENCES Napoj_kategorie(ID_kategorie)
);

CREATE TABLE Objednavka (
    ID_objednavka INTEGER PRIMARY KEY,
    datum TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cislo_stolu INTEGER REFERENCES Stul(cislo_stolu),
    ID_zamestnanec INTEGER REFERENCES Zamestnanec(ID_zamestnanec)
);

CREATE TABLE Jidlo_menu (
    ID_objednavka INTEGER REFERENCES Objednavka(ID_objednavka),
    ID_jidlo INTEGER REFERENCES Jidlo(ID_jidlo),
    kus INTEGER,
    PRIMARY KEY (ID_objednavka, ID_jidlo)
);

CREATE TABLE Napoj_menu (
    ID_objednavka INTEGER REFERENCES Objednavka(ID_objednavka),
    ID_napoj INTEGER REFERENCES Napoj(ID_napoj),
    kus INTEGER,
    PRIMARY KEY (ID_objednavka, ID_napoj)
);

CREATE TABLE Sleva_jidlo (
    ID_sleva SERIAL PRIMARY KEY,
    ID_jidlo INTEGER REFERENCES Jidlo(ID_jidlo),
    sleva_pct INTEGER,
    platnost_od TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    platnost_do TIMESTAMP,
    vytvoreno TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Jidlo_cena_audit (
    ID_audit SERIAL PRIMARY KEY,
    ID_jidlo INTEGER REFERENCES Jidlo(ID_jidlo),
    old_cena DECIMAL,
    new_cena DECIMAL,
    zmena_kdy TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    zmena_kdo TEXT NOT NULL DEFAULT CURRENT_USER
);
