-- Course: CSC265 Database Management System
-- Unit 5: The Relational Algebra
-- Each relational algebra operation written as an SQL query: SELECT (sigma),
-- PROJECT (pi), RENAME (rho), UNION, INTERSECTION, DIFFERENCE, CARTESIAN
-- PRODUCT, THETA/EQUI/NATURAL JOIN, DIVISION, outer joins and aggregation.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_relational_algebra.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS works_on;
DROP TABLE IF EXISTS project;
DROP TABLE IF EXISTS employee;

CREATE TABLE employee (ssn INTEGER PRIMARY KEY, fname VARCHAR(15), salary INTEGER,
                       dno INTEGER, super_ssn INTEGER);
CREATE TABLE project  (pnumber INTEGER PRIMARY KEY, pname VARCHAR(15), dnum INTEGER);
CREATE TABLE works_on (essn INTEGER, pno INTEGER, hours NUMERIC(4,1),
                       PRIMARY KEY (essn, pno));

INSERT INTO employee VALUES (1,'John',30000,5,2),(2,'Franklin',40000,5,8),
  (3,'Alicia',25000,4,7),(4,'Jennifer',43000,4,8),(5,'Ramesh',38000,5,2),
  (6,'Joyce',25000,5,2),(7,'Ahmad',25000,4,4),(8,'James',55000,1,NULL);
INSERT INTO project VALUES (1,'ProductX',5),(2,'ProductY',5),(3,'ProductZ',5),
  (10,'Computerization',4),(20,'Reorganization',1),(30,'Newbenefits',4);
INSERT INTO works_on VALUES (1,1,32.5),(1,2,7.5),(5,3,40),(6,1,20),(6,2,20),
  (2,2,10),(2,3,10),(2,10,10),(2,20,10),(3,30,30),(3,10,10),(7,10,35),
  (7,30,5),(4,30,20),(4,20,15),(8,20,NULL);

-- 1. SELECT:  sigma_{dno=4 AND salary>25000}(EMPLOYEE)
SELECT * FROM employee WHERE dno = 4 AND salary > 25000;

-- 2. PROJECT: pi_{salary}(EMPLOYEE)
--    Relational algebra works on sets, so SQL needs DISTINCT to match it.
SELECT DISTINCT salary FROM employee;

-- 3. Sequence of operations and RENAME (rho):
--    DEP5_EMPS <- sigma_{dno=5}(EMPLOYEE)
--    RESULT(first_name, pay) <- pi_{fname, salary}(DEP5_EMPS)
SELECT dep5_emps.fname AS first_name, dep5_emps.salary AS pay
FROM (SELECT * FROM employee WHERE dno = 5) AS dep5_emps;

-- 4. UNION: SSNs of employees who work in dept 5 OR supervise someone in dept 5
--    RESULT1 <- pi_{ssn}(sigma_{dno=5}(EMPLOYEE))
--    RESULT2 <- pi_{super_ssn}(sigma_{dno=5}(EMPLOYEE))
SELECT ssn FROM employee WHERE dno = 5
UNION
SELECT super_ssn FROM employee WHERE dno = 5
ORDER BY 1;

-- 5. INTERSECTION: employees who work in dept 5 AND supervise someone
SELECT ssn FROM employee WHERE dno = 5
INTERSECT
SELECT super_ssn FROM employee;

-- 6. DIFFERENCE: employees who supervise nobody
SELECT ssn FROM employee
EXCEPT
SELECT super_ssn FROM employee WHERE super_ssn IS NOT NULL
ORDER BY 1;

-- 7. CARTESIAN PRODUCT: EMPLOYEE x PROJECT (8 x 6 = 48 tuples)
SELECT COUNT(*) AS product_size FROM employee, project;

-- 8. THETA JOIN = sigma_condition(R x S):  employee JOIN_{salary > 40000 AND dno = dnum} project
SELECT e.fname, p.pname FROM employee e, project p
WHERE e.dno = p.dnum AND e.salary > 40000;

-- 9. EQUIJOIN: works_on JOIN_{pno = pnumber} project
SELECT w.essn, w.pno, p.pnumber, p.pname
FROM works_on w JOIN project p ON w.pno = p.pnumber
WHERE w.essn = 1;

-- 10. NATURAL JOIN (*): rename so the join attribute has the same name
SELECT * FROM (SELECT essn, pno AS pnumber, hours FROM works_on) AS w
NATURAL JOIN project
WHERE essn = 1;

-- 11. DIVISION: R(essn, pno) / S(pno)
--     "Employees who work on ALL projects that John (ssn 1) works on"
--     Method A, by counting:
SELECT w.essn
FROM works_on w
WHERE w.pno IN (SELECT pno FROM works_on WHERE essn = 1)
GROUP BY w.essn
HAVING COUNT(DISTINCT w.pno) = (SELECT COUNT(*) FROM works_on WHERE essn = 1);

--     Method B, the algebra definition T <- pi_X(R) - pi_X((pi_X(R) x S) - R):
SELECT DISTINCT essn FROM works_on
EXCEPT
SELECT essn FROM (
    SELECT r.essn, s.pno
    FROM (SELECT DISTINCT essn FROM works_on) r,
         (SELECT pno FROM works_on WHERE essn = 1) s
    EXCEPT
    SELECT essn, pno FROM works_on
) AS missing
ORDER BY 1;

-- 12. LEFT OUTER JOIN: every employee with the dept's projects numbered >= 20 (NULL if none)
SELECT e.fname, p.pname
FROM employee e LEFT JOIN project p ON e.dno = p.dnum AND p.pnumber >= 20;

-- 13. Aggregate function (script-F):  dno F COUNT ssn, AVERAGE salary (EMPLOYEE)
SELECT dno, COUNT(ssn) AS no_of_employees, AVG(salary) AS average_sal
FROM employee GROUP BY dno ORDER BY dno;

-- 14. Generalized projection: pi_{fname, salary*0.1 -> bonus}(EMPLOYEE)
SELECT fname, salary * 0.1 AS bonus FROM employee;
