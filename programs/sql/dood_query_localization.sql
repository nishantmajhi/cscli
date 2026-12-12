-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 3: Query Decomposition and Localization of Distributed Data
-- A global query on fragmented relations is localized: the global relation is
-- replaced by its reconstruction (union of fragments), then reduced by
-- removing fragments whose predicate contradicts the query (horizontal),
-- fragments with no needed attribute (vertical), and useless joins between
-- fragments (derived fragmentation). Each step gives the same answer.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_query_localization.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS emp1;
DROP TABLE IF EXISTS emp2;
DROP TABLE IF EXISTS emp3;
DROP TABLE IF EXISTS asg1;
DROP TABLE IF EXISTS asg2;
DROP TABLE IF EXISTS emp_v1;
DROP TABLE IF EXISTS emp_v2;

-- EMP(eno, ename, title) fragmented on eno (Ozsu & Valduriez):
--   EMP1 = sigma eno <= 'E3' (EMP)
--   EMP2 = sigma 'E3' < eno <= 'E6' (EMP)
--   EMP3 = sigma eno > 'E6' (EMP)
CREATE TABLE emp1 (eno VARCHAR(3), ename VARCHAR(15), title VARCHAR(15));
CREATE TABLE emp2 (eno VARCHAR(3), ename VARCHAR(15), title VARCHAR(15));
CREATE TABLE emp3 (eno VARCHAR(3), ename VARCHAR(15), title VARCHAR(15));
INSERT INTO emp1 VALUES ('E1','J. Doe','Elect. Eng.'),('E2','M. Smith','Syst. Anal.'),('E3','A. Lee','Mech. Eng.');
INSERT INTO emp2 VALUES ('E4','J. Miller','Programmer'),('E5','B. Casey','Syst. Anal.'),('E6','L. Chu','Elect. Eng.');
INSERT INTO emp3 VALUES ('E7','R. Davis','Mech. Eng.'),('E8','J. Jones','Syst. Anal.');

-- ASG(eno, pno, resp) derived-fragmented from EMP:  ASG1 = ASG semijoin EMP1 ... here 2 fragments:
--   ASG1 = sigma eno <= 'E3' (ASG),   ASG2 = sigma eno > 'E3' (ASG)
CREATE TABLE asg1 (eno VARCHAR(3), pno VARCHAR(3), resp VARCHAR(15));
CREATE TABLE asg2 (eno VARCHAR(3), pno VARCHAR(3), resp VARCHAR(15));
INSERT INTO asg1 VALUES ('E1','P1','Manager'),('E2','P1','Analyst'),('E2','P2','Analyst'),('E3','P3','Consultant');
INSERT INTO asg2 VALUES ('E4','P2','Programmer'),('E5','P2','Manager'),('E6','P4','Manager'),
                        ('E7','P3','Engineer'),('E8','P3','Manager');

-- ===== Reduction for primary horizontal fragmentation =====
-- Global query: SELECT * FROM EMP WHERE eno = 'E5'
-- Step 1 (localization program): replace EMP by EMP1 U EMP2 U EMP3
SELECT * FROM (SELECT * FROM emp1 UNION ALL SELECT * FROM emp2 UNION ALL SELECT * FROM emp3) AS emp
WHERE eno = 'E5';
-- Step 2 (reduction): eno = 'E5' contradicts the predicates of EMP1 (eno <= 'E3')
-- and EMP3 (eno > 'E6'), so only EMP2 is accessed:
SELECT * FROM emp2 WHERE eno = 'E5';

-- ===== Reduction for joins on horizontally fragmented relations =====
-- Global query: SELECT * FROM EMP JOIN ASG ON eno
-- Distributing the join over unions gives 3 x 2 = 6 fragment joins; joins
-- whose predicates contradict (e.g. EMP1 with ASG2) are empty and removed.
SELECT 'EMP1xASG2' AS pair, COUNT(*) AS rows_ FROM emp1 e JOIN asg2 a ON a.eno = e.eno
UNION ALL SELECT 'EMP2xASG1', COUNT(*) FROM emp2 e JOIN asg1 a ON a.eno = e.eno
UNION ALL SELECT 'EMP3xASG1', COUNT(*) FROM emp3 e JOIN asg1 a ON a.eno = e.eno;
-- Reduced query: only the useful pairs
SELECT e.eno, e.ename, a.pno, a.resp FROM emp1 e JOIN asg1 a ON a.eno = e.eno
UNION ALL
SELECT e.eno, e.ename, a.pno, a.resp FROM emp2 e JOIN asg2 a ON a.eno = e.eno
UNION ALL
SELECT e.eno, e.ename, a.pno, a.resp FROM emp3 e JOIN asg2 a ON a.eno = e.eno
ORDER BY 1, 3;

-- ===== Reduction for vertical fragmentation =====
-- EMP_V1(eno, ename), EMP_V2(eno, title).  Global query: SELECT ename FROM EMP
CREATE TABLE emp_v1 AS SELECT eno, ename FROM emp1 UNION ALL SELECT eno, ename FROM emp2
                       UNION ALL SELECT eno, ename FROM emp3;
CREATE TABLE emp_v2 AS SELECT eno, title FROM emp1 UNION ALL SELECT eno, title FROM emp2
                       UNION ALL SELECT eno, title FROM emp3;
-- Localization program joins both fragments:
SELECT v1.ename FROM emp_v1 v1 JOIN emp_v2 v2 ON v2.eno = v1.eno ORDER BY 1;
-- Reduced: EMP_V2 contributes no needed attribute, so the join is dropped
SELECT ename FROM emp_v1 ORDER BY 1;

-- ===== Query decomposition step: normalization and elimination of redundancy =====
-- The qualification  title = 'Programmer' OR (NOT title = 'Programmer' AND title = 'Programmer')
-- simplifies (idempotence / contradiction rules) to  title = 'Programmer'.
SELECT ename FROM emp2 WHERE title = 'Programmer'
                          OR (NOT title = 'Programmer' AND title = 'Programmer');
SELECT ename FROM emp2 WHERE title = 'Programmer';
