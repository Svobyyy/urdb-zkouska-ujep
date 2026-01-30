-- zabrani duplicitnimu nazvu jidla v ramci stejne kategorie (napr. dve polozky "Pizza Margherita" ve stejne kategorii)
CREATE UNIQUE INDEX IF NOT EXISTS uq_jidlo_kategorie_nazev
ON jidlo (id_kategorie, nazev);

-- zrychluje vyhledavani ve sloupcich nazev + popis
CREATE INDEX IF NOT EXISTS idx_jidlo_fulltext
ON jidlo
USING GIN (to_tsvector('simple', coalesce(nazev,'') || ' ' || coalesce(popis,'')));

-- TEST 1: unikátní index (tahle věc by měla spadnout na duplicitu)
INSERT INTO jidlo (id_jidlo, nazev, popis, cena, id_kategorie)
VALUES (999, 'Pizza Margherita', 'duplicitní test', 180, 6);

-- TEST 2: fulltext vyhleda kde vsude je mozzarella
SELECT id_jidlo, nazev, popis
FROM jidlo
WHERE to_tsvector('simple', coalesce(nazev,'') || ' ' || coalesce(popis,'')) 
      @@ plainto_tsquery('simple', 'mozzarella');
