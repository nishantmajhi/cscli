-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 6: Object Relational Databases (Oracle object-relational features)
-- Oracle's SQL:1999-style object model: CREATE TYPE ... AS OBJECT with
-- MEMBER/ MAP methods, type inheritance (UNDER, NOT FINAL, overriding),
-- object tables with OIDs, REF / DEREF / VALUE, scoped references, VARRAY and
-- nested tables (collection types), TABLE() unnesting, and an object view.
-- Dialect: Oracle Database 19c (SQL and PL/SQL)
-- Run: sqlplus user/pass@db @dood_oracle_object_types_ref.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

SET SERVEROUTPUT ON
-- Clean start (errors are ignored if the objects do not exist yet)
BEGIN
  FOR s IN (SELECT 'DROP VIEW emp_ov' c FROM dual UNION ALL
            SELECT 'DROP TABLE dept_obj_tab' FROM dual UNION ALL
            SELECT 'DROP TABLE person_tab' FROM dual UNION ALL
            SELECT 'DROP TABLE emp_rel' FROM dual UNION ALL
            SELECT 'DROP TYPE dept_t FORCE' FROM dual UNION ALL
            SELECT 'DROP TYPE project_list_t FORCE' FROM dual UNION ALL
            SELECT 'DROP TYPE project_t FORCE' FROM dual UNION ALL
            SELECT 'DROP TYPE phone_list_t FORCE' FROM dual UNION ALL
            SELECT 'DROP TYPE student_t FORCE' FROM dual UNION ALL
            SELECT 'DROP TYPE employee_t FORCE' FROM dual UNION ALL
            SELECT 'DROP TYPE person_t FORCE' FROM dual UNION ALL
            SELECT 'DROP TYPE address_t FORCE' FROM dual) LOOP
    BEGIN EXECUTE IMMEDIATE s.c; EXCEPTION WHEN OTHERS THEN NULL; END;
  END LOOP;
END;
/

-- ===== 1. Object types, collection types, methods =====
CREATE TYPE address_t AS OBJECT (street VARCHAR2(40), city VARCHAR2(30));
/
CREATE TYPE phone_list_t AS VARRAY(3) OF VARCHAR2(15);
/
CREATE TYPE person_t AS OBJECT (
  pid     NUMBER,
  name    VARCHAR2(40),
  birth   DATE,
  address address_t,
  phones  phone_list_t,
  MEMBER FUNCTION age RETURN NUMBER,
  MEMBER FUNCTION describe RETURN VARCHAR2,
  MAP MEMBER FUNCTION sort_key RETURN NUMBER       -- used for ORDER BY / comparisons
) NOT FINAL;
/
CREATE TYPE BODY person_t AS
  MEMBER FUNCTION age RETURN NUMBER IS
  BEGIN
    RETURN TRUNC(MONTHS_BETWEEN(SYSDATE, birth) / 12);
  END;
  MEMBER FUNCTION describe RETURN VARCHAR2 IS
  BEGIN
    RETURN name || ' (' || SELF.age() || ' yrs)';
  END;
  MAP MEMBER FUNCTION sort_key RETURN NUMBER IS
  BEGIN
    RETURN pid;
  END;
END;
/

-- ===== 2. Inheritance: subtypes with overriding methods =====
CREATE TYPE employee_t UNDER person_t (
  salary NUMBER(10,2),
  OVERRIDING MEMBER FUNCTION describe RETURN VARCHAR2
) NOT FINAL;
/
CREATE TYPE BODY employee_t AS
  OVERRIDING MEMBER FUNCTION describe RETURN VARCHAR2 IS
  BEGIN
    RETURN name || ' earns ' || salary;
  END;
END;
/
CREATE TYPE student_t UNDER person_t (
  major VARCHAR2(20),
  OVERRIDING MEMBER FUNCTION describe RETURN VARCHAR2
);
/
CREATE TYPE BODY student_t AS
  OVERRIDING MEMBER FUNCTION describe RETURN VARCHAR2 IS
  BEGIN
    RETURN name || ' studies ' || major;
  END;
END;
/

-- ===== 3. Object table: each row is an object with a system OID =====
CREATE TABLE person_tab OF person_t (pid PRIMARY KEY) OBJECT IDENTIFIER IS SYSTEM GENERATED;

