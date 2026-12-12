-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 4: Time-Stamp Based Concurrency Control Algorithms
-- Basic timestamp ordering (TO): each operation of transaction Ti (timestamp
-- ts(Ti)) on item x is accepted only if it does not arrive "too late":
--   read(x):  rejected if ts(Ti) < write_ts(x)
--   write(x): rejected if ts(Ti) < read_ts(x) or ts(Ti) < write_ts(x)
-- SQL replays a schedule, computing read_ts/write_ts from the earlier ACCEPTED
-- operations (a recursive query), and also applies Thomas' write rule.
-- Dialect: standard SQL WITH RECURSIVE (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_timestamp_ordering_check.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS op;
CREATE TABLE op (step INTEGER PRIMARY KEY, txn VARCHAR(3), ts INTEGER, kind CHAR(1), item CHAR(1));
-- Schedule (timestamps: T1=1, T2=2, T3=3)
INSERT INTO op VALUES
 (1,'T2',2,'R','x'),
 (2,'T1',1,'R','y'),
 (3,'T3',3,'W','x'),
 (4,'T1',1,'W','x'),      -- too late: T3 (younger) already wrote x  -> reject T1
 (5,'T2',2,'R','y'),
 (6,'T2',2,'W','y'),
 (7,'T3',3,'R','y'),
 (8,'T2',2,'R','x'),      -- too late: T3 wrote x                    -> reject T2
 (9,'T3',3,'W','y');

-- Step-by-step replay. State per row: decision and the item timestamps after it.
-- Operations of an already rejected (aborted) transaction are skipped.
-- The decision expression DEC is written out where it is needed, because a
-- recursive CTE may reference itself only once, in the top-level FROM:
--   DEC = skipped if Ti already aborted; reject if the TO rule is violated; else accept
WITH RECURSIVE replay(step, txn, ts, kind, item, decision, rts_x, wts_x, rts_y, wts_y, aborted) AS (
    SELECT 0, CAST('' AS VARCHAR(3)), 0, CAST('' AS CHAR(1)), CAST('' AS CHAR(1)),
           CAST('start' AS VARCHAR(20)), 0, 0, 0, 0, CAST(',' AS VARCHAR(50))
    UNION ALL
    SELECT o.step, o.txn, o.ts, o.kind, o.item,
           CAST((CASE
             WHEN r.aborted LIKE '%,' || o.txn || ',%' THEN 'skipped (aborted)'
             WHEN o.kind = 'R' AND o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END)
                  THEN 'reject (abort)'
             WHEN o.kind = 'W' AND (o.ts < (CASE o.item WHEN 'x' THEN r.rts_x ELSE r.rts_y END)
                                 OR o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END))
                  THEN 'reject (abort)'
             ELSE 'accept' END) AS VARCHAR(20)),
           CASE WHEN (CASE
             WHEN r.aborted LIKE '%,' || o.txn || ',%' THEN 'skipped (aborted)'
             WHEN o.kind = 'R' AND o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END)
                  THEN 'reject (abort)'
             WHEN o.kind = 'W' AND (o.ts < (CASE o.item WHEN 'x' THEN r.rts_x ELSE r.rts_y END)
                                 OR o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END))
                  THEN 'reject (abort)'
             ELSE 'accept' END) = 'accept' AND o.kind = 'R' AND o.item = 'x' AND o.ts > r.rts_x THEN o.ts ELSE r.rts_x END,
           CASE WHEN (CASE
             WHEN r.aborted LIKE '%,' || o.txn || ',%' THEN 'skipped (aborted)'
             WHEN o.kind = 'R' AND o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END)
                  THEN 'reject (abort)'
             WHEN o.kind = 'W' AND (o.ts < (CASE o.item WHEN 'x' THEN r.rts_x ELSE r.rts_y END)
                                 OR o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END))
                  THEN 'reject (abort)'
             ELSE 'accept' END) = 'accept' AND o.kind = 'W' AND o.item = 'x' THEN o.ts ELSE r.wts_x END,
           CASE WHEN (CASE
             WHEN r.aborted LIKE '%,' || o.txn || ',%' THEN 'skipped (aborted)'
             WHEN o.kind = 'R' AND o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END)
                  THEN 'reject (abort)'
             WHEN o.kind = 'W' AND (o.ts < (CASE o.item WHEN 'x' THEN r.rts_x ELSE r.rts_y END)
                                 OR o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END))
                  THEN 'reject (abort)'
             ELSE 'accept' END) = 'accept' AND o.kind = 'R' AND o.item = 'y' AND o.ts > r.rts_y THEN o.ts ELSE r.rts_y END,
           CASE WHEN (CASE
             WHEN r.aborted LIKE '%,' || o.txn || ',%' THEN 'skipped (aborted)'
             WHEN o.kind = 'R' AND o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END)
                  THEN 'reject (abort)'
             WHEN o.kind = 'W' AND (o.ts < (CASE o.item WHEN 'x' THEN r.rts_x ELSE r.rts_y END)
                                 OR o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END))
                  THEN 'reject (abort)'
             ELSE 'accept' END) = 'accept' AND o.kind = 'W' AND o.item = 'y' THEN o.ts ELSE r.wts_y END,
           CAST(CASE WHEN (CASE
             WHEN r.aborted LIKE '%,' || o.txn || ',%' THEN 'skipped (aborted)'
             WHEN o.kind = 'R' AND o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END)
                  THEN 'reject (abort)'
             WHEN o.kind = 'W' AND (o.ts < (CASE o.item WHEN 'x' THEN r.rts_x ELSE r.rts_y END)
                                 OR o.ts < (CASE o.item WHEN 'x' THEN r.wts_x ELSE r.wts_y END))
                  THEN 'reject (abort)'
             ELSE 'accept' END) = 'reject (abort)' THEN r.aborted || o.txn || ',' ELSE r.aborted END AS VARCHAR(50))
    FROM replay r
    JOIN op o ON o.step = r.step + 1
)
SELECT step, txn, kind || '(' || item || ')' AS operation, ts, decision,
       rts_x, wts_x, rts_y, wts_y
FROM replay WHERE step > 0 ORDER BY step;

-- Note: T3 read y after T2 wrote it (step 7), so aborting T2 at step 8
-- cascades to T3 - unless reads of uncommitted data wait (strict TO).

-- Thomas' write rule: a write that is too late only because of a NEWER WRITE
-- (ts < write_ts but ts >= read_ts) is obsolete and can simply be IGNORED
-- instead of aborting. For step 4: ts(T1)=1, read_ts(x)=2 at that time ->
-- still rejected, because T2 has already read x. Example where it helps:
SELECT CASE WHEN 5 < 7 AND 5 >= 3 THEN 'ignore the write (Thomas rule)'
            ELSE 'apply basic TO' END AS decision_for_ts5_wts7_rts3;
