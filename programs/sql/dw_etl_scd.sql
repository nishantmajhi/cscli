-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 1: Data Warehouse Architecture - ETL, Staging, Slowly Changing Dimensions
-- An ETL load cycle: extract into a staging table, transform (clean, trim,
-- standardise, reject bad rows), then load the customer dimension as
--   SCD type 1 (overwrite: phone fixes),
--   SCD type 2 (new versioned row with effective dates: city changes),
-- and finally load facts with surrogate-key lookup, using INSERT ... ON
-- CONFLICT DO UPDATE (upsert) which both SQLite 3.24+ and PostgreSQL support.
-- Dialect: standard SQL + ON CONFLICT upsert (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dw_etl_scd.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS stg_customer;
DROP TABLE IF EXISTS etl_reject;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS stg_sales;
DROP TABLE IF EXISTS fact_sales;

CREATE TABLE dim_customer (
    customer_key  INTEGER PRIMARY KEY,         -- surrogate key
    customer_id   VARCHAR(10) NOT NULL,        -- natural key from the source system
    name          VARCHAR(40),
    city          VARCHAR(20),                 -- type 2 attribute (history kept)
    phone         VARCHAR(15),                 -- type 1 attribute (overwritten)
    valid_from    DATE NOT NULL,
    valid_to      DATE NOT NULL DEFAULT '9999-12-31',
    is_current    INTEGER NOT NULL DEFAULT 1
);
CREATE UNIQUE INDEX ux_customer_current ON dim_customer(customer_id) WHERE is_current = 1;
CREATE TABLE stg_customer (customer_id VARCHAR(10), name VARCHAR(40), city VARCHAR(20), phone VARCHAR(15));
CREATE TABLE etl_reject (customer_id VARCHAR(10), reason VARCHAR(40));
CREATE TABLE fact_sales (customer_key INTEGER REFERENCES dim_customer(customer_key),
                         sale_date DATE, amount DECIMAL(10,2));
CREATE TABLE stg_sales (customer_id VARCHAR(10), sale_date DATE, amount DECIMAL(10,2));

-- ===== Initial load (day 1) =====
INSERT INTO stg_customer VALUES
 ('C001','  asha shrestha ','Kathmandu','9841000001'),
 ('C002','Bikash Gurung','pokhara','9856000002'),
 ('C003','Chandra Rai','Lalitpur',NULL),
 (NULL,'No Id Person','Kathmandu','9800000000');

-- Transform: reject rows without a natural key, clean the rest
INSERT INTO etl_reject SELECT customer_id, 'missing customer_id' FROM stg_customer WHERE customer_id IS NULL;
DELETE FROM stg_customer WHERE customer_id IS NULL;
UPDATE stg_customer SET name  = TRIM(name),
                        city  = UPPER(SUBSTR(TRIM(city), 1, 1)) || LOWER(SUBSTR(TRIM(city), 2)),
                        phone = COALESCE(phone, 'unknown');
UPDATE stg_customer SET name = UPPER(SUBSTR(name, 1, 1)) || SUBSTR(name, 2);

INSERT INTO dim_customer (customer_key, customer_id, name, city, phone, valid_from)
SELECT ROW_NUMBER() OVER (ORDER BY customer_id), customer_id, name, city, phone, '2024-01-01'
FROM stg_customer;
SELECT * FROM dim_customer ORDER BY customer_key;
SELECT * FROM etl_reject;

-- ===== Incremental load (day 2) =====
DELETE FROM stg_customer;
INSERT INTO stg_customer VALUES
 ('C001','Asha shrestha','Kathmandu','9841999999'),   -- phone changed  -> type 1
 ('C002','Bikash Gurung','Kathmandu','9856000002'),   -- city changed   -> type 2
 ('C004','Dipa Thapa','Biratnagar','9842000004');     -- new customer

-- SCD type 1: overwrite in place (all versions, history not kept)
UPDATE dim_customer
SET phone = (SELECT s.phone FROM stg_customer s WHERE s.customer_id = dim_customer.customer_id)
WHERE customer_id IN (SELECT s.customer_id FROM stg_customer s
                      JOIN dim_customer d ON d.customer_id = s.customer_id AND d.is_current = 1
                      WHERE s.phone <> d.phone);

-- SCD type 2: expire the current row ...
CREATE TABLE changed AS
SELECT s.* FROM stg_customer s
JOIN dim_customer d ON d.customer_id = s.customer_id AND d.is_current = 1
WHERE s.city <> d.city;
UPDATE dim_customer SET valid_to = '2024-06-30', is_current = 0
WHERE is_current = 1 AND customer_id IN (SELECT customer_id FROM changed);
-- ... and insert a new current version with a new surrogate key
INSERT INTO dim_customer (customer_key, customer_id, name, city, phone, valid_from)
SELECT (SELECT MAX(customer_key) FROM dim_customer) + ROW_NUMBER() OVER (ORDER BY customer_id),
       customer_id, name, city, phone, '2024-07-01'
FROM changed;
DROP TABLE changed;

-- New customers: upsert keyed on the current-row unique index. Rows that hit
-- the conflict do not use their computed key, so surrogate keys get gaps
-- (harmless: surrogates carry no meaning).
INSERT INTO dim_customer (customer_key, customer_id, name, city, phone, valid_from)
SELECT (SELECT MAX(customer_key) FROM dim_customer) + ROW_NUMBER() OVER (ORDER BY customer_id),
       customer_id, name, city, phone, '2024-07-01'
FROM stg_customer s
WHERE true
ON CONFLICT (customer_id) WHERE is_current = 1
DO UPDATE SET name = excluded.name;           -- existing ones: type 1 refresh of name
SELECT * FROM dim_customer ORDER BY customer_id, valid_from;

-- ===== Fact load with surrogate-key lookup (point-in-time) =====
INSERT INTO stg_sales VALUES ('C002','2024-03-15',5000),('C002','2024-08-20',7000),
                             ('C004','2024-08-21',1200),('C999','2024-08-22',300);
INSERT INTO fact_sales
SELECT d.customer_key, s.sale_date, s.amount
FROM stg_sales s JOIN dim_customer d
  ON d.customer_id = s.customer_id AND s.sale_date BETWEEN d.valid_from AND d.valid_to;
INSERT INTO etl_reject SELECT customer_id, 'unknown customer in sales' FROM stg_sales s
WHERE NOT EXISTS (SELECT 1 FROM dim_customer d WHERE d.customer_id = s.customer_id);

-- History is preserved: Bikash's March sale counts for Pokhara, August for Kathmandu
SELECT d.customer_id, d.name, d.city, f.sale_date, f.amount
FROM fact_sales f JOIN dim_customer d ON d.customer_key = f.customer_key
ORDER BY f.sale_date;
SELECT d.city, SUM(f.amount) AS revenue
FROM fact_sales f JOIN dim_customer d ON d.customer_key = f.customer_key
GROUP BY d.city ORDER BY d.city;
SELECT * FROM etl_reject;

DROP TABLE stg_customer;
DROP TABLE etl_reject;
DROP TABLE stg_sales;
DROP TABLE fact_sales;
DROP TABLE dim_customer;
