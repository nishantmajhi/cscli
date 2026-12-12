-- Course: CSC414 Database Administration
-- Unit 5: Database Security and Auditing
-- Unified auditing policies (actions, privileges, roles, conditions), fine-
-- grained auditing (FGA) of sensitive columns, a trigger-based value audit,
-- reading the audit trail, and purging it.
-- Dialect: Oracle Database 19c (run as a user with AUDIT_ADMIN, e.g. SYSTEM)
-- Run: sqlplus system/password@orclpdb1 @dba_auditing.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- Is pure unified auditing enabled? (TRUE after relinking with uniaud_on)
SELECT value FROM v$option WHERE parameter = 'Unified Auditing';

CREATE TABLE system.payroll (emp_id NUMBER PRIMARY KEY, name VARCHAR2(30), salary NUMBER, bank_acc VARCHAR2(20));
INSERT INTO system.payroll VALUES (1, 'Asha', 80000, 'NIC-0001');
INSERT INTO system.payroll VALUES (2, 'Bikash', 45000, 'NIC-0002');
COMMIT;

-- 1. Unified audit policy on object actions
CREATE AUDIT POLICY pol_payroll_dml
    ACTIONS SELECT ON system.payroll, UPDATE ON system.payroll, DELETE ON system.payroll;
AUDIT POLICY pol_payroll_dml;                          -- for every user
-- AUDIT POLICY pol_payroll_dml BY hr, scott;          -- only for some users
-- AUDIT POLICY pol_payroll_dml WHENEVER NOT SUCCESSFUL;  -- only failed attempts

-- 2. Policy on privileges and on database-wide actions
CREATE AUDIT POLICY pol_dba_actions
    PRIVILEGES CREATE USER, DROP USER, ALTER SYSTEM, GRANT ANY PRIVILEGE
    ACTIONS CREATE TABLE, DROP TABLE, LOGON;
AUDIT POLICY pol_dba_actions;

-- 3. Conditional policy: audit only connections from outside the office network
CREATE AUDIT POLICY pol_outside_access
    ACTIONS ALL ON system.payroll
    WHEN 'SYS_CONTEXT(''USERENV'', ''IP_ADDRESS'') NOT LIKE ''10.0.%'''
    EVALUATE PER SESSION;
AUDIT POLICY pol_outside_access;

-- Predefined policies, e.g. ORA_SECURECONFIG, ORA_LOGON_FAILURES
AUDIT POLICY ora_logon_failures WHENEVER NOT SUCCESSFUL;
SELECT policy_name, enabled_option, entity_name, success, failure FROM audit_unified_enabled_policies;

-- Generate some activity
SELECT * FROM system.payroll WHERE emp_id = 1;
UPDATE system.payroll SET salary = salary + 1000 WHERE emp_id = 2;
COMMIT;

-- 4. Reading the unified audit trail (written asynchronously: flush first)
EXEC DBMS_AUDIT_MGMT.FLUSH_UNIFIED_AUDIT_TRAIL;
SELECT event_timestamp, dbusername, action_name, object_name, return_code, sql_text
FROM unified_audit_trail
WHERE object_name = 'PAYROLL'
ORDER BY event_timestamp DESC FETCH FIRST 20 ROWS ONLY;

-- 5. Fine-grained auditing: record only queries that touch the salary column
--    of high earners
BEGIN
    DBMS_FGA.ADD_POLICY(
        object_schema   => 'SYSTEM',
        object_name     => 'PAYROLL',
        policy_name     => 'FGA_HIGH_SALARY',
        audit_condition => 'SALARY > 50000',
        audit_column    => 'SALARY,BANK_ACC',
        statement_types => 'SELECT,UPDATE');
END;
/
SELECT name FROM system.payroll;                      -- not audited (no salary column)
SELECT name, salary FROM system.payroll;              -- audited (reads Asha's salary)
SELECT db_user, object_name, policy_name, sql_text, timestamp FROM dba_fga_audit_trail
ORDER BY timestamp DESC;

-- 6. Value-based audit with a trigger (keeps old and new values)
CREATE TABLE system.payroll_change (changed_at DATE, changed_by VARCHAR2(30),
                                    emp_id NUMBER, old_salary NUMBER, new_salary NUMBER);
CREATE OR REPLACE TRIGGER system.trg_payroll_change
AFTER UPDATE OF salary ON system.payroll FOR EACH ROW
BEGIN
    INSERT INTO system.payroll_change
    VALUES (SYSDATE, SYS_CONTEXT('USERENV', 'SESSION_USER'), :OLD.emp_id, :OLD.salary, :NEW.salary);
END;
/
UPDATE system.payroll SET salary = 46000 WHERE emp_id = 2;
COMMIT;
SELECT * FROM system.payroll_change;

-- 7. Managing the audit trail size: purge old records
BEGIN
    DBMS_AUDIT_MGMT.SET_LAST_ARCHIVE_TIMESTAMP(
        audit_trail_type  => DBMS_AUDIT_MGMT.AUDIT_TRAIL_UNIFIED,
        last_archive_time => SYSTIMESTAMP - INTERVAL '90' DAY);
    DBMS_AUDIT_MGMT.CLEAN_AUDIT_TRAIL(
        audit_trail_type        => DBMS_AUDIT_MGMT.AUDIT_TRAIL_UNIFIED,
        use_last_arch_timestamp => TRUE);
END;
/

-- ===== Clean up =====
NOAUDIT POLICY pol_payroll_dml;
NOAUDIT POLICY pol_dba_actions;
NOAUDIT POLICY pol_outside_access;
NOAUDIT POLICY ora_logon_failures;
DROP AUDIT POLICY pol_payroll_dml;
DROP AUDIT POLICY pol_dba_actions;
DROP AUDIT POLICY pol_outside_access;
EXEC DBMS_FGA.DROP_POLICY('SYSTEM', 'PAYROLL', 'FGA_HIGH_SALARY');
DROP TABLE system.payroll_change PURGE;
DROP TABLE system.payroll PURGE;
