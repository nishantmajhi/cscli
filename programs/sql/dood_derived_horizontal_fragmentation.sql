-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 2: Fragmentation - Derived Horizontal Fragmentation
-- The member relation EMP is fragmented according to the fragmentation of its
-- owner PAY using a semijoin (EMP semijoin PAYi). Shows that derived fragments
-- keep joins local (EMPi joins only PAYi) and checks completeness.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_derived_horizontal_fragmentation.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS emp;
DROP TABLE IF EXISTS pay;
DROP TABLE IF EXISTS pay1;
DROP TABLE IF EXISTS pay2;
DROP TABLE IF EXISTS emp1;
DROP TABLE IF EXISTS emp2;

-- Owner PAY(title, sal) and member EMP(eno, ename, title): link L: PAY.title = EMP.title
CREATE TABLE pay (title VARCHAR(15) PRIMARY KEY, sal INTEGER);
CREATE TABLE emp (eno VARCHAR(3) PRIMARY KEY, ename VARCHAR(15), title VARCHAR(15));
INSERT INTO pay VALUES ('Elect. Eng.',40000),('Syst. Anal.',34000),('Mech. Eng.',27000),('Programmer',24000);
INSERT INTO emp VALUES ('E1','J. Doe','Elect. Eng.'),('E2','M. Smith','Syst. Anal.'),
  ('E3','A. Lee','Mech. Eng.'),('E4','J. Miller','Programmer'),('E5','B. Casey','Syst. Anal.'),
  ('E6','L. Chu','Elect. Eng.'),('E7','R. Davis','Mech. Eng.'),('E8','J. Jones','Syst. Anal.');

-- Primary horizontal fragmentation of the owner on salary
CREATE TABLE pay1 AS SELECT * FROM pay WHERE sal <= 30000;
CREATE TABLE pay2 AS SELECT * FROM pay WHERE sal > 30000;

-- Derived fragmentation of the member: EMPi = EMP semijoin_{title} PAYi
CREATE TABLE emp1 AS SELECT * FROM emp e WHERE EXISTS (SELECT 1 FROM pay1 p WHERE p.title = e.title);
CREATE TABLE emp2 AS SELECT * FROM emp e WHERE e.title IN (SELECT title FROM pay2);   -- same semijoin

SELECT 'EMP1 (low pay)' AS fragment, eno, ename, title FROM emp1
UNION ALL
SELECT 'EMP2 (high pay)', eno, ename, title FROM emp2
ORDER BY 1, 2;

-- Completeness holds because every EMP.title references an existing PAY tuple
-- (referential integrity): 0 rows
SELECT eno FROM emp EXCEPT SELECT eno FROM (SELECT eno FROM emp1 UNION SELECT eno FROM emp2) f;
-- Disjointness holds because the join attribute title is the key of PAY: 0 rows
SELECT eno FROM emp1 INTERSECT SELECT eno FROM emp2;

-- Benefit: the distributed join EMP JOIN PAY becomes a union of LOCAL joins,
-- EMP1 JOIN PAY1 at site 1 and EMP2 JOIN PAY2 at site 2 (a "simple join graph").
SELECT e.ename, p.sal FROM emp1 e JOIN pay1 p ON p.title = e.title
UNION ALL
SELECT e.ename, p.sal FROM emp2 e JOIN pay2 p ON p.title = e.title
ORDER BY 2 DESC, 1;

-- Same answer as the centralized join (0 differing rows) and the same size:
SELECT COUNT(*) AS differing FROM (
    SELECT e.ename, p.sal FROM emp e JOIN pay p ON p.title = e.title
    EXCEPT
    SELECT * FROM (SELECT e.ename, p.sal FROM emp1 e JOIN pay1 p ON p.title = e.title
                   UNION
                   SELECT e.ename, p.sal FROM emp2 e JOIN pay2 p ON p.title = e.title) AS l
) d;
SELECT (SELECT COUNT(*) FROM emp e JOIN pay p ON p.title = e.title) AS central_rows,
       (SELECT COUNT(*) FROM emp1 e JOIN pay1 p ON p.title = e.title) +
       (SELECT COUNT(*) FROM emp2 e JOIN pay2 p ON p.title = e.title) AS distributed_rows;
