-- Course: CSC414 Database Administration
-- Unit 3: Managing Database Objects - Trigger
-- Oracle triggers: BEFORE/AFTER row triggers with :NEW/:OLD, conditional
-- predicates (INSERTING/UPDATING/DELETING), WHEN clause, statement triggers,
-- an INSTEAD OF trigger on a view, a compound trigger, and DDL / logon
-- system triggers used by DBAs.
-- Dialect: Oracle Database 19c PL/SQL (system triggers need ADMINISTER DATABASE TRIGGER)
-- Run: sqlplus system/password@orclpdb1 @dba_plsql_triggers.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

SET SERVEROUTPUT ON

CREATE TABLE tr_dept (deptno NUMBER PRIMARY KEY, dname VARCHAR2(20), emp_count NUMBER DEFAULT 0);
CREATE TABLE tr_emp (empno NUMBER PRIMARY KEY, ename VARCHAR2(20), salary NUMBER(10,2),
                     deptno NUMBER REFERENCES tr_dept, modified_by VARCHAR2(30), modified_on DATE);
CREATE TABLE tr_audit (log_time TIMESTAMP DEFAULT SYSTIMESTAMP, username VARCHAR2(30),
                       action VARCHAR2(10), empno NUMBER, old_sal NUMBER, new_sal NUMBER);
INSERT INTO tr_dept (deptno, dname) VALUES (10, 'IT');
INSERT INTO tr_dept (deptno, dname) VALUES (20, 'HR');
COMMIT;

-- 1. BEFORE row trigger: validate and set derived columns
CREATE OR REPLACE TRIGGER trg_emp_before
BEFORE INSERT OR UPDATE ON tr_emp
FOR EACH ROW
BEGIN
    IF :NEW.salary < 15000 THEN
        RAISE_APPLICATION_ERROR(-20010, 'Salary below minimum wage');
    END IF;
    :NEW.ename       := INITCAP(:NEW.ename);
    :NEW.modified_by := USER;
    :NEW.modified_on := SYSDATE;
END;
/

-- 2. AFTER row trigger with conditional predicates: audit trail
CREATE OR REPLACE TRIGGER trg_emp_audit
AFTER INSERT OR UPDATE OF salary OR DELETE ON tr_emp
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO tr_audit (username, action, empno, new_sal) VALUES (USER, 'INSERT', :NEW.empno, :NEW.salary);
    ELSIF UPDATING THEN
        INSERT INTO tr_audit (username, action, empno, old_sal, new_sal)
        VALUES (USER, 'UPDATE', :NEW.empno, :OLD.salary, :NEW.salary);
    ELSIF DELETING THEN
        INSERT INTO tr_audit (username, action, empno, old_sal) VALUES (USER, 'DELETE', :OLD.empno, :OLD.salary);
    END IF;
END;
/

-- 3. WHEN clause: fire only for big raises (no colon before NEW in WHEN)
CREATE OR REPLACE TRIGGER trg_big_raise
AFTER UPDATE OF salary ON tr_emp
FOR EACH ROW
WHEN (NEW.salary > OLD.salary * 1.5)
BEGIN
    DBMS_OUTPUT.PUT_LINE('Warning: salary of ' || :NEW.ename || ' raised by more than 50%');
END;
/

-- 4. Keep a derived count in the parent table
CREATE OR REPLACE TRIGGER trg_dept_count
AFTER INSERT OR DELETE OR UPDATE OF deptno ON tr_emp
FOR EACH ROW
BEGIN
    IF INSERTING OR UPDATING THEN
        UPDATE tr_dept SET emp_count = emp_count + 1 WHERE deptno = :NEW.deptno;
    END IF;
    IF DELETING OR UPDATING THEN
        UPDATE tr_dept SET emp_count = emp_count - 1 WHERE deptno = :OLD.deptno;
    END IF;
END;
/

