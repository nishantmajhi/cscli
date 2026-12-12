-- Course: CSC475 Advanced Database
-- Unit 4: NOSQL Systems - Graph-based Systems (property graph in SQL)
-- Nodes and edges tables model a social graph; queries for neighbours,
-- friends-of-friends, mutual friends, degree, reachability and shortest path
-- (what Cypher/Gremlin do natively) are written with joins and WITH RECURSIVE.
-- Dialect: standard SQL WITH RECURSIVE (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < adb_graph_database_queries.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS edge;
DROP TABLE IF EXISTS node;

CREATE TABLE node (id INTEGER PRIMARY KEY, label VARCHAR(10), name VARCHAR(20));
CREATE TABLE edge (src INTEGER REFERENCES node(id), dst INTEGER REFERENCES node(id),
                   rel VARCHAR(10), since INTEGER, PRIMARY KEY (src, dst, rel));

INSERT INTO node VALUES (1,'Person','Aarav'),(2,'Person','Bipana'),(3,'Person','Chirag'),
  (4,'Person','Dikshya'),(5,'Person','Eshan'),(6,'Person','Fiza'),(7,'Company','Leapfrog'),
  (8,'Company','F1Soft');
-- FRIEND edges are stored in both directions (undirected relationship)
INSERT INTO edge VALUES (1,2,'FRIEND',2018),(2,1,'FRIEND',2018),(1,3,'FRIEND',2019),(3,1,'FRIEND',2019),
  (2,4,'FRIEND',2020),(4,2,'FRIEND',2020),(3,4,'FRIEND',2021),(4,3,'FRIEND',2021),
  (4,5,'FRIEND',2022),(5,4,'FRIEND',2022),(5,6,'FRIEND',2023),(6,5,'FRIEND',2023),
  (1,7,'WORKS_AT',2020),(2,7,'WORKS_AT',2021),(4,8,'WORKS_AT',2019),(6,8,'WORKS_AT',2022);

-- 1. Neighbours: MATCH (a {name:'Aarav'})-[:FRIEND]->(f) RETURN f.name
SELECT f.name FROM node a JOIN edge e ON e.src = a.id AND e.rel = 'FRIEND'
JOIN node f ON f.id = e.dst WHERE a.name = 'Aarav';

-- 2. Friends of friends who are not already friends (friend recommendation)
SELECT DISTINCT fof.name AS suggestion
FROM node a
JOIN edge e1 ON e1.src = a.id AND e1.rel = 'FRIEND'
JOIN edge e2 ON e2.src = e1.dst AND e2.rel = 'FRIEND'
JOIN node fof ON fof.id = e2.dst
WHERE a.name = 'Aarav' AND fof.id <> a.id
  AND NOT EXISTS (SELECT 1 FROM edge x WHERE x.src = a.id AND x.dst = fof.id AND x.rel = 'FRIEND');

-- 3. Mutual friends of Aarav and Dikshya
SELECT n.name AS mutual_friend
FROM edge e1 JOIN edge e2 ON e1.dst = e2.dst
JOIN node n ON n.id = e1.dst
WHERE e1.src = 1 AND e2.src = 4 AND e1.rel = 'FRIEND' AND e2.rel = 'FRIEND';

-- 4. Degree centrality: number of friends per person
SELECT n.name, COUNT(e.dst) AS degree
FROM node n LEFT JOIN edge e ON e.src = n.id AND e.rel = 'FRIEND'
WHERE n.label = 'Person' GROUP BY n.id, n.name ORDER BY degree DESC, n.name;

-- 5. Colleagues: people working at the same company
SELECT c.name AS company, p1.name AS person, p2.name AS colleague
FROM edge w1 JOIN edge w2 ON w1.dst = w2.dst AND w1.src < w2.src
JOIN node p1 ON p1.id = w1.src JOIN node p2 ON p2.id = w2.src JOIN node c ON c.id = w1.dst
WHERE w1.rel = 'WORKS_AT' AND w2.rel = 'WORKS_AT';

-- 6. Shortest path (number of hops) from Aarav to everyone: breadth-first search
WITH RECURSIVE bfs(id, hops, path) AS (
    SELECT 1, 0, '/1/'
    UNION ALL
    SELECT e.dst, b.hops + 1, b.path || e.dst || '/'
    FROM bfs b JOIN edge e ON e.src = b.id AND e.rel = 'FRIEND'
    WHERE b.path NOT LIKE '%/' || e.dst || '/%' AND b.hops < 6
)
SELECT n.name, MIN(b.hops) AS distance
FROM bfs b JOIN node n ON n.id = b.id
GROUP BY n.name ORDER BY distance, n.name;

-- 7. One shortest path from Aarav to Fiza, with the names along the way
WITH RECURSIVE bfs(id, hops, path, names) AS (
    SELECT 1, 0, '/1/', CAST('Aarav' AS TEXT)
    UNION ALL
    SELECT e.dst, b.hops + 1, b.path || e.dst || '/', b.names || ' -> ' || n.name
    FROM bfs b JOIN edge e ON e.src = b.id AND e.rel = 'FRIEND'
    JOIN node n ON n.id = e.dst
    WHERE b.path NOT LIKE '%/' || e.dst || '/%' AND b.hops < 6
)
SELECT hops, names FROM bfs WHERE id = 6 ORDER BY hops, names LIMIT 1;

-- 8. Connected component: everyone reachable from Eshan
WITH RECURSIVE reach(id) AS (
    SELECT 5
    UNION                                         -- UNION removes repeats -> terminates
    SELECT e.dst FROM reach r JOIN edge e ON e.src = r.id AND e.rel = 'FRIEND'
)
SELECT n.name FROM reach r JOIN node n ON n.id = r.id ORDER BY n.name;
