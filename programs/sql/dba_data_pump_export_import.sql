-- Course: CSC414 Database Administration
-- Unit 4: Data Pump (logical backup, export and import)
-- Directory objects and privileges in SQL, then expdp/impdp command lines
-- for full, schema, table and query-filtered exports, remapping on import,
-- parameter files, and monitoring Data Pump jobs.
-- Dialect: Oracle Database 19c (SQL part); expdp/impdp are OS commands (commented)
-- Run: sqlplus system/password@orclpdb1 @dba_data_pump_export_import.sql ; then the shell commands
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- 1. A directory object maps a name to a server folder that Data Pump writes to
CREATE OR REPLACE DIRECTORY dp_dir AS '/u01/app/oracle/dpdump';
GRANT READ, WRITE ON DIRECTORY dp_dir TO hr;
SELECT directory_name, directory_path FROM dba_directories WHERE directory_name = 'DP_DIR';

-- 2. Exports (run in the OS shell)
-- Whole database:
--   expdp system/password@orclpdb1 FULL=Y DIRECTORY=dp_dir DUMPFILE=full_%U.dmp
--         LOGFILE=full_exp.log PARALLEL=4 COMPRESSION=ALL
-- One schema:
--   expdp system/password@orclpdb1 SCHEMAS=hr DIRECTORY=dp_dir DUMPFILE=hr.dmp LOGFILE=hr_exp.log
-- Selected tables, only some rows:
--   expdp hr/hr@orclpdb1 TABLES=employees,departments DIRECTORY=dp_dir DUMPFILE=emp.dmp
--         QUERY=employees:'"WHERE department_id = 50"'
-- Metadata only (DDL, no rows) or data only:
--   expdp hr/hr@orclpdb1 SCHEMAS=hr CONTENT=METADATA_ONLY DIRECTORY=dp_dir DUMPFILE=hr_ddl.dmp
-- Consistent as of a moment (no changes leak in during a long export):
--   expdp hr/hr@orclpdb1 SCHEMAS=hr FLASHBACK_TIME=SYSTIMESTAMP DIRECTORY=dp_dir DUMPFILE=hr_cons.dmp
-- Exclude / include object types:
--   expdp hr/hr@orclpdb1 SCHEMAS=hr EXCLUDE=STATISTICS EXCLUDE=INDEX:"LIKE 'TMP%'" ...

-- 3. Imports
-- Into the same schema, replacing existing tables:
--   impdp hr/hr@orclpdb1 DIRECTORY=dp_dir DUMPFILE=hr.dmp TABLE_EXISTS_ACTION=REPLACE
-- Into another schema and tablespace:
--   impdp system/password@orclpdb1 DIRECTORY=dp_dir DUMPFILE=hr.dmp
--         REMAP_SCHEMA=hr:hr_test REMAP_TABLESPACE=users:test_data
-- Only generate the DDL into a script without importing anything:
--   impdp system/password@orclpdb1 DIRECTORY=dp_dir DUMPFILE=hr.dmp SQLFILE=hr_ddl.sql
-- Network import straight from another database (no dump file):
--   impdp system/password@testpdb NETWORK_LINK=prod_link SCHEMAS=hr

-- 4. Parameter file (hr_exp.par) to avoid quoting problems:
--   SCHEMAS=hr
--   DIRECTORY=dp_dir
--   DUMPFILE=hr_%U.dmp
--   FILESIZE=2G
--   PARALLEL=2
--   EXCLUDE=STATISTICS
--   expdp system/password@orclpdb1 PARFILE=hr_exp.par

-- 5. Monitoring and controlling jobs
SELECT owner_name, job_name, operation, job_mode, state, degree FROM dba_datapump_jobs;
-- Attach to a running job and control it:
--   expdp system/password ATTACH=SYS_EXPORT_SCHEMA_01
--   Export> STATUS      Export> STOP_JOB=IMMEDIATE      Export> START_JOB      Export> KILL_JOB

-- 6. The same from PL/SQL with the DBMS_DATAPUMP API
DECLARE
    h     NUMBER;
    state VARCHAR2(30);
BEGIN
    h := DBMS_DATAPUMP.OPEN(operation => 'EXPORT', job_mode => 'SCHEMA');
    DBMS_DATAPUMP.ADD_FILE(h, 'hr_api.dmp', 'DP_DIR');
    DBMS_DATAPUMP.ADD_FILE(h, 'hr_api.log', 'DP_DIR',
                           filetype => DBMS_DATAPUMP.KU$_FILE_TYPE_LOG_FILE);
    DBMS_DATAPUMP.METADATA_FILTER(h, 'SCHEMA_EXPR', 'IN (''HR'')');
    DBMS_DATAPUMP.START_JOB(h);
    DBMS_DATAPUMP.WAIT_FOR_JOB(h, state);
    DBMS_OUTPUT.PUT_LINE('Export finished: ' || state);
END;
/

-- Logical (Data Pump) vs physical (RMAN) backup: Data Pump copies objects and
-- rows, is portable across platforms/versions, but cannot roll forward with
-- redo logs; RMAN copies blocks and supports point-in-time recovery.
