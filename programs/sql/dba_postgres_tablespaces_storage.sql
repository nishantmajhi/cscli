-- Course: CSC414 Database Administration
-- Unit 2: Tablespace and Storage Management (PostgreSQL equivalent)
-- Where PostgreSQL stores data: the data directory, databases as folders,
-- relations as files (relfilenode), tablespaces as directories, moving
-- objects between tablespaces, measuring sizes, WAL files and settings.
-- Dialect: PostgreSQL (run as a superuser; CREATE TABLESPACE needs an empty
--          directory owned by the postgres OS user, e.g. /srv/pg_fast)
-- Run: psql -d testdb -f dba_postgres_tablespaces_storage.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

-- Physical layout
SHOW data_directory;
SELECT oid, datname FROM pg_database ORDER BY oid;      -- base/<oid>/ is each database's folder
SELECT spcname, pg_tablespace_location(oid) AS location FROM pg_tablespace;

-- A table and the file that stores it
DROP TABLE IF EXISTS storage_demo;
CREATE TABLE storage_demo (id INTEGER PRIMARY KEY, payload TEXT);
INSERT INTO storage_demo SELECT g, repeat('x', 200) FROM generate_series(1, 20000) AS g;
SELECT pg_relation_filepath('storage_demo') AS heap_file;
SELECT relname, relpages, reltuples, relfilenode FROM pg_class WHERE relname = 'storage_demo';

-- Sizes: table, indexes, TOAST and total
SELECT pg_size_pretty(pg_relation_size('storage_demo'))       AS heap,
       pg_size_pretty(pg_indexes_size('storage_demo'))        AS indexes,
       pg_size_pretty(pg_total_relation_size('storage_demo')) AS total;
SELECT datname, pg_size_pretty(pg_database_size(datname)) AS size FROM pg_database ORDER BY 1;
-- Largest tables in the current database
SELECT n.nspname, c.relname, pg_size_pretty(pg_total_relation_size(c.oid)) AS total
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind = 'r' AND n.nspname NOT IN ('pg_catalog', 'information_schema')
ORDER BY pg_total_relation_size(c.oid) DESC LIMIT 10;

-- Tablespaces: put hot data on fast disks (uncomment on a real server)
-- CREATE TABLESPACE fast_ssd LOCATION '/srv/pg_fast';
-- ALTER TABLE storage_demo SET TABLESPACE fast_ssd;          -- rewrites the table (locks it)
-- CREATE INDEX idx_demo_payload ON storage_demo (payload) TABLESPACE fast_ssd;
-- ALTER DATABASE testdb SET TABLESPACE fast_ssd;              -- no other connections allowed
-- SET default_tablespace = fast_ssd;  SET temp_tablespaces = fast_ssd;
-- DROP TABLESPACE fast_ssd;                                   -- must be empty first

-- Storage parameters per table: leave free space for HOT updates
ALTER TABLE storage_demo SET (fillfactor = 80);
SELECT relname, reloptions FROM pg_class WHERE relname = 'storage_demo';

-- Write-ahead log (the redo log): location, current position, settings
SELECT pg_current_wal_lsn() AS current_lsn, pg_walfile_name(pg_current_wal_lsn()) AS wal_file;
SELECT name, setting, unit FROM pg_settings
WHERE name IN ('wal_level', 'max_wal_size', 'min_wal_size', 'checkpoint_timeout',
               'archive_mode', 'archive_command', 'wal_segment_size', 'shared_buffers');
CHECKPOINT;          -- force a checkpoint (superuser), like ALTER SYSTEM CHECKPOINT
SELECT * FROM pg_ls_waldir() ORDER BY modification DESC LIMIT 5;

-- Changing server parameters (written to postgresql.auto.conf)
ALTER SYSTEM SET log_min_duration_statement = '500ms';
SELECT pg_reload_conf();
ALTER SYSTEM RESET log_min_duration_statement;
SELECT pg_reload_conf();

DROP TABLE storage_demo;
