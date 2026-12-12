-- Course: CSC414 Database Administration
-- Unit 3: Managing Database Objects - Partitioning and Materialized Views
-- Oracle range, interval, list, hash and composite partitioning, partition
-- maintenance (add/drop/split/truncate/exchange), local and global indexes,
-- and materialized views with complete/fast refresh and query rewrite.
-- Dialect: Oracle Database 19c (Enterprise Edition features)
-- Run: sqlplus system/password@orclpdb1 @dba_partitioning_materialized_views.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- ===== Range partitioning =====
CREATE TABLE sales_p (
    sale_id   NUMBER,
    sale_date DATE,
    region    VARCHAR2(10),
    amount    NUMBER(10,2)
)
PARTITION BY RANGE (sale_date) (
    PARTITION p2023 VALUES LESS THAN (DATE '2024-01-01'),
    PARTITION p2024 VALUES LESS THAN (DATE '2025-01-01'),
    PARTITION pmax  VALUES LESS THAN (MAXVALUE)
);
INSERT INTO sales_p VALUES (1, DATE '2023-05-01', 'EAST', 100);
INSERT INTO sales_p VALUES (2, DATE '2024-02-10', 'WEST', 250);
INSERT INTO sales_p VALUES (3, DATE '2025-07-15', 'EAST', 400);
COMMIT;
SELECT * FROM sales_p PARTITION (p2024);

-- Maintenance operations
ALTER TABLE sales_p SPLIT PARTITION pmax AT (DATE '2026-01-01')
    INTO (PARTITION p2025, PARTITION pmax);
ALTER TABLE sales_p TRUNCATE PARTITION p2023;
ALTER TABLE sales_p DROP PARTITION p2023 UPDATE GLOBAL INDEXES;
-- Exchange: swap a staging table with a partition (instant bulk load)
CREATE TABLE sales_stage AS SELECT * FROM sales_p WHERE 1 = 0;
ALTER TABLE sales_p EXCHANGE PARTITION p2025 WITH TABLE sales_stage;

-- Local index: one index partition per table partition (easy maintenance)
CREATE INDEX idx_sales_p_region ON sales_p (region) LOCAL;
-- Global index: one index spanning all partitions
CREATE INDEX idx_sales_p_amount ON sales_p (amount);

SELECT table_name, partition_name, high_value, num_rows
FROM user_tab_partitions WHERE table_name = 'SALES_P' ORDER BY partition_position;

-- ===== Interval partitioning: Oracle creates monthly partitions automatically =====
CREATE TABLE orders_i (order_id NUMBER, order_date DATE, amount NUMBER)
PARTITION BY RANGE (order_date) INTERVAL (NUMTOYMINTERVAL(1, 'MONTH'))
    (PARTITION p_first VALUES LESS THAN (DATE '2024-01-01'));
INSERT INTO orders_i VALUES (1, DATE '2024-03-15', 99);      -- creates a new partition
SELECT partition_name, high_value FROM user_tab_partitions WHERE table_name = 'ORDERS_I';

-- ===== List and hash partitioning =====
CREATE TABLE customer_l (cid NUMBER, name VARCHAR2(20), province VARCHAR2(15))
PARTITION BY LIST (province) (
    PARTITION p_bagmati VALUES ('Bagmati'),
    PARTITION p_gandaki VALUES ('Gandaki'),
    PARTITION p_others  VALUES (DEFAULT)
);
CREATE TABLE log_h (id NUMBER, msg VARCHAR2(100))
PARTITION BY HASH (id) PARTITIONS 4;

-- ===== Composite: range-hash =====
CREATE TABLE txn_rh (txn_id NUMBER, txn_date DATE, acct NUMBER, amt NUMBER)
PARTITION BY RANGE (txn_date) SUBPARTITION BY HASH (acct) SUBPARTITIONS 4 (
    PARTITION t2024 VALUES LESS THAN (DATE '2025-01-01'),
    PARTITION tmax  VALUES LESS THAN (MAXVALUE)
);

-- ===== Materialized views =====
-- A materialized view STORES the query result; it must be refreshed.
-- Fast (incremental) refresh needs a materialized view log on the base table.
CREATE MATERIALIZED VIEW LOG ON sales_p
    WITH ROWID, SEQUENCE (region, amount) INCLUDING NEW VALUES;

CREATE MATERIALIZED VIEW mv_sales_by_region
    BUILD IMMEDIATE
    REFRESH FAST ON COMMIT
    ENABLE QUERY REWRITE
AS
    SELECT region, COUNT(*) AS cnt, COUNT(amount) AS cnt_amt, SUM(amount) AS total
    FROM sales_p GROUP BY region;

SELECT * FROM mv_sales_by_region;
INSERT INTO sales_p VALUES (4, DATE '2024-11-11', 'EAST', 50);
COMMIT;                                    -- ON COMMIT refresh updates the MV
SELECT * FROM mv_sales_by_region;

-- On-demand complete refresh of another MV, scheduled every day at 2 AM
CREATE MATERIALIZED VIEW mv_monthly
    REFRESH COMPLETE START WITH SYSDATE NEXT TRUNC(SYSDATE) + 1 + 2/24
AS
    SELECT TRUNC(sale_date, 'MM') AS month, SUM(amount) AS total FROM sales_p
    GROUP BY TRUNC(sale_date, 'MM');
EXEC DBMS_MVIEW.REFRESH('MV_MONTHLY', method => 'C');

-- Query rewrite: the optimizer may answer this from mv_sales_by_region
ALTER SESSION SET query_rewrite_enabled = TRUE;
EXPLAIN PLAN FOR SELECT region, SUM(amount) FROM sales_p GROUP BY region;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

SELECT mview_name, refresh_mode, refresh_method, last_refresh_date, staleness
FROM user_mviews;

-- ===== Clean up =====
DROP MATERIALIZED VIEW mv_monthly;
DROP MATERIALIZED VIEW mv_sales_by_region;
DROP MATERIALIZED VIEW LOG ON sales_p;
DROP TABLE txn_rh PURGE;
DROP TABLE log_h PURGE;
DROP TABLE customer_l PURGE;
DROP TABLE orders_i PURGE;
DROP TABLE sales_stage PURGE;
DROP TABLE sales_p PURGE;
