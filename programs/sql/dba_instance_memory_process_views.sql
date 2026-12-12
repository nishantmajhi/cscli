-- Course: CSC414 Database Administration
-- Unit 1: Oracle Logical and Physical Database Structure; Memory and Process Structure
-- Data dictionary and dynamic performance (V$) views that show the instance:
-- SGA components, PGA, background processes, sessions, and the logical
-- (tablespace-segment-extent-block) versus physical (data file) structure.
-- Dialect: Oracle Database 19c (run as SYSTEM or SYSDBA)
-- Run: sqlplus / as sysdba @dba_instance_memory_process_views.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

SET LINESIZE 160 PAGESIZE 100
COLUMN component FORMAT A35
COLUMN name FORMAT A40

-- ===== Memory structures =====
-- SGA summary: fixed size, variable size (shared pool, large pool...),
-- database buffers (buffer cache), redo buffers
SELECT * FROM v$sga;
-- SGA components and their current sizes
SELECT component, ROUND(current_size / 1024 / 1024) AS mb
FROM v$sga_dynamic_components WHERE current_size > 0 ORDER BY mb DESC;
-- PGA (private memory of server processes)
SELECT name, ROUND(value / 1024 / 1024, 1) AS mb FROM v$pgastat
WHERE name IN ('aggregate PGA target parameter', 'total PGA allocated', 'maximum PGA allocated');
-- Memory parameters
SELECT name, display_value FROM v$parameter
WHERE name IN ('memory_target', 'sga_target', 'pga_aggregate_target', 'db_cache_size',
               'shared_pool_size', 'log_buffer', 'db_block_size');

-- ===== Process structure =====
-- Background processes that are running (DBWn, LGWR, CKPT, SMON, PMON, ARCn, ...)
SELECT name, description FROM v$bgprocess WHERE paddr <> '00' ORDER BY name;
-- Server processes and the sessions they serve
SELECT s.sid, s.serial#, s.username, s.status, s.program, p.spid AS os_pid
FROM v$session s JOIN v$process p ON p.addr = s.paddr
WHERE s.type = 'USER';

-- ===== Physical structure =====
SELECT file#, name, ROUND(bytes / 1024 / 1024) AS mb, status FROM v$datafile;
SELECT name FROM v$tempfile;
SELECT name FROM v$controlfile;
SELECT l.group#, l.sequence#, l.status, ROUND(l.bytes / 1024 / 1024) AS mb, f.member
FROM v$log l JOIN v$logfile f ON f.group# = l.group# ORDER BY l.group#;
SELECT value AS alert_log_dir FROM v$diag_info WHERE name = 'Diag Trace';

-- ===== Logical structure: tablespace > segment > extent > block =====
SELECT tablespace_name, block_size, extent_management, segment_space_management, contents
FROM dba_tablespaces;
-- Segments (tables, indexes...) of one schema and the extents they occupy
SELECT segment_name, segment_type, tablespace_name, extents, blocks,
       ROUND(bytes / 1024) AS kb
FROM dba_segments WHERE owner = 'HR' ORDER BY bytes DESC FETCH FIRST 10 ROWS ONLY;
SELECT segment_name, extent_id, file_id, block_id, blocks
FROM dba_extents WHERE owner = 'HR' AND segment_name = 'EMPLOYEES' ORDER BY extent_id;
-- Which data files belong to which tablespace
SELECT tablespace_name, file_name, ROUND(bytes / 1024 / 1024) AS mb, autoextensible
FROM dba_data_files ORDER BY tablespace_name;

-- ===== Instance-wide health at a glance =====
SELECT instance_name, status, database_status, startup_time FROM v$instance;
SELECT name, value FROM v$sysstat
WHERE name IN ('user commits', 'physical reads', 'db block gets', 'consistent gets');
-- Buffer cache hit ratio (classic, though not a perfect tuning metric)
SELECT ROUND(1 - (phy.value / (cur.value + con.value)), 4) AS buffer_cache_hit_ratio
FROM v$sysstat phy, v$sysstat cur, v$sysstat con
WHERE phy.name = 'physical reads' AND cur.name = 'db block gets' AND con.name = 'consistent gets';
