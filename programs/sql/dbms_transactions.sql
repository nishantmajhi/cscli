-- Course: CSC265 Database Management System
-- Unit 8: Introduction to Transaction Processing (ACID properties)
-- BEGIN / COMMIT, ROLLBACK, SAVEPOINT / ROLLBACK TO SAVEPOINT / RELEASE, and
-- an atomic money transfer that is rolled back when it would break a rule.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL; Oracle starts
--          transactions implicitly and has no BEGIN statement)
-- Run: sqlite3 -header -column :memory: < dbms_transactions.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS account;
CREATE TABLE account (
    acc_no  INTEGER PRIMARY KEY,
    owner   VARCHAR(20),
    balance NUMERIC(12,2) CHECK (balance >= 0)
);
INSERT INTO account VALUES (1,'Hari',10000),(2,'Sita',5000),(3,'Gopal',2000);
SELECT * FROM account;

-- 1. COMMIT: transfer Rs 3000 from Hari to Sita. Both updates or neither (atomicity).
BEGIN;
UPDATE account SET balance = balance - 3000 WHERE acc_no = 1;
UPDATE account SET balance = balance + 3000 WHERE acc_no = 2;
COMMIT;
SELECT * FROM account;                 -- Hari 7000, Sita 8000 (durable)

-- 2. ROLLBACK: changes made since BEGIN are undone.
BEGIN;
UPDATE account SET balance = 0;        -- a mistake!
SELECT SUM(balance) AS total_inside_txn FROM account;
ROLLBACK;
SELECT SUM(balance) AS total_after_rollback FROM account;   -- 17000 again

-- 3. SAVEPOINT: partial rollback inside one transaction
BEGIN;
UPDATE account SET balance = balance + 500 WHERE acc_no = 3;       -- keep this
SAVEPOINT before_bonus;
UPDATE account SET balance = balance + 100000 WHERE acc_no = 3;    -- oops
ROLLBACK TO SAVEPOINT before_bonus;                                -- undo only the oops
SAVEPOINT fee;
UPDATE account SET balance = balance - 50 WHERE acc_no = 1;
RELEASE SAVEPOINT fee;          -- forget the savepoint, keep the change
COMMIT;
SELECT * FROM account;          -- Gopal 2500, Hari 6950

-- 4. Consistency: a transfer that would make a balance negative.
--    The CHECK constraint rejects the debit; the application then rolls back
--    the whole transaction so no half-transfer remains.
BEGIN;
UPDATE account SET balance = balance + 9000 WHERE acc_no = 2;   -- credit first
-- EXPECTED ERROR: CHECK constraint (Gopal has only 2500)
UPDATE account SET balance = balance - 9000 WHERE acc_no = 3;
ROLLBACK;                       -- undo the credit as well
SELECT * FROM account;          -- unchanged: Sita still 8000

-- 5. Total money is invariant across all committed transfers
SELECT SUM(balance) AS total_money FROM account;   -- 17450 (17000 + 500 - 50)

-- Isolation levels and concurrent sessions: dbms_isolation_levels.sql
-- Locking (2PL): dbms_locking_concurrency.sql
