-- Course: CSC265 Database Management System
-- Unit 9: Concurrency Control Techniques (Two-Phase Locking, MVCC)
-- Shared/exclusive row locks (FOR SHARE / FOR UPDATE), table locks, a strict
-- 2PL transfer, a deadlock between two sessions, NOWAIT, and the MVCC
-- system columns xmin/xmax that implement multiversion concurrency control.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f dbms_locking_concurrency.sql ; the two-session demos
--      are comments to paste into two psql windows A and B.
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dbms_lock CASCADE;
CREATE SCHEMA dbms_lock;
SET search_path TO dbms_lock;

CREATE TABLE account (acc_no INTEGER PRIMARY KEY, balance NUMERIC(12,2));
INSERT INTO account VALUES (1, 1000), (2, 1000);

-- 1. Strict two-phase locking by hand: GROWING phase acquires X-locks, all
--    locks are released together at COMMIT (the SHRINKING phase).
BEGIN;
SELECT balance FROM account WHERE acc_no = 1 FOR UPDATE;   -- write_lock(A)
SELECT balance FROM account WHERE acc_no = 2 FOR UPDATE;   -- write_lock(B)
UPDATE account SET balance = balance - 100 WHERE acc_no = 1;
UPDATE account SET balance = balance + 100 WHERE acc_no = 2;
COMMIT;                                                    -- unlock(A), unlock(B)

-- 2. Shared (read) lock: others may read and also take FOR SHARE, but may
--    not update the row until we commit.
BEGIN;
SELECT * FROM account WHERE acc_no = 1 FOR SHARE;          -- read_lock(A)
COMMIT;

-- 3. Table-level lock modes
BEGIN;
LOCK TABLE account IN SHARE MODE;            -- blocks writers, allows readers
COMMIT;
BEGIN;
LOCK TABLE account IN ACCESS EXCLUSIVE MODE; -- blocks everything (like ALTER TABLE)
COMMIT;

-- 4. Seeing the locks held right now (run inside a transaction to see rows)
BEGIN;
SELECT * FROM account WHERE acc_no = 1 FOR UPDATE;
SELECT locktype, relation::regclass AS rel, mode, granted
FROM pg_locks WHERE pid = pg_backend_pid();
COMMIT;

-- 5. MVCC: each row version records the creating (xmin) and deleting (xmax)
--    transaction id. An UPDATE writes a NEW version; readers see the old one
--    until the writer commits, so readers never block writers.
SELECT xmin, xmax, acc_no, balance FROM account;
UPDATE account SET balance = balance + 1 WHERE acc_no = 1;
SELECT xmin, xmax, acc_no, balance FROM account;   -- xmin of row 1 changed

-- ===== Two-session demo: LOCK WAIT =====
-- A: BEGIN; UPDATE account SET balance = 0 WHERE acc_no = 1;
--        B: UPDATE account SET balance = 5 WHERE acc_no = 1;   -- waits for A
-- A: COMMIT;                                                   -- B continues

-- ===== Two-session demo: DEADLOCK =====
-- A: BEGIN; UPDATE account SET balance = balance - 1 WHERE acc_no = 1;  -- X(1)
--        B: BEGIN; UPDATE account SET balance = balance - 1 WHERE acc_no = 2;  -- X(2)
-- A: UPDATE account SET balance = balance + 1 WHERE acc_no = 2;  -- waits for B
--        B: UPDATE account SET balance = balance + 1 WHERE acc_no = 1;  -- waits for A
--        ERROR: deadlock detected  (the detector aborts one victim, after
--        deadlock_timeout = 1s by default); the other transaction proceeds.
-- Prevention: always lock rows in the same order (e.g. ORDER BY acc_no FOR UPDATE).

-- ===== NOWAIT / SKIP LOCKED =====
-- B: SELECT * FROM account WHERE acc_no = 1 FOR UPDATE NOWAIT;
--    ERROR: could not obtain lock on row  (instead of waiting)
-- B: SELECT * FROM account FOR UPDATE SKIP LOCKED;  -- only rows not locked by others

-- Lock ordering example that cannot deadlock:
BEGIN;
SELECT acc_no FROM account WHERE acc_no IN (1, 2) ORDER BY acc_no FOR UPDATE;
COMMIT;

-- Clean up
SET search_path TO public;
DROP SCHEMA dbms_lock CASCADE;
