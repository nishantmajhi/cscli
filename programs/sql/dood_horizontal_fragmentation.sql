-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 2: Distributed Database Design - Fragmentation (primary horizontal)
-- Primary horizontal fragmentation of PROJ with simple predicates and their
-- minterm predicates; checks of the three correctness rules (completeness,
-- disjointness, reconstruction by UNION).
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_horizontal_fragmentation.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS proj;
DROP TABLE IF EXISTS proj1;
DROP TABLE IF EXISTS proj2;
DROP TABLE IF EXISTS proj3;
DROP TABLE IF EXISTS proj4;

-- Global relation (Ozsu & Valduriez running example)
CREATE TABLE proj (pno VARCHAR(3) PRIMARY KEY, pname VARCHAR(20), budget INTEGER, loc VARCHAR(10));
INSERT INTO proj VALUES ('P1','Instrumentation',150000,'Montreal'),
  ('P2','Database Develop.',135000,'New York'),('P3','CAD/CAM',250000,'New York'),
  ('P4','Maintenance',310000,'Paris'),('P5','CAD/CAM',500000,'Boston');

-- Applications access projects by location and by budget, so the simple
-- predicates are:  p1: loc = 'Montreal'  p2: loc = 'New York'  p3: loc = 'Paris'
--                  p4: budget <= 200000  p5: budget > 200000
-- Minterms (conjunctions of one predicate from each group) that are not
-- contradictory and not empty in practice give the fragments:
--   m1: loc='Montreal' AND budget<=200000   m2: loc='Montreal' AND budget>200000
--   m3: loc='New York' AND budget<=200000   m4: loc='New York' AND budget>200000
--   m5: loc='Paris'    AND budget<=200000   m6: loc='Paris'    AND budget>200000
-- To keep the example small we use the location groups only, plus "other":
CREATE TABLE proj1 AS SELECT * FROM proj WHERE loc = 'Montreal';
CREATE TABLE proj2 AS SELECT * FROM proj WHERE loc = 'New York';
CREATE TABLE proj3 AS SELECT * FROM proj WHERE loc = 'Paris';
CREATE TABLE proj4 AS SELECT * FROM proj
    WHERE loc NOT IN ('Montreal', 'New York', 'Paris');   -- completes the set of minterms

SELECT 'PROJ1' AS fragment, pno, pname, budget, loc FROM proj1
UNION ALL SELECT 'PROJ2', pno, pname, budget, loc FROM proj2
UNION ALL SELECT 'PROJ3', pno, pname, budget, loc FROM proj3
UNION ALL SELECT 'PROJ4', pno, pname, budget, loc FROM proj4
ORDER BY 1, 2;

-- Minterm fragments using BOTH predicate groups: counts per minterm
SELECT loc,
       CASE WHEN budget <= 200000 THEN 'budget<=200000' ELSE 'budget>200000' END AS budget_pred,
       COUNT(*) AS tuples
FROM proj GROUP BY loc, CASE WHEN budget <= 200000 THEN 'budget<=200000' ELSE 'budget>200000' END
ORDER BY loc, budget_pred;

-- Rule 1 COMPLETENESS: every tuple of PROJ is in some fragment (result: 0 rows)
SELECT pno FROM proj
EXCEPT
SELECT pno FROM (SELECT pno FROM proj1 UNION SELECT pno FROM proj2
                 UNION SELECT pno FROM proj3 UNION SELECT pno FROM proj4) AS f;

-- Rule 2 DISJOINTNESS: no tuple is in two fragments (result: 0 rows)
SELECT pno, COUNT(*) AS copies FROM (
    SELECT pno FROM proj1 UNION ALL SELECT pno FROM proj2
    UNION ALL SELECT pno FROM proj3 UNION ALL SELECT pno FROM proj4) AS f
GROUP BY pno HAVING COUNT(*) > 1;

-- Rule 3 RECONSTRUCTION: PROJ = PROJ1 U PROJ2 U PROJ3 U PROJ4
SELECT COUNT(*) AS differing_tuples FROM (
    SELECT * FROM proj
    EXCEPT
    SELECT * FROM (SELECT * FROM proj1 UNION SELECT * FROM proj2
                   UNION SELECT * FROM proj3 UNION SELECT * FROM proj4) AS r
) AS d;

-- A global view hides the fragmentation from users (fragmentation transparency)
DROP VIEW IF EXISTS proj_global;
CREATE VIEW proj_global AS
    SELECT * FROM proj1 UNION ALL SELECT * FROM proj2
    UNION ALL SELECT * FROM proj3 UNION ALL SELECT * FROM proj4;
SELECT pname, budget FROM proj_global WHERE budget > 200000 ORDER BY budget;
