-- Course: CSC265 Database Management System
-- Unit 6: SQL - Complex Retrieval Queries (comparisons involving NULL)
-- Three-valued logic (TRUE / FALSE / UNKNOWN), IS NULL, COALESCE, NULLIF,
-- NULLs in aggregates, in ORDER BY, and the NOT IN pitfall.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_null_handling.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS emp;

CREATE TABLE emp (
    id         INTEGER PRIMARY KEY,
    name       VARCHAR(20),
    salary     NUMERIC(10,2),
    commission NUMERIC(10,2),     -- NULL = "not applicable / unknown"
    manager_id INTEGER
);

INSERT INTO emp VALUES
    (1, 'Kiran',  80000, NULL, NULL),
    (2, 'Laxmi',  50000, 5000, 1),
    (3, 'Mohan',  45000, 0,    1),
    (4, 'Nabin',  NULL,  2000, 2),
    (5, 'Ojaswi', 40000, NULL, 2);

-- 1. "= NULL" is never TRUE (it is UNKNOWN), so this returns no rows
SELECT name FROM emp WHERE commission = NULL;

-- 2. Use IS NULL / IS NOT NULL instead
SELECT name FROM emp WHERE commission IS NULL;
SELECT name FROM emp WHERE commission IS NOT NULL;

-- 3. Arithmetic with NULL gives NULL
SELECT name, salary, commission, salary + commission AS total FROM emp;

-- 4. COALESCE returns its first non-NULL argument
SELECT name, salary + COALESCE(commission, 0) AS total_pay FROM emp;
SELECT name, COALESCE(CAST(manager_id AS VARCHAR(10)), 'top boss') AS reports_to FROM emp;

-- 5. NULLIF(a, b) is NULL when a = b: avoid division by zero
SELECT name, salary / NULLIF(commission, 0) AS ratio FROM emp;

-- 6. Aggregates ignore NULLs; COUNT(*) counts rows
SELECT COUNT(*)          AS all_rows,
       COUNT(commission) AS with_commission,
       SUM(commission)   AS sum_comm,
       AVG(commission)   AS avg_ignoring_nulls,
       AVG(COALESCE(commission, 0)) AS avg_treating_null_as_0
FROM emp;

-- 7. Truth table of UNKNOWN: a row is kept only when WHERE is TRUE
--    salary > 45000 is UNKNOWN for Nabin, so he appears in neither query.
SELECT name FROM emp WHERE salary > 45000;
SELECT name FROM emp WHERE NOT (salary > 45000);
--    ... unless we ask for it explicitly
SELECT name FROM emp WHERE NOT (salary > 45000) OR salary IS NULL;

-- 8. CASE to label NULLs
SELECT name,
       CASE WHEN commission IS NULL THEN 'no commission'
            WHEN commission = 0     THEN 'zero commission'
            ELSE 'earns commission' END AS commission_status
FROM emp;

-- 9. NOT IN pitfall: if the subquery returns a NULL, NOT IN returns no rows
--    because x NOT IN (1, NULL) means x <> 1 AND x <> NULL -> UNKNOWN.
--    Question: who is not anybody's manager?
SELECT name FROM emp
WHERE id NOT IN (SELECT manager_id FROM emp);                 -- 0 rows!
SELECT name FROM emp
WHERE id NOT IN (SELECT manager_id FROM emp WHERE manager_id IS NOT NULL);
SELECT name FROM emp e
WHERE NOT EXISTS (SELECT 1 FROM emp s WHERE s.manager_id = e.id);   -- safe

-- 10. GROUP BY puts all NULLs in one group; DISTINCT treats NULLs as equal
SELECT manager_id, COUNT(*) AS n FROM emp GROUP BY manager_id ORDER BY manager_id;
