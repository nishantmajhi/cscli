-- Course: CSC414 Database Administration
-- Unit 2: Managing Control Files, Online Redo Logs and Archive Logs; Multiplexing
-- Multiplexing the control file, backing it up, adding/dropping redo log
-- groups and members, log switches and checkpoints, and enabling ARCHIVELOG
-- mode with archive destinations.
-- Dialect: Oracle Database 19c (run as SYSDBA; non-CDB or CDB root; paths are examples)
-- Run: sqlplus / as sysdba @dba_control_files_redo_logs.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- ===== Control files =====
SELECT name, status FROM v$controlfile;
SHOW PARAMETER control_files

-- Multiplex: add a third copy on another disk.
-- 1) record the new list in the spfile, 2) shut down, 3) copy the file at
--    OS level, 4) start up.
ALTER SYSTEM SET control_files =
    '/u01/oradata/ORCL/control01.ctl',
    '/u02/oradata/ORCL/control02.ctl',
    '/u03/oradata/ORCL/control03.ctl' SCOPE = SPFILE;
SHUTDOWN IMMEDIATE
HOST cp /u01/oradata/ORCL/control01.ctl /u03/oradata/ORCL/control03.ctl
STARTUP

-- Back up the control file: binary copy, and a CREATE CONTROLFILE script (trace)
ALTER DATABASE BACKUP CONTROLFILE TO '/backup/control_backup.ctl' REUSE;
ALTER DATABASE BACKUP CONTROLFILE TO TRACE AS '/backup/create_control.sql' REUSE;
-- Contents of the control file (record sections)
SELECT type, records_total, records_used FROM v$controlfile_record_section;

-- ===== Online redo logs =====
SELECT group#, thread#, sequence#, ROUND(bytes / 1048576) AS mb, members, status, archived
FROM v$log ORDER BY group#;
SELECT group#, member, status FROM v$logfile ORDER BY group#;

-- Add a new group with two members (multiplexed on different disks)
ALTER DATABASE ADD LOGFILE GROUP 4
    ('/u01/oradata/ORCL/redo04a.log', '/u02/oradata/ORCL/redo04b.log') SIZE 200M;
-- Add a member to an existing group
ALTER DATABASE ADD LOGFILE MEMBER '/u02/oradata/ORCL/redo01b.log' TO GROUP 1;

-- Force a log switch and a checkpoint
ALTER SYSTEM SWITCH LOGFILE;
ALTER SYSTEM CHECKPOINT;

-- A group can be dropped only when it is INACTIVE (not CURRENT/ACTIVE)
-- and at least two groups remain.
ALTER DATABASE DROP LOGFILE MEMBER '/u02/oradata/ORCL/redo04b.log';
ALTER DATABASE DROP LOGFILE GROUP 4;
-- A damaged inactive group can be re-initialised:
-- ALTER DATABASE CLEAR LOGFILE GROUP 3;

-- How often do log switches happen? (aim for every 15-30 minutes)
SELECT TO_CHAR(first_time, 'YYYY-MM-DD HH24') AS hour, COUNT(*) AS switches
FROM v$log_history WHERE first_time > SYSDATE - 1
GROUP BY TO_CHAR(first_time, 'YYYY-MM-DD HH24') ORDER BY 1;

-- ===== ARCHIVELOG mode (needed for online backups and point-in-time recovery) =====
ARCHIVE LOG LIST
ALTER SYSTEM SET log_archive_dest_1 = 'LOCATION=/u04/arch/ORCL' SCOPE = BOTH;
ALTER SYSTEM SET log_archive_dest_2 = 'LOCATION=/u05/arch/ORCL' SCOPE = BOTH;   -- multiplexed archives
ALTER SYSTEM SET log_archive_format = 'arch_%t_%s_%r.arc' SCOPE = SPFILE;
-- Or use the fast recovery area:
-- ALTER SYSTEM SET db_recovery_file_dest_size = 20G;
-- ALTER SYSTEM SET db_recovery_file_dest = '/u04/fra';

SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ARCHIVE LOG LIST

ALTER SYSTEM ARCHIVE LOG CURRENT;     -- switch and archive now
SELECT name, sequence#, first_time, completion_time FROM v$archived_log
ORDER BY sequence# DESC FETCH FIRST 5 ROWS ONLY;
SELECT dest_name, status, destination FROM v$archive_dest WHERE status <> 'INACTIVE';

-- Going back to NOARCHIVELOG (not recommended for production):
-- SHUTDOWN IMMEDIATE; STARTUP MOUNT; ALTER DATABASE NOARCHIVELOG; ALTER DATABASE OPEN;
