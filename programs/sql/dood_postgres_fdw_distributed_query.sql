-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 1/3: Distributed DBMS Architecture; Distributed Query Processing
-- A real distributed query with postgres_fdw: remote servers, user mappings,
-- foreign tables imported from two "sites", a global view that unions the
-- fragments (location transparency), joins across sites, and EXPLAIN VERBOSE
-- showing which part is pushed down to the remote site.
-- Dialect: PostgreSQL with the postgres_fdw extension. To try it on ONE machine,
--          create databases site_ktm and site_pkr first (see step 0).
-- Run: psql -d hq -f dood_postgres_fdw_distributed_query.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

-- Step 0 (shell, once): build the two "remote" sites as separate databases
--   createdb site_ktm ; createdb site_pkr ; createdb hq
--   psql -d site_ktm -c "CREATE TABLE customer (cid INT PRIMARY KEY, name TEXT, branch TEXT DEFAULT 'KTM');
--                        INSERT INTO customer VALUES (1,'Asha'),(2,'Bikash');
--                        CREATE TABLE account (acc_no INT PRIMARY KEY, cid INT, balance NUMERIC);
--                        INSERT INTO account VALUES (101,1,5000),(102,2,700);"
--   psql -d site_pkr -c "CREATE TABLE customer (cid INT PRIMARY KEY, name TEXT, branch TEXT DEFAULT 'PKR');
--                        INSERT INTO customer VALUES (3,'Chandra'),(4,'Dipa');
--                        CREATE TABLE account (acc_no INT PRIMARY KEY, cid INT, balance NUMERIC);
--                        INSERT INTO account VALUES (201,3,12000),(202,4,300);"

CREATE EXTENSION IF NOT EXISTS postgres_fdw;
DROP SCHEMA IF EXISTS ktm CASCADE;
DROP SCHEMA IF EXISTS pkr CASCADE;
DROP SERVER IF EXISTS site_ktm CASCADE;
DROP SERVER IF EXISTS site_pkr CASCADE;

-- 1. Describe each remote site (host could be another machine)
CREATE SERVER site_ktm FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'localhost', port '5432', dbname 'site_ktm', use_remote_estimate 'true');
CREATE SERVER site_pkr FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'localhost', port '5432', dbname 'site_pkr');

-- 2. How the local user logs in at each site
CREATE USER MAPPING FOR CURRENT_USER SERVER site_ktm OPTIONS (user 'postgres', password 'postgres');
CREATE USER MAPPING FOR CURRENT_USER SERVER site_pkr OPTIONS (user 'postgres', password 'postgres');

-- 3. Foreign tables: import the remote schemas into local schemas
CREATE SCHEMA ktm;
CREATE SCHEMA pkr;
IMPORT FOREIGN SCHEMA public FROM SERVER site_ktm INTO ktm;
IMPORT FOREIGN SCHEMA public FROM SERVER site_pkr INTO pkr;
-- or define one explicitly:
-- CREATE FOREIGN TABLE pkr.customer (cid INT, name TEXT, branch TEXT)
--     SERVER site_pkr OPTIONS (schema_name 'public', table_name 'customer');

-- 4. Global schema: views over the horizontal fragments (fragmentation transparency)
CREATE OR REPLACE VIEW global_customer AS
    SELECT cid, name, branch FROM ktm.customer
    UNION ALL
    SELECT cid, name, branch FROM pkr.customer;
CREATE OR REPLACE VIEW global_account AS
    SELECT acc_no, cid, balance FROM ktm.account
    UNION ALL
    SELECT acc_no, cid, balance FROM pkr.account;

-- 5. Distributed queries written as if the data were local
SELECT * FROM global_customer ORDER BY cid;
SELECT c.name, c.branch, a.balance
FROM global_customer c JOIN global_account a ON a.cid = c.cid
ORDER BY a.balance DESC;
SELECT branch, COUNT(*), SUM(a.balance) AS deposits
FROM global_customer c JOIN global_account a ON a.cid = c.cid GROUP BY branch;

-- 6. What runs where? "Remote SQL" lines show pushed-down filters, joins
--    and aggregates; anything else runs at the local (coordinator) site.
EXPLAIN VERBOSE SELECT name FROM ktm.customer WHERE cid = 1;
EXPLAIN VERBOSE SELECT c.name, a.balance FROM ktm.customer c JOIN ktm.account a ON a.cid = c.cid;
EXPLAIN VERBOSE SELECT SUM(balance) FROM pkr.account;
EXPLAIN VERBOSE SELECT c.name, a.balance FROM ktm.customer c JOIN pkr.account a ON a.cid = c.cid;

-- 7. Updates through foreign tables are sent to the owning site
UPDATE pkr.account SET balance = balance + 100 WHERE acc_no = 202;

-- 8. Fragments as partitions: the global table can itself be partitioned
--    with foreign tables as partitions (see adb_partitioning.sql, section 7).

-- Catalog of servers and foreign tables
SELECT srvname, srvoptions FROM pg_foreign_server;
SELECT foreign_table_schema, foreign_table_name, foreign_server_name
FROM information_schema.foreign_tables ORDER BY 1, 2;

-- Clean up
DROP VIEW global_account;
DROP VIEW global_customer;
DROP SCHEMA ktm CASCADE;
DROP SCHEMA pkr CASCADE;
DROP SERVER site_ktm CASCADE;
DROP SERVER site_pkr CASCADE;
