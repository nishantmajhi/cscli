-- Course: CSC414 Database Administration
-- Unit 3: Working with Tables and Constraints (integrity enforcement, PostgreSQL)
-- Adding constraints to existing tables without long locks (NOT VALID then
-- VALIDATE), deferrable constraints checked at COMMIT, exclusion constraints,
-- cross-table rules with triggers, finding violating rows, and the catalog.
-- Dialect: PostgreSQL 12+
-- Run: psql -d testdb -f dba_postgres_constraints_integrity.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS dba_integrity CASCADE;
CREATE SCHEMA dba_integrity;
SET search_path TO dba_integrity;

CREATE TABLE department (dno INTEGER PRIMARY KEY, dname TEXT NOT NULL, budget NUMERIC);
CREATE TABLE employee (eid INTEGER PRIMARY KEY, name TEXT, salary NUMERIC, dno INTEGER,
                       manager_id INTEGER);
INSERT INTO department VALUES (1, 'IT', 500000), (2, 'HR', 200000);
INSERT INTO employee VALUES (1, 'Asha', 90000, 1, NULL), (2, 'Bikash', -5, 1, 1),
                            (3, 'Chandra', 40000, 9, 1);       -- bad salary, bad dno

-- 1. Find violating rows BEFORE adding a constraint
SELECT * FROM employee WHERE salary <= 0;
SELECT e.* FROM employee e LEFT JOIN department d ON d.dno = e.dno
WHERE e.dno IS NOT NULL AND d.dno IS NULL;

-- 2. NOT VALID: enforce for new rows immediately, check old rows later.
--    Adding is instant; VALIDATE takes only a light lock.
ALTER TABLE employee ADD CONSTRAINT ck_salary_positive CHECK (salary > 0) NOT VALID;
ALTER TABLE employee ADD CONSTRAINT fk_emp_dept FOREIGN KEY (dno) REFERENCES department NOT VALID;
-- EXPECTED ERROR: new rows are already checked
INSERT INTO employee VALUES (4, 'Dipa', 0, 1, 1);
-- EXPECTED ERROR: validation fails while bad rows exist
ALTER TABLE employee VALIDATE CONSTRAINT ck_salary_positive;
-- Fix the data, then validate
UPDATE employee SET salary = 30000 WHERE eid = 2;
UPDATE employee SET dno = 2 WHERE eid = 3;
ALTER TABLE employee VALIDATE CONSTRAINT ck_salary_positive;
ALTER TABLE employee VALIDATE CONSTRAINT fk_emp_dept;

-- 3. Deferrable constraint: circular references inserted in one transaction
ALTER TABLE employee ADD CONSTRAINT fk_emp_manager FOREIGN KEY (manager_id)
    REFERENCES employee (eid) DEFERRABLE INITIALLY IMMEDIATE;
BEGIN;
SET CONSTRAINTS fk_emp_manager DEFERRED;
INSERT INTO employee VALUES (10, 'Hari', 50000, 2, 11);     -- manager 11 does not exist yet
INSERT INTO employee VALUES (11, 'Gita', 60000, 2, 10);
COMMIT;                                                     -- checked here: OK

-- 4. A UNIQUE constraint, and a unique partial index for a rule UNIQUE cannot express
ALTER TABLE department ADD CONSTRAINT uq_dname UNIQUE (dname);
CREATE UNIQUE INDEX uq_one_ceo ON employee ((manager_id IS NULL)) WHERE manager_id IS NULL;
-- EXPECTED ERROR: only one employee may have no manager
INSERT INTO employee VALUES (12, 'Second CEO', 99000, 1, NULL);

-- 5. Exclusion constraint: no two bookings of a room may overlap
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE TABLE room_booking (room INTEGER, during TSRANGE,
                           EXCLUDE USING gist (room WITH =, during WITH &&));
INSERT INTO room_booking VALUES (101, '[2024-06-01 09:00, 2024-06-01 11:00)');
-- EXPECTED ERROR: conflicting key value violates exclusion constraint
INSERT INTO room_booking VALUES (101, '[2024-06-01 10:00, 2024-06-01 12:00)');

-- 6. A business rule spanning tables: total salaries may not exceed the budget
CREATE FUNCTION check_budget() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total NUMERIC;
    v_budget NUMERIC;
BEGIN
    SELECT COALESCE(SUM(salary), 0) INTO v_total FROM employee WHERE dno = NEW.dno;
    SELECT budget INTO v_budget FROM department WHERE dno = NEW.dno;
    IF v_total > v_budget THEN
        RAISE EXCEPTION 'department % salaries (%) exceed budget (%)', NEW.dno, v_total, v_budget;
    END IF;
    RETURN NULL;
END;
$$;
CREATE CONSTRAINT TRIGGER trg_check_budget
    AFTER INSERT OR UPDATE OF salary, dno ON employee
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION check_budget();
-- EXPECTED ERROR at commit: HR budget is 200000
INSERT INTO employee VALUES (13, 'Big Salary', 150000, 2, 10);

-- 7. Domains centralise a rule for many columns
CREATE DOMAIN email_t AS TEXT CHECK (VALUE ~ '^[^@\s]+@[^@\s]+\.[a-z]{2,}$');
ALTER TABLE employee ADD COLUMN email email_t;

-- 8. Catalog: all constraints, their type and whether validated
SELECT conrelid::regclass AS table_name, conname, contype, convalidated, condeferrable,
       pg_get_constraintdef(oid) AS definition
FROM pg_constraint WHERE connamespace = 'dba_integrity'::regnamespace
ORDER BY 1, 2;

SET search_path TO public;
DROP SCHEMA dba_integrity CASCADE;
