-- Course: CSC414 Database Administration
-- Unit 7: Database Tuning - AWR, ADDM, Tuning SQL, SQL Tuning Advisor
-- Execution plans (EXPLAIN PLAN, DBMS_XPLAN), optimizer statistics
-- (DBMS_STATS), finding expensive SQL in V$SQL, wait events, AWR snapshots
-- and reports, ADDM findings, the SQL Tuning Advisor, memory advisors, and
-- reducing network traffic with array fetch / bulk binds.
-- Dialect: Oracle Database 19c (AWR/ADDM/advisors need the Diagnostics and Tuning Packs)
-- Run: sqlplus system/password@orclpdb1 @dba_tuning_awr_addm_sqltune.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

SET LINESIZE 200 PAGESIZE 100 SERVEROUTPUT ON
CREATE TABLE tun_orders AS
    SELECT LEVEL AS order_id, MOD(LEVEL, 5000) AS cust_id,
           TRUNC(SYSDATE) - MOD(LEVEL, 1000) AS order_date,
           ROUND(DBMS_RANDOM.VALUE(100, 10000), 2) AS amount
    FROM dual CONNECT BY LEVEL <= 200000;

-- ===== 1. Statistics: the optimizer is only as good as its statistics =====
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'TUN_ORDERS', estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE, method_opt => 'FOR ALL COLUMNS SIZE AUTO', cascade => TRUE);
SELECT table_name, num_rows, blocks, last_analyzed FROM user_tables WHERE table_name = 'TUN_ORDERS';
SELECT column_name, num_distinct, histogram FROM user_tab_col_statistics WHERE table_name = 'TUN_ORDERS';

-- ===== 2. Execution plans =====
EXPLAIN PLAN FOR SELECT * FROM tun_orders WHERE cust_id = 42;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);                 -- TABLE ACCESS FULL
CREATE INDEX idx_tun_cust ON tun_orders (cust_id);
EXPLAIN PLAN FOR SELECT * FROM tun_orders WHERE cust_id = 42;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);                 -- INDEX RANGE SCAN
-- Actual row counts of the last execution
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*) FROM tun_orders WHERE cust_id = 42;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
-- SQL*Plus autotrace:  SET AUTOTRACE TRACEONLY EXPLAIN STATISTICS

-- ===== 3. Find the most expensive SQL statements =====
SELECT sql_id, executions, ROUND(elapsed_time / 1e6, 2) AS elapsed_s,
       buffer_gets, disk_reads, SUBSTR(sql_text, 1, 60) AS sql_text
FROM v$sql ORDER BY elapsed_time DESC FETCH FIRST 10 ROWS ONLY;

-- ===== 4. Wait events: what sessions are waiting for =====
SELECT event, total_waits, ROUND(time_waited_micro / 1e6) AS seconds
FROM v$system_event WHERE wait_class <> 'Idle' ORDER BY time_waited_micro DESC FETCH FIRST 10 ROWS ONLY;
SELECT sid, username, event, wait_class, seconds_in_wait, sql_id
FROM v$session WHERE status = 'ACTIVE' AND username IS NOT NULL;
-- Active Session History (sampled every second)
SELECT event, COUNT(*) AS samples FROM v$active_session_history
WHERE sample_time > SYSDATE - 1/24 GROUP BY event ORDER BY samples DESC FETCH FIRST 5 ROWS ONLY;

-- ===== 5. AWR: Automatic Workload Repository snapshots and reports =====
EXEC DBMS_WORKLOAD_REPOSITORY.CREATE_SNAPSHOT;
-- ... run the workload ...
BEGIN
    FOR i IN 1 .. 200 LOOP
        FOR r IN (SELECT SUM(amount) s FROM tun_orders WHERE cust_id = MOD(i, 5000)) LOOP NULL; END LOOP;
    END LOOP;
END;
/
EXEC DBMS_WORKLOAD_REPOSITORY.CREATE_SNAPSHOT;
SELECT snap_id, begin_interval_time, end_interval_time FROM dba_hist_snapshot
ORDER BY snap_id DESC FETCH FIRST 3 ROWS ONLY;
-- Report between two snapshots (interactive script):  @?/rdbms/admin/awrrpt.sql
-- Retention and interval:
EXEC DBMS_WORKLOAD_REPOSITORY.MODIFY_SNAPSHOT_SETTINGS(retention => 11520, interval => 30);

-- ===== 6. ADDM: Automatic Database Diagnostic Monitor analyses AWR snapshots =====
-- Report for the last two snapshots:  @?/rdbms/admin/addmrpt.sql
SELECT task_name, finding_name, type, impact, message FROM dba_advisor_findings
WHERE task_name IN (SELECT task_name FROM dba_advisor_tasks WHERE advisor_name = 'ADDM')
ORDER BY impact DESC FETCH FIRST 10 ROWS ONLY;

-- ===== 7. SQL Tuning Advisor for one statement =====
DECLARE
    v_task VARCHAR2(64);
BEGIN
    v_task := DBMS_SQLTUNE.CREATE_TUNING_TASK(
                  sql_text  => 'SELECT * FROM tun_orders WHERE amount > 9990 ORDER BY order_date',
                  task_name => 'TUNE_ORDERS_AMOUNT',
                  time_limit => 60);
    DBMS_SQLTUNE.EXECUTE_TUNING_TASK('TUNE_ORDERS_AMOUNT');
END;
/
SELECT DBMS_SQLTUNE.REPORT_TUNING_TASK('TUNE_ORDERS_AMOUNT') AS recommendations FROM dual;
EXEC DBMS_SQLTUNE.DROP_TUNING_TASK('TUNE_ORDERS_AMOUNT');

-- ===== 8. Memory advisors =====
SELECT size_for_estimate AS cache_mb, estd_physical_read_factor FROM v$db_cache_advice
WHERE name = 'DEFAULT' AND advice_status = 'ON';
SELECT pga_target_for_estimate / 1048576 AS pga_mb, estd_pga_cache_hit_percentage FROM v$pga_target_advice;
SELECT shared_pool_size_for_estimate AS sp_mb, estd_lc_time_saved FROM v$shared_pool_advice;

-- ===== 9. Tuning data manipulation and network traffic =====
-- Bulk binds: one round trip/context switch instead of one per row
DECLARE
    TYPE t_ids IS TABLE OF tun_orders.order_id%TYPE;
    v_ids t_ids;
BEGIN
    SELECT order_id BULK COLLECT INTO v_ids FROM tun_orders WHERE cust_id = 7;
    FORALL i IN 1 .. v_ids.COUNT
        UPDATE tun_orders SET amount = amount * 1.01 WHERE order_id = v_ids(i);
    DBMS_OUTPUT.PUT_LINE('Updated ' || SQL%ROWCOUNT || ' rows');
    ROLLBACK;
END;
/
-- Fetch more rows per round trip in SQL*Plus (default 15):
SET ARRAYSIZE 500
-- Bind variables avoid hard parses (shared pool reuse):
VARIABLE c NUMBER
EXEC :c := 42
SELECT COUNT(*) FROM tun_orders WHERE cust_id = :c;
-- Tuning in multitenant: AWR can be taken per PDB (awr_pdb_autoflush_enabled)
-- and resource plans limit CPU per PDB.

DROP TABLE tun_orders PURGE;
