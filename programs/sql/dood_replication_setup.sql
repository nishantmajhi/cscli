-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 2: Distribution Design - Replication and Allocation
-- Data replication in PostgreSQL: logical replication (publication on the
-- primary, subscription on a replica; whole tables, filtered rows or chosen
-- columns, i.e. replicated FRAGMENTS), monitoring, and the configuration of
-- physical streaming replication (commented).
-- Dialect: PostgreSQL 15+ (row filters and column lists need 15+)
-- Run: publisher part in the primary database, subscriber part in the replica
--      database (two servers, or two databases on one server for testing)
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

-- ===================== ON THE PUBLISHER (site 1) =====================
-- postgresql.conf:  wal_level = logical   (restart required)
SHOW wal_level;

DROP PUBLICATION IF EXISTS pub_all_accounts;
DROP PUBLICATION IF EXISTS pub_ktm_customers;
DROP TABLE IF EXISTS repl_customer;
DROP TABLE IF EXISTS repl_account;
CREATE TABLE repl_customer (cid INTEGER PRIMARY KEY, name TEXT, branch TEXT, phone TEXT);
CREATE TABLE repl_account (acc_no INTEGER PRIMARY KEY, cid INTEGER, balance NUMERIC);
INSERT INTO repl_customer VALUES (1,'Asha','KTM','9841'),(2,'Bikash','PKR','9856'),(3,'Chandra','KTM','9803');
INSERT INTO repl_account VALUES (101,1,5000),(102,2,700),(103,3,9000);

-- Full replication of a table
CREATE PUBLICATION pub_all_accounts FOR TABLE repl_account;
-- Replicate only a horizontal fragment (row filter) and a vertical fragment
-- (column list): the Kathmandu branch copy without phone numbers
CREATE PUBLICATION pub_ktm_customers
    FOR TABLE repl_customer (cid, name, branch) WHERE (branch = 'KTM');

-- A role that the subscriber uses to connect
-- CREATE ROLE replicator LOGIN REPLICATION PASSWORD 'Repl#2024';
-- GRANT SELECT ON repl_customer, repl_account TO replicator;
-- pg_hba.conf:  host  all  replicator  10.0.0.0/24  scram-sha-256

SELECT pubname, puballtables, pubinsert, pubupdate, pubdelete FROM pg_publication;
SELECT pubname, schemaname, tablename, attnames, rowfilter FROM pg_publication_tables;

-- ===================== ON THE SUBSCRIBER (site 2) =====================
-- The tables must already exist on the subscriber (schema is not replicated):
--   CREATE TABLE repl_customer (cid INTEGER PRIMARY KEY, name TEXT, branch TEXT, phone TEXT);
--   CREATE TABLE repl_account (acc_no INTEGER PRIMARY KEY, cid INTEGER, balance NUMERIC);
--   CREATE SUBSCRIPTION sub_site2
--       CONNECTION 'host=site1.example.com dbname=bank user=replicator password=Repl#2024'
--       PUBLICATION pub_all_accounts, pub_ktm_customers;
-- Initial data is copied, then every committed change streams across.
-- Monitoring on the subscriber:
--   SELECT subname, received_lsn, latest_end_lsn, last_msg_receipt_time FROM pg_stat_subscription;
--   ALTER SUBSCRIPTION sub_site2 DISABLE;   ALTER SUBSCRIPTION sub_site2 ENABLE;
--   DROP SUBSCRIPTION sub_site2;

-- Changes on the publisher after the subscription exists are replicated:
UPDATE repl_account SET balance = balance - 500 WHERE acc_no = 101;
INSERT INTO repl_customer VALUES (4, 'Dipa', 'KTM', '9811');     -- replicated (KTM)
INSERT INTO repl_customer VALUES (5, 'Eka', 'BRT', '9822');      -- filtered out

-- Replication slots and lag on the publisher
SELECT slot_name, plugin, slot_type, active, confirmed_flush_lsn FROM pg_replication_slots;
SELECT application_name, state, sent_lsn, replay_lsn FROM pg_stat_replication;

-- ===================== PHYSICAL STREAMING REPLICATION =====================
-- Whole-cluster, read-only hot standby (synchronous or asynchronous):
-- primary postgresql.conf:
--     wal_level = replica ; max_wal_senders = 10
--     synchronous_standby_names = 'standby1'      # omit for asynchronous
-- standby (shell):
--     pg_basebackup -h primary -U replicator -D $PGDATA -R -X stream -C -S standby1_slot
--     # -R writes primary_conninfo and standby.signal for you
--     pg_ctl start -D $PGDATA
-- standby SQL:  SELECT pg_is_in_recovery();          -- true on the standby
-- failover:     SELECT pg_promote();                 -- standby becomes primary
--
-- Synchronous vs asynchronous replication = eager vs lazy update propagation;
-- logical replication with a single publisher = primary-copy (master) replication.
-- Multi-master (update anywhere) needs conflict resolution (e.g. BDR, pglogical).

-- Clean up (publisher)
DROP PUBLICATION pub_ktm_customers;
DROP PUBLICATION pub_all_accounts;
DROP TABLE repl_account;
DROP TABLE repl_customer;