INSERT INTO person_tab VALUES (person_t(1, 'Ram', DATE '1970-01-01',
        address_t('Thamel', 'Kathmandu'), phone_list_t('01-4411223')));
INSERT INTO person_tab VALUES (employee_t(2, 'Asha', DATE '1990-04-01',
        address_t('Baneshwor', 'Kathmandu'), phone_list_t('9841000001', '01-4000000'), 60000));
INSERT INTO person_tab VALUES (student_t(3, 'Chandra', DATE '2003-07-07',
        address_t('Lakeside', 'Pokhara'), phone_list_t(), 'CSIT'));
COMMIT;

-- Substitutability and late binding: describe() runs the subtype's version
SELECT p.pid, p.name, p.describe() AS described, p.address.city AS city
FROM person_tab p ORDER BY VALUE(p);
-- Only employees, with subtype attributes via TREAT
SELECT p.name, TREAT(VALUE(p) AS employee_t).salary AS salary
FROM person_tab p WHERE VALUE(p) IS OF (employee_t);
-- Unnest the VARRAY
SELECT p.name, t.COLUMN_VALUE AS phone FROM person_tab p, TABLE(p.phones) t;

-- ===== 4. REF, DEREF and nested tables =====
CREATE TYPE project_t AS OBJECT (pname VARCHAR2(30), hours NUMBER);
/
CREATE TYPE project_list_t AS TABLE OF project_t;
/
CREATE TYPE dept_t AS OBJECT (
  dname    VARCHAR2(30),
  manager  REF person_t,              -- reference to an object in person_tab
  projects project_list_t             -- nested table
);
/
CREATE TABLE dept_obj_tab OF dept_t (
  manager SCOPE IS person_tab          -- scoped REF: must point into person_tab
) NESTED TABLE projects STORE AS dept_projects_nt;

INSERT INTO dept_obj_tab
SELECT dept_t('Research', REF(p),
              project_list_t(project_t('ProductX', 32.5), project_t('ProductY', 7.5)))
FROM person_tab p WHERE p.pid = 2;
COMMIT;

-- Implicit dereference by path, explicit DEREF, and the REF value itself
SELECT d.dname, d.manager.name AS manager_name, DEREF(d.manager).describe() AS mgr
FROM dept_obj_tab d;
SELECT d.dname, REF(p) AS ref_value FROM dept_obj_tab d, person_tab p
WHERE d.manager = REF(p);
-- Query inside the nested table
SELECT d.dname, np.pname, np.hours FROM dept_obj_tab d, TABLE(d.projects) np;
-- Insert into the nested table of one department
INSERT INTO TABLE (SELECT d.projects FROM dept_obj_tab d WHERE d.dname = 'Research')
VALUES (project_t('ProductZ', 10));
-- Dangling references can be detected
SELECT d.dname FROM dept_obj_tab d WHERE d.manager IS DANGLING;

-- ===== 5. Object view over a plain relational table =====
CREATE TABLE emp_rel (eno NUMBER PRIMARY KEY, ename VARCHAR2(40), city VARCHAR2(30), sal NUMBER);
INSERT INTO emp_rel VALUES (10, 'Bikash', 'Pokhara', 50000);
CREATE VIEW emp_ov OF employee_t WITH OBJECT IDENTIFIER (pid) AS
  SELECT e.eno, e.ename, CAST(NULL AS DATE), address_t(NULL, e.city), phone_list_t(), e.sal
  FROM emp_rel e;
SELECT v.name, v.address.city, v.describe() FROM emp_ov v;

-- PL/SQL working with objects
DECLARE
  v_p person_t;
BEGIN
  SELECT VALUE(p) INTO v_p FROM person_tab p WHERE p.pid = 1;
  v_p.address.city := 'Lalitpur';
  UPDATE person_tab p SET VALUE(p) = v_p WHERE p.pid = 1;
  DBMS_OUTPUT.PUT_LINE('Moved: ' || v_p.describe() || ' to ' || v_p.address.city);
END;
/

-- Clean up
DROP VIEW emp_ov;
DROP TABLE emp_rel;
DROP TABLE dept_obj_tab;
DROP TABLE person_tab;
DROP TYPE dept_t;
DROP TYPE project_list_t;
DROP TYPE project_t;
DROP TYPE student_t;
DROP TYPE employee_t;
DROP TYPE person_t;
DROP TYPE phone_list_t;
DROP TYPE address_t;
