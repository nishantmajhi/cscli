-- Course: CSC414 Database Administration
-- Unit 5: Virtual Private Database (row-level security)
-- An application context that remembers who the user is, a policy function
-- that returns a WHERE predicate, DBMS_RLS.ADD_POLICY to attach it to a
-- table, and a column-masking policy. Each user then sees only "their" rows.
-- Dialect: Oracle Database 19c Enterprise Edition (run as SYSTEM in a PDB)
-- Run: sqlplus system/password@orclpdb1 @dba_virtual_private_database.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- Setup: data owner and two branch users
CREATE USER vpd_owner IDENTIFIED BY "VpdOwner#2024" QUOTA 10M ON users;
CREATE USER ktm_user IDENTIFIED BY "KtmUser#2024";
CREATE USER pkr_user IDENTIFIED BY "PkrUser#2024";
GRANT CREATE SESSION TO ktm_user, pkr_user;

CREATE TABLE vpd_owner.loan (loan_id NUMBER PRIMARY KEY, customer VARCHAR2(20),
                             branch VARCHAR2(15), amount NUMBER, ssn VARCHAR2(11));
INSERT INTO vpd_owner.loan VALUES (1, 'Asha',   'KATHMANDU', 500000, '111-11-1111');
INSERT INTO vpd_owner.loan VALUES (2, 'Bikash', 'POKHARA',   300000, '222-22-2222');
INSERT INTO vpd_owner.loan VALUES (3, 'Chandra','KATHMANDU', 750000, '333-33-3333');
COMMIT;
GRANT SELECT, UPDATE ON vpd_owner.loan TO ktm_user, pkr_user;

-- Mapping of users to branches
CREATE TABLE vpd_owner.user_branch (username VARCHAR2(30) PRIMARY KEY, branch VARCHAR2(15));
INSERT INTO vpd_owner.user_branch VALUES ('KTM_USER', 'KATHMANDU');
INSERT INTO vpd_owner.user_branch VALUES ('PKR_USER', 'POKHARA');
COMMIT;

-- 1. Application context, set by a trusted package at logon
CREATE OR REPLACE CONTEXT branch_ctx USING vpd_owner.branch_ctx_pkg;

CREATE OR REPLACE PACKAGE vpd_owner.branch_ctx_pkg AS
    PROCEDURE set_branch;
END;
/
CREATE OR REPLACE PACKAGE BODY vpd_owner.branch_ctx_pkg AS
    PROCEDURE set_branch IS
        v_branch VARCHAR2(15);
    BEGIN
        SELECT branch INTO v_branch FROM vpd_owner.user_branch
        WHERE username = SYS_CONTEXT('USERENV', 'SESSION_USER');
        DBMS_SESSION.SET_CONTEXT('branch_ctx', 'branch', v_branch);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN NULL;       -- unknown users get no branch
    END;
END;
/
CREATE OR REPLACE TRIGGER vpd_owner.trg_set_branch AFTER LOGON ON DATABASE
BEGIN
    vpd_owner.branch_ctx_pkg.set_branch;
END;
/

-- 2. Policy function: returns the predicate Oracle appends to every query
CREATE OR REPLACE FUNCTION vpd_owner.loan_policy (p_schema IN VARCHAR2, p_object IN VARCHAR2)
RETURN VARCHAR2 AS
BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') IN ('VPD_OWNER', 'SYSTEM') THEN
        RETURN NULL;                                   -- no restriction
    END IF;
    RETURN 'branch = SYS_CONTEXT(''branch_ctx'', ''branch'')';
END;
/

-- 3. Attach the policy to the table for SELECT and UPDATE
BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'VPD_OWNER',
        object_name     => 'LOAN',
        policy_name     => 'LOAN_BRANCH_POLICY',
        function_schema => 'VPD_OWNER',
        policy_function => 'LOAN_POLICY',
        statement_types => 'SELECT, UPDATE',
        update_check    => TRUE,                       -- cannot update a row into another branch
        policy_type     => DBMS_RLS.CONTEXT_SENSITIVE);
END;
/

-- 4. Column masking: ssn is shown as NULL unless the row is in your branch
BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema         => 'VPD_OWNER',
        object_name           => 'LOAN',
        policy_name           => 'LOAN_SSN_MASK',
        function_schema       => 'VPD_OWNER',
        policy_function       => 'LOAN_POLICY',
        sec_relevant_cols     => 'SSN',
        sec_relevant_cols_opt => DBMS_RLS.ALL_ROWS);
END;
/

-- 5. Test (each block as the named user)
-- CONNECT ktm_user/"KtmUser#2024"@orclpdb1
-- SELECT * FROM vpd_owner.loan;          -- only loans 1 and 3
-- UPDATE vpd_owner.loan SET amount = 1 WHERE loan_id = 2;   -- 0 rows: not visible
-- CONNECT pkr_user/"PkrUser#2024"@orclpdb1
-- SELECT * FROM vpd_owner.loan;          -- only loan 2
-- CONNECT system/password@orclpdb1

SELECT object_name, policy_name, function, sel, upd, enable FROM dba_policies
WHERE object_owner = 'VPD_OWNER';

-- Clean up
EXEC DBMS_RLS.DROP_POLICY('VPD_OWNER', 'LOAN', 'LOAN_SSN_MASK');
EXEC DBMS_RLS.DROP_POLICY('VPD_OWNER', 'LOAN', 'LOAN_BRANCH_POLICY');
DROP TRIGGER vpd_owner.trg_set_branch;
DROP CONTEXT branch_ctx;
DROP USER pkr_user CASCADE;
DROP USER ktm_user CASCADE;
DROP USER vpd_owner CASCADE;
