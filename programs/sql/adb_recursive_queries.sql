-- Course: CSC475 Advanced Database
-- Unit 1: SQL and Advanced Features - Recursive Queries (WITH RECURSIVE)
-- Number series, factorial/Fibonacci, an organization hierarchy (all
-- subordinates with level and path), bill of materials explosion, and
-- shortest routes in a graph with cycle protection.
-- Dialect: standard SQL WITH RECURSIVE (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < adb_recursive_queries.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS employee;
DROP TABLE IF EXISTS part_use;
DROP TABLE IF EXISTS flight;

-- 1. Anatomy: anchor member UNION ALL recursive member, with a stop condition
WITH RECURSIVE counter(n) AS (
    SELECT 1                         -- anchor
    UNION ALL
    SELECT n + 1 FROM counter        -- recursive step
    WHERE n < 10                     -- termination
)
SELECT n FROM counter;

-- 2. Factorial and Fibonacci
WITH RECURSIVE fact(n, f) AS (
    SELECT 1, 1
    UNION ALL
    SELECT n + 1, f * (n + 1) FROM fact WHERE n < 10
)
SELECT n, f AS factorial FROM fact;

WITH RECURSIVE fib(i, a, b) AS (
    SELECT 1, 0, 1
    UNION ALL
    SELECT i + 1, b, a + b FROM fib WHERE i < 15
)
SELECT i, a AS fibonacci FROM fib;

-- 3. Hierarchy: the organization chart
CREATE TABLE employee (emp_id INTEGER PRIMARY KEY, name VARCHAR(20), manager_id INTEGER);
INSERT INTO employee VALUES (1,'CEO Sharma',NULL),(2,'CTO Joshi',1),(3,'CFO Rai',1),
  (4,'Dev Lead Thapa',2),(5,'QA Lead Gurung',2),(6,'Dev Anil',4),(7,'Dev Binu',4),
  (8,'Tester Chet',5),(9,'Accountant Devi',3);

-- All subordinates of the CTO, with level and the management path
WITH RECURSIVE sub(emp_id, name, lvl, path) AS (
    SELECT emp_id, name, 0, CAST(name AS TEXT) FROM employee WHERE emp_id = 2  -- TEXT: PostgreSQL needs anchor and recursive types to match
    UNION ALL
    SELECT e.emp_id, e.name, s.lvl + 1, s.path || ' > ' || e.name
    FROM employee e JOIN sub s ON e.manager_id = s.emp_id
)
SELECT emp_id, lvl, path FROM sub ORDER BY path;

-- The chain of command ABOVE an employee (walking up)
WITH RECURSIVE boss(emp_id, name, manager_id, steps) AS (
    SELECT emp_id, name, manager_id, 0 FROM employee WHERE name = 'Tester Chet'
    UNION ALL
    SELECT e.emp_id, e.name, e.manager_id, b.steps + 1
    FROM employee e JOIN boss b ON e.emp_id = b.manager_id
)
SELECT steps, name FROM boss ORDER BY steps;

-- Number of people (directly or indirectly) under each manager
WITH RECURSIVE pairs(boss_id, emp_id) AS (
    SELECT manager_id, emp_id FROM employee WHERE manager_id IS NOT NULL
    UNION ALL
    SELECT p.boss_id, e.emp_id FROM pairs p JOIN employee e ON e.manager_id = p.emp_id
)
SELECT m.name, COUNT(*) AS team_size
FROM pairs p JOIN employee m ON m.emp_id = p.boss_id
GROUP BY m.name ORDER BY team_size DESC, m.name;

-- 4. Bill of materials: how many basic parts does one bicycle need?
CREATE TABLE part_use (assembly VARCHAR(10), component VARCHAR(10), qty INTEGER);
INSERT INTO part_use VALUES ('bicycle','wheel',2),('bicycle','frame',1),('wheel','spoke',32),
  ('wheel','tyre',1),('wheel','hub',1),('hub','bearing',2),('frame','tube',3),('hub','axle',1);

WITH RECURSIVE explode(part, qty) AS (
    SELECT component, qty FROM part_use WHERE assembly = 'bicycle'
    UNION ALL
    SELECT u.component, e.qty * u.qty
    FROM explode e JOIN part_use u ON u.assembly = e.part
)
SELECT part, SUM(qty) AS total_needed
FROM explode
WHERE part NOT IN (SELECT assembly FROM part_use)     -- leaf (basic) parts only
GROUP BY part ORDER BY part;

-- 5. Graph search with cycles: cheapest route from KTM to every city.
--    The path string prevents visiting a city twice (avoids infinite loops).
CREATE TABLE flight (src VARCHAR(3), dst VARCHAR(3), fare INTEGER);
INSERT INTO flight VALUES ('KTM','PKR',4000),('PKR','KTM',4000),('KTM','BWA',4500),
  ('BWA','PKR',2500),('KTM','BIR',5000),('BIR','KTM',5000),('PKR','JUM',6000),('BWA','JUM',5500);

WITH RECURSIVE route(dst, fare, path, hops) AS (
    SELECT dst, fare, 'KTM-' || dst, 1 FROM flight WHERE src = 'KTM'
    UNION ALL
    SELECT f.dst, r.fare + f.fare, r.path || '-' || f.dst, r.hops + 1
    FROM route r JOIN flight f ON f.src = r.dst
    WHERE r.path NOT LIKE '%' || f.dst || '%' AND r.hops < 5
)
SELECT r.dst, r.fare AS cheapest_fare, r.path
FROM route r
WHERE r.fare = (SELECT MIN(fare) FROM route r2 WHERE r2.dst = r.dst)
ORDER BY r.dst;

-- PostgreSQL 14+ also offers:  ... ) SEARCH DEPTH FIRST BY emp_id SET ord
--                              ... ) CYCLE dst SET is_cycle USING path_arr
