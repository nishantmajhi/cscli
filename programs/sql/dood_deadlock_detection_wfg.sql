-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 4: Distributed Concurrency Control - Deadlock Management
-- Each site keeps a local wait-for graph (WFG). No site sees a cycle on its
-- own, but the union of local WFGs (the global WFG, as built by a central
-- deadlock detector) contains one. A recursive query finds the cycle and a
-- victim (the youngest transaction) is chosen. Also shows wait-die and
-- wound-wait prevention decisions from transaction timestamps.
-- Dialect: standard SQL WITH RECURSIVE (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_deadlock_detection_wfg.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS wait_for;
DROP TABLE IF EXISTS txn;

CREATE TABLE txn (tid VARCHAR(3) PRIMARY KEY, start_ts INTEGER, home_site VARCHAR(3));
INSERT INTO txn VALUES ('T1',10,'S1'),('T2',20,'S1'),('T3',30,'S2'),('T4',40,'S2'),('T5',50,'S1');

-- Local wait-for edges: waiter -> holder, recorded at the site where the lock is
CREATE TABLE wait_for (site VARCHAR(3), waiter VARCHAR(3), holder VARCHAR(3), item VARCHAR(5));
INSERT INTO wait_for VALUES
 ('S1','T1','T2','x'),     -- at S1: T1 waits for T2
 ('S1','T5','T1','y'),
 ('S2','T2','T3','z'),     -- at S2: T2 (a remote agent) waits for T3
 ('S2','T3','T4','w'),
 ('S2','T4','T1','v');     -- at S2: T4 waits for T1's agent

-- 1. Local deadlock detection: look for cycles inside each site only
WITH RECURSIVE reach(site, start_t, cur, path) AS (
    SELECT site, waiter, holder, waiter || '>' || holder FROM wait_for
    UNION ALL
    SELECT r.site, r.start_t, w.holder, r.path || '>' || w.holder
    FROM reach r JOIN wait_for w ON w.site = r.site AND w.waiter = r.cur
    WHERE r.path NOT LIKE '%' || w.holder || '>%'
)
SELECT site, COUNT(*) AS local_cycles FROM reach WHERE start_t = cur GROUP BY site;
-- (no rows: no site sees a deadlock locally)

-- 2. Global detection: union of the local graphs (site column ignored)
WITH RECURSIVE gwfg(waiter, holder) AS (SELECT DISTINCT waiter, holder FROM wait_for),
reach(start_t, cur, path, len) AS (
    SELECT waiter, holder, waiter || '>' || holder, 1 FROM gwfg
    UNION ALL
    SELECT r.start_t, g.holder, r.path || '>' || g.holder, r.len + 1
    FROM reach r JOIN gwfg g ON g.waiter = r.cur
    WHERE r.len < 10 AND (r.path NOT LIKE '%' || g.holder || '>%' OR g.holder = r.start_t)
)
SELECT path AS deadlock_cycle, len AS edges FROM reach
WHERE cur = start_t ORDER BY start_t LIMIT 1;

-- 3. Choose a victim: the youngest transaction (largest timestamp) on the cycle
WITH RECURSIVE gwfg(waiter, holder) AS (SELECT DISTINCT waiter, holder FROM wait_for),
reach(start_t, cur, len) AS (
    SELECT waiter, holder, 1 FROM gwfg
    UNION
    SELECT r.start_t, g.holder, r.len + 1 FROM reach r JOIN gwfg g ON g.waiter = r.cur WHERE r.len < 10
),
on_cycle AS (SELECT DISTINCT start_t AS tid FROM reach WHERE cur = start_t)
SELECT t.tid AS victim, t.start_ts FROM on_cycle c JOIN txn t ON t.tid = c.tid
ORDER BY t.start_ts DESC LIMIT 1;

-- 4. Prevention instead of detection (decided when a request would wait):
--    wait-die  : older requester waits, younger requester dies (aborts)
--    wound-wait: older requester wounds (aborts) the holder, younger waits
SELECT w.waiter AS requester, w.holder,
       CASE WHEN r.start_ts < h.start_ts THEN 'wait' ELSE 'die (abort requester)' END AS wait_die,
       CASE WHEN r.start_ts < h.start_ts THEN 'wound (abort holder)' ELSE 'wait' END AS wound_wait
FROM wait_for w JOIN txn r ON r.tid = w.waiter JOIN txn h ON h.tid = w.holder
ORDER BY w.waiter;
