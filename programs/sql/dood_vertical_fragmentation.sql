-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 2: Fragmentation - Vertical Fragmentation and Hybrid Fragmentation
-- Splits PROJ into vertical fragments that each repeat the key, rebuilds it
-- with a join on the key (lossless), checks completeness of attributes, and
-- then applies horizontal fragmentation to a vertical fragment (hybrid).
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_vertical_fragmentation.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS proj;
DROP TABLE IF EXISTS proj_v1;
DROP TABLE IF EXISTS proj_v2;
DROP TABLE IF EXISTS proj_v2_ny;
DROP TABLE IF EXISTS proj_v2_other;

CREATE TABLE proj (pno VARCHAR(3) PRIMARY KEY, pname VARCHAR(20), budget INTEGER, loc VARCHAR(10));
INSERT INTO proj VALUES ('P1','Instrumentation',150000,'Montreal'),
  ('P2','Database Develop.',135000,'New York'),('P3','CAD/CAM',250000,'New York'),
  ('P4','Maintenance',310000,'Paris');

-- ===== Vertical fragmentation =====
-- The accounting application uses (pno, budget); the project directory uses
-- (pno, pname, loc). Each fragment keeps the key pno.
CREATE TABLE proj_v1 AS SELECT pno, budget FROM proj;
CREATE TABLE proj_v2 AS SELECT pno, pname, loc FROM proj;
SELECT * FROM proj_v1;
SELECT * FROM proj_v2;

-- Completeness: every attribute of PROJ appears in some fragment
--   {pno, budget} U {pno, pname, loc} = {pno, pname, budget, loc}
-- Disjointness: fragments share only the key (which is replicated on purpose)

-- Reconstruction: PROJ = PROJ_V1 JOIN_{pno} PROJ_V2 (lossless because pno is a key)
SELECT v2.pno, v2.pname, v1.budget, v2.loc
FROM proj_v1 v1 JOIN proj_v2 v2 ON v1.pno = v2.pno
ORDER BY v2.pno;
SELECT COUNT(*) AS differing FROM (
    SELECT pno, pname, budget, loc FROM proj
    EXCEPT
    SELECT v2.pno, v2.pname, v1.budget, v2.loc FROM proj_v1 v1 JOIN proj_v2 v2 ON v1.pno = v2.pno
) d;

-- A query that needs only one fragment is answered locally:
SELECT SUM(budget) AS total_budget FROM proj_v1;
-- A query that needs attributes from both must join (a cost of vertical fragmentation):
SELECT v2.pname FROM proj_v1 v1 JOIN proj_v2 v2 ON v1.pno = v2.pno WHERE v1.budget > 200000;

-- ===== Hybrid (mixed) fragmentation =====
-- Fragment PROJ_V2 horizontally by location:
CREATE TABLE proj_v2_ny    AS SELECT * FROM proj_v2 WHERE loc = 'New York';
CREATE TABLE proj_v2_other AS SELECT * FROM proj_v2 WHERE loc <> 'New York';
-- Reconstruction of a hybrid fragmentation: union first, then join
SELECT u.pno, u.pname, v1.budget, u.loc
FROM (SELECT * FROM proj_v2_ny UNION ALL SELECT * FROM proj_v2_other) u
JOIN proj_v1 v1 ON v1.pno = u.pno
ORDER BY u.pno;
