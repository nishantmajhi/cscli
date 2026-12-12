-- Course: CSC265 Database Management System
-- Unit 7: Multivalued Dependency and Fourth Normal Form; Properties of Decomposition
-- An all-key relation with two independent multivalued facts, the redundancy
-- it causes, an SQL test for an MVD, the 4NF decomposition, a lossless-join
-- check, and an example of a LOSSY decomposition (spurious tuples).
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_fourth_normal_form.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS emp;
DROP TABLE IF EXISTS emp_projects;
DROP TABLE IF EXISTS emp_dependents;
DROP TABLE IF EXISTS emp_proj;
DROP TABLE IF EXISTS r1;
DROP TABLE IF EXISTS r2;

-- EMP(ename, pname, dname): an employee works on projects and has
-- dependents; the two facts are independent:  ename ->> pname | dname
CREATE TABLE emp (ename VARCHAR(10), pname VARCHAR(5), dname VARCHAR(10),
                  PRIMARY KEY (ename, pname, dname));
-- Every project must be paired with every dependent (2 x 2 = 4 rows for Smith)
INSERT INTO emp VALUES ('Smith','X','John'),('Smith','Y','John'),
                       ('Smith','X','Anna'),('Smith','Y','Anna'),
                       ('Brown','W','Jim'),('Brown','X','Jim'),('Brown','Y','Jim');
SELECT * FROM emp ORDER BY ename, pname, dname;

-- MVD test: ename ->> pname holds iff EMP equals the join of its projections
-- on (ename, pname) and (ename, dname). Count tuples in the join not in EMP:
SELECT COUNT(*) AS tuples_missing_from_emp FROM (
    SELECT a.ename, a.pname, b.dname
    FROM (SELECT DISTINCT ename, pname FROM emp) a
    JOIN (SELECT DISTINCT ename, dname FROM emp) b ON a.ename = b.ename
    EXCEPT
    SELECT ename, pname, dname FROM emp
) AS t;     -- 0 -> the MVD holds, so EMP is in BCNF but NOT in 4NF

-- Anomaly: adding a new dependent for Smith needs one row PER project.

-- 4NF decomposition:
CREATE TABLE emp_projects   AS SELECT DISTINCT ename, pname FROM emp;
CREATE TABLE emp_dependents AS SELECT DISTINCT ename, dname FROM emp;
SELECT * FROM emp_projects ORDER BY ename, pname;
SELECT * FROM emp_dependents ORDER BY ename, dname;

-- Now a new dependent is one row:
INSERT INTO emp_dependents VALUES ('Smith', 'Mira');
SELECT p.ename, p.pname, d.dname
FROM emp_projects p JOIN emp_dependents d ON d.ename = p.ename
WHERE p.ename = 'Smith' ORDER BY p.pname, d.dname;

-- ---------- Lossless vs lossy decomposition ----------
-- Rule: R -> (R1, R2) is lossless iff (R1 n R2) -> R1 or (R1 n R2) -> R2.
CREATE TABLE emp_proj (ssn INTEGER, ename VARCHAR(10), pnumber INTEGER,
                       plocation VARCHAR(10), hours INTEGER);
INSERT INTO emp_proj VALUES (1,'Smith',1,'Bellaire',32),(1,'Smith',2,'Sugarland',8),
  (2,'Narayan',3,'Houston',40),(3,'English',1,'Bellaire',20),(3,'English',2,'Sugarland',20),
  (4,'Wong',2,'Sugarland',10),(4,'Wong',3,'Houston',10);

-- Bad split on plocation, which is not a key of either part:
CREATE TABLE r1 AS SELECT DISTINCT ename, plocation FROM emp_proj;
CREATE TABLE r2 AS SELECT DISTINCT ssn, pnumber, hours, plocation FROM emp_proj;
SELECT (SELECT COUNT(*) FROM emp_proj) AS original_rows,
       (SELECT COUNT(*) FROM r1 JOIN r2 ON r1.plocation = r2.plocation) AS rows_after_join;
-- The extra rows are SPURIOUS tuples, e.g. pairs Smith with Wong's ssn:
SELECT r2.ssn, r1.ename, r2.pnumber FROM r1 JOIN r2 ON r1.plocation = r2.plocation
WHERE r1.ename = 'Smith' ORDER BY r2.ssn, r2.pnumber;
