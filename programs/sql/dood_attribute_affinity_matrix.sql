-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 2: Distribution Design - Vertical Fragmentation Algorithm (affinity and BEA)
-- From the attribute usage matrix use(q, A) and query access frequencies
-- acc(q, site), SQL computes the attribute affinity matrix
--   aff(Ai, Aj) = sum over queries using both Ai and Aj of sum over sites acc(q, s)
-- and the "bond" values used by the Bond Energy Algorithm to order columns,
-- then evaluates the split point quality z = CTQ * CBQ - COQ^2.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_attribute_affinity_matrix.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS attr_use;
DROP TABLE IF EXISTS query_freq;

-- Ozsu & Valduriez example: PROJ(A1=pno, A2=pname, A3=budget, A4=loc)
-- q1: SELECT budget FROM proj WHERE pno = ?          uses A1, A3
-- q2: SELECT pname, budget FROM proj                  uses A2, A3
-- q3: SELECT pname FROM proj WHERE loc = ?            uses A2, A4
-- q4: SELECT SUM(budget) FROM proj WHERE loc = ?      uses A3, A4
CREATE TABLE attr_use (q VARCHAR(2), attr VARCHAR(2));
INSERT INTO attr_use VALUES ('q1','A1'),('q1','A3'),('q2','A2'),('q2','A3'),
                            ('q3','A2'),('q3','A4'),('q4','A3'),('q4','A4');
CREATE TABLE query_freq (q VARCHAR(2), site VARCHAR(2), acc INTEGER);
INSERT INTO query_freq VALUES ('q1','S1',15),('q1','S2',20),('q1','S3',10),
  ('q2','S1',5),('q2','S2',0),('q2','S3',0),('q3','S1',25),('q3','S2',25),('q3','S3',25),
  ('q4','S1',3),('q4','S2',0),('q4','S3',0);

-- 1. Attribute affinity matrix AA (as rows i, j, value)
DROP VIEW IF EXISTS aff;
CREATE VIEW aff AS
    SELECT a.attr AS ai, b.attr AS aj, SUM(f.acc) AS affinity
    FROM attr_use a JOIN attr_use b ON a.q = b.q
    JOIN query_freq f ON f.q = a.q
    GROUP BY a.attr, b.attr;

-- Printed as a matrix (textbook values: A1A1=45 A1A3=45 A2A2=80 A2A3=5 A2A4=75 ...)
SELECT x.ai,
       COALESCE(SUM(CASE WHEN x.aj = 'A1' THEN x.affinity END), 0) AS a1,
       COALESCE(SUM(CASE WHEN x.aj = 'A2' THEN x.affinity END), 0) AS a2,
       COALESCE(SUM(CASE WHEN x.aj = 'A3' THEN x.affinity END), 0) AS a3,
       COALESCE(SUM(CASE WHEN x.aj = 'A4' THEN x.affinity END), 0) AS a4
FROM aff x GROUP BY x.ai ORDER BY x.ai;

-- 2. bond(Ax, Ay) = sum over z of aff(z, x) * aff(z, y)
DROP VIEW IF EXISTS bond;
CREATE VIEW bond AS
    SELECT x.aj AS ax, y.aj AS ay, SUM(x.affinity * y.affinity) AS bond
    FROM aff x JOIN aff y ON x.ai = y.ai
    GROUP BY x.aj, y.aj;
SELECT ax, ay, bond FROM bond WHERE ax < ay ORDER BY bond DESC;

-- 3. BEA step: contribution of placing A3 between A1 and A2
--    cont(Ai, Ak, Aj) = 2 bond(Ai,Ak) + 2 bond(Ak,Aj) - 2 bond(Ai,Aj)
SELECT 2 * (SELECT bond FROM bond WHERE ax = 'A1' AND ay = 'A3')
     + 2 * (SELECT bond FROM bond WHERE ax = 'A3' AND ay = 'A2')
     - 2 * (SELECT bond FROM bond WHERE ax = 'A1' AND ay = 'A2') AS cont_A1_A3_A2,
       2 * (SELECT bond FROM bond WHERE ax = 'A2' AND ay = 'A3') AS cont_A2_A3_end,
       2 * (SELECT bond FROM bond WHERE ax = 'A3' AND ay = 'A1') AS cont_start_A3_A1;
-- The final BEA order in the textbook is A1, A3, A2, A4.

-- 4. Split point: TA = {A1, A3}, BA = {A2, A4}
--    CTQ = accesses of queries using only TA, CBQ = only BA, COQ = both
WITH qs AS (
    SELECT u.q,
           MAX(CASE WHEN u.attr IN ('A1','A3') THEN 1 ELSE 0 END) AS uses_top,
           MAX(CASE WHEN u.attr IN ('A2','A4') THEN 1 ELSE 0 END) AS uses_bottom
    FROM attr_use u GROUP BY u.q
),
acc AS (SELECT q, SUM(acc) AS total FROM query_freq GROUP BY q)
SELECT SUM(CASE WHEN uses_top = 1 AND uses_bottom = 0 THEN total ELSE 0 END) AS ctq,
       SUM(CASE WHEN uses_top = 0 AND uses_bottom = 1 THEN total ELSE 0 END) AS cbq,
       SUM(CASE WHEN uses_top = 1 AND uses_bottom = 1 THEN total ELSE 0 END) AS coq,
       SUM(CASE WHEN uses_top = 1 AND uses_bottom = 0 THEN total ELSE 0 END)
     * SUM(CASE WHEN uses_top = 0 AND uses_bottom = 1 THEN total ELSE 0 END)
     - SUM(CASE WHEN uses_top = 1 AND uses_bottom = 1 THEN total ELSE 0 END)
     * SUM(CASE WHEN uses_top = 1 AND uses_bottom = 1 THEN total ELSE 0 END) AS z
FROM qs JOIN acc ON acc.q = qs.q;
-- z > 0, so the fragments PROJ1(pno, budget) and PROJ2(pno, pname, loc) are chosen
-- (the key pno is added to every fragment).