-- 5. Statement-level trigger: no changes on Saturdays (if you run this script
--    on a Saturday, the inserts below are refused - that is the point)
CREATE OR REPLACE TRIGGER trg_emp_office_hours
BEFORE INSERT OR UPDATE OR DELETE ON tr_emp
BEGIN
    IF TO_CHAR(SYSDATE, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') = 'SAT' THEN
        RAISE_APPLICATION_ERROR(-20020, 'No changes to employees on Saturday');
    END IF;
END;
/

-- Fire them
INSERT INTO tr_emp (empno, ename, salary, deptno) VALUES (1, 'asha rai', 40000, 10);
INSERT INTO tr_emp (empno, ename, salary, deptno) VALUES (2, 'BIKASH', 30000, 10);
UPDATE tr_emp SET salary = 70000 WHERE empno = 2;         -- prints warning
UPDATE tr_emp SET deptno = 20 WHERE empno = 1;
DELETE FROM tr_emp WHERE empno = 2;
COMMIT;
SELECT * FROM tr_emp;
SELECT * FROM tr_dept;
SELECT action, empno, old_sal, new_sal FROM tr_audit ORDER BY log_time;

-- 6. INSTEAD OF trigger makes a join view updatable
CREATE OR REPLACE VIEW v_emp_dept AS
    SELECT e.empno, e.ename, e.salary, d.dname FROM tr_emp e JOIN tr_dept d ON d.deptno = e.deptno;
CREATE OR REPLACE TRIGGER trg_v_emp_dept_ins
INSTEAD OF INSERT ON v_emp_dept
FOR EACH ROW
DECLARE
    v_deptno tr_dept.deptno%TYPE;
BEGIN
    SELECT deptno INTO v_deptno FROM tr_dept WHERE dname = :NEW.dname;
    INSERT INTO tr_emp (empno, ename, salary, deptno) VALUES (:NEW.empno, :NEW.ename, :NEW.salary, v_deptno);
END;
/
INSERT INTO v_emp_dept (empno, ename, salary, dname) VALUES (3, 'chhiring', 45000, 'HR');

-- 7. Compound trigger: avoids the "mutating table" error by collecting rows
--    in the row section and checking the table in the AFTER STATEMENT section
CREATE OR REPLACE TRIGGER trg_max_salary_ratio
FOR UPDATE OF salary ON tr_emp
COMPOUND TRIGGER
    TYPE t_ids IS TABLE OF tr_emp.empno%TYPE;
    g_ids t_ids := t_ids();
    v_max NUMBER;                 -- declarations belong to the trigger,
    v_min NUMBER;                 -- not to the timing-point sections
    AFTER EACH ROW IS
    BEGIN
        g_ids.EXTEND;
        g_ids(g_ids.LAST) := :NEW.empno;
    END AFTER EACH ROW;
    AFTER STATEMENT IS
    BEGIN
        SELECT MAX(salary), MIN(salary) INTO v_max, v_min FROM tr_emp;
        IF v_max > 10 * v_min THEN
            RAISE_APPLICATION_ERROR(-20030, 'Highest salary may not exceed 10x the lowest');
        END IF;
    END AFTER STATEMENT;
END trg_max_salary_ratio;
/

-- 8. System triggers for the DBA: log DDL and logons
CREATE TABLE ddl_log (event_time DATE, username VARCHAR2(30), event VARCHAR2(30),
                      obj_type VARCHAR2(30), obj_name VARCHAR2(128));
CREATE OR REPLACE TRIGGER trg_ddl_log
AFTER DDL ON SCHEMA
BEGIN
    INSERT INTO ddl_log VALUES (SYSDATE, ORA_LOGIN_USER, ORA_SYSEVENT,
                                ORA_DICT_OBJ_TYPE, ORA_DICT_OBJ_NAME);
END;
/
CREATE TABLE tr_tmp (x NUMBER);
DROP TABLE tr_tmp PURGE;
SELECT * FROM ddl_log;
-- Logon trigger (database level):
-- CREATE OR REPLACE TRIGGER trg_logon AFTER LOGON ON DATABASE
-- BEGIN
--     INSERT INTO system.logon_log VALUES (SYSDATE, ORA_LOGIN_USER, SYS_CONTEXT('USERENV','IP_ADDRESS'));
-- END;
-- /

-- Managing triggers
SELECT trigger_name, trigger_type, triggering_event, status FROM user_triggers;
ALTER TRIGGER trg_emp_office_hours DISABLE;
ALTER TABLE tr_emp ENABLE ALL TRIGGERS;

-- Clean up
DROP TRIGGER trg_ddl_log;
DROP TABLE ddl_log PURGE;
DROP VIEW v_emp_dept;
DROP TABLE tr_audit PURGE;
DROP TABLE tr_emp PURGE;
DROP TABLE tr_dept PURGE;
