-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 2: View Management, Data Security, Semantic Integrity Control
-- Global views over fragments (and why only some are updatable), views
-- used for security (each branch sees its fragment), and semantic integrity
-- constraints that span fragments: a global key and a global aggregate rule
-- enforced with triggers, which in a real DDBMS would need remote checks.
-- Dialect: PostgreSQL (fragments shown as tables in one database)
-- Run: psql -d testdb -f dood_distributed_views_integrity.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS dood_views CASCADE;
DROP ROLE IF EXISTS ktm_manager;
CREATE SCHEMA dood_views;
SET search_path TO dood_views;

-- Horizontal fragments of EMP stored at two sites
CREATE TABLE emp_ktm (eno INTEGER PRIMARY KEY, ename TEXT, salary NUMERIC, branch TEXT DEFAULT 'KTM'
                      CHECK (branch = 'KTM'));
CREATE TABLE emp_pkr (eno INTEGER PRIMARY KEY, ename TEXT, salary NUMERIC, branch TEXT DEFAULT 'PKR'
                      CHECK (branch = 'PKR'));
INSERT INTO emp_ktm (eno, ename, salary) VALUES (1, 'Asha', 60000), (2, 'Bikash', 45000);
INSERT INTO emp_pkr (eno, ename, salary) VALUES (3, 'Chandra', 50000);

-- ===== 1. View management =====
CREATE VIEW emp AS                                   -- global relation
    SELECT eno, ename, salary, branch FROM emp_ktm
    UNION ALL
    SELECT eno, ename, salary, branch FROM emp_pkr;
CREATE VIEW payroll_by_branch AS
    SELECT branch, COUNT(*) AS staff, SUM(salary) AS total FROM emp GROUP BY branch;
SELECT * FROM emp ORDER BY eno;
SELECT * FROM payroll_by_branch;

-- A UNION view is not automatically updatable; route inserts to the right
-- fragment with an INSTEAD OF trigger (the "fragmentation transparency" for updates)
CREATE FUNCTION emp_insert_router() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.branch = 'KTM' THEN
        INSERT INTO emp_ktm VALUES (NEW.eno, NEW.ename, NEW.salary, NEW.branch);
    ELSIF NEW.branch = 'PKR' THEN
        INSERT INTO emp_pkr VALUES (NEW.eno, NEW.ename, NEW.salary, NEW.branch);
    ELSE
        RAISE EXCEPTION 'no fragment for branch %', NEW.branch;
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_emp_insert INSTEAD OF INSERT ON emp
    FOR EACH ROW EXECUTE FUNCTION emp_insert_router();
INSERT INTO emp VALUES (4, 'Dipa', 52000, 'PKR');
SELECT * FROM emp_pkr ORDER BY eno;

-- Materialized view = a snapshot replicated at a site, refreshed periodically
CREATE MATERIALIZED VIEW payroll_snapshot AS SELECT * FROM payroll_by_branch;
REFRESH MATERIALIZED VIEW payroll_snapshot;

-- ===== 2. Data security with views =====
CREATE ROLE ktm_manager LOGIN PASSWORD 'Ktm#2024';
CREATE VIEW emp_ktm_public AS SELECT eno, ename FROM emp_ktm;          -- no salary column
GRANT USAGE ON SCHEMA dood_views TO ktm_manager;
GRANT SELECT ON emp_ktm_public TO ktm_manager;
SET ROLE ktm_manager;
SELECT * FROM emp_ktm_public;
-- EXPECTED ERROR: permission denied for table emp_pkr
SELECT * FROM emp_pkr;
RESET ROLE;

-- ===== 3. Semantic integrity control across fragments =====
-- (a) Global key: eno must be unique over ALL fragments, which no single
--     local PRIMARY KEY can guarantee.
CREATE FUNCTION check_global_eno() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM dood_views.emp WHERE eno = NEW.eno AND branch <> NEW.branch) THEN
        RAISE EXCEPTION 'eno % already exists at another site', NEW.eno;
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_global_eno_ktm BEFORE INSERT OR UPDATE OF eno ON emp_ktm
    FOR EACH ROW EXECUTE FUNCTION check_global_eno();
CREATE TRIGGER trg_global_eno_pkr BEFORE INSERT OR UPDATE OF eno ON emp_pkr
    FOR EACH ROW EXECUTE FUNCTION check_global_eno();
-- EXPECTED ERROR: eno 3 already exists at another site
INSERT INTO emp_ktm (eno, ename, salary) VALUES (3, 'Duplicate', 40000);

-- (b) Global aggregate constraint: total payroll of the company <= 250000.
--     Checking it requires data from every site (a "global, set-oriented" assertion).
CREATE FUNCTION check_total_payroll() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT SUM(salary) INTO v_total FROM dood_views.emp;
    IF v_total > 250000 THEN
        RAISE EXCEPTION 'company payroll % exceeds 250000', v_total;
    END IF;
    RETURN NULL;
END;
$$;
CREATE TRIGGER trg_payroll_ktm AFTER INSERT OR UPDATE OF salary ON emp_ktm
    FOR EACH STATEMENT EXECUTE FUNCTION check_total_payroll();
CREATE TRIGGER trg_payroll_pkr AFTER INSERT OR UPDATE OF salary ON emp_pkr
    FOR EACH STATEMENT EXECUTE FUNCTION check_total_payroll();
-- EXPECTED ERROR: payroll would become 207000 + 50000 = 257000
UPDATE emp_ktm SET salary = salary + 50000 WHERE eno = 1;
-- Allowed:
UPDATE emp_ktm SET salary = salary + 5000 WHERE eno = 2;
SELECT * FROM payroll_by_branch;

-- In a real DDBMS, (a) and (b) need messages to remote sites (or a
-- pre-computed "compiled assertion" kept at each site) - costly, so designers
-- prefer constraints that can be checked locally (e.g. the CHECK on branch).

SET search_path TO public;
DROP SCHEMA dood_views CASCADE;
DROP ROLE ktm_manager;
