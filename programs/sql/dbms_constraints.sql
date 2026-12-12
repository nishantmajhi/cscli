-- Course: CSC265 Database Management System
-- Unit 4: Relational Model Constraints / Unit 6: Specifying Constraints in SQL
-- PRIMARY KEY, FOREIGN KEY (ON DELETE CASCADE / SET NULL / RESTRICT),
-- UNIQUE, CHECK, NOT NULL and DEFAULT, plus statements that violate them.
-- Dialect: standard SQL (the PRAGMA line is SQLite only; delete it for PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_constraints.sql
--      The "EXPECTED ERROR" statements print an error and the script continues.
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

PRAGMA foreign_keys = ON;   -- SQLite checks foreign keys only when this is on

DROP TABLE IF EXISTS works_on;
DROP TABLE IF EXISTS project;
DROP TABLE IF EXISTS employee;
DROP TABLE IF EXISTS department;

CREATE TABLE department (
    dept_no    INTEGER      PRIMARY KEY,                -- entity integrity
    dept_name  VARCHAR(30)  NOT NULL UNIQUE,            -- candidate key
    budget     NUMERIC(12,2) DEFAULT 100000 CHECK (budget >= 0)
);

CREATE TABLE employee (
    emp_id     INTEGER      PRIMARY KEY,
    name       VARCHAR(40)  NOT NULL,
    email      VARCHAR(50)  UNIQUE,
    gender     CHAR(1)      CHECK (gender IN ('M', 'F', 'O')),
    salary     NUMERIC(10,2) NOT NULL CHECK (salary > 0),
    hire_date  DATE         DEFAULT CURRENT_DATE,
    dept_no    INTEGER,
    supervisor INTEGER,
    -- named table-level constraints (names appear in error messages)
    CONSTRAINT fk_emp_dept FOREIGN KEY (dept_no)
        REFERENCES department (dept_no) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_emp_super FOREIGN KEY (supervisor)
        REFERENCES employee (emp_id) ON DELETE SET NULL
);

CREATE TABLE project (
    proj_no    INTEGER PRIMARY KEY,
    proj_name  VARCHAR(30) NOT NULL,
    dept_no    INTEGER NOT NULL,
    CONSTRAINT fk_proj_dept FOREIGN KEY (dept_no)
        REFERENCES department (dept_no) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Composite primary key; deleting an employee or project cascades here.
CREATE TABLE works_on (
    emp_id   INTEGER,
    proj_no  INTEGER,
    hours    NUMERIC(4,1) DEFAULT 0 CHECK (hours BETWEEN 0 AND 60),
    PRIMARY KEY (emp_id, proj_no),
    FOREIGN KEY (emp_id)  REFERENCES employee (emp_id) ON DELETE CASCADE,
    FOREIGN KEY (proj_no) REFERENCES project  (proj_no) ON DELETE CASCADE
);

INSERT INTO department (dept_no, dept_name) VALUES (1, 'Research');   -- budget DEFAULT
INSERT INTO department VALUES (2, 'Admin', 50000);
INSERT INTO department VALUES (3, 'Sales', 75000);

INSERT INTO employee (emp_id, name, email, gender, salary, dept_no, supervisor)
VALUES (1, 'Asha',  'asha@x.com',  'F', 90000, 1, NULL),
       (2, 'Bikash','bikash@x.com','M', 60000, 1, 1),
       (3, 'Chandra','chandra@x.com','M', 45000, 2, 1),
       (4, 'Dipa',  'dipa@x.com',  'F', 52000, 3, 3);

INSERT INTO project VALUES (10, 'ProductX', 1), (20, 'Payroll', 2);
INSERT INTO works_on VALUES (1, 10, 20), (2, 10, 32.5), (3, 20, 40), (2, 20, 7.5);

SELECT * FROM department;
SELECT emp_id, name, salary, dept_no, supervisor FROM employee;

-- ---------- Constraint violations (each one is rejected) ----------
-- EXPECTED ERROR: duplicate primary key (entity integrity)
INSERT INTO department VALUES (1, 'Duplicate', 10);
-- EXPECTED ERROR: NOT NULL violated
INSERT INTO employee (emp_id, name, salary) VALUES (5, NULL, 30000);
-- EXPECTED ERROR: UNIQUE violated
INSERT INTO employee (emp_id, name, email, salary) VALUES (6, 'Eka', 'asha@x.com', 30000);
-- EXPECTED ERROR: CHECK violated (salary must be > 0)
INSERT INTO employee (emp_id, name, salary) VALUES (7, 'Gita', -10);
-- EXPECTED ERROR: CHECK violated (gender domain)
INSERT INTO employee (emp_id, name, gender, salary) VALUES (8, 'Hem', 'X', 30000);
-- EXPECTED ERROR: referential integrity (department 99 does not exist)
INSERT INTO employee (emp_id, name, salary, dept_no) VALUES (9, 'Indra', 30000, 99);
-- EXPECTED ERROR: ON DELETE RESTRICT (project 20 still refers to dept 2)
DELETE FROM department WHERE dept_no = 2;

-- ---------- Referential actions ----------
-- ON DELETE SET NULL: deleting dept 3 sets Dipa's dept_no to NULL.
DELETE FROM department WHERE dept_no = 3;
SELECT emp_id, name, dept_no FROM employee WHERE emp_id = 4;

-- ON DELETE CASCADE: deleting employee 2 removes his works_on rows.
SELECT 'before' AS stage, COUNT(*) AS works_on_rows FROM works_on;
DELETE FROM employee WHERE emp_id = 2;
SELECT 'after' AS stage, COUNT(*) AS works_on_rows FROM works_on;

-- ON UPDATE CASCADE: renumbering dept 1 updates the employees that refer to it.
UPDATE department SET dept_no = 100 WHERE dept_no = 1;
SELECT emp_id, name, dept_no FROM employee ORDER BY emp_id;

-- Constraints can be added after creation (PostgreSQL / Oracle syntax;
-- SQLite cannot add constraints to an existing table):
--   ALTER TABLE employee ADD CONSTRAINT chk_name_len CHECK (length(name) >= 2);
--   ALTER TABLE employee DROP CONSTRAINT chk_name_len;
