
-- 1o skelos 
-- dimiourgia prosorinou pinaka gia tin eisagogi tou keimenou
DROP TABLE IF EXISTS temp_json_storage;
CREATE TABLE temp_json_storage (
    raw_content TEXT
);

--fortosi tou arxeiou 
COPY temp_json_storage (raw_content)
FROM 'C:/temp/data.txt';

-- sinartisi gia ton elenxo egkirotitas tou JSON 

CREATE OR REPLACE FUNCTION is_valid_json(p_json text) RETURNS boolean AS $$
BEGIN
  RETURN (p_json::jsonb IS NOT NULL);
EXCEPTION WHEN others THEN
  RETURN false;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- dimiourgia tou telikou pinaka
DROP TABLE IF EXISTS articles;
CREATE TABLE articles (
    id SERIAL PRIMARY KEY,
    title TEXT,
    abstract TEXT
);

-- gemisma tou pinaka mono ta egkira JSON antikeimena

INSERT INTO articles (title, abstract)
SELECT 
    raw_content::jsonb ->> 'title',
    raw_content::jsonb ->> 'abstract'
FROM temp_json_storage
WHERE is_valid_json(raw_content) = true;


SELECT COUNT(*) AS total_rows_inserted FROM articles;

-- 2o skelos 

DROP TABLE IF EXISTS docs;


ALTER TABLE articles RENAME TO docs;

-- prosthiki ton stilon tsvector
ALTER TABLE docs 
ADD COLUMN title_tsv tsvector,
ADD COLUMN abstract_tsv tsvector;

-- gemisma ton stilon
UPDATE docs 
SET 
    title_tsv = to_tsvector('english', COALESCE(title, '')),
    abstract_tsv = to_tsvector('english', COALESCE(abstract, ''));

-- dimiourgia ton eyretirion GIN
CREATE INDEX IF NOT EXISTS title_tsv_idx ON docs USING GIN (title_tsv);
CREATE INDEX IF NOT EXISTS abstract_tsv_idx ON docs USING GIN (abstract_tsv);

-- 1. 
SELECT count(*) AS count_1 FROM docs 
WHERE title_tsv @@ to_tsquery('english', 'rat | liver');

-- 2. 
SELECT count(*) AS count_2 FROM docs 
WHERE abstract_tsv @@ to_tsquery('english', 'rat | liver');

-- 3. 
SELECT count(*) AS count_3 FROM docs 
WHERE title_tsv @@ to_tsquery('english', 'rat | liver') 
   OR abstract_tsv @@ to_tsquery('english', 'rat | liver');

-- 4. 
SELECT count(*) AS count_4 FROM docs 
WHERE title_tsv @@ to_tsquery('english', 'rat | liver') 
  AND abstract_tsv @@ to_tsquery('english', 'rat | liver');

-- 5a. 
SELECT count(*) AS count_5a FROM docs 
WHERE title_tsv @@ to_tsquery('english', 'rat & liver');

-- 5b. 
SELECT count(*) AS count_5b FROM docs 
WHERE abstract_tsv @@ to_tsquery('english', 'rat & liver');

-- 5g. 
SELECT count(*) AS count_5c FROM docs 
WHERE title_tsv @@ to_tsquery('english', 'rat & liver') 
   OR abstract_tsv @@ to_tsquery('english', 'rat & liver');

-- 5d.
SELECT count(*) AS count_5d FROM docs 
WHERE title_tsv @@ to_tsquery('english', 'rat & liver') 
  AND abstract_tsv @@ to_tsquery('english', 'rat & liver');

-- 6. 
SELECT id, title, ts_rank_cd(abstract_tsv, query) AS rank
FROM docs, to_tsquery('english', 'cancer & liver') query
WHERE abstract_tsv @@ query
ORDER BY rank DESC;


-- 7. 
SELECT * FROM ts_stat('SELECT abstract_tsv FROM docs')
ORDER BY ndoc DESC
LIMIT 10;

-- 8. 
SELECT * FROM ts_stat('SELECT abstract_tsv FROM docs')
ORDER BY nentry DESC
LIMIT 10;