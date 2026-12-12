-- Course: CSC414 Database Administration
-- Unit 4: Flashback Operations
-- Flashback Query (AS OF), Flashback Versions Query, Flashback Transaction
-- Query, Flashback Table to a timestamp/SCN, Flashback Drop with the recycle
-- bin, and Flashback Database with restore points.
-- Dialect: Oracle Database 19c (undo retention for queries; FRA for flashback database)
-- Run: sqlplus hr/hr@orclpdb1 @dba_flashback_operations.sql  (a normal user with
--      SELECT_CATALOG_ROLE: the recycle bin is not used for objects in SYSTEM)
-- Checked on: not checked (no Oracle server available here); reviewed by hand

SET SERVEROUTPUT ON
SHOW PARAMETER undo_retention

CREATE TABLE fb_account (acc_no NUMBER PRIMARY KEY, holder VARCHAR2(20), balance NUMBER);
ALTER TABLE fb_account ENABLE ROW MOVEMENT;       -- needed later by FLASHBACK TABLE
INSERT INTO fb_account VALUES (1, 'Hari', 10000);
INSERT INTO fb_account VALUES (2, 'Sita', 5000);
COMMIT;

-- Remember the current SCN (system change number) and time
COLUMN scn_before NEW_VALUE scn_before
SELECT current_scn AS scn_before FROM v$database;
EXEC DBMS_SESSION.SLEEP(2)

-- A "mistake": update and delete, committed
UPDATE fb_account SET balance = 0 WHERE acc_no = 1;
DELETE FROM fb_account WHERE acc_no = 2;
COMMIT;
UPDATE fb_account SET balance = 100 WHERE acc_no = 1;
COMMIT;

-- 1. Flashback Query: see the table as it was (uses undo data)
SELECT * FROM fb_account AS OF SCN &scn_before;
SELECT * FROM fb_account AS OF TIMESTAMP (SYSTIMESTAMP - INTERVAL '1' MINUTE);

-- Repair just the lost row from the past image
INSERT INTO fb_account
    SELECT * FROM fb_account AS OF SCN &scn_before WHERE acc_no = 2;
COMMIT;

-- 2. Flashback Versions Query: every committed version of a row in a window
SELECT versions_startscn, versions_endscn, versions_operation, versions_xid, balance
FROM fb_account VERSIONS BETWEEN SCN &scn_before AND MAXVALUE
WHERE acc_no = 1
ORDER BY versions_startscn NULLS FIRST;

-- 3. Flashback Transaction Query: the undo SQL of a transaction
--    (needs supplemental logging: ALTER DATABASE ADD SUPPLEMENTAL LOG DATA;)
SELECT xid, operation, undo_sql FROM flashback_transaction_query
WHERE table_name = 'FB_ACCOUNT' AND commit_scn > &scn_before;

-- 4. Flashback Table: rewind the whole table (row movement enabled above)
FLASHBACK TABLE fb_account TO SCN &scn_before;
SELECT * FROM fb_account;

-- 5. Flashback Drop: dropped tables go to the recycle bin
DROP TABLE fb_account;
SELECT object_name, original_name, type, droptime FROM user_recyclebin;
FLASHBACK TABLE fb_account TO BEFORE DROP;
-- or under a new name:  FLASHBACK TABLE fb_account TO BEFORE DROP RENAME TO fb_account_old;
SELECT COUNT(*) FROM fb_account;
-- PURGE skips the recycle bin; PURGE RECYCLEBIN empties it
DROP TABLE fb_account PURGE;
PURGE RECYCLEBIN;

-- 6. Flashback Database: rewind the entire database (needs FRA and flashback logs)
--    As SYSDBA in the CDB root / non-CDB:
--   ALTER SYSTEM SET db_flashback_retention_target = 1440;   -- minutes
--   ALTER DATABASE FLASHBACK ON;
--   CREATE RESTORE POINT before_upgrade GUARANTEE FLASHBACK DATABASE;
--   ... risky change, e.g. application upgrade ...
--   SHUTDOWN IMMEDIATE
--   STARTUP MOUNT
--   FLASHBACK DATABASE TO RESTORE POINT before_upgrade;
--   ALTER DATABASE OPEN RESETLOGS;
--   DROP RESTORE POINT before_upgrade;
SELECT flashback_on FROM v$database;
SELECT name, scn, time, guarantee_flashback_database FROM v$restore_point;
SELECT oldest_flashback_scn, oldest_flashback_time, retention_target FROM v$flashback_database_log;

-- 7. Flashback Data Archive (long-term history of a table, 11g+):
--   CREATE FLASHBACK ARCHIVE fda_1yr TABLESPACE fda_ts RETENTION 1 YEAR;
--   ALTER TABLE hr.employees FLASHBACK ARCHIVE fda_1yr;
