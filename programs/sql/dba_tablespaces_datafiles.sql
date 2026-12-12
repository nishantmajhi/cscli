-- Course: CSC414 Database Administration
-- Unit 2: Tablespace and Storage Management - Working with Tablespaces and Data Files
-- Creating permanent, temporary, undo and bigfile tablespaces, adding and
-- resizing data files, autoextend, read-only/offline tablespaces, user quotas,
-- moving a table, monitoring free space, and dropping tablespaces.
-- Dialect: Oracle Database 19c (run as a user with DBA role; paths are examples)
-- Run: sqlplus system/password@orclpdb1 @dba_tablespaces_datafiles.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- 1. A locally managed permanent tablespace with automatic segment space management
CREATE TABLESPACE app_data
    DATAFILE '/u01/oradata/ORCL/app_data01.dbf' SIZE 100M
    AUTOEXTEND ON NEXT 10M MAXSIZE 2G
    EXTENT MANAGEMENT LOCAL AUTOALLOCATE
    SEGMENT SPACE MANAGEMENT AUTO;

-- With Oracle Managed Files (db_create_file_dest set) no file name is needed:
-- ALTER SYSTEM SET db_create_file_dest = '/u01/oradata';
-- CREATE TABLESPACE app_idx DATAFILE SIZE 50M;
CREATE TABLESPACE app_idx
    DATAFILE '/u01/oradata/ORCL/app_idx01.dbf' SIZE 50M
    EXTENT MANAGEMENT LOCAL UNIFORM SIZE 1M;

-- 2. Adding space: add a data file, or resize / autoextend an existing one
ALTER TABLESPACE app_data ADD DATAFILE '/u01/oradata/ORCL/app_data02.dbf' SIZE 100M;
ALTER DATABASE DATAFILE '/u01/oradata/ORCL/app_data01.dbf' RESIZE 200M;
ALTER DATABASE DATAFILE '/u01/oradata/ORCL/app_idx01.dbf' AUTOEXTEND ON NEXT 5M MAXSIZE 500M;

-- 3. Temporary tablespace (sorts, hash joins) and making it the default
CREATE TEMPORARY TABLESPACE temp2 TEMPFILE '/u01/oradata/ORCL/temp2_01.dbf' SIZE 100M;
ALTER DATABASE DEFAULT TEMPORARY TABLESPACE temp2;

-- 4. Undo tablespace (before images for rollback and read consistency)
CREATE UNDO TABLESPACE undotbs2 DATAFILE '/u01/oradata/ORCL/undotbs2_01.dbf' SIZE 200M;
-- ALTER SYSTEM SET undo_tablespace = undotbs2;    -- switch (in a non-CDB / CDB root)
SHOW PARAMETER undo

-- 5. Bigfile tablespace: one very large data file (up to 128 TB with 32K blocks)
CREATE BIGFILE TABLESPACE big_data DATAFILE '/u01/oradata/ORCL/big_data01.dbf' SIZE 1G;

-- 6. Users and quotas: where a user's objects go and how much space they may use
CREATE USER app_owner IDENTIFIED BY "AppOwner#2024"
    DEFAULT TABLESPACE app_data TEMPORARY TABLESPACE temp2
    QUOTA 500M ON app_data QUOTA 100M ON app_idx;
GRANT CREATE SESSION, CREATE TABLE TO app_owner;

CREATE TABLE app_owner.orders (id NUMBER PRIMARY KEY, amount NUMBER)
    TABLESPACE app_data;
CREATE INDEX app_owner.idx_orders_amount ON app_owner.orders (amount) TABLESPACE app_idx;

-- 7. Moving a segment to another tablespace (indexes become UNUSABLE -> rebuild)
ALTER TABLE app_owner.orders MOVE TABLESPACE big_data;
ALTER INDEX app_owner.idx_orders_amount REBUILD;
-- Online move (12.2+): ALTER TABLE app_owner.orders MOVE ONLINE TABLESPACE app_data;

-- 8. Status changes
ALTER TABLESPACE app_idx READ ONLY;        -- e.g. historical data; back up once
ALTER TABLESPACE app_idx READ WRITE;
ALTER TABLESPACE big_data OFFLINE NORMAL;  -- unavailable to users
ALTER TABLESPACE big_data ONLINE;
-- Renaming / moving a data file online (12c+)
ALTER DATABASE MOVE DATAFILE '/u01/oradata/ORCL/app_data02.dbf'
                          TO '/u02/oradata/ORCL/app_data02.dbf';

-- 9. Monitoring space usage
SELECT df.tablespace_name,
       ROUND(df.total_mb) AS total_mb,
       ROUND(df.total_mb - NVL(fs.free_mb, 0)) AS used_mb,
       ROUND(NVL(fs.free_mb, 0)) AS free_mb,
       ROUND(100 * (df.total_mb - NVL(fs.free_mb, 0)) / df.total_mb, 1) AS pct_used
FROM (SELECT tablespace_name, SUM(bytes) / 1048576 AS total_mb
      FROM dba_data_files GROUP BY tablespace_name) df
LEFT JOIN (SELECT tablespace_name, SUM(bytes) / 1048576 AS free_mb
           FROM dba_free_space GROUP BY tablespace_name) fs
       ON fs.tablespace_name = df.tablespace_name
ORDER BY pct_used DESC;
SELECT tablespace_name, used_percent FROM dba_tablespace_usage_metrics ORDER BY used_percent DESC;
SELECT username, tablespace_name, bytes / 1048576 AS used_mb, max_bytes / 1048576 AS quota_mb
FROM dba_ts_quotas WHERE username = 'APP_OWNER';

-- 10. Clean up (INCLUDING CONTENTS AND DATAFILES also deletes the OS files)
DROP USER app_owner CASCADE;
ALTER DATABASE DEFAULT TEMPORARY TABLESPACE temp;
DROP TABLESPACE temp2 INCLUDING CONTENTS AND DATAFILES;
DROP TABLESPACE undotbs2 INCLUDING CONTENTS AND DATAFILES;
DROP TABLESPACE big_data INCLUDING CONTENTS AND DATAFILES;
DROP TABLESPACE app_idx INCLUDING CONTENTS AND DATAFILES;
DROP TABLESPACE app_data INCLUDING CONTENTS AND DATAFILES;
