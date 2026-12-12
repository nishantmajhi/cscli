-- Course: CSC265 Database Management System
-- Unit 6: SQL - Complex Retrieval Queries (ANY / SOME / ALL comparisons)
-- "> ALL", "> ANY", "= ANY" (same as IN), "<> ALL" (same as NOT IN), with
-- equivalent rewrites using MAX/MIN that work everywhere.
-- Dialect: PostgreSQL (also Oracle/MySQL/SQL Server; SQLite has no ANY/ALL)
-- Run: psql -d testdb -f dbms_subquery_any_all.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dbms_anyall CASCADE;
CREATE SCHEMA dbms_anyall;
SET search_path TO dbms_anyall;

CREATE TABLE employee (
    emp_id  INTEGER PRIMARY KEY,
    name    VARCHAR(20),
    dept_no INTEGER,
    salary  NUMERIC(10,2)
);

INSERT INTO employee VALUES
    (1,'Amit',5,30000),(2,'Bina',5,40000),(3,'Chiri',5,38000),
    (4,'Dawa',4,25000),(5,'Elina',4,43000),(6,'Ganesh',1,55000),
    (7,'Hira',4,25000);

-- 1. > ALL: greater than every value returned (Elmasri Q: salary greater
--    than the salary of all employees in department 5)
SELECT name, salary FROM employee
WHERE salary > ALL (SELECT salary FROM employee WHERE dept_no = 5);
--    equivalent:
SELECT name, salary FROM employee
WHERE salary > (SELECT MAX(salary) FROM employee WHERE dept_no = 5);

-- 2. > ANY (SOME is a synonym): greater than at least one value
SELECT name, salary FROM employee
WHERE salary > ANY (SELECT salary FROM employee WHERE dept_no = 4);
--    equivalent:
SELECT name, salary FROM employee
WHERE salary > (SELECT MIN(salary) FROM employee WHERE dept_no = 4);

-- 3. = ANY is the same as IN
SELECT name FROM employee
WHERE dept_no = ANY (SELECT dept_no FROM employee WHERE salary > 50000);

-- 4. <> ALL is the same as NOT IN
SELECT name FROM employee
WHERE dept_no <> ALL (SELECT dept_no FROM employee WHERE salary > 50000);

-- 5. <= ALL: the lowest paid employee(s)
SELECT name, salary FROM employee
WHERE salary <= ALL (SELECT salary FROM employee);

-- 6. Edge cases: on an EMPTY subquery, "> ALL" is TRUE for every row and
--    "> ANY" is FALSE for every row.
SELECT COUNT(*) AS all_on_empty FROM employee
WHERE salary > ALL (SELECT salary FROM employee WHERE dept_no = 99);   -- 7
SELECT COUNT(*) AS any_on_empty FROM employee
WHERE salary > ANY (SELECT salary FROM employee WHERE dept_no = 99);   -- 0

-- 7. PostgreSQL also allows ANY/ALL over an array value
SELECT name FROM employee WHERE dept_no = ANY (ARRAY[1, 4]);

-- Clean up
SET search_path TO public;
DROP SCHEMA dbms_anyall CASCADE;
