-- Course: CSC265 Database Management System
-- Unit 6: Data Definition and Data Types / Unit 4: Domain Constraints
-- The SQL data types in a strongly typed DBMS, user-defined DOMAINs with
-- CHECK constraints, ENUM types, identity (auto number) columns, sequences,
-- and date/time arithmetic.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f dbms_data_types_domains.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dbms_types CASCADE;
CREATE SCHEMA dbms_types;
SET search_path TO dbms_types;

-- A domain is a named data type with constraints, reusable in many tables.
CREATE DOMAIN phone_no AS VARCHAR(10) CHECK (VALUE ~ '^9[78][0-9]{8}$');
CREATE DOMAIN positive_money AS NUMERIC(12,2) CHECK (VALUE > 0);
CREATE DOMAIN gpa_value AS NUMERIC(3,2) CHECK (VALUE BETWEEN 0 AND 4);

-- An enumerated type: only the listed values are allowed
CREATE TYPE semester_t AS ENUM ('I','II','III','IV','V','VI','VII','VIII');

CREATE TABLE student (
    id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,  -- auto number
    name        VARCHAR(40) NOT NULL,
    gender      CHAR(1),
    phone       phone_no,
    semester    semester_t DEFAULT 'I',
    gpa         gpa_value,
    fee_paid    positive_money,
    is_regular  BOOLEAN DEFAULT TRUE,
    dob         DATE,
    admitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    class_time  TIME,
    photo       BYTEA,                 -- binary data
    remarks     TEXT                   -- unlimited length text
);

INSERT INTO student (name, gender, phone, semester, gpa, fee_paid, dob, class_time)
VALUES ('Anisha', 'F', '9841234567', 'IV', 3.45, 25000, '2003-05-14', '07:00'),
       ('Bikram', 'M', '9812345678', 'II', 2.90, 22000.50, '2004-11-02', '10:15'),
       ('Chhiring','M', '9761112223', 'VIII', 3.88, 30000, '2001-01-30', '07:00');

SELECT id, name, semester, gpa, fee_paid FROM student;

-- EXPECTED ERRORS: values outside the domains / enum
INSERT INTO student (name, phone) VALUES ('Bad Phone', '12345');
INSERT INTO student (name, gpa) VALUES ('Bad GPA', 4.5);
INSERT INTO student (name, semester) VALUES ('Bad Sem', 'IX');
-- EXPECTED ERROR: cannot insert into an identity column GENERATED ALWAYS
INSERT INTO student (id, name) VALUES (100, 'Manual id');

-- ENUM values are ordered as declared
SELECT name, semester FROM student WHERE semester > 'III' ORDER BY semester;

-- Date and time arithmetic
SELECT name, dob,
       AGE(DATE '2026-01-01', dob)                       AS age_on_new_year,
       EXTRACT(YEAR FROM dob)                            AS birth_year,
       dob + INTERVAL '18 years'                         AS adult_on,
       DATE '2026-01-01' - dob                           AS days_lived,
       TO_CHAR(dob, 'DD Mon YYYY')                       AS formatted
FROM student;

-- Type conversion (CAST and the PostgreSQL :: shorthand)
SELECT CAST('123' AS INTEGER) + 1 AS cast_int,
       '2024-12-25'::DATE AS cast_date,
       3.14159::NUMERIC(4,2) AS rounded_numeric,
       CAST(42 AS VARCHAR(5)) || ' students' AS text_concat;

-- Sequences: an independent number generator (what SERIAL uses internally)
CREATE SEQUENCE invoice_seq START WITH 1000 INCREMENT BY 10;
SELECT nextval('invoice_seq') AS first, nextval('invoice_seq') AS second;
SELECT currval('invoice_seq') AS current;

-- Catalog: see the declared type of every column
SELECT column_name, data_type, domain_name, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = 'dbms_types' AND table_name = 'student'
ORDER BY ordinal_position;

-- Clean up
SET search_path TO public;
DROP SCHEMA dbms_types CASCADE;
