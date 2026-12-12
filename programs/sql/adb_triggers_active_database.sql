-- Course: CSC475 Advanced Database
-- Unit 5: Active Database Concepts and Triggers (Event-Condition-Action rules)
-- BEFORE row triggers that validate/modify data, AFTER row triggers for an
-- audit trail and derived totals, a statement-level trigger, a WHEN condition,
-- and trigger management (disable/drop).
-- Dialect: PostgreSQL (PL/pgSQL trigger functions)
-- Run: psql -d testdb -f adb_triggers_active_database.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS adb_trig CASCADE;
CREATE SCHEMA adb_trig;
SET search_path TO adb_trig;

CREATE TABLE department (dno INTEGER PRIMARY KEY, dname VARCHAR(20),
                         total_salary NUMERIC(12,2) DEFAULT 0);
CREATE TABLE employee (ssn INTEGER PRIMARY KEY, name VARCHAR(20), salary NUMERIC(10,2),
                       dno INTEGER REFERENCES department(dno), updated_at TIMESTAMP);
CREATE TABLE salary_audit (id SERIAL PRIMARY KEY, ssn INTEGER, operation CHAR(1),
                           old_salary NUMERIC(10,2), new_salary NUMERIC(10,2),
                           changed_by TEXT DEFAULT current_user, changed_at TIMESTAMP DEFAULT now());
CREATE TABLE statement_log (id SERIAL PRIMARY KEY, event TEXT, at TIMESTAMP DEFAULT now());

INSERT INTO department (dno, dname) VALUES (1,'Research'),(2,'Admin');

-- RULE 1 (BEFORE, row): Event INSERT/UPDATE; Condition salary invalid;
-- Action reject. Also normalizes the name and stamps updated_at.
CREATE FUNCTION check_employee() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.salary < 10000 THEN
        RAISE EXCEPTION 'salary % is below the minimum wage', NEW.salary;
    END IF;
    NEW.name := initcap(NEW.name);     -- a BEFORE trigger may change NEW
    NEW.updated_at := now();
    RETURN NEW;                        -- returning NULL would silently skip the row
END;
$$;
CREATE TRIGGER trg_check_employee
    BEFORE INSERT OR UPDATE ON employee
    FOR EACH ROW EXECUTE FUNCTION check_employee();

-- RULE 2 (AFTER, row): keep department.total_salary consistent (derived data)
CREATE FUNCTION maintain_total() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP IN ('INSERT', 'UPDATE') AND NEW.dno IS NOT NULL THEN
        UPDATE department SET total_salary = total_salary + NEW.salary WHERE dno = NEW.dno;
    END IF;
    IF TG_OP IN ('UPDATE', 'DELETE') AND OLD.dno IS NOT NULL THEN
        UPDATE department SET total_salary = total_salary - OLD.salary WHERE dno = OLD.dno;
    END IF;
    RETURN NULL;                       -- result of an AFTER trigger is ignored
END;
$$;
CREATE TRIGGER trg_total_salary
    AFTER INSERT OR UPDATE OF salary, dno OR DELETE ON employee
    FOR EACH ROW EXECUTE FUNCTION maintain_total();

-- RULE 3 (AFTER, row, with WHEN condition): audit only real salary changes
CREATE FUNCTION audit_salary() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        INSERT INTO salary_audit (ssn, operation, old_salary) VALUES (OLD.ssn, 'D', OLD.salary);
    ELSIF TG_OP = 'INSERT' THEN
        INSERT INTO salary_audit (ssn, operation, new_salary) VALUES (NEW.ssn, 'I', NEW.salary);
    ELSE
        INSERT INTO salary_audit (ssn, operation, old_salary, new_salary)
        VALUES (NEW.ssn, 'U', OLD.salary, NEW.salary);
    END IF;
    RETURN NULL;
END;
$$;
CREATE TRIGGER trg_audit_insert_delete
    AFTER INSERT OR DELETE ON employee
    FOR EACH ROW EXECUTE FUNCTION audit_salary();
CREATE TRIGGER trg_audit_update
    AFTER UPDATE ON employee
    FOR EACH ROW WHEN (OLD.salary IS DISTINCT FROM NEW.salary)
    EXECUTE FUNCTION audit_salary();

-- RULE 4 (statement level): fires once per statement, however many rows change
CREATE FUNCTION log_statement() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO statement_log (event) VALUES (TG_OP || ' on ' || TG_TABLE_NAME);
    RETURN NULL;
END;
$$;
CREATE TRIGGER trg_log_statement
    AFTER INSERT OR UPDATE OR DELETE ON employee
    FOR EACH STATEMENT EXECUTE FUNCTION log_statement();

-- ---------- Fire the rules ----------
INSERT INTO employee (ssn, name, salary, dno) VALUES
    (1, 'john smith', 30000, 1), (2, 'FRANKLIN WONG', 40000, 1), (3, 'alicia', 25000, 2);
SELECT ssn, name, salary, dno FROM employee ORDER BY ssn;     -- names capitalized
SELECT * FROM department ORDER BY dno;                        -- totals maintained

UPDATE employee SET salary = salary * 1.10 WHERE dno = 1;     -- 2 rows, 1 statement
UPDATE employee SET dno = 1 WHERE ssn = 3;                    -- moves salary between depts
UPDATE employee SET name = 'Alicia Z' WHERE ssn = 3;          -- no audit row (WHEN false)
DELETE FROM employee WHERE ssn = 2;
-- EXPECTED ERROR: rejected by trg_check_employee
INSERT INTO employee (ssn, name, salary, dno) VALUES (9, 'low pay', 500, 2);

SELECT * FROM department ORDER BY dno;
SELECT ssn, operation, old_salary, new_salary FROM salary_audit ORDER BY id;
SELECT event FROM statement_log ORDER BY id;

-- ---------- Managing triggers ----------
SELECT trigger_name, action_timing, event_manipulation, action_orientation
FROM information_schema.triggers WHERE trigger_schema = 'adb_trig'
ORDER BY trigger_name, event_manipulation;
ALTER TABLE employee DISABLE TRIGGER trg_log_statement;
ALTER TABLE employee ENABLE TRIGGER trg_log_statement;
DROP TRIGGER trg_log_statement ON employee;

SET search_path TO public;
DROP SCHEMA adb_trig CASCADE;
