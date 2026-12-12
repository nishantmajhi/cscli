-- Course: CSC414 Database Administration
-- Unit 5: Managing Users, Privileges and Roles (PostgreSQL equivalent of the Oracle labs)
-- Login and group roles, role attributes, password expiry, connection limits,
-- schemas and search_path, schema/table/column privileges, default
-- privileges, a read-only reporting role, and per-role settings.
-- Dialect: PostgreSQL (run as a superuser)
-- Run: psql -d testdb -f dba_postgres_users_roles_schemas.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

-- Clean start
DROP SCHEMA IF EXISTS sales CASCADE;
DROP ROLE IF EXISTS sales_owner;
DROP ROLE IF EXISTS sales_rw;
DROP ROLE IF EXISTS sales_ro;
DROP ROLE IF EXISTS alice;
DROP ROLE IF EXISTS bob;

-- 1. Group roles (NOLOGIN) carry privileges; user roles (LOGIN) receive them
CREATE ROLE sales_owner NOLOGIN;
CREATE ROLE sales_rw NOLOGIN;
CREATE ROLE sales_ro NOLOGIN;

CREATE ROLE alice LOGIN PASSWORD 'Alice#2024' VALID UNTIL '2027-12-31'
    CONNECTION LIMIT 5 IN ROLE sales_rw;
CREATE ROLE bob LOGIN PASSWORD 'Bob#2024' IN ROLE sales_ro;
-- Role attributes: SUPERUSER, CREATEDB, CREATEROLE, REPLICATION, BYPASSRLS, INHERIT
ALTER ROLE alice CREATEDB;
ALTER ROLE alice NOCREATEDB;

-- 2. A schema is a namespace inside a database (Oracle: schema = user)
CREATE SCHEMA sales AUTHORIZATION sales_owner;
-- Hardening tip: REVOKE CREATE ON SCHEMA public FROM PUBLIC;  (already the default in PG15+)
GRANT USAGE ON SCHEMA sales TO sales_ro, sales_rw;

-- Objects created by the owner role
SET ROLE sales_owner;
CREATE TABLE sales.customer (id SERIAL PRIMARY KEY, name TEXT, phone TEXT, credit NUMERIC);
CREATE TABLE sales.invoice (id SERIAL PRIMARY KEY, cust_id INTEGER REFERENCES sales.customer,
                            amount NUMERIC);
-- 3. Default privileges: tables the owner creates LATER get these grants automatically
ALTER DEFAULT PRIVILEGES IN SCHEMA sales GRANT SELECT ON TABLES TO sales_ro;
ALTER DEFAULT PRIVILEGES IN SCHEMA sales GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO sales_rw;
ALTER DEFAULT PRIVILEGES IN SCHEMA sales GRANT USAGE ON SEQUENCES TO sales_rw;
RESET ROLE;

-- Grants for tables that already exist
GRANT SELECT ON ALL TABLES IN SCHEMA sales TO sales_ro;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA sales TO sales_rw;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA sales TO sales_rw;
-- Column-level: read-only users may not see phone numbers
REVOKE SELECT ON sales.customer FROM sales_ro;
GRANT SELECT (id, name, credit) ON sales.customer TO sales_ro;

-- 4. search_path decides which schema unqualified names resolve to
ALTER ROLE alice SET search_path = sales, public;
ALTER ROLE bob SET statement_timeout = '30s';       -- per-role setting

-- 5. Test as the users
SET ROLE alice;
INSERT INTO sales.customer (name, phone, credit) VALUES ('Asha', '9841', 5000);
SELECT current_user, session_user;
RESET ROLE;
SET ROLE bob;
SELECT id, name FROM sales.customer;                -- allowed
-- EXPECTED ERROR: permission denied (column phone)
SELECT phone FROM sales.customer;
RESET ROLE;

-- 6. Inspecting roles and privileges
SELECT rolname, rolsuper, rolcreatedb, rolcanlogin, rolconnlimit, rolvaliduntil
FROM pg_roles WHERE rolname IN ('alice', 'bob', 'sales_owner', 'sales_rw', 'sales_ro');
SELECT r.rolname AS member, g.rolname AS member_of
FROM pg_auth_members m JOIN pg_roles r ON r.oid = m.member JOIN pg_roles g ON g.oid = m.roleid
WHERE r.rolname IN ('alice', 'bob');
SELECT grantee, table_name, privilege_type FROM information_schema.role_table_grants
WHERE table_schema = 'sales' ORDER BY grantee, table_name, privilege_type;
SELECT has_table_privilege('bob', 'sales.invoice', 'INSERT') AS bob_can_insert,
       has_schema_privilege('alice', 'sales', 'USAGE') AS alice_schema_usage;
SELECT nspname AS schema, pg_get_userbyid(nspowner) AS owner FROM pg_namespace
WHERE nspname NOT LIKE 'pg_%' AND nspname <> 'information_schema';

-- 7. Removing a user who owns objects: reassign, then drop
REASSIGN OWNED BY sales_owner TO CURRENT_USER;
DROP OWNED BY sales_owner;          -- removes its remaining privileges / default privileges
DROP SCHEMA sales CASCADE;
DROP OWNED BY sales_rw;
DROP OWNED BY sales_ro;
DROP ROLE alice;
DROP ROLE bob;
DROP ROLE sales_rw;
DROP ROLE sales_ro;
DROP ROLE sales_owner;
