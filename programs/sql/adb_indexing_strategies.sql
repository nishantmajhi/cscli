-- Course: CSC475 Advanced Database
-- Unit 1: Concepts of File Structures, Hashing, and Indexing
-- PostgreSQL index types and strategies: B-tree (primary/secondary,
-- composite, covering INCLUDE), hash, partial, expression (function-based),
-- GIN (arrays / full text), GiST (ranges, geometry), BRIN (block range for
-- huge naturally ordered tables), clustering a table, and index usage stats.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f adb_indexing_strategies.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_index CASCADE;
CREATE SCHEMA adb_index;
SET search_path TO adb_index;

CREATE TABLE orders (
    order_id   BIGINT PRIMARY KEY,             -- implicit unique B-tree index
    customer   TEXT,
    email      TEXT,
    status     TEXT,
    amount     NUMERIC(10,2),
    tags       TEXT[],
    created_at TIMESTAMP,
    valid      TSRANGE
);
INSERT INTO orders
SELECT i, 'cust' || (i % 5000), 'User' || (i % 5000) || '@Mail.com',
       CASE WHEN i % 50 = 0 THEN 'pending' ELSE 'shipped' END,
       (i % 1000) + 0.99,
       ARRAY['t' || (i % 7), 't' || (i % 11)],
       TIMESTAMP '2024-01-01' + (i || ' minutes')::INTERVAL,          -- grows with i
       tsrange(TIMESTAMP '2024-01-01' + (i || ' minutes')::INTERVAL,
               TIMESTAMP '2024-01-01' + ((i + 60) || ' minutes')::INTERVAL)
FROM generate_series(1, 200000) AS i;
ANALYZE orders;

-- 1. B-tree (default): equality and range, supports ORDER BY
CREATE INDEX idx_orders_customer ON orders (customer);
EXPLAIN SELECT * FROM orders WHERE customer = 'cust42';

-- 2. Composite B-tree: column order matters (leftmost prefix rule)
CREATE INDEX idx_orders_cust_amount ON orders (customer, amount);
EXPLAIN SELECT * FROM orders WHERE customer = 'cust42' AND amount > 500;   -- uses it
EXPLAIN SELECT * FROM orders WHERE amount > 998;                           -- cannot seek on 2nd column

-- 3. Covering index (INCLUDE): enables index-only scans
CREATE INDEX idx_orders_created_cover ON orders (created_at) INCLUDE (amount);
VACUUM ANALYZE orders;   -- sets the visibility map needed for index-only scans
EXPLAIN SELECT created_at, amount FROM orders
WHERE created_at BETWEEN '2024-02-01' AND '2024-02-02';

-- 4. Hash index: equality only (no ranges, no ordering)
CREATE INDEX idx_orders_email_hash ON orders USING hash (email);
EXPLAIN SELECT * FROM orders WHERE email = 'User7@Mail.com';

-- 5. Expression (function-based) index: matches queries on lower(email)
CREATE INDEX idx_orders_email_lower ON orders (lower(email));
EXPLAIN SELECT * FROM orders WHERE lower(email) = 'user7@mail.com';

-- 6. Partial index: index only the 2% of rows that are queried often
CREATE INDEX idx_orders_pending ON orders (created_at) WHERE status = 'pending';
EXPLAIN SELECT * FROM orders WHERE status = 'pending' AND created_at > '2024-03-01';

-- 7. GIN: inverted index for multi-valued columns (arrays, jsonb, tsvector)
CREATE INDEX idx_orders_tags ON orders USING gin (tags);
EXPLAIN SELECT COUNT(*) FROM orders WHERE tags @> ARRAY['t3', 't5'];

-- 8. GiST: overlap/containment for ranges and geometric types
CREATE INDEX idx_orders_valid ON orders USING gist (valid);
EXPLAIN SELECT COUNT(*) FROM orders WHERE valid @> TIMESTAMP '2024-02-10 10:00';

-- 9. BRIN: tiny index storing min/max per block range; ideal for an
--    append-only, naturally ordered column such as created_at
CREATE INDEX idx_orders_created_brin ON orders USING brin (created_at);

-- 10. Compare index sizes (BRIN is orders of magnitude smaller)
SELECT indexrelname AS index_name, pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_stat_user_indexes WHERE schemaname = 'adb_index' ORDER BY pg_relation_size(indexrelid) DESC;

-- 11. Unique index enforcing a business rule on an expression
CREATE TABLE app_user (id SERIAL PRIMARY KEY, username TEXT);
CREATE UNIQUE INDEX uq_username_ci ON app_user (lower(username));
INSERT INTO app_user (username) VALUES ('Admin');
-- EXPECTED ERROR: duplicate key value violates unique constraint "uq_username_ci"
INSERT INTO app_user (username) VALUES ('ADMIN');

-- 12. CLUSTER physically reorders the heap by an index (a "clustering index")
CLUSTER orders USING idx_orders_customer;

-- 13. Is an index actually used? (idx_scan counts since stats reset)
SELECT indexrelname, idx_scan, idx_tup_read FROM pg_stat_user_indexes
WHERE schemaname = 'adb_index' ORDER BY idx_scan DESC;

SET search_path TO public;
DROP SCHEMA adb_index CASCADE;
