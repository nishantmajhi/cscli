-- Course: CSC265 Database Management System
-- Unit 10: Database Recovery Techniques (log-based recovery)
-- Simulates a system log after a crash and computes, with SQL, which
-- transactions to REDO and UNDO for (a) immediate update (UNDO/REDO) and
-- (b) deferred update (NO-UNDO/REDO), then applies them to the database.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_recovery_log_undo_redo.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS sys_log;
DROP TABLE IF EXISTS db_item;

-- Database on disk at crash time (immediate update: some uncommitted
-- writes already reached the disk).
CREATE TABLE db_item (item CHAR(1) PRIMARY KEY, value INTEGER);
INSERT INTO db_item VALUES ('A', 30), ('B', 15), ('C', 40), ('D', 26);

-- The log: [start, T], [write, T, item, old, new], [commit, T], [checkpoint]
CREATE TABLE sys_log (
    lsn     INTEGER PRIMARY KEY,
    rec     VARCHAR(10),      -- start / write / commit / checkpoint
    txn     VARCHAR(3),
    item    CHAR(1),
    old_val INTEGER,          -- before image (for UNDO)
    new_val INTEGER           -- after image  (for REDO)
);
INSERT INTO sys_log VALUES
 (1,'start','T1',NULL,NULL,NULL),
 (2,'write','T1','D',20,25),
 (3,'commit','T1',NULL,NULL,NULL),
 (4,'checkpoint',NULL,NULL,NULL,NULL),
 (5,'start','T2',NULL,NULL,NULL),
 (6,'write','T2','B',12,18),
 (7,'start','T4',NULL,NULL,NULL),
 (8,'write','T4','D',25,15),
 (9,'start','T3',NULL,NULL,NULL),
 (10,'write','T3','C',30,40),
 (11,'write','T4','A',30,20),
 (12,'commit','T4',NULL,NULL,NULL),
 (13,'write','T2','D',15,26),
 (14,'write','T3','B',18,15);
-- ---- SYSTEM CRASH here ----

SELECT * FROM sys_log ORDER BY lsn;

-- Committed and active (uncommitted) transactions since the last checkpoint.
-- T1 committed before the checkpoint, so its writes are already on disk.
SELECT DISTINCT s.txn,
       CASE WHEN EXISTS (SELECT 1 FROM sys_log c WHERE c.rec = 'commit' AND c.txn = s.txn)
            THEN 'REDO (committed)' ELSE 'UNDO (active at crash)' END AS action
FROM sys_log s
WHERE s.rec = 'start'
  AND s.lsn > (SELECT MAX(lsn) FROM sys_log WHERE rec = 'checkpoint')
ORDER BY s.txn;

-- ===== (a) UNDO/REDO for immediate update =====
-- UNDO pass: scan BACKWARD, restore before-images of uncommitted writes.
-- The final value of an item = the OLD value of its EARLIEST uncommitted write.
UPDATE db_item SET value = (
    SELECT l.old_val FROM sys_log l
    WHERE l.rec = 'write' AND l.item = db_item.item
      AND NOT EXISTS (SELECT 1 FROM sys_log c WHERE c.rec = 'commit' AND c.txn = l.txn)
    ORDER BY l.lsn ASC LIMIT 1)
WHERE item IN (SELECT l.item FROM sys_log l WHERE l.rec = 'write'
               AND NOT EXISTS (SELECT 1 FROM sys_log c WHERE c.rec = 'commit' AND c.txn = l.txn));

SELECT 'after UNDO' AS phase, item, value FROM db_item ORDER BY item;

-- REDO pass: scan FORWARD from the checkpoint, re-apply after-images of
-- committed writes. Final value = NEW value of the LATEST committed write.
UPDATE db_item SET value = (
    SELECT l.new_val FROM sys_log l
    WHERE l.rec = 'write' AND l.item = db_item.item
      AND l.lsn > (SELECT MAX(lsn) FROM sys_log WHERE rec = 'checkpoint')
      AND EXISTS (SELECT 1 FROM sys_log c WHERE c.rec = 'commit' AND c.txn = l.txn)
    ORDER BY l.lsn DESC LIMIT 1)
WHERE item IN (SELECT l.item FROM sys_log l WHERE l.rec = 'write'
               AND l.lsn > (SELECT MAX(lsn) FROM sys_log WHERE rec = 'checkpoint')
               AND EXISTS (SELECT 1 FROM sys_log c WHERE c.rec = 'commit' AND c.txn = l.txn));

SELECT 'after REDO' AS phase, item, value FROM db_item ORDER BY item;
-- Expected: A=20 (T4), B=12 (T2,T3 undone), C=30 (T3 undone), D=15 (T4 redone,
-- T2's write undone).

-- ===== (b) NO-UNDO/REDO for deferred update =====
-- With deferred update nothing is written to disk before commit, so the
-- uncommitted transactions are simply ignored (no UNDO) and committed ones are
-- redone. The REDO list is the set of committed transactions after the checkpoint:
SELECT l.lsn, l.txn, l.item, l.new_val AS redo_value
FROM sys_log l
WHERE l.rec = 'write'
  AND l.lsn > (SELECT MAX(lsn) FROM sys_log WHERE rec = 'checkpoint')
  AND EXISTS (SELECT 1 FROM sys_log c WHERE c.rec = 'commit' AND c.txn = l.txn)
ORDER BY l.lsn;
-- Writes of T2 and T3 are ignored; they must be resubmitted by the user.

-- Real systems: PostgreSQL writes a WAL (write-ahead log) and replays it on
-- restart (REDO only, MVCC makes UNDO unnecessary); see
-- dba_postgres_backup_restore.sql for backups and point-in-time recovery.
