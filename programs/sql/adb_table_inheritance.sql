-- Course: CSC475 Advanced Database
-- Unit 2: Object Database Concepts - Type Hierarchies and Inheritance
-- PostgreSQL table inheritance: subtables INHERIT the columns of a supertable,
-- queries on the parent include children (substitutability), ONLY restricts
-- to the parent, tableoid tells which subtable a row came from, and the
-- limitations (keys/foreign keys are not inherited).
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f adb_table_inheritance.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_inherit CASCADE;
CREATE SCHEMA adb_inherit;
SET search_path TO adb_inherit;

-- Superclass PERSON and its subclasses
CREATE TABLE person (
    pid    INTEGER PRIMARY KEY,
    name   VARCHAR(20) NOT NULL,
    city   VARCHAR(15)
);
CREATE TABLE student (
    program VARCHAR(10),
    gpa     NUMERIC(3,2) CHECK (gpa BETWEEN 0 AND 4)
) INHERITS (person);
CREATE TABLE faculty (
    rank    VARCHAR(20),
    salary  NUMERIC(10,2)
) INHERITS (person);
-- Multi-level: teaching assistant IS-A student (and gets a stipend)
CREATE TABLE teaching_assistant (
    stipend NUMERIC(8,2)
) INHERITS (student);

INSERT INTO person  VALUES (1, 'Visitor Ram', 'Kathmandu');
INSERT INTO student VALUES (2, 'Asmita', 'Lalitpur', 'CSIT', 3.6);
INSERT INTO student VALUES (3, 'Bikal',  'Bhaktapur', 'BIT', 3.1);
INSERT INTO faculty VALUES (4, 'Dr. Koirala', 'Kathmandu', 'Professor', 150000);
INSERT INTO teaching_assistant VALUES (5, 'Chetan', 'Pokhara', 'CSIT', 3.9, 15000);

-- 1. Querying the parent returns rows of ALL subtables (inherited columns only)
SELECT pid, name, city FROM person ORDER BY pid;

-- 2. tableoid::regclass shows the actual table of each row
SELECT tableoid::regclass AS stored_in, pid, name FROM person ORDER BY pid;

-- 3. ONLY: just the rows stored in the parent itself
SELECT pid, name FROM ONLY person;

-- 4. Querying a subtable also includes ITS subtables (TA is a student)
SELECT pid, name, program, gpa FROM student ORDER BY pid;
SELECT pid, name FROM ONLY student ORDER BY pid;

-- 5. Updates and deletes on the parent propagate to children too
UPDATE person SET city = 'Kathmandu' WHERE name = 'Chetan';
SELECT name, city, stipend FROM teaching_assistant;

-- 6. Polymorphic report: count per actual type
SELECT tableoid::regclass AS type, COUNT(*) FROM person GROUP BY tableoid ORDER BY 1;

-- 7. Limitation: PRIMARY KEY / UNIQUE are NOT inherited, so a duplicate pid in
--    a child table is accepted (pid 2 already exists in student):
INSERT INTO faculty VALUES (2, 'Duplicate Id', 'Butwal', 'Lecturer', 60000);
SELECT pid, COUNT(*) FROM person GROUP BY pid HAVING COUNT(*) > 1;
--    CHECK and NOT NULL constraints ARE inherited:
-- EXPECTED ERROR: null value in column "name" violates not-null constraint
INSERT INTO teaching_assistant (pid, name) VALUES (9, NULL);

-- 8. Adding a column to the parent adds it to every child
ALTER TABLE person ADD COLUMN email VARCHAR(40);
SELECT column_name FROM information_schema.columns
WHERE table_schema = 'adb_inherit' AND table_name = 'teaching_assistant'
ORDER BY ordinal_position;

-- 9. The catalog of the hierarchy
SELECT inhrelid::regclass AS child, inhparent::regclass AS parent
FROM pg_inherits
WHERE inhparent::regclass::text IN ('person', 'student') ORDER BY 2, 1;

-- Note: declarative partitioning (adb_partitioning.sql) is built on the same
-- mechanism. Oracle's object types use "CREATE TYPE ... UNDER ..." instead;
-- see dood_oracle_object_types_ref.sql.

SET search_path TO public;
DROP SCHEMA adb_inherit CASCADE;
