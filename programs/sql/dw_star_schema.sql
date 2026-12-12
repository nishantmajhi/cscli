-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 1: Data Warehouse Modeling - Star Schema
-- A retail sales star schema: one fact table (sales) with additive measures
-- and foreign keys to four denormalised dimension tables (date, product,
-- store, customer) using surrogate keys; typical star-join queries that
-- constrain dimensions and aggregate the fact table.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dw_star_schema.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_store;
DROP TABLE IF EXISTS dim_customer;

-- Dimension tables: wide, denormalised (hierarchies flattened into columns)
CREATE TABLE dim_date (
    date_key     INTEGER PRIMARY KEY,          -- surrogate key, e.g. 20240115
    full_date    DATE NOT NULL,
    day_name     VARCHAR(10),
    month_num    INTEGER, month_name VARCHAR(10),
    quarter      INTEGER,
    year         INTEGER
);
CREATE TABLE dim_product (
    product_key  INTEGER PRIMARY KEY,
    product_code VARCHAR(10),                  -- natural (business) key
    product_name VARCHAR(40),
    brand        VARCHAR(20),
    category     VARCHAR(20),                  -- product -> brand/category hierarchy
    unit_price   DECIMAL(10,2)
);
CREATE TABLE dim_store (
    store_key    INTEGER PRIMARY KEY,
    store_name   VARCHAR(30),
    city         VARCHAR(20),
    province     VARCHAR(20),                  -- store -> city -> province -> country
    country      VARCHAR(20)
);
CREATE TABLE dim_customer (
    customer_key INTEGER PRIMARY KEY,
    customer_name VARCHAR(30),
    gender       CHAR(1),
    age_group    VARCHAR(10),
    city         VARCHAR(20)
);
-- Fact table: grain = one product sold in one store to one customer on one day
CREATE TABLE fact_sales (
    date_key     INTEGER NOT NULL REFERENCES dim_date(date_key),
    product_key  INTEGER NOT NULL REFERENCES dim_product(product_key),
    store_key    INTEGER NOT NULL REFERENCES dim_store(store_key),
    customer_key INTEGER NOT NULL REFERENCES dim_customer(customer_key),
    quantity     INTEGER NOT NULL,             -- additive measure
    amount       DECIMAL(12,2) NOT NULL,       -- additive measure
    cost         DECIMAL(12,2) NOT NULL,       -- additive measure
    PRIMARY KEY (date_key, product_key, store_key, customer_key)
);

INSERT INTO dim_date VALUES
 (20240115,'2024-01-15','Monday',1,'January',1,2024),
 (20240220,'2024-02-20','Tuesday',2,'February',1,2024),
 (20240410,'2024-04-10','Wednesday',4,'April',2,2024),
 (20240705,'2024-07-05','Friday',7,'July',3,2024),
 (20241012,'2024-10-12','Saturday',10,'October',4,2024),
 (20250110,'2025-01-10','Friday',1,'January',1,2025);
INSERT INTO dim_product VALUES
 (1,'P-TV1','Smart TV 43','Samsung','Electronics',45000),
 (2,'P-PH1','Galaxy A15','Samsung','Mobile',25000),
 (3,'P-PH2','Redmi 13','Xiaomi','Mobile',18000),
 (4,'P-RC1','Rice Cooker','Baltra','Appliances',4000);
INSERT INTO dim_store VALUES
 (1,'New Road Store','Kathmandu','Bagmati','Nepal'),
 (2,'Lakeside Store','Pokhara','Gandaki','Nepal'),
 (3,'Lalitpur Store','Lalitpur','Bagmati','Nepal');
INSERT INTO dim_customer VALUES
 (1,'Asha','F','18-30','Kathmandu'),(2,'Bikash','M','31-50','Pokhara'),
 (3,'Chandra','M','18-30','Lalitpur'),(4,'Dipa','F','51+','Kathmandu');
INSERT INTO fact_sales VALUES
 (20240115,1,1,1,1,45000,38000),(20240115,4,1,4,2,8000,6000),
 (20240220,2,2,2,1,25000,21000),(20240220,3,1,3,2,36000,30000),
 (20240410,1,3,3,1,44000,38000),(20240410,2,1,1,1,25000,21000),
 (20240705,3,2,2,3,54000,45000),(20240705,4,3,4,1,4000,3000),
 (20241012,1,2,2,2,88000,76000),(20241012,2,3,3,2,50000,42000),
 (20250110,3,1,1,1,17500,15000),(20250110,4,2,2,4,15000,12000);

-- Star join 1: revenue and profit by category and quarter (2024)
SELECT p.category, d.quarter, SUM(f.quantity) AS units,
       SUM(f.amount) AS revenue, SUM(f.amount - f.cost) AS profit
FROM fact_sales f
JOIN dim_product p ON p.product_key = f.product_key
JOIN dim_date d    ON d.date_key    = f.date_key
WHERE d.year = 2024
GROUP BY p.category, d.quarter
ORDER BY p.category, d.quarter;

-- Star join 2: constrain several dimensions at once
SELECT s.city, c.gender, SUM(f.amount) AS revenue
FROM fact_sales f
JOIN dim_store s    ON s.store_key = f.store_key
JOIN dim_customer c ON c.customer_key = f.customer_key
JOIN dim_product p  ON p.product_key = f.product_key
WHERE s.province = 'Bagmati' AND p.brand = 'Samsung'
GROUP BY s.city, c.gender ORDER BY s.city, c.gender;

-- Star join 3: brands ranked by revenue within each province
SELECT s.province, p.brand, SUM(f.amount) AS revenue
FROM fact_sales f
JOIN dim_store s   ON s.store_key = f.store_key
JOIN dim_product p ON p.product_key = f.product_key
GROUP BY s.province, p.brand
ORDER BY s.province, revenue DESC;

-- Non-additive derived measure: compute ratios from sums, never sum ratios
SELECT p.category,
       ROUND(100.0 * SUM(f.amount - f.cost) / SUM(f.amount), 1) AS margin_pct
FROM fact_sales f JOIN dim_product p ON p.product_key = f.product_key
GROUP BY p.category ORDER BY margin_pct DESC;

-- Fact table size vs dimension sizes (facts are long and thin)
SELECT 'fact_sales' AS tbl, COUNT(*) AS n_rows FROM fact_sales
UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL SELECT 'dim_product', COUNT(*) FROM dim_product
UNION ALL SELECT 'dim_store', COUNT(*) FROM dim_store
UNION ALL SELECT 'dim_customer', COUNT(*) FROM dim_customer;

DROP TABLE fact_sales;
DROP TABLE dim_date;
DROP TABLE dim_product;
DROP TABLE dim_store;
DROP TABLE dim_customer;
