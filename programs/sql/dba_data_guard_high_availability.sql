-- Course: CSC414 Database Administration
-- Unit 4: High Availability Features; Oracle Data Guard
-- Setting up a physical standby database (commented steps with the SQL run
-- on primary and standby), protection modes, switchover and failover, the
-- Data Guard broker, and monitoring views. RAC and Flashback are mentioned.
-- Dialect: Oracle Database 19c Enterprise Edition (SQL*Plus as SYSDBA, DGMGRL)
-- Run: commented procedure; execute each block on the host named in it
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- Names used: primary DB_UNIQUE_NAME = orcl_prm (host prm), standby = orcl_stb (host stb)

-- ===== Step 1 (primary): prerequisites =====
-- ALTER DATABASE FORCE LOGGING;                  -- no unlogged operations
-- (database must be in ARCHIVELOG mode, see dba_control_files_redo_logs.sql)
-- Standby redo logs: one more group than the online groups, same size
-- ALTER DATABASE ADD STANDBY LOGFILE GROUP 11 ('/u01/oradata/ORCL/srl11.log') SIZE 200M;
-- ALTER DATABASE ADD STANDBY LOGFILE GROUP 12 ('/u01/oradata/ORCL/srl12.log') SIZE 200M;
-- ALTER DATABASE ADD STANDBY LOGFILE GROUP 13 ('/u01/oradata/ORCL/srl13.log') SIZE 200M;
-- ALTER DATABASE ADD STANDBY LOGFILE GROUP 14 ('/u01/oradata/ORCL/srl14.log') SIZE 200M;

-- ===== Step 2 (primary): redo transport parameters =====
-- ALTER SYSTEM SET log_archive_config = 'DG_CONFIG=(orcl_prm,orcl_stb)';
-- ALTER SYSTEM SET log_archive_dest_2 =
--   'SERVICE=orcl_stb ASYNC VALID_FOR=(ONLINE_LOGFILES,PRIMARY_ROLE) DB_UNIQUE_NAME=orcl_stb';
-- ALTER SYSTEM SET log_archive_dest_state_2 = ENABLE;
-- ALTER SYSTEM SET fal_server = 'orcl_stb';
-- ALTER SYSTEM SET standby_file_management = AUTO;
-- (tnsnames.ora on both hosts must define orcl_prm and orcl_stb; copy the password file)

-- ===== Step 3 (standby host): create the standby with RMAN =====
-- $ sqlplus / as sysdba  ->  STARTUP NOMOUNT PFILE='/tmp/initorcl_stb.ora'  (db_name=orcl)
-- $ rman TARGET sys@orcl_prm AUXILIARY sys@orcl_stb
-- RMAN> DUPLICATE TARGET DATABASE FOR STANDBY FROM ACTIVE DATABASE DORECOVER
--         SPFILE SET db_unique_name='orcl_stb' SET fal_server='orcl_prm'
--         SET log_archive_dest_2='SERVICE=orcl_prm ASYNC VALID_FOR=(ONLINE_LOGFILES,PRIMARY_ROLE) DB_UNIQUE_NAME=orcl_prm'
--         NOFILENAMECHECK;

-- ===== Step 4 (standby): start redo apply (managed recovery) =====
-- ALTER DATABASE RECOVER MANAGED STANDBY DATABASE DISCONNECT FROM SESSION;
-- Active Data Guard (licensed option): open read-only while applying
-- ALTER DATABASE RECOVER MANAGED STANDBY DATABASE CANCEL;
-- ALTER DATABASE OPEN READ ONLY;
-- ALTER DATABASE RECOVER MANAGED STANDBY DATABASE DISCONNECT;

-- ===== Protection modes (primary) =====
--   MAXIMUM PERFORMANCE  (default, ASYNC) - no impact on primary, small data-loss window
--   MAXIMUM AVAILABILITY (SYNC)           - zero data loss unless the standby is unreachable
--   MAXIMUM PROTECTION   (SYNC)           - zero data loss; primary stops if no standby confirms
-- ALTER DATABASE SET STANDBY DATABASE TO MAXIMIZE AVAILABILITY;

-- ===== Role transitions =====
-- Switchover (planned, no data loss), 12c+ single command on the primary:
--   ALTER DATABASE SWITCHOVER TO orcl_stb VERIFY;
--   ALTER DATABASE SWITCHOVER TO orcl_stb;
-- Failover (primary lost), on the standby:
--   ALTER DATABASE RECOVER MANAGED STANDBY DATABASE FINISH;
--   ALTER DATABASE ACTIVATE PHYSICAL STANDBY DATABASE;   -- or: ALTER DATABASE FAILOVER TO orcl_stb;
--   ALTER DATABASE OPEN;
-- The old primary can be reinstated with FLASHBACK DATABASE if flashback was on.

-- ===== Data Guard broker (DGMGRL) does the same with fewer commands =====
-- ALTER SYSTEM SET dg_broker_start = TRUE;     (both databases)
-- $ dgmgrl sys@orcl_prm
-- DGMGRL> CREATE CONFIGURATION dgconf AS PRIMARY DATABASE IS orcl_prm CONNECT IDENTIFIER IS orcl_prm;
-- DGMGRL> ADD DATABASE orcl_stb AS CONNECT IDENTIFIER IS orcl_stb MAINTAINED AS PHYSICAL;
-- DGMGRL> ENABLE CONFIGURATION;
-- DGMGRL> SHOW CONFIGURATION;
-- DGMGRL> SWITCHOVER TO orcl_stb;
-- DGMGRL> FAILOVER TO orcl_stb;
-- DGMGRL> ENABLE FAST_START FAILOVER;          -- automatic failover with an observer

-- ===== Monitoring (run on primary or standby) =====
SELECT name, db_unique_name, database_role, open_mode, protection_mode, switchover_status
FROM v$database;
SELECT dest_id, dest_name, status, target, error FROM v$archive_dest
WHERE target = 'STANDBY' OR dest_id = 2;
SELECT process, status, thread#, sequence#, block# FROM v$managed_standby;   -- deprecated; v$dataguard_process in 12.2+
SELECT name, value, unit FROM v$dataguard_stats
WHERE name IN ('transport lag', 'apply lag', 'apply finish time');
SELECT thread#, MAX(sequence#) AS last_applied FROM v$archived_log
WHERE applied = 'YES' GROUP BY thread#;

-- Other high-availability features: Real Application Clusters (many instances,
-- one database), Flashback (dba_flashback_operations.sql), RMAN, online
-- redefinition (DBMS_REDEFINITION), GoldenGate replication.
