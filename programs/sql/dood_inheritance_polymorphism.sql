-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 5: Type Hierarchies and Inheritance, Polymorphism (overloading, late binding)
-- A class hierarchy PERSON <- EMPLOYEE <- MANAGER and PERSON <- STUDENT with
-- PostgreSQL table inheritance: queries on the superclass see all subclass
-- objects (substitutability), ONLY restricts to one class, tableoid tells the
-- most specific class, and a "method" area() / describe() is overloaded and
-- dispatched by type (late binding emulated with CASE on the class).
-- Dialect: PostgreSQL (INHERITS, function overloading)
-- Run: psql -d testdb -f dood_inheritance_polymorphism.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS dood_inh CASCADE;
CREATE SCHEMA dood_inh;
SET search_path TO dood_inh;

CREATE TABLE person   (pid SERIAL PRIMARY KEY, name TEXT NOT NULL, birth DATE);
CREATE TABLE employee (salary NUMERIC(10,2), dept TEXT) INHERITS (person);
CREATE TABLE manager  (bonus NUMERIC(10,2))             INHERITS (employee);
CREATE TABLE student  (major TEXT, gpa NUMERIC(3,2))    INHERITS (person);

INSERT INTO person   (name, birth) VALUES ('Visitor Ram', '1970-01-01');
INSERT INTO employee (name, birth, salary, dept) VALUES ('Asha', '1990-04-01', 60000, 'IT');
INSERT INTO manager  (name, birth, salary, dept, bonus) VALUES ('Bikash', '1980-02-02', 90000, 'IT', 15000);
INSERT INTO student  (name, birth, major, gpa) VALUES ('Chandra', '2003-07-07', 'CSIT', 3.6);

-- Substitutability: every employee, manager and student IS-A person
SELECT p.tableoid::regclass AS most_specific_class, p.pid, p.name FROM person p ORDER BY p.pid;
SELECT name FROM ONLY person;                         -- direct instances only
SELECT name, salary FROM employee ORDER BY name;      -- employees incl. managers
-- Inherited attributes plus the subclass's own
SELECT name, birth, salary, bonus FROM manager;

-- ===== Polymorphism 1: overloading (same name, different argument types) =====
CREATE FUNCTION describe(e employee) RETURNS TEXT LANGUAGE sql AS
  $$ SELECT e.name || ' works in ' || e.dept || ' earning ' || e.salary $$;
CREATE FUNCTION describe(s student) RETURNS TEXT LANGUAGE sql AS
  $$ SELECT s.name || ' studies ' || s.major || ' (GPA ' || s.gpa || ')' $$;
CREATE FUNCTION describe(m manager) RETURNS TEXT LANGUAGE sql AS
  $$ SELECT m.name || ' manages ' || m.dept || ' with bonus ' || m.bonus $$;
-- The parser picks the version from the static type of the argument
SELECT describe(e) FROM ONLY employee e;
SELECT describe(s) FROM student s;
SELECT describe(m) FROM manager m;

-- ===== Polymorphism 2: late binding (dispatch on the runtime class) =====
-- A query on PERSON sees rows of many classes; choose the method body by
-- each row's most specific class, like a virtual method call.
CREATE FUNCTION annual_cost(p_pid INTEGER) RETURNS NUMERIC LANGUAGE plpgsql AS $$
DECLARE
    v_class TEXT;
    v_cost  NUMERIC;
BEGIN
    SELECT tableoid::regclass::text INTO v_class FROM person WHERE pid = p_pid;
    CASE v_class
        WHEN 'manager'  THEN SELECT salary + bonus INTO v_cost FROM manager WHERE pid = p_pid;
        WHEN 'employee' THEN SELECT salary INTO v_cost FROM ONLY employee WHERE pid = p_pid;
        WHEN 'student'  THEN v_cost := 0;     -- students are not paid
        ELSE v_cost := NULL;
    END CASE;
    RETURN v_cost;
END;
$$;
SELECT tableoid::regclass AS class, name, annual_cost(pid) FROM person ORDER BY pid;

-- Schema evolution: an attribute added to the superclass is inherited by all
ALTER TABLE person ADD COLUMN email TEXT;
SELECT column_name FROM information_schema.columns
WHERE table_schema = 'dood_inh' AND table_name = 'manager' ORDER BY ordinal_position;

-- Limitation (worth knowing): PRIMARY KEY/UNIQUE are not inherited across the
-- hierarchy, so pid uniqueness relies on the shared sequence.

SET search_path TO public;
DROP SCHEMA dood_inh CASCADE;
