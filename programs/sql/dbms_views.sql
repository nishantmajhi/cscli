-- Course: CSC265 Database Management System
-- Unit 6: SQL - Views (Virtual Tables)
-- CREATE VIEW to simplify queries and hide columns, views built on views,
-- views with aggregates and joins, and DROP VIEW. A view stores no data: it
-- always shows the current contents of its base tables.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_views.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP VIEW IF EXISTS well_paid_research;
DROP VIEW IF EXISTS dept_summary;
DROP VIEW IF EXISTS emp_public;
DROP TABLE IF EXISTS employee;
DROP TABLE IF EXISTS department;

CREATE TABLE department (dept_no INTEGER PRIMARY KEY, dept_name VARCHAR(20));
CREATE TABLE employee (
    emp_id  INTEGER PRIMARY KEY,
    name    VARCHAR(20),
    salary  NUMERIC(10,2),
    phone   VARCHAR(15),
    dept_no INTEGER REFERENCES department(dept_no)
);

INSERT INTO department VALUES (1,'Research'),(2,'Admin'),(3,'Sales');
INSERT INTO employee VALUES
 (1,'Anup',70000,'9841000001',1),(2,'Bishnu',52000,'9841000002',1),
 (3,'Chhiring',39000,'9841000003',2),(4,'Durga',61000,'9841000004',3),
 (5,'Eshan',45000,'9841000005',3);

-- 1. A view that hides sensitive columns (salary, phone): external schema
CREATE VIEW emp_public AS
    SELECT e.emp_id, e.name, d.dept_name
    FROM employee e JOIN department d ON e.dept_no = d.dept_no;

SELECT * FROM emp_public;

-- 2. A view with aggregates (computed when queried)
CREATE VIEW dept_summary (dept_name, num_emp, total_salary, avg_salary) AS
    SELECT d.dept_name, COUNT(e.emp_id), SUM(e.salary), AVG(e.salary)
    FROM department d LEFT JOIN employee e ON e.dept_no = d.dept_no
    GROUP BY d.dept_name;

SELECT * FROM dept_summary ORDER BY total_salary DESC;

-- 3. Querying a view exactly like a table
SELECT dept_name FROM dept_summary WHERE num_emp >= 2;

-- 4. A view defined on another view
CREATE VIEW well_paid_research AS
    SELECT p.name FROM emp_public p
    JOIN employee e ON e.emp_id = p.emp_id
    WHERE p.dept_name = 'Research' AND e.salary > 60000;

SELECT * FROM well_paid_research;

-- 5. Views are always up to date: change a base table and query again
UPDATE employee SET salary = 65000 WHERE emp_id = 2;
INSERT INTO employee VALUES (6,'Fulmaya',48000,'9841000006',2);
SELECT * FROM well_paid_research;
SELECT * FROM dept_summary ORDER BY dept_name;

-- 6. Dropping views (dependent views first)
DROP VIEW well_paid_research;
DROP VIEW dept_summary;
DROP VIEW emp_public;

-- Updatable views and WITH CHECK OPTION: see dbms_updatable_views.sql.
-- Materialized views (which DO store data): see dba_partitioning_materialized_views.sql
-- and dw_cube_materialization.sql.
