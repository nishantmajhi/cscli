-- Course: CSC414 Database Administration
-- Unit 1: Introduction - SQL*Plus Overview
-- The SQL*Plus commands a DBA uses every day: connecting, formatting output,
-- describing objects, substitution variables, spooling to a file, running
-- scripts, and checking which instance/container you are connected to.
-- Dialect: Oracle Database 19c, SQL*Plus client
-- Run: sqlplus system/password@//localhost:1521/ORCLPDB1 @dba_sqlplus_basics.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- Connecting (from the OS shell or with CONNECT inside SQL*Plus):
--   sqlplus / as sysdba                      OS authentication, SYSDBA privilege
--   sqlplus hr/hr@//dbhost:1521/orclpdb1     EZConnect string
--   CONNECT system@orclpdb1                  prompts for the password

-- Environment settings (SQL*Plus commands need no semicolon)
SET LINESIZE 150
SET PAGESIZE 50
SET FEEDBACK ON
SET TIMING ON
SET SERVEROUTPUT ON
COLUMN name   FORMAT A20
COLUMN value  FORMAT A40

-- Who and where am I?
SHOW USER
SHOW CON_NAME
SELECT instance_name, host_name, version, status FROM v$instance;
SELECT name, open_mode, log_mode FROM v$database;
SELECT sys_context('USERENV', 'SESSION_USER') AS session_user,
       sys_context('USERENV', 'DB_NAME') AS db_name FROM dual;

-- A practice table
CREATE TABLE sp_demo (id NUMBER PRIMARY KEY, name VARCHAR2(20), salary NUMBER(10,2));
INSERT INTO sp_demo VALUES (1, 'Asha', 50000);
INSERT INTO sp_demo VALUES (2, 'Bikash', 42000);
COMMIT;

-- DESCRIBE shows the structure of a table, view or procedure
DESCRIBE sp_demo

-- Column formatting
COLUMN salary FORMAT 999,999.99 HEADING 'Monthly|Salary'
SELECT * FROM sp_demo;
CLEAR COLUMNS

-- Substitution variables: &var prompts, DEFINE sets a value
DEFINE min_sal = 45000
SELECT name FROM sp_demo WHERE salary > &min_sal;
UNDEFINE min_sal

-- Bind variables (used by the SQL engine, good for shared cursors)
VARIABLE v_id NUMBER
EXEC :v_id := 2
SELECT name FROM sp_demo WHERE id = :v_id;

-- PL/SQL block with output
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM sp_demo;
    DBMS_OUTPUT.PUT_LINE('Rows in sp_demo: ' || v_count);
END;
/

-- Spool output to a file, e.g. for a report
SPOOL /tmp/sp_demo_report.txt
SELECT * FROM sp_demo;
SPOOL OFF

-- Running scripts: @file runs a script, @@file runs one relative to the current script
-- @?/rdbms/admin/utlrp.sql        (? = ORACLE_HOME; recompiles invalid objects)

-- Showing parameters and errors
SHOW PARAMETER db_block_size
SHOW PARAMETER sga_target
SHOW ERRORS

-- Command history / editing: L (list), / (re-run buffer), EDIT (open editor)

DROP TABLE sp_demo PURGE;
-- EXIT
