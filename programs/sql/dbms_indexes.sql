-- Course: CSC265 Database Management System
-- Unit 6: SQL (indexes as a physical-level DDL feature)
-- CREATE INDEX (single column, composite, UNIQUE), how the optimizer uses
-- them (EXPLAIN QUERY PLAN), and DROP INDEX.
-- Dialect: standard SQL; the EXPLAIN lines are SQLite (PostgreSQL: EXPLAIN SELECT ...)
-- Run: sqlite3 -header -column :memory: < dbms_indexes.sql
-- Checked on: SQLite 3.45 (executed)

DROP TABLE IF EXISTS customer;

CREATE TABLE customer (
    cust_id   INTEGER PRIMARY KEY,      -- the primary key is indexed automatically
    name      VARCHAR(30),
    city      VARCHAR(20),
    phone     VARCHAR(15),
    balance   NUMERIC(10,2)
);

-- Generate 1000 sample rows with a recursive query
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 1000)
INSERT INTO customer
SELECT i,
       'Customer ' || i,
       CASE i % 4 WHEN 0 THEN 'Kathmandu' WHEN 1 THEN 'Pokhara'
                  WHEN 2 THEN 'Butwal' ELSE 'Dharan' END,
       '98' || (10000000 + i),
       (i * 37) % 5000
FROM n;

-- 1. Without an index, a search on city must scan the whole table
EXPLAIN QUERY PLAN SELECT * FROM customer WHERE city = 'Pokhara';

-- 2. CREATE INDEX on one column: now the plan uses the index
CREATE INDEX idx_customer_city ON customer (city);
EXPLAIN QUERY PLAN SELECT * FROM customer WHERE city = 'Pokhara';

-- 3. UNIQUE index: also enforces that no two rows share a phone number
CREATE UNIQUE INDEX idx_customer_phone ON customer (phone);
-- EXPECTED ERROR (uncomment to try): duplicate phone
-- INSERT INTO customer VALUES (1001, 'Dup', 'Butwal', '9810000001', 0);

-- 4. Composite (multi-column) index: useful for WHERE city = ? AND balance > ?
--    and for searches on the leading column (city) alone, but not on balance alone
CREATE INDEX idx_customer_city_bal ON customer (city, balance);
EXPLAIN QUERY PLAN SELECT name FROM customer WHERE city = 'Butwal' AND balance > 4000;
EXPLAIN QUERY PLAN SELECT name FROM customer WHERE balance > 4000;

-- 5. Index helps ORDER BY as well (rows can be read in index order)
EXPLAIN QUERY PLAN SELECT city, balance FROM customer ORDER BY city, balance;

-- The query results are the same with or without an index; only speed differs.
SELECT city, COUNT(*) AS customers, MAX(balance) AS max_balance
FROM customer GROUP BY city ORDER BY city;

-- 6. DROP INDEX
DROP INDEX idx_customer_city_bal;
DROP INDEX idx_customer_city;

-- Trade-off: indexes speed up retrieval but slow down INSERT/UPDATE/DELETE
-- and take extra space. More index types (hash, GIN, BRIN, partial,
-- expression) are in adb_indexing_strategies.sql.
