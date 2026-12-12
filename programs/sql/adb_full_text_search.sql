-- Course: CSC475 Advanced Database
-- Unit 5: Introduction to Information Retrieval and Web Search
-- Full-text search inside the DBMS: documents become tsvector (stemmed,
-- stop words removed), queries become tsquery (AND/OR/NOT/phrase/prefix),
-- results are ranked (ts_rank, ts_rank_cd), highlighted (ts_headline) and
-- indexed with an inverted GIN index.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f adb_full_text_search.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_fts CASCADE;
CREATE SCHEMA adb_fts;
SET search_path TO adb_fts;

CREATE TABLE article (
    id     SERIAL PRIMARY KEY,
    title  TEXT,
    body   TEXT,
    -- generated column keeps the document vector in sync; title weighted higher
    tsv    TSVECTOR GENERATED ALWAYS AS (
               setweight(to_tsvector('english', coalesce(title, '')), 'A') ||
               setweight(to_tsvector('english', coalesce(body, '')), 'B')) STORED
);

INSERT INTO article (title, body) VALUES
 ('Introduction to Databases', 'A database management system stores and retrieves data efficiently.'),
 ('Query Optimization', 'The optimizer chooses the cheapest execution plan for a database query.'),
 ('Web Search Engines', 'Search engines crawl web pages, build an inverted index and rank results.'),
 ('Information Retrieval Models', 'The vector space model ranks documents by tf-idf weighted similarity to the query.'),
 ('NoSQL Databases', 'Document stores and key-value stores relax the relational model for scalability.');

-- 1. What the text becomes: lexemes (stems) with positions, stop words removed
SELECT to_tsvector('english', 'The engines are crawling the web pages quickly');
SELECT to_tsquery('english', 'crawled & pages');

-- 2. Boolean retrieval with the match operator @@
SELECT title FROM article WHERE tsv @@ to_tsquery('english', 'database');           -- stems: databases too
SELECT title FROM article WHERE tsv @@ to_tsquery('english', 'database & query');   -- AND
SELECT title FROM article WHERE tsv @@ to_tsquery('english', 'index | model');      -- OR
SELECT title FROM article WHERE tsv @@ to_tsquery('english', 'store & !relational');-- NOT
SELECT title FROM article WHERE tsv @@ to_tsquery('english', 'invert:*');            -- prefix
SELECT title FROM article WHERE tsv @@ phraseto_tsquery('english', 'inverted index');-- phrase
-- Web-search style input (quotes, -, or)
SELECT title FROM article WHERE tsv @@ websearch_to_tsquery('english', 'stores -relational');

-- 3. Ranked retrieval: order by relevance
SELECT title,
       ROUND(ts_rank(tsv, q)::NUMERIC, 4)    AS rank,
       ROUND(ts_rank_cd(tsv, q)::NUMERIC, 4) AS cover_density_rank
FROM article, to_tsquery('english', 'database | query | model') AS q
WHERE tsv @@ q
ORDER BY rank DESC;

-- 4. Snippets with highlighted terms
SELECT title, ts_headline('english', body, to_tsquery('english', 'rank | index'),
                          'StartSel=[, StopSel=]') AS snippet
FROM article WHERE tsv @@ to_tsquery('english', 'rank | index');

-- 5. Corpus statistics: most frequent terms (document frequency)
SELECT word, ndoc, nentry FROM ts_stat('SELECT tsv FROM adb_fts.article')
ORDER BY ndoc DESC, word LIMIT 10;

-- 6. Inverted index: GIN maps each lexeme to the list of rows containing it
CREATE INDEX idx_article_tsv ON article USING gin (tsv);
SET enable_seqscan = off;
EXPLAIN SELECT title FROM article WHERE tsv @@ to_tsquery('english', 'search');
RESET enable_seqscan;

-- 7. Fuzzy matching for misspellings needs the pg_trgm extension:
--   CREATE EXTENSION pg_trgm;
--   SELECT title, similarity(title, 'Databse') FROM article ORDER BY 2 DESC LIMIT 3;

SET search_path TO public;
DROP SCHEMA adb_fts CASCADE;
