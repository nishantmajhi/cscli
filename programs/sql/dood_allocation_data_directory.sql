-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 2: Allocation and Data Directory
-- A global data directory (catalog) recording fragments, their defining
-- predicates and the sites holding copies; queries that locate data,
-- choose the cheapest replica, and evaluate a simple allocation cost model
-- (local reads vs remote reads vs update propagation) for each candidate site.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dood_allocation_data_directory.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS site;
DROP TABLE IF EXISTS fragment;
DROP TABLE IF EXISTS allocation;
DROP TABLE IF EXISTS link_cost;
DROP TABLE IF EXISTS access_pattern;

-- Sites of the distributed database
CREATE TABLE site (site_id VARCHAR(3) PRIMARY KEY, city VARCHAR(15), dbms VARCHAR(12));
INSERT INTO site VALUES ('S1','Kathmandu','PostgreSQL'),('S2','Pokhara','PostgreSQL'),
                        ('S3','Biratnagar','Oracle');

-- Global directory: global relation -> fragments with their definitions
CREATE TABLE fragment (frag_id VARCHAR(8) PRIMARY KEY, global_rel VARCHAR(10),
                       frag_type CHAR(1),               -- H horizontal, V vertical
                       definition VARCHAR(60));
INSERT INTO fragment VALUES
 ('EMP1','EMP','H','sigma branch=''KTM'' (EMP)'),
 ('EMP2','EMP','H','sigma branch=''PKR'' (EMP)'),
 ('EMP3','EMP','H','sigma branch=''BRT'' (EMP)'),
 ('ACC1','ACCOUNT','V','pi acc_no, balance (ACCOUNT)'),
 ('ACC2','ACCOUNT','V','pi acc_no, owner, address (ACCOUNT)');

-- Allocation: which site stores which fragment (replicas allowed)
CREATE TABLE allocation (frag_id VARCHAR(8) REFERENCES fragment(frag_id),
                         site_id VARCHAR(3) REFERENCES site(site_id),
                         is_primary INTEGER,               -- 1 = primary copy for updates
                         PRIMARY KEY (frag_id, site_id));
INSERT INTO allocation VALUES ('EMP1','S1',1),('EMP2','S2',1),('EMP2','S1',0),
  ('EMP3','S3',1),('ACC1','S1',1),('ACC1','S2',0),('ACC1','S3',0),('ACC2','S1',1);

-- Communication cost per unit between sites
CREATE TABLE link_cost (from_site VARCHAR(3), to_site VARCHAR(3), cost INTEGER);
INSERT INTO link_cost VALUES ('S1','S1',0),('S1','S2',5),('S1','S3',8),('S2','S1',5),
  ('S2','S2',0),('S2','S3',10),('S3','S1',8),('S3','S2',10),('S3','S3',0);

-- 1. Where is each global relation stored? (location transparency is built on this)
SELECT f.global_rel, f.frag_id, f.frag_type, f.definition,
       a.site_id, s.city, CASE a.is_primary WHEN 1 THEN 'primary' ELSE 'replica' END AS copy
FROM fragment f JOIN allocation a ON a.frag_id = f.frag_id JOIN site s ON s.site_id = a.site_id
ORDER BY f.global_rel, f.frag_id, a.is_primary DESC;

-- 2. Degree of replication per fragment
SELECT frag_id, COUNT(*) AS copies FROM allocation GROUP BY frag_id ORDER BY copies DESC;

-- 3. A query at site S2 needs EMP2 and ACC1: pick the cheapest copy of each
SELECT a.frag_id, a.site_id AS read_from, l.cost
FROM allocation a JOIN link_cost l ON l.from_site = a.site_id AND l.to_site = 'S2'
WHERE a.frag_id IN ('EMP2', 'ACC1')
  AND l.cost = (SELECT MIN(l2.cost) FROM allocation a2
                JOIN link_cost l2 ON l2.from_site = a2.site_id AND l2.to_site = 'S2'
                WHERE a2.frag_id = a.frag_id);

-- 4. Sites that must be contacted to update ACC1 (write-all / ROWA: all copies)
SELECT site_id FROM allocation WHERE frag_id = 'ACC1' ORDER BY is_primary DESC, site_id;

-- 5. Allocation decision for a new fragment EMP4 (non-replicated):
--    reads(site) and updates(site) per day from each site
CREATE TABLE access_pattern (from_site VARCHAR(3), reads INTEGER, updates INTEGER);
INSERT INTO access_pattern VALUES ('S1', 500, 50), ('S2', 120, 10), ('S3', 300, 80);
-- Cost of placing the fragment at candidate site c =
--   sum over requesting sites r of (reads(r) + updates(r)) * cost(r -> c)
SELECT c.site_id AS candidate,
       SUM((p.reads + p.updates) * l.cost) AS total_comm_cost
FROM site c CROSS JOIN access_pattern p
JOIN link_cost l ON l.from_site = p.from_site AND l.to_site = c.site_id
GROUP BY c.site_id ORDER BY total_comm_cost;
-- The cheapest candidate is the best single site for EMP4.
-- With replication at every site, reads become free but each update costs
-- the sum of links to every other copy:
SELECT SUM(p.updates * l.cost) AS update_cost_full_replication
FROM access_pattern p JOIN link_cost l ON l.from_site = p.from_site;
