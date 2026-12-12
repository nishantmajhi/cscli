-- Course: CSC475 Advanced Database
-- Unit 5: Introduction to Information Retrieval - Vector Space Model
-- Computes term frequency (TF), inverse document frequency (IDF), TF-IDF
-- weights and cosine similarity between a query and each document, all in
-- SQL over a term-document table (an inverted index).
-- Dialect: standard SQL + LN/SQRT (SQLite 3.35+ math functions; PostgreSQL)
-- Run: sqlite3 -header -column :memory: < adb_tf_idf_ranking.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS posting;
DROP TABLE IF EXISTS query_term;

-- Inverted index already built from the documents:
-- D1 "database query optimization query"
-- D2 "web search engine ranking"
-- D3 "database search index"
-- D4 "query ranking in web search"
CREATE TABLE posting (doc VARCHAR(3), term VARCHAR(15), freq INTEGER, PRIMARY KEY (doc, term));
INSERT INTO posting VALUES
 ('D1','database',1),('D1','query',2),('D1','optimization',1),
 ('D2','web',1),('D2','search',1),('D2','engine',1),('D2','ranking',1),
 ('D3','database',1),('D3','search',1),('D3','index',1),
 ('D4','query',1),('D4','ranking',1),('D4','web',1),('D4','search',1);

CREATE TABLE query_term (term VARCHAR(15));
INSERT INTO query_term VALUES ('web'), ('search'), ('ranking');

-- 1. Document frequency and IDF = ln(N / df)
SELECT term, COUNT(*) AS df,
       ROUND(LN(1.0 * (SELECT COUNT(DISTINCT doc) FROM posting) / COUNT(*)), 4) AS idf
FROM posting GROUP BY term ORDER BY idf DESC, term;

-- 2. TF-IDF weight of every term in every document  (tf = raw count)
SELECT p.doc, p.term, p.freq AS tf,
       ROUND(p.freq * LN(1.0 * n.total / d.df), 4) AS tf_idf
FROM posting p
JOIN (SELECT term, COUNT(*) AS df FROM posting GROUP BY term) d ON d.term = p.term
CROSS JOIN (SELECT COUNT(DISTINCT doc) AS total FROM posting) n
ORDER BY p.doc, tf_idf DESC;

-- 3. Cosine similarity between the query vector and each document vector
WITH n AS (SELECT COUNT(DISTINCT doc) AS total FROM posting),
     idf AS (SELECT term, LN(1.0 * (SELECT total FROM n) / COUNT(*)) AS w
             FROM posting GROUP BY term),
     dvec AS (SELECT p.doc, p.term, p.freq * i.w AS w
              FROM posting p JOIN idf i ON i.term = p.term),
     qvec AS (SELECT q.term, i.w AS w FROM query_term q JOIN idf i ON i.term = q.term),
     dnorm AS (SELECT doc, SQRT(SUM(w * w)) AS len FROM dvec GROUP BY doc),
     qnorm AS (SELECT SQRT(SUM(w * w)) AS len FROM qvec),
     dotp AS (SELECT d.doc, SUM(d.w * q.w) AS dot
              FROM dvec d JOIN qvec q ON q.term = d.term GROUP BY d.doc)
SELECT dn.doc,
       ROUND(COALESCE(dp.dot, 0) / (dn.len * (SELECT len FROM qnorm)), 4) AS cosine_similarity
FROM dnorm dn LEFT JOIN dotp dp ON dp.doc = dn.doc
ORDER BY cosine_similarity DESC, dn.doc;

-- 4. Boolean model for comparison: documents containing ALL query terms
SELECT doc FROM posting WHERE term IN (SELECT term FROM query_term)
GROUP BY doc HAVING COUNT(*) = (SELECT COUNT(*) FROM query_term);
