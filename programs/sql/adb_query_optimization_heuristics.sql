-- Course: CSC475 Advanced Database
-- Unit 3: Query Trees and Heuristics for Query Optimization
-- Equivalent formulations of the same query, mirroring the heuristic rules:
-- push selections down, push projections down, replace Cartesian product +
-- selection by a join, perform the most restrictive operation first, and
-- unnest subqueries. Results are identical; only the work done differs.
-- Dialect: standard SQL; section (h) uses SQLite's EXPLAIN QUERY PLAN
-- Run: sqlite3 -header -column :memory: < adb_query_optimization_heuristics.sql
-- Checked on: SQLite 3.45 (executed)

DROP TABLE IF EXISTS works_on;
DROP TABLE IF EXISTS project;
DROP TABLE IF EXISTS employee;

CREATE TABLE employee (ssn INTEGER PRIMARY KEY, lname VARCHAR(15), bdate DATE, dno INTEGER);
CREATE TABLE project  (pnumber INTEGER PRIMARY KEY, pname VARCHAR(20), dnum INTEGER);
CREATE TABLE works_on (essn INTEGER, pno INTEGER, hours INTEGER, PRIMARY KEY (essn, pno));

-- Sample data: 2000 employees, 100 projects, 6000 assignments
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 2000)
INSERT INTO employee SELECT i, 'L' || i,
       CASE WHEN i % 3 = 0 THEN '1985-01-01' ELSE '1950-06-01' END, 1 + i % 10 FROM n;
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 100)
INSERT INTO project SELECT i, CASE WHEN i = 7 THEN 'Aquarius' ELSE 'P' || i END, 1 + i % 10 FROM n;
WITH RECURSIVE n(i) AS (SELECT 0 UNION ALL SELECT i + 1 FROM n WHERE i < 5999)
INSERT INTO works_on SELECT 1 + i % 2000, 1 + (i * 7 + (i / 2000) * 31) % 100, 10 FROM n;

-- Textbook query (Elmasri): last names of employees born after 1957 who
-- work on the project named 'Aquarius'.
--   pi_lname( sigma_{pname='Aquarius' AND pnumber=pno AND essn=ssn AND bdate>'1957-12-31'}
--             (EMPLOYEE x WORKS_ON x PROJECT) )

-- (a) Initial (canonical) query tree: Cartesian product, then one big selection.
SELECT e.lname
FROM employee e, works_on w, project p
WHERE p.pname = 'Aquarius' AND p.pnumber = w.pno AND w.essn = e.ssn
  AND e.bdate > '1957-12-31'
ORDER BY e.lname;
-- Size of the intermediate Cartesian product an unoptimized evaluator would build:
SELECT (SELECT COUNT(*) FROM employee) * (SELECT COUNT(*) FROM works_on)
       * (SELECT COUNT(*) FROM project) AS cartesian_tuples;

-- (b) Rule: move SELECT operations down the tree (apply them first).
-- (c) Rule: apply the MOST RESTRICTIVE selection first (pname = 'Aquarius'
--     keeps 1 of 100 projects; bdate keeps 1 of 3 employees).
-- (d) Rule: replace Cartesian product + join condition by JOIN.
-- (e) Rule: move PROJECT operations down (keep only needed attributes).
SELECT e.lname
FROM (SELECT pnumber FROM project WHERE pname = 'Aquarius') p           -- sigma, pi first
JOIN (SELECT essn, pno FROM works_on) w ON w.pno = p.pnumber            -- pi early
JOIN (SELECT ssn, lname FROM employee WHERE bdate > '1957-12-31') e     -- sigma, pi first
  ON e.ssn = w.essn
ORDER BY e.lname;

-- Intermediate result sizes along the optimized tree:
SELECT (SELECT COUNT(*) FROM project WHERE pname = 'Aquarius') AS after_sigma_project,
       (SELECT COUNT(*) FROM works_on w JOIN project p ON p.pnumber = w.pno
        WHERE p.pname = 'Aquarius') AS after_join_works_on,
       (SELECT COUNT(*) FROM works_on w JOIN project p ON p.pnumber = w.pno
        JOIN employee e ON e.ssn = w.essn
        WHERE p.pname = 'Aquarius' AND e.bdate > '1957-12-31') AS final_rows;

-- (f) Subquery unnesting: an IN-subquery is equivalent to a (semi)join.
SELECT lname FROM employee
WHERE ssn IN (SELECT essn FROM works_on WHERE pno IN
                 (SELECT pnumber FROM project WHERE pname = 'Aquarius'))
  AND bdate > '1957-12-31'
ORDER BY lname;

-- (g) Cascade/commutativity of selection: these WHERE clauses are equivalent
SELECT COUNT(*) FROM employee WHERE dno = 5 AND bdate > '1957-12-31';
SELECT COUNT(*) FROM (SELECT * FROM employee WHERE bdate > '1957-12-31') t WHERE dno = 5;

-- (h) A non-sargable predicate (function on the column) prevents index use;
--     rewrite it so the column stands alone.
CREATE INDEX idx_emp_bdate ON employee (bdate);
EXPLAIN QUERY PLAN SELECT COUNT(*) FROM employee WHERE SUBSTR(bdate, 1, 4) = '1985';
EXPLAIN QUERY PLAN SELECT COUNT(*) FROM employee WHERE bdate >= '1985-01-01' AND bdate < '1986-01-01';
-- (EXPLAIN QUERY PLAN is SQLite syntax; in PostgreSQL write EXPLAIN SELECT ...)
