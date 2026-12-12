-- Course: CSC265 Database Management System
-- Unit 6: SQL - Views (view update and WITH CHECK OPTION)
-- Which views can be updated, how an UPDATE on a view changes the base table,
-- WITH CHECK OPTION, and making a join view updatable with an INSTEAD OF trigger.
-- Dialect: PostgreSQL (auto-updatable views since 9.3)
-- Run: psql -d testdb -f dbms_updatable_views.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dbms_uview CASCADE;
CREATE SCHEMA dbms_uview;
SET search_path TO dbms_uview;

CREATE TABLE department (dept_no INTEGER PRIMARY KEY, dept_name VARCHAR(20));
CREATE TABLE employee (
    emp_id  INTEGER PRIMARY KEY,
    name    VARCHAR(20) NOT NULL,
    salary  NUMERIC(10,2),
    dept_no INTEGER REFERENCES department(dept_no)
);
INSERT INTO department VALUES (1,'Research'),(2,'Admin');
INSERT INTO employee VALUES (1,'Anup',70000,1),(2,'Bishnu',52000,1),(3,'Chhiring',39000,2);

-- 1. A simple view on ONE table, no DISTINCT / GROUP BY / aggregates:
--    it is automatically updatable.
CREATE VIEW research_emp AS
    SELECT emp_id, name, salary, dept_no FROM employee WHERE dept_no = 1;

UPDATE research_emp SET salary = salary * 1.10 WHERE name = 'Bishnu';
INSERT INTO research_emp VALUES (4, 'Deepika', 58000, 1);
SELECT * FROM employee ORDER BY emp_id;          -- base table changed

-- Without CHECK OPTION a row can "disappear" from the view after insert:
INSERT INTO research_emp VALUES (5, 'Eshan', 41000, 2);   -- allowed, but
SELECT * FROM research_emp;                               -- Eshan not visible

-- 2. WITH CHECK OPTION rejects changes that would move a row out of the view
CREATE VIEW research_emp_checked AS
    SELECT emp_id, name, salary, dept_no FROM employee WHERE dept_no = 1
    WITH CHECK OPTION;

INSERT INTO research_emp_checked VALUES (6, 'Firoj', 45000, 1);   -- OK
-- EXPECTED ERROR: new row violates check option for view
INSERT INTO research_emp_checked VALUES (7, 'Gopal', 45000, 2);

-- 3. A view with an aggregate is NOT updatable
CREATE VIEW dept_total AS
    SELECT dept_no, SUM(salary) AS total FROM employee GROUP BY dept_no;
-- EXPECTED ERROR: cannot update view "dept_total"
UPDATE dept_total SET total = 0 WHERE dept_no = 1;

-- 4. A join view is not automatically updatable; an INSTEAD OF trigger
--    tells the DBMS how to translate the change to the base tables.
CREATE VIEW emp_dept AS
    SELECT e.emp_id, e.name, d.dept_name
    FROM employee e JOIN department d ON d.dept_no = e.dept_no;

CREATE FUNCTION emp_dept_update() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE employee
    SET name    = NEW.name,
        dept_no = (SELECT dept_no FROM department WHERE dept_name = NEW.dept_name)
    WHERE emp_id = OLD.emp_id;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_emp_dept_update
    INSTEAD OF UPDATE ON emp_dept
    FOR EACH ROW EXECUTE FUNCTION emp_dept_update();

UPDATE emp_dept SET dept_name = 'Admin' WHERE name = 'Anup';
SELECT * FROM emp_dept ORDER BY emp_id;

-- Clean up
SET search_path TO public;
DROP SCHEMA dbms_uview CASCADE;
