-- Course: CSC414 Database Administration
-- Unit 6: Multitenant Database Architecture (CDB, root, PDBs)
-- Inspecting a container database, creating PDBs from the seed and by
-- cloning, opening/closing and saving state, switching containers, common vs
-- local users, unplug/plug, per-PDB resource limits, backup in multitenant,
-- and dropping PDBs.
-- Dialect: Oracle Database 19c (run as SYSDBA in CDB$ROOT; OMF paths assumed)
-- Run: sqlplus / as sysdba @dba_multitenant_cdb_pdb.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- ===== Where am I? =====
SELECT name, cdb, con_id FROM v$database;
SHOW CON_NAME
SHOW PDBS
SELECT con_id, name, open_mode, restricted FROM v$pdbs ORDER BY con_id;
SELECT pdb_id, pdb_name, status FROM cdb_pdbs ORDER BY pdb_id;
-- CDB_ views show all containers (CON_ID column); DBA_ views show the current one
SELECT con_id, tablespace_name FROM cdb_tablespaces ORDER BY con_id, tablespace_name;

-- ===== Create a PDB from the seed (PDB$SEED) =====
-- With OMF (db_create_file_dest set) no FILE_NAME_CONVERT is needed.
CREATE PLUGGABLE DATABASE salespdb
    ADMIN USER sales_admin IDENTIFIED BY "SalesAdm#2024"
    ROLES = (DBA)
    DEFAULT TABLESPACE sales_data DATAFILE SIZE 100M AUTOEXTEND ON
    STORAGE (MAXSIZE 2G);
ALTER PLUGGABLE DATABASE salespdb OPEN;
ALTER PLUGGABLE DATABASE salespdb SAVE STATE;        -- reopen automatically after CDB restart

-- ===== Work inside a PDB =====
ALTER SESSION SET CONTAINER = salespdb;
SHOW CON_NAME
CREATE USER sales_app IDENTIFIED BY "SalesApp#2024" QUOTA 50M ON sales_data;  -- LOCAL user
GRANT CREATE SESSION, CREATE TABLE TO sales_app;
CREATE TABLE sales_app.invoice (id NUMBER PRIMARY KEY, amount NUMBER);
INSERT INTO sales_app.invoice VALUES (1, 1000);
COMMIT;
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- ===== Common users and roles (exist in every container, prefix C##) =====
CREATE USER c##dba_team IDENTIFIED BY "Team#2024" CONTAINER = ALL;
GRANT CREATE SESSION, SET CONTAINER TO c##dba_team CONTAINER = ALL;
CREATE ROLE c##monitor CONTAINER = ALL;
GRANT SELECT ANY DICTIONARY TO c##monitor CONTAINER = ALL;
GRANT c##monitor TO c##dba_team CONTAINER = ALL;
SELECT username, common, con_id FROM cdb_users WHERE username IN ('C##DBA_TEAM', 'SALES_APP');

-- ===== Clone a PDB (hot clone in 12.2+ with local undo) =====
CREATE PLUGGABLE DATABASE salespdb_test FROM salespdb;
ALTER PLUGGABLE DATABASE salespdb_test OPEN;

-- ===== Unplug and plug (move a PDB to another CDB) =====
ALTER PLUGGABLE DATABASE salespdb_test CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE salespdb_test UNPLUG INTO '/tmp/salespdb_test.xml';
DROP PLUGGABLE DATABASE salespdb_test KEEP DATAFILES;
-- On the target CDB: check compatibility, then plug in
SET SERVEROUTPUT ON
DECLARE
    ok BOOLEAN;
BEGIN
    ok := DBMS_PDB.CHECK_PLUG_COMPATIBILITY(pdb_descr_file => '/tmp/salespdb_test.xml',
                                            pdb_name => 'SALESPDB_TEST');
    DBMS_OUTPUT.PUT_LINE(CASE WHEN ok THEN 'compatible' ELSE 'see PDB_PLUG_IN_VIOLATIONS' END);
END;
/
CREATE PLUGGABLE DATABASE salespdb_test USING '/tmp/salespdb_test.xml' NOCOPY TEMPFILE REUSE;
ALTER PLUGGABLE DATABASE salespdb_test OPEN;
SELECT name, cause, type, message, status FROM pdb_plug_in_violations WHERE status <> 'RESOLVED';

-- ===== Open modes and administration of PDBs =====
ALTER PLUGGABLE DATABASE ALL OPEN;
ALTER PLUGGABLE DATABASE salespdb CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE salespdb OPEN READ ONLY;
ALTER PLUGGABLE DATABASE salespdb CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE salespdb OPEN RESTRICTED;
ALTER PLUGGABLE DATABASE salespdb CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE salespdb OPEN;
-- Parameters can be set per PDB (from inside it)
ALTER SESSION SET CONTAINER = salespdb;
ALTER SYSTEM SET open_cursors = 200 SCOPE = BOTH;
-- Per-PDB memory/CPU limits (19c)
ALTER SYSTEM SET sga_target = 512M SCOPE = BOTH;
ALTER SYSTEM SET cpu_count = 2 SCOPE = BOTH;
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- ===== Backup and recovery in a multitenant environment (RMAN) =====
-- RMAN> BACKUP DATABASE;                          -- whole CDB, all PDBs
-- RMAN> BACKUP PLUGGABLE DATABASE salespdb;
-- RMAN> BACKUP DATABASE ROOT;
-- RMAN> RESTORE PLUGGABLE DATABASE salespdb;  RECOVER PLUGGABLE DATABASE salespdb;
-- PDB point-in-time recovery:
-- RMAN> RUN { SET UNTIL TIME "SYSDATE-1/24"; RESTORE PLUGGABLE DATABASE salespdb;
--             RECOVER PLUGGABLE DATABASE salespdb; }
-- RMAN> ALTER PLUGGABLE DATABASE salespdb OPEN RESETLOGS;
-- Databases in the cloud (Oracle Autonomous Database, AWS RDS, ...) run
-- PDBs as the unit of provisioning; backups and patching are automated.

-- ===== Clean up =====
ALTER PLUGGABLE DATABASE salespdb_test CLOSE IMMEDIATE;
DROP PLUGGABLE DATABASE salespdb_test INCLUDING DATAFILES;
ALTER PLUGGABLE DATABASE salespdb CLOSE IMMEDIATE;
DROP PLUGGABLE DATABASE salespdb INCLUDING DATAFILES;
DROP USER c##dba_team CASCADE;
DROP ROLE c##monitor;
