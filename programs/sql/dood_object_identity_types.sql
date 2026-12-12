-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 5: Object Oriented Database Concepts - Object Identity, Object Structure, Type Constructors
-- Object identity (OID) vs value equality: system-generated immutable
-- identifiers, two objects with equal state but different identity, identity
-- that survives state changes, and type constructors (atom, tuple/row,
-- set/array, reference) expressed with PostgreSQL composite types.
-- Dialect: PostgreSQL 13+ (gen_random_uuid is built in from 13)
-- Run: psql -d testdb -f dood_object_identity_types.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dood_oid CASCADE;
CREATE SCHEMA dood_oid;
SET search_path TO dood_oid;

-- Type constructors
CREATE TYPE address_t AS (street TEXT, city TEXT, zip TEXT);           -- tuple constructor
CREATE TYPE person_t  AS (name TEXT, birth DATE, address address_t);   -- nested tuple

-- An object table: every object gets an OID that is independent of its value
CREATE TABLE person_obj (
    oid_    UUID PRIMARY KEY DEFAULT gen_random_uuid(),   -- immutable, system generated
    state   person_t NOT NULL,
    phones  TEXT[]                                          -- set/array constructor
);
-- An identity column is the other common OID emulation
CREATE TABLE dept_obj (
    oid_ BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dname TEXT,
    manager UUID REFERENCES person_obj(oid_)               -- reference constructor
);

INSERT INTO person_obj (state, phones) VALUES
  (ROW('Asha',  DATE '1990-04-01', ROW('Baneshwor 1', 'Kathmandu', '44600')::address_t)::person_t, ARRAY['9841000001']),
  (ROW('Asha',  DATE '1990-04-01', ROW('Baneshwor 1', 'Kathmandu', '44600')::address_t)::person_t, ARRAY['9841000001']),
  (ROW('Bikash',DATE '1985-11-20', ROW('Lakeside 3',  'Pokhara',   '33700')::address_t)::person_t, ARRAY['9856000002','061-123456']);

-- Two DIFFERENT objects with EQUAL state (value-equal / shallow-equal, not identical)
SELECT a.oid_ AS obj1, b.oid_ AS obj2,
       a.state = b.state AS equal_state,
       a.oid_  = b.oid_  AS identical
FROM person_obj a JOIN person_obj b ON a.oid_ < b.oid_
WHERE (a.state).name = 'Asha' AND (b.state).name = 'Asha';

-- Identity survives a change of state: the OID does not change when Asha moves
UPDATE person_obj
SET state.address = ROW('New Road 5', 'Kathmandu', '44600')::address_t
WHERE oid_ = (SELECT MIN(oid_::text)::uuid FROM person_obj WHERE (state).name = 'Asha');
SELECT oid_, (state).name, (state).address.city, ((state).address).street FROM person_obj ORDER BY (state).name;

-- References use the OID, so the department still points to the same object
INSERT INTO dept_obj (dname, manager)
SELECT 'Research', oid_ FROM person_obj WHERE (state).name = 'Bikash';
SELECT d.oid_, d.dname, (p.state).name AS manager_name, p.phones[1] AS first_phone
FROM dept_obj d JOIN person_obj p ON p.oid_ = d.manager;

-- EXPECTED ERROR: an OID cannot be assigned by the user (GENERATED ALWAYS)
INSERT INTO dept_obj (oid_, dname) VALUES (99, 'Sales');

-- The value-based alternative: a key made of attribute values changes when
-- the values change, which is why OO models prefer immutable OIDs.
-- Deep equality = equal state including the referenced objects' state:
SELECT p1.oid_ = p2.oid_ AS identical,
       p1.state = p2.state AND p1.phones = p2.phones AS deep_equal
FROM person_obj p1, person_obj p2
WHERE (p1.state).name = 'Bikash' AND (p2.state).name = 'Bikash';

SET search_path TO public;
DROP SCHEMA dood_oid CASCADE;
