-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 4: Serializability Theory (local vs global serializability)
-- Two sites each execute a serializable local schedule, but the local
-- serialization orders disagree (T1 before T2 at S1, T2 before T1 at S2), so
-- the global history is NOT serializable. SQL builds the precedence graph per
-- site and for the union, and detects the cycle.
-- Dialect: standard SQL WITH RECURSIVE (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_global_serializability.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS hist;
CREATE TABLE hist (site VARCHAR(3), step INTEGER, txn VARCHAR(3), op CHAR(1), item CHAR(1));
-- x is stored at S1, y at S2.
-- T1: read(x); x := x - 100; write(x); read(y); y := y + 100; write(y)  (transfer)
-- T2: read(x); read(y); commit                                          (audit)
-- S1 history: r1(x) w1(x) r2(x)       -> T1 before T2
-- S2 history: r2(y) r1(y) w1(y)       -> T2 before T1
INSERT INTO hist VALUES ('S1',1,'T1','R','x'),('S1',2,'T1','W','x'),('S1',3,'T2','R','x'),
                        ('S2',1,'T2','R','y'),('S2',2,'T1','R','y'),('S2',3,'T1','W','y');

-- Local precedence graphs: an edge Ti -> Tj for conflicting ops, Ti's first
DROP VIEW IF EXISTS edges;
CREATE VIEW edges AS
    SELECT DISTINCT a.site, a.txn AS src, b.txn AS dst
    FROM hist a JOIN hist b
      ON a.site = b.site AND a.item = b.item AND a.txn <> b.txn
     AND a.step < b.step AND (a.op = 'W' OR b.op = 'W');
SELECT * FROM edges ORDER BY site;

-- Each local graph is acyclic (no edge in both directions at one site):
SELECT e1.site, 'local cycle' AS problem FROM edges e1
JOIN edges e2 ON e1.site = e2.site AND e1.src = e2.dst AND e1.dst = e2.src;

-- Global graph = union of local graphs; check for a cycle with transitive closure
WITH RECURSIVE g(src, dst) AS (SELECT DISTINCT src, dst FROM edges),
reach(src, dst) AS (
    SELECT src, dst FROM g
    UNION
    SELECT r.src, g.dst FROM reach r JOIN g ON g.src = r.dst
)
SELECT CASE WHEN EXISTS (SELECT 1 FROM reach WHERE src = dst)
            THEN 'global history is NOT serializable (cycle T1 -> T2 -> T1)'
            ELSE 'global history is serializable' END AS verdict;

-- Fix: distributed 2PL (locks held until commit at every site) or a global
-- timestamp order forces the same serialization order at all sites. With
-- strict 2PL, r2(y) at S2 would have to wait... here is a corrected history:
DELETE FROM hist WHERE site = 'S2';
INSERT INTO hist VALUES ('S2',1,'T1','R','y'),('S2',2,'T1','W','y'),('S2',3,'T2','R','y');
WITH RECURSIVE g(src, dst) AS (SELECT DISTINCT src, dst FROM edges),
reach(src, dst) AS (
    SELECT src, dst FROM g UNION SELECT r.src, g.dst FROM reach r JOIN g ON g.src = r.dst
)
SELECT CASE WHEN EXISTS (SELECT 1 FROM reach WHERE src = dst)
            THEN 'NOT serializable' ELSE 'serializable: equivalent to T1 then T2' END AS verdict_after_fix;
