-- Course: CSC475 Advanced Database
-- Unit 4: BigData - MapReduce and Hadoop (the model expressed in SQL)
-- The classic word-count job: the MAP phase splits documents into
-- (word, 1) pairs with a recursive query, SHUFFLE groups by key, REDUCE sums
-- the counts. A second job computes an inverted index and a join job.
-- Dialect: SQLite (uses INSTR; for PostgreSQL replace INSTR(a, b) with STRPOS(a, b))
-- Run: sqlite3 -header -column :memory: < adb_mapreduce_word_count.sql
-- Checked on: SQLite 3.45 (executed)

DROP TABLE IF EXISTS document;
DROP TABLE IF EXISTS map_output;
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS store;

-- Input split: one line per row (HDFS blocks would hold many such lines)
CREATE TABLE document (doc_id INTEGER PRIMARY KEY, line TEXT);
INSERT INTO document VALUES
 (1, 'big data needs big storage'),
 (2, 'hadoop stores big data in hdfs'),
 (3, 'mapreduce processes data in parallel'),
 (4, 'map then reduce');

-- ===== MAP: emit (word, 1) for every word of every line =====
-- The recursive CTE peels off one word at a time (text up to the first space).
CREATE TABLE map_output AS
WITH RECURSIVE split(doc_id, word, rest) AS (
    SELECT doc_id, CAST('' AS TEXT), line || ' ' FROM document
    UNION ALL
    SELECT doc_id,
           SUBSTR(rest, 1, INSTR(rest, ' ') - 1),
           SUBSTR(rest, INSTR(rest, ' ') + 1)
    FROM split WHERE rest <> ''
)
SELECT doc_id, word AS k, 1 AS v FROM split WHERE word <> '';
-- (PostgreSQL: use STRPOS instead of INSTR, or simply
--  SELECT doc_id, regexp_split_to_table(line, ' ') ... )

SELECT * FROM map_output ORDER BY doc_id, k LIMIT 10;

-- ===== SHUFFLE + REDUCE: group the pairs by key and sum the values =====
SELECT k AS word, SUM(v) AS count
FROM map_output
GROUP BY k
ORDER BY count DESC, word;

-- A COMBINER does a local reduce per mapper (here: per document) to cut the
-- data sent over the network; the reducer then sums partial counts.
SELECT k AS word, SUM(partial) AS count
FROM (SELECT doc_id, k, SUM(v) AS partial FROM map_output GROUP BY doc_id, k) AS combined
GROUP BY k HAVING SUM(partial) > 1 ORDER BY count DESC, word;

-- ===== Job 2: inverted index  word -> list of documents =====
SELECT k AS word, COUNT(DISTINCT doc_id) AS doc_freq,
       MIN(doc_id) AS first_doc, MAX(doc_id) AS last_doc
FROM map_output GROUP BY k HAVING COUNT(DISTINCT doc_id) > 1 ORDER BY word;

-- ===== Job 3: reduce-side join (sales by store city) =====
CREATE TABLE store (store_id INTEGER PRIMARY KEY, city VARCHAR(15));
CREATE TABLE sales (store_id INTEGER, amount INTEGER);
INSERT INTO store VALUES (1,'Kathmandu'),(2,'Pokhara'),(3,'Kathmandu');
INSERT INTO sales VALUES (1,100),(2,250),(1,50),(3,400),(2,10);
-- Mappers tag each record with its source; reducer joins records sharing a key
SELECT s.city, SUM(t.amount) AS revenue
FROM (SELECT store_id AS k, 'S' AS tag, city, NULL AS amount FROM store) s
JOIN (SELECT store_id AS k, 'T' AS tag, NULL AS city, amount FROM sales) t ON t.k = s.k
GROUP BY s.city ORDER BY revenue DESC;
