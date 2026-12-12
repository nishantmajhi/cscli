-- Course: CSC475 Advanced Database
-- Unit 2: Object Database Extensions to SQL (object-relational features)
-- User-defined composite types (structured types), nested types, typed
-- tables (CREATE TABLE ... OF type), functions acting as methods, enums, and
-- accessing attributes with (col).field notation.
-- Dialect: PostgreSQL (SQL:1999 object-relational subset)
-- Run: psql -d testdb -f adb_object_relational_types.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS adb_ortype CASCADE;
CREATE SCHEMA adb_ortype;
SET search_path TO adb_ortype;

-- 1. Structured (composite) types: like a class without methods
CREATE TYPE address_t AS (
    street   VARCHAR(30),
    city     VARCHAR(20),
    zip      VARCHAR(6)
);
CREATE TYPE name_t AS (first_name VARCHAR(15), last_name VARCHAR(15));
CREATE TYPE gender_t AS ENUM ('male', 'female', 'other');

-- A type can contain other types (complex object)
CREATE TYPE person_t AS (
    name    name_t,
    gender  gender_t,
    birth   DATE,
    home    address_t
);

-- 2. Using composite types as column types
CREATE TABLE customer (
    cust_id  INTEGER PRIMARY KEY,
    cname    name_t,
    home     address_t,
    office   address_t
);

INSERT INTO customer VALUES
 (1, ROW('Ram','Shrestha'), ROW('Baneshwor-10','Kathmandu','44600'), ROW('Putalisadak','Kathmandu','44600')),
 (2, ('Sita','Gurung'),     ('Lakeside','Pokhara','33700'),          NULL);

-- Field access uses (column).field - parentheses are required
SELECT cust_id, (cname).first_name, (cname).last_name, (home).city
FROM customer;
SELECT (cname).first_name FROM customer WHERE (home).city = 'Pokhara';
-- Expand all fields of a composite value
SELECT cust_id, (home).* FROM customer;

-- Updating one field of a composite column
UPDATE customer SET home.zip = '33701' WHERE cust_id = 2;

-- 3. "Methods": functions whose argument is the type, called as full_name(x).
--    For whole table rows PostgreSQL also accepts attribute notation (see 4).
CREATE FUNCTION full_name(n name_t) RETURNS TEXT LANGUAGE sql IMMUTABLE AS $$
    SELECT n.first_name || ' ' || n.last_name;
$$;
CREATE FUNCTION mailing_label(a address_t) RETURNS TEXT LANGUAGE sql IMMUTABLE AS $$
    SELECT a.street || ', ' || a.city || ' ' || a.zip;
$$;
SELECT full_name(cname) AS customer, mailing_label(home) AS label FROM customer;

-- 4. Typed table: a table whose rows ARE objects of a type
CREATE TABLE people OF person_t (PRIMARY KEY (name));
INSERT INTO people VALUES
    (ROW('Hari','Thapa'), 'male', '1999-03-12', ROW('Bagbazar','Kathmandu','44600')),
    (ROW('Gita','Rai'),   'female', '2001-07-01', ROW('Dharan-5','Dharan','56700'));

-- A function on the whole row works as a method: p.age is the same as age(p)
CREATE FUNCTION age(p people) RETURNS INTEGER LANGUAGE sql STABLE AS $$
    SELECT EXTRACT(YEAR FROM AGE(DATE '2026-01-01', p.birth))::INTEGER;
$$;
SELECT full_name(p.name) AS name, p.gender, p.age AS age_attribute_notation, age(p) AS age_call
FROM people p;

-- 5. Comparing and ordering composite values (field by field)
SELECT full_name(cname) FROM customer ORDER BY cname;
SELECT ROW('Kathmandu', 1) < ROW('Pokhara', 0) AS row_comparison;

-- 6. Altering a type: CASCADE propagates the new attribute to typed tables.
--    (A type used as an ordinary column type, like address_t, cannot be altered.)
ALTER TYPE person_t ADD ATTRIBUTE email VARCHAR(40) CASCADE;
UPDATE people SET email = lower((name).first_name) || '@example.com';
SELECT full_name(name), email FROM people;

-- 7. The system catalog sees composite types like any other type
SELECT typname, typtype FROM pg_type
WHERE typnamespace = 'adb_ortype'::regnamespace AND typtype IN ('c', 'e')
ORDER BY typname;

SET search_path TO public;
DROP SCHEMA adb_ortype CASCADE;
