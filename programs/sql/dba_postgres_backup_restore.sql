-- Course: CSC414 Database Administration
-- Unit 4: Database Backup, Restore, and Recovery (PostgreSQL equivalent)
-- Logical backups (pg_dump / pg_dumpall / pg_restore), physical base backups
-- (pg_basebackup), WAL archiving and point-in-time recovery (PITR), the
-- low-level backup API, and verifying backups. Shell commands are comments.
-- Dialect: PostgreSQL 15+ (SQL parts run in psql as superuser)
-- Run: read step by step; SQL lines: psql -d postgres -f dba_postgres_backup_restore.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

-- ===== 1. Logical backup with pg_dump (like Oracle Data Pump) =====
-- Plain SQL script of one database:
--   pg_dump -U postgres -d shopdb -f shopdb.sql
-- Custom compressed format (allows selective and parallel restore):
--   pg_dump -U postgres -d shopdb -Fc -f shopdb.dump
-- Directory format, 4 parallel jobs:
--   pg_dump -U postgres -d shopdb -Fd -j 4 -f shopdb_dir
-- Only one schema / one table / schema without data:
--   pg_dump -d shopdb -n sales -Fc -f sales.dump
--   pg_dump -d shopdb -t sales.invoice -f invoice.sql
--   pg_dump -d shopdb --schema-only -f ddl.sql
-- Whole cluster including roles and tablespaces:
--   pg_dumpall -U postgres -f cluster.sql
--   pg_dumpall --globals-only -f roles.sql

-- ===== 2. Restore =====
--   psql -d shopdb_new -f shopdb.sql                            (plain format)
--   createdb shopdb_new
--   pg_restore -d shopdb_new -j 4 shopdb.dump                   (custom/directory)
--   pg_restore -d shopdb_new -t invoice shopdb.dump             (one table)
--   pg_restore -l shopdb.dump > toc.txt ; edit ; pg_restore -L toc.txt -d shopdb_new shopdb.dump
--   pg_restore --clean --if-exists -d shopdb shopdb.dump        (drop then recreate)

-- ===== 3. Physical backup: enable WAL archiving (postgresql.conf / ALTER SYSTEM) =====
ALTER SYSTEM SET wal_level = 'replica';
ALTER SYSTEM SET archive_mode = 'on';                                  -- needs restart
ALTER SYSTEM SET archive_command = 'test ! -f /backup/wal/%f && cp %p /backup/wal/%f';
-- (restart the server:  pg_ctl restart -D $PGDATA   or  systemctl restart postgresql)
SELECT name, setting FROM pg_settings WHERE name IN ('wal_level', 'archive_mode', 'archive_command');
SELECT archived_count, last_archived_wal, last_archived_time, failed_count FROM pg_stat_archiver;
SELECT pg_switch_wal();                -- close the current WAL segment so it gets archived

-- Base backup of the whole cluster (online, consistent with the WAL):
--   pg_basebackup -U replicator -D /backup/base_2024_06_15 -Ft -z -P -X stream
-- Verify it (PG13+):
--   pg_verifybackup /backup/base_2024_06_15

-- Low-level API (what pg_basebackup does; for file-system snapshots):
SELECT pg_backup_start(label => 'nightly', fast => TRUE);
--   ... copy $PGDATA with rsync / snapshot while the database keeps running ...
SELECT * FROM pg_backup_stop(wait_for_archive => TRUE);   -- returns backup_label contents

-- ===== 4. Point-in-time recovery (e.g. undo a DROP TABLE at 10:42) =====
--   systemctl stop postgresql
--   mv $PGDATA $PGDATA.broken
--   tar -xzf /backup/base_2024_06_15/base.tar.gz -C $PGDATA
--   # postgresql.conf:
--   #   restore_command = 'cp /backup/wal/%f %p'
--   #   recovery_target_time = '2024-06-15 10:40:00'
--   #   recovery_target_action = 'promote'
--   touch $PGDATA/recovery.signal
--   systemctl start postgresql          # replays WAL up to 10:40, then opens
-- A named restore point can be a target instead of a time:
SELECT pg_create_restore_point('before_upgrade');
--   recovery_target_name = 'before_upgrade'

-- ===== 5. Checking backup readiness and history =====
SELECT pg_is_in_recovery() AS in_recovery, pg_current_wal_lsn() AS lsn;
SELECT timeline_id, redo_lsn, checkpoint_time FROM pg_control_checkpoint();

-- ===== 6. Strategy summary =====
--  * daily pg_basebackup + continuous WAL archive  -> PITR to any second
--  * weekly pg_dump of each database               -> portable, object-level restores
--  * keep backups off the database server; test restores regularly
--  * tools such as pgBackRest / Barman add retention, incremental and parallel backups

ALTER SYSTEM RESET archive_command;
ALTER SYSTEM RESET archive_mode;
ALTER SYSTEM RESET wal_level;
