-- Course: CSC265 Database Management System
-- Unit 6: SQL - Data Definition and Data Types
-- Data Definition Language: CREATE TABLE with common data types, ALTER TABLE
-- (add / rename / drop column, rename table) and DROP TABLE.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_ddl_create_alter_drop.sql
--      or: psql -d testdb -f dbms_ddl_create_alter_drop.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

-- Start from a clean slate so the script can be re-run.
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS employee;
DROP TABLE IF EXISTS department;

-- CREATE TABLE: each column has a name and a data type.
--   INTEGER, SMALLINT       exact whole numbers
--   NUMERIC(p, s)           exact decimal: p digits in total, s after the point
--   REAL / DOUBLE PRECISION approximate floating point
--   CHAR(n)                 fixed length string (padded with blanks)
--   VARCHAR(n)              variable length string up to n characters
--   DATE, TIME, TIMESTAMP   temporal types (literal form 'YYYY-MM-DD')
--   BOOLEAN                 TRUE / FALSE (SQLite stores 1 / 0)
CREATE TABLE department (
    dept_no    INTEGER,
    dept_name  VARCHAR(30),
    location   VARCHAR(30)
);

CREATE TABLE employee (
    emp_id     INTEGER,
    first_name VARCHAR(20),
    last_name  VARCHAR(20),
    gender     CHAR(1),
    birth_date DATE,
    salary     NUMERIC(10, 2),
    dept_no    INTEGER
);

INSERT INTO department VALUES (1, 'Research', 'Kathmandu');
INSERT INTO department VALUES (2, 'Accounts', 'Lalitpur');

INSERT INTO employee VALUES (101, 'Ram',   'Sharma',  'M', '1990-04-12', 55000.00, 1);
INSERT INTO employee VALUES (102, 'Sita',  'Thapa',   'F', '1993-11-02', 62000.50, 1);
INSERT INTO employee VALUES (103, 'Hari',  'Karki',   'M', '1988-01-25', 48000.00, 2);

SELECT * FROM employee;

-- ALTER TABLE ... ADD COLUMN: new column is NULL for existing rows
-- unless a DEFAULT is given.
ALTER TABLE employee ADD COLUMN email VARCHAR(50);
ALTER TABLE employee ADD COLUMN is_active BOOLEAN DEFAULT TRUE;

UPDATE employee SET email = lower(first_name) || '@example.com';

SELECT emp_id, first_name, email, is_active FROM employee;

-- ALTER TABLE ... RENAME COLUMN
ALTER TABLE employee RENAME COLUMN birth_date TO dob;

-- ALTER TABLE ... DROP COLUMN
ALTER TABLE employee DROP COLUMN gender;

-- ALTER TABLE ... RENAME TO (rename the whole table)
ALTER TABLE employee RENAME TO staff;

SELECT * FROM staff;

-- Changing a column's type is dialect specific (not supported by SQLite):
--   PostgreSQL: ALTER TABLE staff ALTER COLUMN salary TYPE NUMERIC(12, 2);
--   Oracle    : ALTER TABLE staff MODIFY (salary NUMBER(12, 2));
--   MySQL     : ALTER TABLE staff MODIFY salary DECIMAL(12, 2);

-- CREATE TABLE ... AS SELECT copies structure and data of a query result.
CREATE TABLE research_staff AS
    SELECT emp_id, first_name, salary FROM staff WHERE dept_no = 1;

SELECT * FROM research_staff;

-- DROP TABLE removes both the data and the definition.
-- (DELETE FROM t removes only the rows; the empty table remains.)
DROP TABLE research_staff;
DROP TABLE staff;
DROP TABLE department;
