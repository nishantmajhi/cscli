-- Course: CSC265 Database Management System
-- Unit 8: Characterizing Schedules Based on Serializability
-- A schedule is stored as rows (step, transaction, operation, item). SQL then
-- finds the conflicting pairs, builds the precedence graph and detects a cycle
-- with a recursive query: no cycle <=> the schedule is conflict serializable.
-- Dialect: standard SQL with WITH RECURSIVE (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_serializability_precedence_graph.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS schedule_op;
CREATE TABLE schedule_op (
    sched VARCHAR(2),     -- schedule name
    step  INTEGER,        -- position in the schedule
    txn   VARCHAR(3),     -- transaction
    op    CHAR(1),        -- 'R' read, 'W' write
    item  CHAR(1)
);

-- Schedule S1:  r1(X) w1(X) r2(X) w2(X) r1(Y) w1(Y)        (serializable: T1 -> T2)
INSERT INTO schedule_op VALUES ('S1',1,'T1','R','X'),('S1',2,'T1','W','X'),
  ('S1',3,'T2','R','X'),('S1',4,'T2','W','X'),('S1',5,'T1','R','Y'),('S1',6,'T1','W','Y');
-- Schedule S2:  r1(X) r2(X) w1(X) r1(Y) w2(X) w1(Y)        (lost update: not serializable)
INSERT INTO schedule_op VALUES ('S2',1,'T1','R','X'),('S2',2,'T2','R','X'),
  ('S2',3,'T1','W','X'),('S2',4,'T1','R','Y'),('S2',5,'T2','W','X'),('S2',6,'T1','W','Y');
-- Schedule S3 (cycle T1 -> T2 -> T3 -> T1):  r2(Z) r2(Y) w2(Y) r3(Y) r3(Z) r1(X) w1(X) w3(Y) w3(Z) r2(X) r1(Y) w1(Y) w2(X)
INSERT INTO schedule_op VALUES ('S3',1,'T2','R','Z'),('S3',2,'T2','R','Y'),('S3',3,'T2','W','Y'),
  ('S3',4,'T3','R','Y'),('S3',5,'T3','R','Z'),('S3',6,'T1','R','X'),('S3',7,'T1','W','X'),
  ('S3',8,'T3','W','Y'),('S3',9,'T3','W','Z'),('S3',10,'T2','R','X'),('S3',11,'T1','R','Y'),
  ('S3',12,'T1','W','Y'),('S3',13,'T2','W','X');

-- Step 1: conflicting operation pairs: same item, different transactions,
-- at least one is a write; the earlier one gives an edge Ti -> Tj.
SELECT a.sched, a.step AS step_i, a.txn || ':' || a.op || '(' || a.item || ')' AS op_i,
       b.step AS step_j, b.txn || ':' || b.op || '(' || b.item || ')' AS op_j
FROM schedule_op a JOIN schedule_op b
  ON a.sched = b.sched AND a.item = b.item AND a.txn <> b.txn
 AND a.step < b.step AND (a.op = 'W' OR b.op = 'W')
ORDER BY a.sched, a.step, b.step;

-- Step 2: the precedence graph (distinct edges)
SELECT DISTINCT a.sched, a.txn AS from_txn, b.txn AS to_txn
FROM schedule_op a JOIN schedule_op b
  ON a.sched = b.sched AND a.item = b.item AND a.txn <> b.txn
 AND a.step < b.step AND (a.op = 'W' OR b.op = 'W')
ORDER BY 1, 2, 3;

-- Step 3: transitive closure of the graph; a cycle exists if some T reaches itself.
WITH RECURSIVE edge(sched, src, dst) AS (
    SELECT DISTINCT a.sched, a.txn, b.txn
    FROM schedule_op a JOIN schedule_op b
      ON a.sched = b.sched AND a.item = b.item AND a.txn <> b.txn
     AND a.step < b.step AND (a.op = 'W' OR b.op = 'W')
),
reach(sched, src, dst) AS (
    SELECT sched, src, dst FROM edge
    UNION                                   -- UNION (not ALL) stops on cycles
    SELECT r.sched, r.src, e.dst
    FROM reach r JOIN edge e ON e.sched = r.sched AND e.src = r.dst
)
SELECT s.sched,
       CASE WHEN EXISTS (SELECT 1 FROM reach r WHERE r.sched = s.sched AND r.src = r.dst)
            THEN 'NOT conflict serializable (cycle)'
            ELSE 'conflict serializable' END AS verdict
FROM (SELECT DISTINCT sched FROM schedule_op) s
ORDER BY s.sched;

-- Step 4: for an acyclic graph, an equivalent serial order is a topological
-- sort: order transactions by how many others can reach them.
WITH RECURSIVE edge(sched, src, dst) AS (
    SELECT DISTINCT a.sched, a.txn, b.txn
    FROM schedule_op a JOIN schedule_op b
      ON a.sched = b.sched AND a.item = b.item AND a.txn <> b.txn
     AND a.step < b.step AND (a.op = 'W' OR b.op = 'W')
),
reach(sched, src, dst) AS (
    SELECT sched, src, dst FROM edge
    UNION
    SELECT r.sched, r.src, e.dst FROM reach r JOIN edge e ON e.sched = r.sched AND e.src = r.dst
)
SELECT t.sched, t.txn,
       (SELECT COUNT(*) FROM reach r WHERE r.sched = t.sched AND r.dst = t.txn) AS predecessors
FROM (SELECT DISTINCT sched, txn FROM schedule_op) t
WHERE t.sched = 'S1'
ORDER BY t.sched, predecessors;
