-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 3: Distributed Query Processing - join strategies and the semijoin reduction
-- Relations EMP (site 1) and ASG (site 2) must be joined at site 2. SQL
-- computes the data that each strategy ships: (a) ship the whole relation,
-- (b) semijoin: ship only the join column, reduce, ship the reduced relation
-- back, and compares their transfer costs.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_semijoin_distributed_join.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS emp_site1;
DROP TABLE IF EXISTS asg_site2;
DROP TABLE IF EXISTS shipped_keys;
DROP TABLE IF EXISTS emp_reduced;

-- Site 1: 1000 employees, each tuple 100 bytes wide
CREATE TABLE emp_site1 (eno INTEGER PRIMARY KEY, ename VARCHAR(30), title VARCHAR(20), address VARCHAR(40));
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 1000)
INSERT INTO emp_site1 SELECT i, 'Employee ' || i, 'Title ' || (i % 7), 'Address ' || i FROM n;

-- Site 2: assignments, but only 50 distinct employees are assigned to projects
CREATE TABLE asg_site2 (eno INTEGER, pno VARCHAR(4), dur INTEGER, PRIMARY KEY (eno, pno));
WITH RECURSIVE n(i) AS (SELECT 0 UNION ALL SELECT i + 1 FROM n WHERE i < 149)
INSERT INTO asg_site2 SELECT 1 + (i % 50) * 20, 'P' || (i / 50), 6 + i % 12 FROM n;

-- Cost model (communication dominates): cost = C0 * messages + C1 * bytes
-- with C0 = 100 per message and C1 = 1 per byte; key = 4 bytes, EMP tuple = 100 bytes.

-- Strategy A: ship all of EMP to site 2, join there
SELECT COUNT(*) AS emp_tuples_shipped,
       COUNT(*) * 100 AS bytes_shipped,
       100 + COUNT(*) * 100 AS cost_A
FROM emp_site1;

-- Strategy B: semijoin  EMP JOIN ASG = (EMP SEMIJOIN ASG) JOIN ASG
-- B1. site 2 ships pi_eno(ASG) to site 1
CREATE TABLE shipped_keys AS SELECT DISTINCT eno FROM asg_site2;
-- B2. site 1 computes EMP' = EMP semijoin keys (only matching employees)
CREATE TABLE emp_reduced AS SELECT e.* FROM emp_site1 e WHERE e.eno IN (SELECT eno FROM shipped_keys);
-- B3. site 1 ships EMP' to site 2, which joins it with ASG
SELECT (SELECT COUNT(*) FROM shipped_keys) AS keys_shipped,
       (SELECT COUNT(*) FROM emp_reduced)  AS emp_tuples_shipped,
       (SELECT COUNT(*) FROM shipped_keys) * 4 + (SELECT COUNT(*) FROM emp_reduced) * 100 AS bytes_shipped,
       2 * 100 + (SELECT COUNT(*) FROM shipped_keys) * 4
               + (SELECT COUNT(*) FROM emp_reduced) * 100 AS cost_B;

-- Both strategies give the same join result
SELECT COUNT(*) AS join_rows_full FROM emp_site1 e JOIN asg_site2 a ON a.eno = e.eno;
SELECT COUNT(*) AS join_rows_semijoin FROM emp_reduced e JOIN asg_site2 a ON a.eno = e.eno;

-- Semijoin selectivity: fraction of EMP that survives the reduction
SELECT ROUND(1.0 * (SELECT COUNT(*) FROM emp_reduced) / (SELECT COUNT(*) FROM emp_site1), 3)
       AS semijoin_selectivity;
-- Rule of thumb: the semijoin pays off when
--   size(pi_eno ASG) + size(EMP semijoin ASG) < size(EMP)
-- i.e. the join is selective; for a join where almost every tuple matches, the
-- extra message and key transfer make strategy A cheaper.

-- The result of a distributed query as a user writes it (location transparent):
SELECT e.ename, a.pno, a.dur FROM emp_site1 e JOIN asg_site2 a ON a.eno = e.eno
ORDER BY e.eno, a.pno LIMIT 5;
