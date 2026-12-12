-- Course: CSC265 Database Management System
-- Unit 8: Transaction Support in SQL / Unit 9: Snapshot Isolation
-- The four SQL isolation levels and the anomalies they allow (dirty read,
-- non-repeatable read, phantom, serialization anomaly), as two-session scripts.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f dbms_isolation_levels.sql   (setup part); then open two
--      psql windows (A and B) and paste the commented steps in the order shown.
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

--  Level              Dirty read   Non-repeatable read   Phantom   (PostgreSQL)
--  READ UNCOMMITTED   possible*    possible              possible  *behaves as READ COMMITTED
--  READ COMMITTED     no           possible              possible  default
--  REPEATABLE READ    no           no                    possible* *PostgreSQL: no (snapshot)
--  SERIALIZABLE       no           no                    no        SSI, may abort with 40001

DROP SCHEMA IF EXISTS dbms_iso CASCADE;
CREATE SCHEMA dbms_iso;
SET search_path TO dbms_iso;

CREATE TABLE account (acc_no INTEGER PRIMARY KEY, owner VARCHAR(20), balance NUMERIC(12,2));
CREATE TABLE doctor (name VARCHAR(10) PRIMARY KEY, on_call BOOLEAN);
INSERT INTO account VALUES (1,'Hari',1000),(2,'Sita',2000);
INSERT INTO doctor VALUES ('Alice', TRUE), ('Bob', TRUE);

-- How to choose a level (must be the first statement in the transaction):
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SHOW transaction_isolation;
COMMIT;
-- or:  SET SESSION CHARACTERISTICS AS TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- ===== Demo 1: NON-REPEATABLE READ under READ COMMITTED =====
-- A: SET search_path TO dbms_iso;
-- A: BEGIN ISOLATION LEVEL READ COMMITTED;
-- A: SELECT balance FROM account WHERE acc_no = 1;        -- 1000
--        B: SET search_path TO dbms_iso;
--        B: UPDATE account SET balance = 500 WHERE acc_no = 1;  -- autocommit
-- A: SELECT balance FROM account WHERE acc_no = 1;        -- 500  (changed!)
-- A: COMMIT;

-- ===== Demo 2: the same under REPEATABLE READ =====
-- A: BEGIN ISOLATION LEVEL REPEATABLE READ;
-- A: SELECT balance FROM account WHERE acc_no = 1;        -- 500
--        B: UPDATE account SET balance = 700 WHERE acc_no = 1;
-- A: SELECT balance FROM account WHERE acc_no = 1;        -- still 500 (snapshot)
-- A: UPDATE account SET balance = balance + 1 WHERE acc_no = 1;
--    ERROR: could not serialize access due to concurrent update  (lost update prevented)
-- A: ROLLBACK;

-- ===== Demo 3: PHANTOM under READ COMMITTED =====
-- A: BEGIN;  SELECT COUNT(*) FROM account WHERE balance > 100;   -- 2
--        B: INSERT INTO account VALUES (3, 'Gopal', 900);
-- A: SELECT COUNT(*) FROM account WHERE balance > 100;           -- 3 (phantom row)
-- A: COMMIT;

-- ===== Demo 4: DIRTY READ never happens in PostgreSQL =====
--        B: BEGIN; UPDATE account SET balance = 0 WHERE acc_no = 2;  -- not committed
-- A: SELECT balance FROM account WHERE acc_no = 2;   -- 2000: uncommitted data invisible
--        B: ROLLBACK;

-- ===== Demo 5: WRITE SKEW (serialization anomaly) =====
-- Rule: at least one doctor must stay on call.
-- With REPEATABLE READ both commit and the rule is broken; with SERIALIZABLE
-- one of them fails with "could not serialize access ..." and must retry.
-- A: BEGIN ISOLATION LEVEL SERIALIZABLE;
-- A: SELECT COUNT(*) FROM doctor WHERE on_call;                  -- 2
--        B: BEGIN ISOLATION LEVEL SERIALIZABLE;
--        B: SELECT COUNT(*) FROM doctor WHERE on_call;           -- 2
-- A: UPDATE doctor SET on_call = FALSE WHERE name = 'Alice';
--        B: UPDATE doctor SET on_call = FALSE WHERE name = 'Bob';
-- A: COMMIT;                                                     -- succeeds
--        B: COMMIT;   -- ERROR: could not serialize access (SQLSTATE 40001)

-- Single-session part that runs as a script: a read-only serializable txn
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE READ ONLY;
SELECT SUM(balance) AS total FROM account;
COMMIT;

SELECT * FROM doctor;

-- Clean up
SET search_path TO public;
DROP SCHEMA dbms_iso CASCADE;
