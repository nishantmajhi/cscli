-- Course: CSC414 Database Administration
-- Unit 4: Backup and Recovery Overview; User-Managed Backup and Recovery
-- Cold (consistent) and hot (online) backups done with OS copy commands, and
-- recovery of a lost data file, a tablespace, and point-in-time (incomplete)
-- recovery. A commented script: OS commands are shown with HOST.
-- Dialect: Oracle Database 19c, SQL*Plus as SYSDBA, database in ARCHIVELOG mode
-- Run: read and execute step by step: sqlplus / as sysdba  (paths are examples)
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- ===== Backup strategy (write it down before you need it) =====
--  * Level of loss acceptable (RPO) and time to restore (RTO)
--  * Full weekly + incremental daily (RMAN), archived logs every hour
--  * Keep copies off-site; TEST restores regularly

-- Which files make up the database?
SELECT name FROM v$datafile;
SELECT name FROM v$controlfile;
SELECT member FROM v$logfile;
SELECT name FROM v$tempfile;              -- temp files need no backup (re-created)

-- ===== 1. Cold (offline, consistent) backup - works in NOARCHIVELOG too =====
-- SHUTDOWN IMMEDIATE
-- HOST mkdir -p /backup/cold
-- HOST cp /u01/oradata/ORCL/*.dbf /u01/oradata/ORCL/*.ctl /u01/oradata/ORCL/*.log /backup/cold/
-- HOST cp $ORACLE_HOME/dbs/spfileORCL.ora /backup/cold/
-- STARTUP

-- ===== 2. Hot (online) backup - requires ARCHIVELOG mode =====
ARCHIVE LOG LIST
-- Whole database in backup mode (or per tablespace: ALTER TABLESPACE users BEGIN BACKUP)
ALTER DATABASE BEGIN BACKUP;
SELECT file#, status, change# FROM v$backup;          -- ACTIVE = in backup mode
HOST cp /u01/oradata/ORCL/*.dbf /backup/hot/
ALTER DATABASE END BACKUP;
ALTER SYSTEM ARCHIVE LOG CURRENT;                    -- archive redo needed for consistency
ALTER DATABASE BACKUP CONTROLFILE TO '/backup/hot/control.bkp' REUSE;

-- ===== 3. Recovering a lost NON-SYSTEM data file while the database stays open =====
-- Symptom: ORA-01116 / ORA-01110 when users touch the USERS tablespace.
ALTER DATABASE DATAFILE '/u01/oradata/ORCL/users01.dbf' OFFLINE;
HOST cp /backup/hot/users01.dbf /u01/oradata/ORCL/users01.dbf
RECOVER DATAFILE '/u01/oradata/ORCL/users01.dbf';    -- applies archived + online redo
ALTER DATABASE DATAFILE '/u01/oradata/ORCL/users01.dbf' ONLINE;

-- Tablespace-level variant:
-- ALTER TABLESPACE users OFFLINE IMMEDIATE;
-- (restore its files)  RECOVER TABLESPACE users;  ALTER TABLESPACE users ONLINE;

-- ===== 4. Lost SYSTEM data file: database must be mounted, not open =====
-- SHUTDOWN ABORT
-- HOST cp /backup/hot/system01.dbf /u01/oradata/ORCL/system01.dbf
-- STARTUP MOUNT
-- RECOVER DATABASE;
-- ALTER DATABASE OPEN;

-- ===== 5. Incomplete (point-in-time) recovery: undo a user error =====
-- Someone dropped an important table at 10:42. Restore ALL data files from
-- a backup taken before that time and roll forward only to 10:40.
-- SHUTDOWN IMMEDIATE
-- HOST cp /backup/hot/*.dbf /u01/oradata/ORCL/
-- STARTUP MOUNT
-- RECOVER DATABASE UNTIL TIME '2024-06-15:10:40:00';
--     (alternatives: UNTIL CANCEL, UNTIL CHANGE <scn>)
-- ALTER DATABASE OPEN RESETLOGS;           -- new incarnation; take a new backup now!

-- ===== 6. Loss of all control files =====
-- STARTUP NOMOUNT
-- HOST cp /backup/hot/control.bkp /u01/oradata/ORCL/control01.ctl
-- HOST cp /backup/hot/control.bkp /u02/oradata/ORCL/control02.ctl
-- ALTER DATABASE MOUNT;
-- RECOVER DATABASE USING BACKUP CONTROLFILE UNTIL CANCEL;
-- ALTER DATABASE OPEN RESETLOGS;

-- ===== 7. Loss of an inactive online redo log member =====
-- ALTER DATABASE DROP LOGFILE MEMBER '/u02/oradata/ORCL/redo02b.log';
-- ALTER DATABASE ADD LOGFILE MEMBER '/u02/oradata/ORCL/redo02b.log' TO GROUP 2;

-- Files needing recovery and the archived logs required
SELECT file#, error, change#, time FROM v$recover_file;
SELECT thread#, sequence#, name FROM v$recovery_log;

-- RMAN automates all of this: see dba_rman_backup_recovery.sql
