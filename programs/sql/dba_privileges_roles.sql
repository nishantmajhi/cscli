-- Course: CSC414 Database Administration
-- Unit 5: Database Authorization Methods; Managing Privileges, Managing Roles
-- System privileges vs object privileges, WITH ADMIN OPTION vs WITH GRANT
-- OPTION (and how their revokes differ), user-defined roles, default and
-- password-protected roles, least-privilege design, and dictionary views.
-- Dialect: Oracle Database 19c (run as SYSTEM in a PDB)
-- Run: sqlplus system/password@orclpdb1 @dba_privileges_roles.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

CREATE USER app_owner IDENTIFIED BY "Owner#2024pwd" QUOTA 50M ON users;
CREATE USER clerk IDENTIFIED BY "Clerk#2024pwd";
CREATE USER manager IDENTIFIED BY "Manager#2024pwd";
CREATE USER auditor IDENTIFIED BY "Auditor#2024pwd";

-- ===== System privileges: the right to perform an action =====
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE PROCEDURE, CREATE SEQUENCE TO app_owner;
GRANT CREATE SESSION TO clerk, manager, auditor;
-- WITH ADMIN OPTION lets the grantee grant the system privilege further
GRANT CREATE SESSION TO manager WITH ADMIN OPTION;

-- Objects owned by app_owner
CREATE TABLE app_owner.customer (id NUMBER PRIMARY KEY, name VARCHAR2(30), credit_limit NUMBER);
INSERT INTO app_owner.customer VALUES (1, 'Asha', 50000);
COMMIT;

-- ===== Object privileges: the right to use a specific object =====
GRANT SELECT ON app_owner.customer TO clerk;
GRANT SELECT, INSERT, UPDATE ON app_owner.customer TO manager WITH GRANT OPTION;
GRANT UPDATE (credit_limit) ON app_owner.customer TO clerk;          -- column-level
-- (in 19c, column-level grants exist for INSERT, UPDATE and REFERENCES)

-- ===== Roles: named groups of privileges =====
CREATE ROLE app_read;
CREATE ROLE app_write;
CREATE ROLE app_admin IDENTIFIED BY "RolePwd#1";      -- must be enabled with the password
GRANT SELECT ON app_owner.customer TO app_read;
GRANT INSERT, UPDATE, DELETE ON app_owner.customer TO app_write;
GRANT app_read TO app_write;                          -- roles can contain roles
GRANT app_write TO app_admin;
GRANT app_read TO auditor;
GRANT app_write TO manager;
GRANT app_admin TO manager;
-- Predefined roles: CONNECT, RESOURCE, DBA, SELECT_CATALOG_ROLE, ...
GRANT SELECT_CATALOG_ROLE TO auditor;

-- Default roles are enabled at login; others are enabled with SET ROLE
ALTER USER manager DEFAULT ROLE ALL EXCEPT app_admin;
-- (as manager)  SET ROLE app_admin IDENTIFIED BY "RolePwd#1";

-- ===== Inspecting privileges =====
SELECT grantee, privilege, admin_option FROM dba_sys_privs
WHERE grantee IN ('APP_OWNER', 'CLERK', 'MANAGER') ORDER BY grantee, privilege;
SELECT grantee, owner, table_name, privilege, grantable FROM dba_tab_privs
WHERE owner = 'APP_OWNER' ORDER BY grantee;
SELECT grantee, table_name, column_name, privilege FROM dba_col_privs WHERE owner = 'APP_OWNER';
SELECT grantee, granted_role, admin_option, default_role FROM dba_role_privs
WHERE grantee IN ('MANAGER', 'AUDITOR', 'APP_WRITE', 'APP_ADMIN') ORDER BY grantee;
SELECT role, privilege FROM role_sys_privs WHERE role LIKE 'APP%';
-- From the user's own point of view:  SELECT * FROM session_privs;  SELECT * FROM session_roles;

-- ===== Revoking =====
-- Object privilege revoke CASCADES to grants made WITH GRANT OPTION:
-- (if manager granted SELECT to another user, that user loses it too)
REVOKE SELECT, INSERT, UPDATE ON app_owner.customer FROM manager;
-- System privilege revoke does NOT cascade grants made WITH ADMIN OPTION.
REVOKE CREATE SESSION FROM manager;
REVOKE app_read FROM auditor;
-- Privilege analysis (find unused privileges, 19c): DBMS_PRIVILEGE_CAPTURE

-- ===== Clean up =====
DROP ROLE app_admin;
DROP ROLE app_write;
DROP ROLE app_read;
DROP USER auditor CASCADE;
DROP USER manager CASCADE;
DROP USER clerk CASCADE;
DROP USER app_owner CASCADE;
