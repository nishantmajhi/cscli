-- Course: CSC475 Advanced Database
-- Unit 1: SQL and Advanced Features (application-level concurrency control)
-- Concurrency control patterns used by applications: optimistic concurrency
-- with a version column, pessimistic locking, a job queue with SKIP LOCKED,
-- advisory locks, and retrying a SERIALIZABLE transaction.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f adb_concurrency_control_demo.sql  (the two-session
--      parts are comments to paste into two psql windows A and B)
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS adb_cc CASCADE;
CREATE SCHEMA adb_cc;
SET search_path TO adb_cc;

CREATE TABLE product (id INTEGER PRIMARY KEY, name TEXT, stock INTEGER CHECK (stock >= 0),
                      version INTEGER NOT NULL DEFAULT 1);
INSERT INTO product VALUES (1, 'Laptop', 10, 1), (2, 'Phone', 5, 1);

-- 1. OPTIMISTIC concurrency control (validation at write time):
--    read the row with its version, compute, then write only if the version
--    is unchanged. 0 rows updated means somebody else won -> re-read and retry.
SELECT id, stock, version FROM product WHERE id = 1;          -- app reads version 1
UPDATE product SET stock = stock - 1, version = version + 1
WHERE id = 1 AND version = 1;                                 -- succeeds: UPDATE 1
UPDATE product SET stock = stock - 1, version = version + 1
WHERE id = 1 AND version = 1;                                 -- stale: UPDATE 0
SELECT id, stock, version FROM product WHERE id = 1;

-- The same as a function that reports success
CREATE FUNCTION buy_optimistic(p_id INTEGER, p_seen_version INTEGER) RETURNS BOOLEAN
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE product SET stock = stock - 1, version = version + 1
    WHERE id = p_id AND version = p_seen_version;
    RETURN FOUND;                 -- FALSE -> conflict detected, caller retries
END;
$$;
SELECT buy_optimistic(1, 2) AS first_try, buy_optimistic(1, 2) AS stale_retry;

-- 2. PESSIMISTIC: lock first, then read-modify-write (no lost update possible)
BEGIN;
SELECT stock FROM product WHERE id = 2 FOR UPDATE;
UPDATE product SET stock = stock - 1 WHERE id = 2;
COMMIT;

-- 3. Work queue: many workers take jobs concurrently without blocking each
--    other; SKIP LOCKED makes each worker skip rows another worker holds.
CREATE TABLE job (id SERIAL PRIMARY KEY, payload TEXT, done BOOLEAN DEFAULT FALSE);
INSERT INTO job (payload) SELECT 'email #' || g FROM generate_series(1, 6) AS g;

BEGIN;
WITH next_job AS (
    SELECT id FROM job WHERE NOT done ORDER BY id
    LIMIT 1 FOR UPDATE SKIP LOCKED
)
UPDATE job SET done = TRUE FROM next_job WHERE job.id = next_job.id
RETURNING job.id, job.payload;
COMMIT;
-- Two workers running the block above at the same time get different jobs.

-- 4. Advisory locks: application-defined locks on an arbitrary number
SELECT pg_try_advisory_lock(42) AS got_lock;        -- TRUE
SELECT pg_advisory_unlock(42) AS released;
BEGIN;
SELECT pg_advisory_xact_lock(7);                   -- released automatically at COMMIT
COMMIT;

-- 5. SERIALIZABLE with retry loop (serialization_failure = SQLSTATE 40001).
--    Retrying must happen in the client, because the failed transaction is
--    aborted. Pseudocode for the application:
--      loop
--        BEGIN ISOLATION LEVEL SERIALIZABLE;
--        ... statements ...
--        COMMIT;  exit loop
--      on error 40001: ROLLBACK; wait a little; continue loop
BEGIN ISOLATION LEVEL SERIALIZABLE;
UPDATE product SET stock = stock + 5 WHERE id = 2;
COMMIT;

-- ===== Two-session demo: lost update vs optimistic check =====
-- A: SELECT stock, version FROM product WHERE id = 1;   -- e.g. stock 7, version 4
--        B: SELECT stock, version FROM product WHERE id = 1;   -- same values
-- A: UPDATE product SET stock = 6, version = 5 WHERE id = 1 AND version = 4;  -- UPDATE 1
--        B: UPDATE product SET stock = 6, version = 5 WHERE id = 1 AND version = 4;  -- UPDATE 0
--        B detects the conflict instead of silently overwriting A's change.

SELECT * FROM product ORDER BY id;
SELECT * FROM job ORDER BY id;

SET search_path TO public;
DROP SCHEMA adb_cc CASCADE;
