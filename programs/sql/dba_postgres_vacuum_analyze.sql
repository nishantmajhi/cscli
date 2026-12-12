-- Course: CSC414 Database Administration
-- Unit 7: Database Tuning (PostgreSQL routine maintenance: VACUUM and ANALYZE)
-- Why MVCC leaves dead tuples, measuring them, VACUUM vs VACUUM FULL,
-- ANALYZE and planner statistics, autovacuum settings per table, freezing
-- and transaction-ID wraparound monitoring, and progress views.
-- Dialect: PostgreSQL 13+ (VACUUM cannot run inside a transaction block)
-- Run: psql -d testdb -f dba_postgres_vacuum_analyze.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP TABLE IF EXISTS vac_demo;
CREATE TABLE vac_demo (id INTEGER PRIMARY KEY, status TEXT, note TEXT) WITH (autovacuum_enabled = off);
INSERT INTO vac_demo SELECT g, 'new', repeat('n', 100) FROM generate_series(1, 100000) AS g;

-- 1. Every UPDATE writes a new row version; the old one becomes a dead tuple
UPDATE vac_demo SET status = 'done';
DELETE FROM vac_demo WHERE id % 2 = 0;
SELECT pg_size_pretty(pg_relation_size('vac_demo')) AS size_before_vacuum;
SELECT n_live_tup, n_dead_tup, last_vacuum, last_autovacuum, last_analyze
FROM pg_stat_user_tables WHERE relname = 'vac_demo';

-- 2. Plain VACUUM: marks dead space reusable (no exclusive lock, file size
--    usually stays the same) and updates the visibility map
VACUUM (VERBOSE) vac_demo;
SELECT pg_size_pretty(pg_relation_size('vac_demo')) AS size_after_vacuum;
SELECT n_live_tup, n_dead_tup FROM pg_stat_user_tables WHERE relname = 'vac_demo';

-- 3. VACUUM FULL: rewrites the table compactly and returns space to the OS,
--    but takes an ACCESS EXCLUSIVE lock (blocks everyone) - use sparingly
VACUUM FULL vac_demo;
SELECT pg_size_pretty(pg_relation_size('vac_demo')) AS size_after_vacuum_full;

-- 4. ANALYZE: refresh statistics used by the query planner
ANALYZE vac_demo;
SELECT attname, null_frac, n_distinct, most_common_vals
FROM pg_stats WHERE tablename = 'vac_demo';
ALTER TABLE vac_demo ALTER COLUMN status SET STATISTICS 500;     -- finer histogram for this column
VACUUM (ANALYZE) vac_demo;                                        -- both at once

-- 5. Autovacuum: global settings and per-table overrides for busy tables
SELECT name, setting FROM pg_settings WHERE name LIKE 'autovacuum%' ORDER BY name;
ALTER TABLE vac_demo SET (autovacuum_enabled = on,
                          autovacuum_vacuum_scale_factor = 0.05,  -- vacuum after 5% dead rows
                          autovacuum_analyze_scale_factor = 0.02);
-- Tables most in need of vacuum right now
SELECT relname, n_dead_tup, n_live_tup,
       ROUND(100.0 * n_dead_tup / NULLIF(n_live_tup + n_dead_tup, 0), 1) AS dead_pct,
       last_autovacuum
FROM pg_stat_user_tables ORDER BY n_dead_tup DESC LIMIT 10;

-- 6. Freezing and transaction ID wraparound: XIDs are 32-bit, so very old
--    rows must be "frozen". Watch the age; autovacuum freezes before 200M.
SELECT datname, age(datfrozenxid) AS xid_age,
       current_setting('autovacuum_freeze_max_age') AS freeze_max_age
FROM pg_database ORDER BY xid_age DESC;
SELECT relname, age(relfrozenxid) AS xid_age FROM pg_class
WHERE relkind = 'r' AND relname = 'vac_demo';
VACUUM (FREEZE) vac_demo;

-- 7. Progress of a running vacuum (from another session)
SELECT pid, relid::regclass, phase, heap_blks_total, heap_blks_scanned, heap_blks_vacuumed
FROM pg_stat_progress_vacuum;

-- 8. Whole database from the shell:
--   vacuumdb --all --analyze-in-stages      (after an upgrade or bulk load)
--   vacuumdb -d testdb --jobs=4 --analyze

DROP TABLE vac_demo;
