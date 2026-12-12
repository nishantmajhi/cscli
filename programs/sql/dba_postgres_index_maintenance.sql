-- Course: CSC414 Database Administration
-- Unit 3/7: Working with Indexes; Tuning Data Access (PostgreSQL index maintenance)
-- Building indexes without blocking writes (CONCURRENTLY), finding unused,
-- duplicate and invalid indexes, index bloat and REINDEX, index sizes, and
-- checking that foreign keys are indexed.
-- Dialect: PostgreSQL 12+ (CONCURRENTLY commands cannot run inside a transaction block)
-- Run: psql -d testdb -f dba_postgres_index_maintenance.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP TABLE IF EXISTS im_order;
DROP TABLE IF EXISTS im_customer;
CREATE TABLE im_customer (id INTEGER PRIMARY KEY, email TEXT, city TEXT);
CREATE TABLE im_order (id BIGINT PRIMARY KEY, customer_id INTEGER REFERENCES im_customer,
                       status TEXT, created DATE);
INSERT INTO im_customer SELECT g, 'u' || g || '@x.com', 'City' || (g % 20) FROM generate_series(1, 10000) g;
INSERT INTO im_order SELECT g, 1 + g % 10000, CASE WHEN g % 10 = 0 THEN 'open' ELSE 'closed' END,
                            DATE '2024-01-01' + g % 365
FROM generate_series(1, 200000) g;

-- 1. Build an index while the table stays writable
CREATE INDEX CONCURRENTLY idx_im_order_customer ON im_order (customer_id);
CREATE INDEX CONCURRENTLY idx_im_order_status ON im_order (status);
CREATE INDEX idx_im_order_status_dup ON im_order (status);            -- a duplicate (mistake)
CREATE INDEX idx_im_customer_city ON im_customer (city);              -- never used below

-- 2. Index sizes and usage counters
SELECT s.relname AS table_name, s.indexrelname AS index_name, s.idx_scan,
       pg_size_pretty(pg_relation_size(s.indexrelid)) AS size
FROM pg_stat_user_indexes s
WHERE s.relname IN ('im_order', 'im_customer') ORDER BY pg_relation_size(s.indexrelid) DESC;

-- 3. Unused indexes (never scanned, not backing a constraint)
SELECT s.schemaname, s.relname, s.indexrelname, pg_size_pretty(pg_relation_size(s.indexrelid)) AS size
FROM pg_stat_user_indexes s JOIN pg_index i ON i.indexrelid = s.indexrelid
WHERE s.idx_scan = 0 AND NOT i.indisunique AND NOT i.indisprimary
ORDER BY pg_relation_size(s.indexrelid) DESC;

-- 4. Duplicate indexes (same table, same columns, same predicate/expression)
SELECT indrelid::regclass AS table_name, array_agg(indexrelid::regclass) AS duplicates
FROM pg_index
GROUP BY indrelid, indkey::text, COALESCE(indexprs::text, ''), COALESCE(indpred::text, '')
HAVING COUNT(*) > 1;
DROP INDEX CONCURRENTLY idx_im_order_status_dup;

-- 5. Invalid indexes (left behind by a failed CREATE INDEX CONCURRENTLY)
SELECT indexrelid::regclass AS invalid_index FROM pg_index WHERE NOT indisvalid;

-- 6. Foreign keys without a supporting index (slow joins and cascades)
SELECT c.conrelid::regclass AS table_name, c.conname, a.attname AS fk_column
FROM pg_constraint c
JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = ANY (c.conkey)
WHERE c.contype = 'f'
  AND NOT EXISTS (SELECT 1 FROM pg_index i
                  WHERE i.indrelid = c.conrelid AND i.indkey[0] = c.conkey[1]);

-- 7. Bloat after heavy updates, and REINDEX to rebuild
UPDATE im_order SET status = 'closed' WHERE status = 'open';
UPDATE im_order SET status = 'open' WHERE id % 10 = 0;
SELECT pg_size_pretty(pg_relation_size('idx_im_order_status')) AS before_reindex;
REINDEX INDEX CONCURRENTLY idx_im_order_status;
SELECT pg_size_pretty(pg_relation_size('idx_im_order_status')) AS after_reindex;
REINDEX TABLE im_order;                       -- all indexes of a table (blocks writes)
-- From the shell: reindexdb -d testdb --concurrently

-- 8. Replace a large index with a smaller partial index for the hot rows
CREATE INDEX CONCURRENTLY idx_im_order_open ON im_order (created) WHERE status = 'open';
ANALYZE im_order;
EXPLAIN SELECT * FROM im_order WHERE status = 'open' AND created > '2024-12-01';

-- 9. Reset statistics to measure usage from now on
-- SELECT pg_stat_reset();

DROP TABLE im_order;
DROP TABLE im_customer;
