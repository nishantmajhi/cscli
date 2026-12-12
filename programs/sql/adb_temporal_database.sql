-- Course: CSC475 Advanced Database
-- Unit 5: Temporal Database Concepts
-- Valid time (when a fact is true in the real world) with date ranges and an
-- exclusion constraint that forbids overlapping periods; transaction time
-- (when the database recorded it) kept by a history trigger; "as of" queries,
-- temporal joins and coalescing periods.
-- Dialect: PostgreSQL (range types; btree_gist contrib extension)
-- Run: psql -d testdb -f adb_temporal_database.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS adb_temporal CASCADE;
CREATE SCHEMA adb_temporal;
SET search_path TO adb_temporal;
CREATE EXTENSION IF NOT EXISTS btree_gist;   -- lets "=" on integers be used in a GiST EXCLUDE

-- ===== 1. Valid-time table =====
-- Each row says: employee emp_id earned salary during the period valid.
-- daterange '[2020-01-01,2022-01-01)' includes the start, excludes the end.
CREATE TABLE emp_salary (
    emp_id  INTEGER,
    salary  NUMERIC(10,2),
    dept    TEXT,
    valid   DATERANGE NOT NULL,
    EXCLUDE USING gist (emp_id WITH =, valid WITH &&)   -- no overlapping periods per employee
);

INSERT INTO emp_salary VALUES
 (1, 30000, 'IT',    '[2019-01-01,2021-01-01)'),
 (1, 38000, 'IT',    '[2021-01-01,2023-07-01)'),
 (1, 45000, 'Admin', '[2023-07-01,)'),                 -- open-ended: still valid
 (2, 25000, 'HR',    '[2020-05-01,2022-05-01)'),
 (2, 25000, 'HR',    '[2022-05-01,2024-01-01)'),
 (3, 50000, 'IT',    '[2018-01-01,2020-01-01)');

-- EXPECTED ERROR: conflicting key value violates exclusion constraint (overlap)
INSERT INTO emp_salary VALUES (1, 99999, 'IT', '[2022-01-01,2022-06-01)');

-- Timeslice ("as of") query: who earned what on 2022-03-15?
SELECT emp_id, salary, dept FROM emp_salary WHERE valid @> DATE '2022-03-15';

-- Current state (valid now)
SELECT emp_id, salary, dept FROM emp_salary WHERE valid @> CURRENT_DATE;

-- Full history of employee 1 with period lengths
SELECT salary, dept, lower(valid) AS from_date, upper(valid) AS to_date,
       COALESCE(upper(valid), DATE '2026-01-01') - lower(valid) AS days
FROM emp_salary WHERE emp_id = 1 ORDER BY lower(valid);

-- Temporal predicates (Allen's relations via range operators)
SELECT a.emp_id AS e1, b.emp_id AS e2, a.valid * b.valid AS overlap_period
FROM emp_salary a JOIN emp_salary b ON a.emp_id < b.emp_id AND a.valid && b.valid;   -- overlaps
SELECT emp_id, valid FROM emp_salary WHERE valid << DATERANGE('2020-01-01', '2020-12-31');  -- strictly before

-- Coalescing: merge adjacent periods with the same value (employee 2 had one
-- unchanged salary split into two rows)
SELECT emp_id, salary, dept, range_agg(valid) AS coalesced
FROM emp_salary GROUP BY emp_id, salary, dept ORDER BY emp_id;

-- Temporal aggregation: total payroll per year (sum over rows valid that year)
SELECT y AS year, SUM(salary) AS monthly_payroll_on_jan_1
FROM generate_series(2019, 2025) AS y
JOIN emp_salary ON valid @> make_date(y, 1, 1)
GROUP BY y ORDER BY y;

-- ===== 2. Transaction time with a history table (system versioning) =====
CREATE TABLE product (id INTEGER PRIMARY KEY, name TEXT, price NUMERIC(10,2),
                      sys_period TSTZRANGE NOT NULL DEFAULT tstzrange(now(), NULL));
CREATE TABLE product_history (LIKE product);

CREATE FUNCTION product_versioning() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    -- close the old version and copy it to the history table
    INSERT INTO product_history
    VALUES (OLD.id, OLD.name, OLD.price, tstzrange(lower(OLD.sys_period), now()));
    IF TG_OP = 'UPDATE' THEN
        NEW.sys_period := tstzrange(now(), NULL);
        RETURN NEW;
    END IF;
    RETURN OLD;
END;
$$;
CREATE TRIGGER trg_product_versioning
    BEFORE UPDATE OR DELETE ON product
    FOR EACH ROW EXECUTE FUNCTION product_versioning();

INSERT INTO product (id, name, price) VALUES (1, 'Laptop', 90000);
UPDATE product SET price = 85000 WHERE id = 1;
UPDATE product SET price = 80000 WHERE id = 1;

-- All versions the database has ever stored
SELECT id, price, sys_period FROM product
UNION ALL
SELECT id, price, sys_period FROM product_history
ORDER BY sys_period;

-- "As of" a transaction time: what did the database say at time T?
--   SELECT * FROM (SELECT * FROM product UNION ALL SELECT * FROM product_history) v
--   WHERE v.sys_period @> TIMESTAMPTZ '2026-01-01 10:00';
-- A bitemporal table would keep BOTH a valid-time and a transaction-time range.

SET search_path TO public;
DROP SCHEMA adb_temporal CASCADE;
