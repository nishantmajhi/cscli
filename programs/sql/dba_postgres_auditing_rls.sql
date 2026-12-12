-- Course: CSC414 Database Administration
-- Unit 5: Database Security and Auditing; Virtual Private Database (PostgreSQL equivalents)
-- A generic audit trigger that records who changed what (old and new rows as
-- JSONB), server log settings for statement auditing, and Row-Level Security
-- policies - PostgreSQL's equivalent of Oracle VPD.
-- Dialect: PostgreSQL 13+ (run as a superuser)
-- Run: psql -d testdb -f dba_postgres_auditing_rls.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS dba_audit CASCADE;
DROP ROLE IF EXISTS ktm_clerk;
DROP ROLE IF EXISTS pkr_clerk;
CREATE SCHEMA dba_audit;
SET search_path TO dba_audit;

-- ===== 1. Trigger-based audit trail =====
CREATE TABLE audit_log (
    id         BIGSERIAL PRIMARY KEY,
    at         TIMESTAMPTZ DEFAULT now(),
    db_user    TEXT DEFAULT current_user,
    client_ip  INET DEFAULT inet_client_addr(),
    table_name TEXT,
    operation  TEXT,
    old_row    JSONB,
    new_row    JSONB
);

CREATE FUNCTION audit_trigger() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
    INSERT INTO dba_audit.audit_log (table_name, operation, old_row, new_row)
    VALUES (TG_TABLE_NAME, TG_OP,
            CASE WHEN TG_OP IN ('UPDATE', 'DELETE') THEN to_jsonb(OLD) END,
            CASE WHEN TG_OP IN ('INSERT', 'UPDATE') THEN to_jsonb(NEW) END);
    RETURN NULL;
END;
$$;

CREATE TABLE loan (loan_id INTEGER PRIMARY KEY, customer TEXT, branch TEXT, amount NUMERIC);
CREATE TRIGGER trg_audit_loan AFTER INSERT OR UPDATE OR DELETE ON loan
    FOR EACH ROW EXECUTE FUNCTION audit_trigger();

INSERT INTO loan VALUES (1, 'Asha', 'KATHMANDU', 500000), (2, 'Bikash', 'POKHARA', 300000),
                        (3, 'Chandra', 'KATHMANDU', 750000);
UPDATE loan SET amount = 550000 WHERE loan_id = 1;
DELETE FROM loan WHERE loan_id = 3;
INSERT INTO loan VALUES (3, 'Chandra', 'KATHMANDU', 750000);

SELECT id, db_user, operation, old_row->>'amount' AS old_amount, new_row->>'amount' AS new_amount
FROM audit_log ORDER BY id;
-- Which columns changed in each UPDATE?
SELECT a.id, n.key AS column_name, a.old_row->n.key AS old_value, n.value AS new_value
FROM audit_log a, jsonb_each(a.new_row) AS n
WHERE a.operation = 'UPDATE' AND a.old_row->n.key IS DISTINCT FROM n.value;

-- ===== 2. Statement and connection auditing in the server log =====
ALTER SYSTEM SET log_connections = on;
ALTER SYSTEM SET log_disconnections = on;
ALTER SYSTEM SET log_statement = 'ddl';            -- none | ddl | mod | all
ALTER SYSTEM SET log_line_prefix = '%m [%p] user=%u db=%d client=%h ';
SELECT pg_reload_conf();
-- Per role:  ALTER ROLE ktm_clerk SET log_statement = 'all';
-- For object-level auditing, the pgaudit extension adds AUDIT-like policies:
--   shared_preload_libraries = 'pgaudit';  ALTER SYSTEM SET pgaudit.log = 'read, write';

-- ===== 3. Row-Level Security (Oracle VPD equivalent) =====
CREATE ROLE ktm_clerk LOGIN PASSWORD 'Ktm#2024';
CREATE ROLE pkr_clerk LOGIN PASSWORD 'Pkr#2024';
CREATE TABLE user_branch (username TEXT PRIMARY KEY, branch TEXT);
INSERT INTO user_branch VALUES ('ktm_clerk', 'KATHMANDU'), ('pkr_clerk', 'POKHARA');
GRANT USAGE ON SCHEMA dba_audit TO ktm_clerk, pkr_clerk;
GRANT SELECT, UPDATE ON loan TO ktm_clerk, pkr_clerk;
GRANT SELECT ON user_branch TO ktm_clerk, pkr_clerk;

ALTER TABLE loan ENABLE ROW LEVEL SECURITY;
-- USING filters visible rows; WITH CHECK validates new/updated rows
CREATE POLICY branch_isolation ON loan
    FOR ALL
    USING (branch = (SELECT branch FROM user_branch WHERE username = current_user))
    WITH CHECK (branch = (SELECT branch FROM user_branch WHERE username = current_user));

SET ROLE ktm_clerk;
SELECT * FROM loan;                                    -- only KATHMANDU loans
UPDATE loan SET amount = 1 WHERE loan_id = 2;          -- UPDATE 0: POKHARA row invisible
-- EXPECTED ERROR: new row violates row-level security policy
UPDATE loan SET branch = 'POKHARA' WHERE loan_id = 1;
RESET ROLE;
SET ROLE pkr_clerk;
SELECT * FROM loan;                                    -- only POKHARA loans
RESET ROLE;

-- Table owners and superusers bypass RLS unless forced:
-- ALTER TABLE loan FORCE ROW LEVEL SECURITY;
SELECT tablename, policyname, cmd, qual, with_check FROM pg_policies WHERE schemaname = 'dba_audit';

-- ===== Clean up =====
ALTER SYSTEM RESET log_connections;
ALTER SYSTEM RESET log_disconnections;
ALTER SYSTEM RESET log_statement;
ALTER SYSTEM RESET log_line_prefix;
SELECT pg_reload_conf();
SET search_path TO public;
DROP SCHEMA dba_audit CASCADE;
DROP ROLE ktm_clerk;
DROP ROLE pkr_clerk;
