-- Course: CSC414 Database Administration
-- Unit 7: Database Tuning (PostgreSQL monitoring queries)
-- Day-to-day monitoring queries: active sessions and long-running queries,
-- blocking locks, cache hit ratio, table access patterns (seq vs index scans),
-- top statements from pg_stat_statements, connection counts, replication lag,
-- and cancelling or terminating a backend.
-- Dialect: PostgreSQL 14+ (pg_stat_statements must be in shared_preload_libraries)
-- Run: psql -d testdb -f dba_postgres_performance_monitoring.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

-- 1. Who is connected and what are they doing?
SELECT pid, usename, datname, client_addr, state, wait_event_type, wait_event,
       now() - query_start AS running_for, left(query, 60) AS query
FROM pg_stat_activity
WHERE backend_type = 'client backend'
ORDER BY query_start NULLS LAST;

-- 2. Long-running queries (more than 5 minutes) and idle-in-transaction sessions
SELECT pid, usename, now() - query_start AS duration, left(query, 80) AS query
FROM pg_stat_activity
WHERE state = 'active' AND now() - query_start > INTERVAL '5 minutes';
SELECT pid, usename, now() - xact_start AS open_for
FROM pg_stat_activity WHERE state = 'idle in transaction';

-- 3. Blocking: who blocks whom
SELECT blocked.pid AS blocked_pid, left(blocked.query, 40) AS blocked_query,
       blocking.pid AS blocking_pid, left(blocking.query, 40) AS blocking_query
FROM pg_stat_activity blocked
JOIN LATERAL unnest(pg_blocking_pids(blocked.pid)) AS b(pid) ON TRUE
JOIN pg_stat_activity blocking ON blocking.pid = b.pid;
SELECT locktype, relation::regclass, mode, granted, pid FROM pg_locks WHERE NOT granted;

-- 4. Buffer cache hit ratio per database (should be > 0.99 for OLTP)
SELECT datname, blks_hit, blks_read,
       ROUND(blks_hit::NUMERIC / NULLIF(blks_hit + blks_read, 0), 4) AS hit_ratio,
       xact_commit, xact_rollback, deadlocks, temp_files
FROM pg_stat_database WHERE datname IS NOT NULL;

-- 5. Tables read mostly by sequential scans (candidates for an index)
SELECT relname, seq_scan, seq_tup_read, idx_scan, n_live_tup
FROM pg_stat_user_tables
WHERE seq_scan > 0 ORDER BY seq_tup_read DESC LIMIT 10;

-- 6. Per-table I/O: hits vs disk reads
SELECT relname, heap_blks_read, heap_blks_hit,
       ROUND(heap_blks_hit::NUMERIC / NULLIF(heap_blks_hit + heap_blks_read, 0), 3) AS hit_ratio
FROM pg_statio_user_tables ORDER BY heap_blks_read DESC LIMIT 10;

-- 7. Top SQL by total time (like Oracle V$SQL / AWR "SQL ordered by elapsed time")
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
SELECT calls, ROUND(total_exec_time::NUMERIC, 1) AS total_ms,
       ROUND(mean_exec_time::NUMERIC, 2) AS mean_ms, rows,
       shared_blks_hit, shared_blks_read, left(query, 60) AS query
FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 10;
-- SELECT pg_stat_statements_reset();     -- start a new measurement window

-- 8. Connections versus the limit
SELECT COUNT(*) AS connections, current_setting('max_connections') AS max_connections
FROM pg_stat_activity;
SELECT state, COUNT(*) FROM pg_stat_activity GROUP BY state;

-- 9. Checkpoints and background writer (too frequent checkpoints = raise max_wal_size)
SELECT * FROM pg_stat_bgwriter;

-- 10. Replication status (on a primary)
SELECT client_addr, state, sent_lsn, replay_lsn,
       pg_wal_lsn_diff(sent_lsn, replay_lsn) AS replay_lag_bytes, replay_lag
FROM pg_stat_replication;

-- 11. Memory/tuning settings worth reviewing
SELECT name, setting, unit FROM pg_settings
WHERE name IN ('shared_buffers', 'work_mem', 'maintenance_work_mem', 'effective_cache_size',
               'random_page_cost', 'max_connections', 'max_parallel_workers_per_gather');

-- 12. Stopping a runaway query
-- SELECT pg_cancel_backend(12345);       -- cancel the current query only
-- SELECT pg_terminate_backend(12345);    -- close the whole connection
-- Logging slow statements for later analysis:
--   ALTER SYSTEM SET log_min_duration_statement = '1s';  SELECT pg_reload_conf();
-- For one statement: EXPLAIN (ANALYZE, BUFFERS) ... (see adb_explain_query_plans.sql)
