-- Course: CSC265 Database Management System
-- Unit 6: SQL (Data Control Language) / database security and authorization
-- Creating roles/users, GRANT of table and column privileges, WITH GRANT
-- OPTION, granting a role to a user, REVOKE ... CASCADE, and checking privileges.
-- Dialect: PostgreSQL (run as a superuser or a role with CREATEROLE)
-- Run: psql -d testdb -f dbms_grant_revoke.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dbms_dcl CASCADE;
DROP ROLE IF EXISTS dcl_clerk;
DROP ROLE IF EXISTS dcl_manager;
DROP ROLE IF EXISTS dcl_reporting;

CREATE SCHEMA dbms_dcl;
SET search_path TO dbms_dcl;

CREATE TABLE employee (emp_id INTEGER PRIMARY KEY, name VARCHAR(20),
                       salary NUMERIC(10,2), dept_no INTEGER);
INSERT INTO employee VALUES (1,'Anu',50000,1),(2,'Bijay',42000,2);

-- Users are roles that can log in; groups are roles that cannot.
CREATE ROLE dcl_clerk   LOGIN PASSWORD 'clerk123';
CREATE ROLE dcl_manager LOGIN PASSWORD 'manager123';
CREATE ROLE dcl_reporting NOLOGIN;

-- A user needs USAGE on the schema before any table privilege is useful.
GRANT USAGE ON SCHEMA dbms_dcl TO dcl_clerk, dcl_manager, dcl_reporting;

-- 1. Table privileges
GRANT SELECT ON employee TO dcl_reporting;
GRANT SELECT, INSERT, UPDATE, DELETE ON employee TO dcl_manager;

-- 2. Column-level privileges: the clerk may read names but not salaries,
--    and may update only the dept_no column.
GRANT SELECT (emp_id, name, dept_no) ON employee TO dcl_clerk;
GRANT UPDATE (dept_no) ON employee TO dcl_clerk;

-- 3. WITH GRANT OPTION: the manager may pass SELECT on to others
GRANT SELECT ON employee TO dcl_manager WITH GRANT OPTION;

-- 4. Granting a role (group) to a user: the clerk inherits reporting rights
GRANT dcl_reporting TO dcl_clerk;

-- 5. Testing as another user (SET ROLE switches the current privileges)
SET ROLE dcl_clerk;
SELECT current_user;
SELECT emp_id, name FROM employee;           -- allowed
UPDATE employee SET dept_no = 3 WHERE emp_id = 2;   -- allowed (column privilege)
-- EXPECTED ERROR: permission denied for table employee
DELETE FROM employee;
RESET ROLE;

-- 6. Inspecting privileges
SELECT grantee, privilege_type, is_grantable
FROM information_schema.role_table_grants
WHERE table_schema = 'dbms_dcl' AND table_name = 'employee'
ORDER BY grantee, privilege_type;
SELECT grantee, column_name, privilege_type
FROM information_schema.column_privileges
WHERE table_schema = 'dbms_dcl' AND grantee = 'dcl_clerk';

-- 7. REVOKE: take privileges back
REVOKE DELETE ON employee FROM dcl_manager;
REVOKE UPDATE (dept_no) ON employee FROM dcl_clerk;
-- CASCADE also revokes grants that dcl_manager made using its grant option
REVOKE SELECT ON employee FROM dcl_manager CASCADE;
REVOKE dcl_reporting FROM dcl_clerk;

-- 8. PUBLIC means every role
GRANT SELECT ON employee TO PUBLIC;
REVOKE SELECT ON employee FROM PUBLIC;

-- Clean up: privileges must be removed before roles can be dropped
SET search_path TO public;
DROP SCHEMA dbms_dcl CASCADE;
DROP ROLE dcl_clerk;
DROP ROLE dcl_manager;
DROP ROLE dcl_reporting;
