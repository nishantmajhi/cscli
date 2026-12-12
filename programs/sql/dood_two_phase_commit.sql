-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 4: Distributed Concurrency Control (atomic commitment with two-phase commit)
-- PostgreSQL's PREPARE TRANSACTION / COMMIT PREPARED / ROLLBACK PREPARED are
-- the participant side of 2PC. The script plays the coordinator for two
-- participants (two databases), shows the vote, the decision, recovery of an
-- in-doubt transaction after a crash, and a log of the protocol messages.
-- Dialect: PostgreSQL (requires max_prepared_transactions > 0 on every participant)
-- Run: psql -d testdb -f dood_two_phase_commit.sql   (single-database demo; the
--      two-site version is shown in comments)
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

SHOW max_prepared_transactions;       -- must be > 0, e.g. 10 (restart to change)

DROP TABLE IF EXISTS account_ktm;
DROP TABLE IF EXISTS account_pkr;
DROP TABLE IF EXISTS coordinator_log;
-- Each table stands for the data at one site
CREATE TABLE account_ktm (acc_no INTEGER PRIMARY KEY, balance NUMERIC CHECK (balance >= 0));
CREATE TABLE account_pkr (acc_no INTEGER PRIMARY KEY, balance NUMERIC CHECK (balance >= 0));
CREATE TABLE coordinator_log (lsn SERIAL PRIMARY KEY, gid TEXT, record TEXT, at TIMESTAMP DEFAULT now());
INSERT INTO account_ktm VALUES (1, 10000);
INSERT INTO account_pkr VALUES (2, 2000);

-- ===== Successful transfer of 3000 from KTM to PKR =====
INSERT INTO coordinator_log (gid, record) VALUES ('tx_1001', 'begin_commit');

-- Participant KTM does its work and votes (phase 1: PREPARE = "vote-commit")
BEGIN;
UPDATE account_ktm SET balance = balance - 3000 WHERE acc_no = 1;
PREPARE TRANSACTION 'tx_1001_ktm';      -- changes are now durable but undecided

-- Participant PKR does its work and votes
BEGIN;
UPDATE account_pkr SET balance = balance + 3000 WHERE acc_no = 2;
PREPARE TRANSACTION 'tx_1001_pkr';

-- Prepared (in-doubt) transactions survive disconnects and even crashes
SELECT gid, prepared, owner, database FROM pg_prepared_xacts ORDER BY gid;

-- Both voted commit -> coordinator writes the decision, then phase 2
INSERT INTO coordinator_log (gid, record) VALUES ('tx_1001', 'commit');
COMMIT PREPARED 'tx_1001_ktm';
COMMIT PREPARED 'tx_1001_pkr';
INSERT INTO coordinator_log (gid, record) VALUES ('tx_1001', 'end_of_transaction');
SELECT 'KTM' AS site, balance FROM account_ktm UNION ALL SELECT 'PKR', balance FROM account_pkr;

-- ===== A participant votes abort =====
INSERT INTO coordinator_log (gid, record) VALUES ('tx_1002', 'begin_commit');
BEGIN;
UPDATE account_pkr SET balance = balance + 50000 WHERE acc_no = 2;
PREPARE TRANSACTION 'tx_1002_pkr';                 -- PKR votes commit
-- KTM cannot do its part: the CHECK constraint fails -> its local transaction
-- aborts, which is a "vote-abort"
BEGIN;
-- EXPECTED ERROR: new row violates check constraint (balance would be negative)
UPDATE account_ktm SET balance = balance - 50000 WHERE acc_no = 1;
ROLLBACK;
-- Any abort vote -> global abort: tell every prepared participant to roll back
INSERT INTO coordinator_log (gid, record) VALUES ('tx_1002', 'abort');
ROLLBACK PREPARED 'tx_1002_pkr';
SELECT 'KTM' AS site, balance FROM account_ktm UNION ALL SELECT 'PKR', balance FROM account_pkr;

-- ===== Recovery: the coordinator crashed after participants prepared =====
BEGIN;
UPDATE account_ktm SET balance = balance - 100 WHERE acc_no = 1;
PREPARE TRANSACTION 'tx_1003_ktm';
-- ... coordinator crashes here; KTM is BLOCKED holding its locks ...
-- After restart, the recovery process looks for in-doubt transactions and
-- consults the coordinator log: no 'commit' record for tx_1003 -> abort.
SELECT p.gid,
       CASE WHEN EXISTS (SELECT 1 FROM coordinator_log l
                         WHERE p.gid LIKE l.gid || '%' AND l.record = 'commit')
            THEN 'COMMIT PREPARED' ELSE 'ROLLBACK PREPARED' END AS recovery_action
FROM pg_prepared_xacts p;
ROLLBACK PREPARED 'tx_1003_ktm';

SELECT * FROM coordinator_log ORDER BY lsn;

-- ===== Two real sites (sketch) =====
-- The coordinator opens one connection per participant database and does:
--   site_ktm: BEGIN; ...; PREPARE TRANSACTION 'g42';    -> "ready"
--   site_pkr: BEGIN; ...; PREPARE TRANSACTION 'g42';    -> "ready"
--   (force-write commit record in its own log)
--   site_ktm: COMMIT PREPARED 'g42';   site_pkr: COMMIT PREPARED 'g42';
-- Note: stock postgres_fdw does NOT run 2PC; when one transaction updates
-- several foreign servers it commits each remote transaction separately, so
-- an application (or transaction manager) must drive PREPARE/COMMIT PREPARED.

DROP TABLE coordinator_log;
DROP TABLE account_pkr;
DROP TABLE account_ktm;
