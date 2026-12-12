-- Course: CSC475 Advanced Database
-- Unit 4: Distributed Databases - Data Fragmentation and Allocation (partitioning DDL)
-- Declarative RANGE, LIST and HASH partitioning, a default partition,
-- sub-partitioning, partition pruning in EXPLAIN, attaching/detaching
-- partitions, and (commented) distributing partitions to remote servers.
-- Dialect: PostgreSQL 11+
-- Run: psql -d testdb -f adb_partitioning.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_part CASCADE;
CREATE SCHEMA adb_part;
SET search_path TO adb_part;

-- 1. RANGE partitioning by date (horizontal fragmentation on a range predicate)
CREATE TABLE sales (
    sale_id   BIGINT,
    sale_date DATE NOT NULL,
    region    TEXT NOT NULL,
    amount    NUMERIC(10,2),
    PRIMARY KEY (sale_id, sale_date)          -- PK must include the partition key
) PARTITION BY RANGE (sale_date);

CREATE TABLE sales_2023 PARTITION OF sales FOR VALUES FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE sales_2024 PARTITION OF sales FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE sales_2025 PARTITION OF sales FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE sales_other PARTITION OF sales DEFAULT;          -- anything else

INSERT INTO sales
SELECT g, DATE '2023-01-01' + (g % 1000), (ARRAY['East','West','North'])[1 + g % 3], g % 500
FROM generate_series(1, 30000) AS g;
ANALYZE sales;

-- Rows land in the right partition automatically
SELECT tableoid::regclass AS partition, COUNT(*), MIN(sale_date), MAX(sale_date)
FROM sales GROUP BY tableoid ORDER BY 1;

-- Partition pruning: only sales_2024 is scanned
EXPLAIN SELECT SUM(amount) FROM sales WHERE sale_date BETWEEN '2024-03-01' AND '2024-03-31';

-- 2. LIST partitioning by region (fragment per site/branch)
CREATE TABLE customer (
    cid    INTEGER,
    name   TEXT,
    branch TEXT NOT NULL
) PARTITION BY LIST (branch);
CREATE TABLE customer_ktm PARTITION OF customer FOR VALUES IN ('Kathmandu', 'Lalitpur', 'Bhaktapur');
CREATE TABLE customer_pkr PARTITION OF customer FOR VALUES IN ('Pokhara');
CREATE TABLE customer_brt PARTITION OF customer FOR VALUES IN ('Biratnagar', 'Dharan');
INSERT INTO customer VALUES (1,'Asha','Kathmandu'),(2,'Bimal','Pokhara'),(3,'Chandra','Dharan'),
                            (4,'Devi','Lalitpur');
SELECT tableoid::regclass AS partition, * FROM customer ORDER BY cid;
-- EXPECTED ERROR: no partition of relation "customer" found for row (no default)
INSERT INTO customer VALUES (5, 'Eka', 'Jumla');

-- 3. HASH partitioning: spread rows evenly when there is no natural range
CREATE TABLE web_log (id BIGINT, user_id INTEGER, url TEXT) PARTITION BY HASH (user_id);
CREATE TABLE web_log_p0 PARTITION OF web_log FOR VALUES WITH (MODULUS 4, REMAINDER 0);
CREATE TABLE web_log_p1 PARTITION OF web_log FOR VALUES WITH (MODULUS 4, REMAINDER 1);
CREATE TABLE web_log_p2 PARTITION OF web_log FOR VALUES WITH (MODULUS 4, REMAINDER 2);
CREATE TABLE web_log_p3 PARTITION OF web_log FOR VALUES WITH (MODULUS 4, REMAINDER 3);
INSERT INTO web_log SELECT g, g % 1000, '/page/' || (g % 37) FROM generate_series(1, 10000) AS g;
SELECT tableoid::regclass AS partition, COUNT(*) FROM web_log GROUP BY 1 ORDER BY 1;

-- 4. Sub-partitioning: by year, then by region inside 2026
CREATE TABLE sales_2026 PARTITION OF sales
    FOR VALUES FROM ('2026-01-01') TO ('2027-01-01') PARTITION BY LIST (region);
CREATE TABLE sales_2026_east  PARTITION OF sales_2026 FOR VALUES IN ('East');
CREATE TABLE sales_2026_other PARTITION OF sales_2026 DEFAULT;

-- 5. Indexes created on the parent are created on every partition
CREATE INDEX idx_sales_region ON sales (region);

-- 6. Maintenance: detach an old partition (archive) and attach a new table
ALTER TABLE sales DETACH PARTITION sales_2023;               -- now an ordinary table
CREATE TABLE sales_2027 (LIKE sales INCLUDING DEFAULTS);
ALTER TABLE sales ATTACH PARTITION sales_2027 FOR VALUES FROM ('2027-01-01') TO ('2028-01-01');
SELECT inhrelid::regclass AS partition, pg_get_expr(c.relpartbound, c.oid) AS bounds
FROM pg_inherits i JOIN pg_class c ON c.oid = i.inhrelid
WHERE i.inhparent = 'sales'::regclass ORDER BY 1;

-- 7. Distribution: a partition can be a FOREIGN table on another server
--    (sharding with postgres_fdw). Requires a second server, so commented:
-- CREATE EXTENSION postgres_fdw;
-- CREATE SERVER site_pokhara FOREIGN DATA WRAPPER postgres_fdw
--     OPTIONS (host 'pokhara.example.com', dbname 'bank');
-- CREATE USER MAPPING FOR CURRENT_USER SERVER site_pokhara
--     OPTIONS (user 'app', password 'secret');
-- CREATE FOREIGN TABLE customer_pkr_remote PARTITION OF customer
--     FOR VALUES IN ('Butwal') SERVER site_pokhara OPTIONS (table_name 'customer_butwal');

SET search_path TO public;
DROP SCHEMA adb_part CASCADE;
