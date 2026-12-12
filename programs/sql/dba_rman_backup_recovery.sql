-- Course: CSC414 Database Administration
-- Unit 4: Configuring RMAN; RMAN Backups, Restore and Recovery
-- Recovery Manager commands as a commented script: configuration, full and
-- incremental backups, archived log backups, reporting, validation, restore
-- and recovery of files, tablespaces, the whole database and a single table.
-- Dialect: Oracle RMAN 19c (these are RMAN commands, not SQL; run them at the RMAN> prompt)
-- Run: rman target /     then paste the commands, or:  rman target / cmdfile=backup.rman
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- ===== Configuration (persistent settings stored in the control file) =====
-- RMAN> SHOW ALL;
-- RMAN> CONFIGURE RETENTION POLICY TO RECOVERY WINDOW OF 7 DAYS;
-- RMAN> CONFIGURE CONTROLFILE AUTOBACKUP ON;
-- RMAN> CONFIGURE DEFAULT DEVICE TYPE TO DISK;
-- RMAN> CONFIGURE CHANNEL DEVICE TYPE DISK FORMAT '/backup/rman/%d_%T_%U.bkp';
-- RMAN> CONFIGURE DEVICE TYPE DISK PARALLELISM 2 BACKUP TYPE TO COMPRESSED BACKUPSET;
-- RMAN> CONFIGURE ARCHIVELOG DELETION POLICY TO BACKED UP 1 TIMES TO DISK;
-- RMAN> CONFIGURE ENCRYPTION FOR DATABASE ON;          -- needs a wallet / password

-- ===== Backups =====
-- Whole database plus archived logs, then delete logs already backed up
-- RMAN> BACKUP DATABASE PLUS ARCHIVELOG DELETE INPUT;
-- Image copies (exact file copies, fast to switch to)
-- RMAN> BACKUP AS COPY DATABASE;
-- Incremental strategy: level 0 = full baseline, level 1 = changed blocks only
-- RMAN> BACKUP INCREMENTAL LEVEL 0 DATABASE TAG 'weekly_full';
-- RMAN> BACKUP INCREMENTAL LEVEL 1 DATABASE TAG 'daily_incr';            -- differential
-- RMAN> BACKUP INCREMENTAL LEVEL 1 CUMULATIVE DATABASE;                 -- cumulative
-- Faster incrementals with block change tracking (run in SQL*Plus):
--   ALTER DATABASE ENABLE BLOCK CHANGE TRACKING USING FILE '/u01/oradata/ORCL/bct.chg';
-- Parts of the database
-- RMAN> BACKUP TABLESPACE users;
-- RMAN> BACKUP DATAFILE 4;
-- RMAN> BACKUP CURRENT CONTROLFILE;
-- RMAN> BACKUP SPFILE;
-- RMAN> BACKUP ARCHIVELOG ALL;
-- Explicit channels in a RUN block
-- RMAN> RUN {
--         ALLOCATE CHANNEL c1 DEVICE TYPE DISK;
--         ALLOCATE CHANNEL c2 DEVICE TYPE DISK;
--         BACKUP DATABASE FILESPERSET 4;
--       }

-- ===== Reporting and maintenance =====
-- RMAN> LIST BACKUP SUMMARY;
-- RMAN> LIST BACKUP OF DATABASE;
-- RMAN> REPORT NEED BACKUP;                 -- files not covered by the retention policy
-- RMAN> REPORT OBSOLETE;
-- RMAN> DELETE OBSOLETE;
-- RMAN> CROSSCHECK BACKUP;                  -- mark missing backup pieces EXPIRED
-- RMAN> DELETE EXPIRED BACKUP;
-- RMAN> VALIDATE DATABASE;                  -- check for corrupt blocks
-- RMAN> RESTORE DATABASE VALIDATE;          -- prove the backups can be restored

-- ===== Recovery scenarios =====
-- Data Recovery Advisor (single instance):
-- RMAN> LIST FAILURE;  ADVISE FAILURE;  REPAIR FAILURE;

-- 1. Lost data file (database open)
-- RMAN> ALTER DATABASE DATAFILE 4 OFFLINE;
-- RMAN> RESTORE DATAFILE 4;
-- RMAN> RECOVER DATAFILE 4;
-- RMAN> ALTER DATABASE DATAFILE 4 ONLINE;

-- 2. Tablespace
-- RMAN> ALTER TABLESPACE users OFFLINE IMMEDIATE;
-- RMAN> RESTORE TABLESPACE users;  RECOVER TABLESPACE users;
-- RMAN> ALTER TABLESPACE users ONLINE;

-- 3. Whole database (e.g. lost SYSTEM file or disk)
-- RMAN> STARTUP MOUNT;
-- RMAN> RESTORE DATABASE;
-- RMAN> RECOVER DATABASE;
-- RMAN> ALTER DATABASE OPEN;

-- 4. Point-in-time recovery of the whole database
-- RMAN> RUN {
--         SET UNTIL TIME "TO_DATE('2024-06-15 10:40:00','YYYY-MM-DD HH24:MI:SS')";
--         RESTORE DATABASE;
--         RECOVER DATABASE;
--       }
-- RMAN> ALTER DATABASE OPEN RESETLOGS;

-- 5. Lost control files and spfile (using autobackup)
-- RMAN> STARTUP NOMOUNT;
-- RMAN> SET DBID 1234567890;
-- RMAN> RESTORE SPFILE FROM AUTOBACKUP;
-- RMAN> RESTORE CONTROLFILE FROM AUTOBACKUP;
-- RMAN> ALTER DATABASE MOUNT;
-- RMAN> RECOVER DATABASE;
-- RMAN> ALTER DATABASE OPEN RESETLOGS;

-- 6. Recover a single dropped table to a point in time (12c+)
-- RMAN> RECOVER TABLE hr.employees UNTIL TIME "SYSDATE - 1/24"
--         AUXILIARY DESTINATION '/u01/aux'
--         REMAP TABLE hr.employees:employees_restored;

-- 7. Block media recovery of corrupt blocks only
-- RMAN> RECOVER CORRUPTION LIST;

-- 8. Duplicate a database (test copy or standby)
-- RMAN> DUPLICATE TARGET DATABASE TO testdb FROM ACTIVE DATABASE;

-- ===== SQL views to monitor RMAN (run in SQL*Plus) =====
SELECT session_key, input_type, status, start_time, end_time,
       ROUND(output_bytes / 1048576) AS out_mb
FROM v$rman_backup_job_details ORDER BY start_time DESC;
SELECT sid, opname, sofar, totalwork, ROUND(100 * sofar / totalwork, 1) AS pct_done
FROM v$session_longops WHERE opname LIKE 'RMAN%' AND totalwork > 0 AND sofar < totalwork;
SELECT corruption_type, file#, block#, blocks FROM v$database_block_corruption;
