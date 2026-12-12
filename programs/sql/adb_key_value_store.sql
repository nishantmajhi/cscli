-- Course: CSC475 Advanced Database
-- Unit 4: NOSQL Systems - Key-value Stores and Column-based (wide-column) model
-- Emulates a key-value store (PUT/GET/DELETE with upsert, TTL expiry,
-- namespaced keys) and the wide-column / EAV model (row key, column family,
-- column, value) in SQL, and shows how a relational view is reconstructed.
-- Dialect: standard SQL + INSERT ... ON CONFLICT (SQLite >= 3.24 and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < adb_key_value_store.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS kv;
DROP TABLE IF EXISTS wide_column;

-- ===== Key-value store: the only access path is the key =====
CREATE TABLE kv (
    k          VARCHAR(100) PRIMARY KEY,   -- e.g. "session:42", "cart:ram"
    v          TEXT,                       -- opaque value (often JSON)
    expires_at INTEGER                     -- TTL as a unix-like tick; NULL = never
);

-- PUT (insert or overwrite) = upsert
INSERT INTO kv VALUES ('user:1:name', 'Ram', NULL)
    ON CONFLICT (k) DO UPDATE SET v = excluded.v, expires_at = excluded.expires_at;
INSERT INTO kv VALUES ('user:1:city', 'Kathmandu', NULL)
    ON CONFLICT (k) DO UPDATE SET v = excluded.v;
INSERT INTO kv VALUES ('session:abc', '{"user": 1}', 100)
    ON CONFLICT (k) DO UPDATE SET v = excluded.v, expires_at = excluded.expires_at;
INSERT INTO kv VALUES ('cart:1', '["pen","book"]', NULL)
    ON CONFLICT (k) DO UPDATE SET v = excluded.v;
INSERT INTO kv VALUES ('counter:visits', '0', NULL)
    ON CONFLICT (k) DO UPDATE SET v = excluded.v;
-- PUT again on an existing key overwrites it
INSERT INTO kv VALUES ('user:1:city', 'Lalitpur', NULL)
    ON CONFLICT (k) DO UPDATE SET v = excluded.v;

-- GET by key
SELECT v FROM kv WHERE k = 'user:1:city';

-- Atomic increment (INCR)
UPDATE kv SET v = CAST(CAST(v AS INTEGER) + 1 AS VARCHAR(20)) WHERE k = 'counter:visits';
UPDATE kv SET v = CAST(CAST(v AS INTEGER) + 1 AS VARCHAR(20)) WHERE k = 'counter:visits';
SELECT k, v FROM kv WHERE k = 'counter:visits';

-- Key-prefix scan (like Redis SCAN user:1:*) - works because keys are ordered
SELECT k, v FROM kv WHERE k LIKE 'user:1:%' ORDER BY k;

-- TTL: at "time" 150 the session has expired; GET must ignore it and a
-- background job deletes it.
SELECT k, v FROM kv WHERE k = 'session:abc' AND (expires_at IS NULL OR expires_at > 150);
DELETE FROM kv WHERE expires_at IS NOT NULL AND expires_at <= 150;

-- DELETE key
DELETE FROM kv WHERE k = 'cart:1';
SELECT * FROM kv ORDER BY k;

-- ===== Wide-column (Bigtable/Cassandra/HBase style) =====
-- Each row key may have a different set of columns, grouped in families.
CREATE TABLE wide_column (
    row_key   VARCHAR(20),
    family    VARCHAR(10),
    col       VARCHAR(20),
    val       VARCHAR(40),
    ts        INTEGER,                      -- version timestamp
    PRIMARY KEY (row_key, family, col, ts)
);
INSERT INTO wide_column VALUES
 ('emp#001','info','name','Asha',1),('emp#001','info','dept','IT',1),
 ('emp#001','contact','email','asha@x.com',1),('emp#001','contact','phone','9841',1),
 ('emp#002','info','name','Bijay',1),('emp#002','contact','twitter','@bijay',1),
 ('emp#001','info','dept','Research',2);       -- a newer version of a cell

-- Read a whole row (all families), latest version of each cell
SELECT w.family, w.col, w.val
FROM wide_column w
WHERE w.row_key = 'emp#001'
  AND w.ts = (SELECT MAX(ts) FROM wide_column x
              WHERE x.row_key = w.row_key AND x.family = w.family AND x.col = w.col)
ORDER BY w.family, w.col;

-- Version history of one cell
SELECT ts, val FROM wide_column WHERE row_key = 'emp#001' AND col = 'dept' ORDER BY ts;

-- Pivot back to a relational view using the latest version of each cell
-- (sparse columns become NULL)
SELECT row_key,
       MAX(CASE WHEN col = 'name'    THEN val END) AS name,
       MAX(CASE WHEN col = 'dept'    THEN val END) AS dept,
       MAX(CASE WHEN col = 'email'   THEN val END) AS email,
       MAX(CASE WHEN col = 'twitter' THEN val END) AS twitter
FROM wide_column w
WHERE w.ts = (SELECT MAX(ts) FROM wide_column x
              WHERE x.row_key = w.row_key AND x.family = w.family AND x.col = w.col)
GROUP BY row_key ORDER BY row_key;
