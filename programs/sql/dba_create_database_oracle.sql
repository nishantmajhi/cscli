-- Course: CSC414 Database Administration
-- Unit 1: Introduction - Database Architecture, Creating a Database
-- Creating an Oracle database manually: the parameter file, STARTUP NOMOUNT,
-- CREATE DATABASE (control files, redo logs, SYSTEM/SYSAUX/UNDO/TEMP), the
-- data dictionary scripts, and the startup/shutdown stages.
-- Dialect: Oracle Database 19c (run as SYSDBA in SQL*Plus; most DBAs use DBCA instead)
-- Run: export ORACLE_SID=demo; sqlplus / as sysdba @dba_create_database_oracle.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- Step 1 (shell): create directories and a text parameter file
--   $ORACLE_HOME/dbs/initdemo.ora containing:
--     db_name='demo'
--     control_files=('/u01/oradata/demo/control01.ctl','/u02/oradata/demo/control02.ctl')
--     db_block_size=8192
--     memory_target=1G
--     undo_tablespace='UNDOTBS1'
--     diagnostic_dest='/u01/app/oracle'
--     enable_pluggable_database=false

-- Step 2: start the instance only (memory + background processes; no database yet)
STARTUP NOMOUNT PFILE='?/dbs/initdemo.ora'

-- Step 3: create the database
CREATE DATABASE demo
    USER SYS IDENTIFIED BY "Sys#Pass2024"
    USER SYSTEM IDENTIFIED BY "System#Pass2024"
    LOGFILE GROUP 1 ('/u01/oradata/demo/redo01a.log', '/u02/oradata/demo/redo01b.log') SIZE 100M,
            GROUP 2 ('/u01/oradata/demo/redo02a.log', '/u02/oradata/demo/redo02b.log') SIZE 100M,
            GROUP 3 ('/u01/oradata/demo/redo03a.log', '/u02/oradata/demo/redo03b.log') SIZE 100M
    MAXLOGFILES 16
    MAXDATAFILES 200
    CHARACTER SET AL32UTF8
    NATIONAL CHARACTER SET AL16UTF16
    EXTENT MANAGEMENT LOCAL
    DATAFILE '/u01/oradata/demo/system01.dbf' SIZE 700M REUSE AUTOEXTEND ON NEXT 10M MAXSIZE UNLIMITED
    SYSAUX DATAFILE '/u01/oradata/demo/sysaux01.dbf' SIZE 550M REUSE AUTOEXTEND ON
    DEFAULT TABLESPACE users
        DATAFILE '/u01/oradata/demo/users01.dbf' SIZE 100M REUSE AUTOEXTEND ON
    DEFAULT TEMPORARY TABLESPACE temp
        TEMPFILE '/u01/oradata/demo/temp01.dbf' SIZE 100M REUSE
    UNDO TABLESPACE undotbs1
        DATAFILE '/u01/oradata/demo/undotbs01.dbf' SIZE 200M REUSE AUTOEXTEND ON;

-- Step 4: build the data dictionary views and PL/SQL packages
@?/rdbms/admin/catalog.sql
@?/rdbms/admin/catproc.sql
CONNECT system/"System#Pass2024"
@?/sqlplus/admin/pupbld.sql
CONNECT / AS SYSDBA

-- Step 5: create a server parameter file (binary, changeable with ALTER SYSTEM)
CREATE SPFILE FROM PFILE='?/dbs/initdemo.ora';

-- ===== Startup and shutdown stages =====
--   SHUTDOWN NORMAL       wait for all users to disconnect
--   SHUTDOWN TRANSACTIONAL wait for active transactions to finish
--   SHUTDOWN IMMEDIATE    roll back active transactions, disconnect users (usual choice)
--   SHUTDOWN ABORT        instant; instance recovery needed at next startup
SHUTDOWN IMMEDIATE
STARTUP NOMOUNT          -- reads spfile, allocates SGA, starts background processes
ALTER DATABASE MOUNT;    -- opens the control files
ALTER DATABASE OPEN;     -- opens data files and redo logs; users can connect
-- STARTUP alone does all three; STARTUP RESTRICT allows only DBAs in.

-- Check the result
SELECT name, created, log_mode, open_mode FROM v$database;
SELECT tablespace_name, contents, status FROM dba_tablespaces;
SELECT name FROM v$controlfile;
SELECT group#, member FROM v$logfile ORDER BY group#;

-- Changing a parameter: SCOPE=MEMORY (now), SPFILE (next restart) or BOTH
ALTER SYSTEM SET open_cursors = 500 SCOPE = BOTH;
SHOW PARAMETER open_cursors
