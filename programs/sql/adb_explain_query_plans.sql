-- Course: CSC475 Advanced Database
-- Unit 3: Query Processing - Choice of Query Execution Plans, Cost-Based Optimization
-- Reading EXPLAIN / EXPLAIN ANALYZE output: sequential vs index vs bitmap
-- scans, nested-loop / hash / merge joins, the effect of statistics
-- (ANALYZE, pg_stats) and of selectivity on the optimizer's choice.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f adb_explain_query_plans.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_explain CASCADE;
CREATE SCHEMA adb_explain;
SET search_path TO adb_explain;

CREATE TABLE department (dno INTEGER PRIMARY KEY, dname VARCHAR(20));
CREATE TABLE employee (eid INTEGER PRIMARY KEY, name TEXT, dno INTEGER REFERENCES department,
                       salary INTEGER, city TEXT);

INSERT INTO department SELECT d, 'Dept ' || d FROM generate_series(1, 50) AS d;
INSERT INTO employee
SELECT i, 'Emp ' || i, 1 + (i % 50), 20000 + (i * 37) % 80000,
       CASE WHEN i % 100 = 0 THEN 'Jumla' ELSE 'Kathmandu' END   -- skewed column
FROM generate_series(1, 100000) AS i;

-- Statistics drive cost estimates: always ANALYZE after bulk loads
ANALYZE department;
ANALYZE employee;

-- 1. Full table scan (no usable index): "Seq Scan", cost=startup..total rows=estimate
EXPLAIN SELECT * FROM employee WHERE salary = 50000;

-- 2. EXPLAIN ANALYZE actually runs the query and shows real times and row counts
EXPLAIN ANALYZE SELECT * FROM employee WHERE salary = 50000;

-- 3. After creating an index the optimizer switches to an index / bitmap scan
CREATE INDEX idx_emp_salary ON employee (salary);
EXPLAIN SELECT * FROM employee WHERE salary = 50000;          -- Bitmap/Index Scan
EXPLAIN SELECT * FROM employee WHERE salary > 30000;          -- many rows: Seq Scan wins

-- 4. Selectivity and skew: the planner knows 'Jumla' is rare (1%) but
--    'Kathmandu' is 99%, so the same index is used for one and not the other.
CREATE INDEX idx_emp_city ON employee (city);
ANALYZE employee;
EXPLAIN SELECT * FROM employee WHERE city = 'Jumla';
EXPLAIN SELECT * FROM employee WHERE city = 'Kathmandu';
SELECT attname, n_distinct, most_common_vals, most_common_freqs
FROM pg_stats WHERE schemaname = 'adb_explain' AND tablename = 'employee' AND attname = 'city';

-- 5. Index-only scan: all needed columns are in the index
EXPLAIN SELECT salary FROM employee WHERE salary BETWEEN 40000 AND 40100;

-- 6. Join algorithms chosen by cost
EXPLAIN SELECT e.name, d.dname FROM employee e JOIN department d ON d.dno = e.dno;   -- Hash Join
EXPLAIN SELECT e.name, d.dname FROM employee e JOIN department d ON d.dno = e.dno
        WHERE e.eid = 42;                                                        -- Nested Loop
-- Force the planner to show alternatives (for teaching only!)
SET enable_hashjoin = off;
EXPLAIN SELECT e.name, d.dname FROM employee e JOIN department d ON d.dno = e.dno;   -- Merge Join
SET enable_mergejoin = off;
EXPLAIN SELECT e.name, d.dname FROM employee e JOIN department d ON d.dno = e.dno;   -- Nested Loop
RESET enable_hashjoin;
RESET enable_mergejoin;

-- 7. Aggregation and sorting nodes
EXPLAIN SELECT dno, AVG(salary) FROM employee GROUP BY dno ORDER BY dno;        -- HashAggregate + Sort
EXPLAIN SELECT * FROM employee ORDER BY salary LIMIT 10;                        -- Limit + Index Scan

-- 8. Output formats (JSON is handy for tools) and buffer usage
EXPLAIN (FORMAT JSON) SELECT * FROM employee WHERE eid = 7;
EXPLAIN (ANALYZE, BUFFERS) SELECT COUNT(*) FROM employee WHERE dno = 7;

-- 9. Cost parameters the optimizer uses (page reads are the dominant cost)
SELECT name, setting FROM pg_settings
WHERE name IN ('seq_page_cost', 'random_page_cost', 'cpu_tuple_cost',
               'cpu_index_tuple_cost', 'cpu_operator_cost', 'effective_cache_size');

-- How a cost is computed for a Seq Scan:
--   cost = pages * seq_page_cost + rows * cpu_tuple_cost (+ rows * cpu_operator_cost per filter)
SELECT relpages, reltuples,
       relpages * 1.0 + reltuples * 0.01 AS seq_scan_cost_estimate
FROM pg_class WHERE relname = 'employee' AND relnamespace = 'adb_explain'::regnamespace;

SET search_path TO public;
DROP SCHEMA adb_explain CASCADE;
