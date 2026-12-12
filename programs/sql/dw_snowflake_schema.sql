-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 1: Data Warehouse Modeling - Snowflake Schema
-- The star schema's product and store dimensions normalised into hierarchies
-- (product -> brand -> category, store -> city -> province). Shows the extra
-- joins a snowflake query needs, the space/update advantages, and a view that
-- re-flattens a snowflaked dimension back into a star dimension.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dw_snowflake_schema.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP VIEW IF EXISTS dim_product_flat;
DROP TABLE IF EXISTS sf_fact_sales;
DROP TABLE IF EXISTS sf_product;
DROP TABLE IF EXISTS sf_brand;
DROP TABLE IF EXISTS sf_category;
DROP TABLE IF EXISTS sf_store;
DROP TABLE IF EXISTS sf_city;
DROP TABLE IF EXISTS sf_province;
DROP TABLE IF EXISTS sf_date;

CREATE TABLE sf_category (category_key INTEGER PRIMARY KEY, category_name VARCHAR(20), department VARCHAR(20));
CREATE TABLE sf_brand    (brand_key INTEGER PRIMARY KEY, brand_name VARCHAR(20), country_of_origin VARCHAR(20));
CREATE TABLE sf_product  (product_key INTEGER PRIMARY KEY, product_name VARCHAR(40),
                          brand_key INTEGER REFERENCES sf_brand(brand_key),
                          category_key INTEGER REFERENCES sf_category(category_key));
CREATE TABLE sf_province (province_key INTEGER PRIMARY KEY, province_name VARCHAR(20), country VARCHAR(20));
CREATE TABLE sf_city     (city_key INTEGER PRIMARY KEY, city_name VARCHAR(20),
                          province_key INTEGER REFERENCES sf_province(province_key));
CREATE TABLE sf_store    (store_key INTEGER PRIMARY KEY, store_name VARCHAR(30),
                          city_key INTEGER REFERENCES sf_city(city_key));
CREATE TABLE sf_date     (date_key INTEGER PRIMARY KEY, full_date DATE, month_num INTEGER, quarter INTEGER, year INTEGER);
CREATE TABLE sf_fact_sales (
    date_key INTEGER REFERENCES sf_date(date_key),
    product_key INTEGER REFERENCES sf_product(product_key),
    store_key INTEGER REFERENCES sf_store(store_key),
    quantity INTEGER, amount DECIMAL(12,2),
    PRIMARY KEY (date_key, product_key, store_key)
);

INSERT INTO sf_category VALUES (1,'Electronics','Technology'),(2,'Mobile','Technology'),(3,'Appliances','Home');
INSERT INTO sf_brand VALUES (1,'Samsung','South Korea'),(2,'Xiaomi','China'),(3,'Baltra','Nepal');
INSERT INTO sf_product VALUES (1,'Smart TV 43',1,1),(2,'Galaxy A15',1,2),(3,'Redmi 13',2,2),(4,'Rice Cooker',3,3);
INSERT INTO sf_province VALUES (1,'Bagmati','Nepal'),(2,'Gandaki','Nepal');
INSERT INTO sf_city VALUES (1,'Kathmandu',1),(2,'Lalitpur',1),(3,'Pokhara',2);
INSERT INTO sf_store VALUES (1,'New Road Store',1),(2,'Lakeside Store',3),(3,'Lalitpur Store',2);
INSERT INTO sf_date VALUES (20240115,'2024-01-15',1,1,2024),(20240410,'2024-04-10',4,2,2024),
                           (20240705,'2024-07-05',7,3,2024),(20241012,'2024-10-12',10,4,2024);
INSERT INTO sf_fact_sales VALUES
 (20240115,1,1,1,45000),(20240115,4,1,2,8000),(20240410,1,3,1,44000),(20240410,2,1,1,25000),
 (20240705,3,2,3,54000),(20240705,4,3,1,4000),(20241012,1,2,2,88000),(20241012,2,3,2,50000);

-- Snowflake query: revenue by department and province needs a chain of joins
-- fact -> product -> category   and   fact -> store -> city -> province
SELECT c.department, pr.province_name, SUM(f.amount) AS revenue
FROM sf_fact_sales f
JOIN sf_product p   ON p.product_key = f.product_key
JOIN sf_category c  ON c.category_key = p.category_key
JOIN sf_store s     ON s.store_key = f.store_key
JOIN sf_city ci     ON ci.city_key = s.city_key
JOIN sf_province pr ON pr.province_key = ci.province_key
GROUP BY c.department, pr.province_name
ORDER BY c.department, pr.province_name;

-- Benefit: an attribute of a hierarchy level is stored ONCE.
-- Re-classifying a category changes one row instead of every product row.
UPDATE sf_category SET department = 'Consumer Tech' WHERE category_key = 2;
SELECT c.department, COUNT(*) AS products FROM sf_product p
JOIN sf_category c ON c.category_key = p.category_key GROUP BY c.department ORDER BY 1;

-- A view re-flattens the snowflaked dimension into a star-style dimension
CREATE VIEW dim_product_flat AS
SELECT p.product_key, p.product_name, b.brand_name, b.country_of_origin,
       c.category_name, c.department
FROM sf_product p
JOIN sf_brand b    ON b.brand_key = p.brand_key
JOIN sf_category c ON c.category_key = p.category_key;
SELECT * FROM dim_product_flat ORDER BY product_key;

-- With the view, the query looks like a star join again
SELECT d.brand_name, SUM(f.quantity) AS units, SUM(f.amount) AS revenue
FROM sf_fact_sales f JOIN dim_product_flat d ON d.product_key = f.product_key
GROUP BY d.brand_name ORDER BY revenue DESC;

-- Count the joins each design needs for "revenue by country of brand origin and province":
--   star:      fact + dim_product + dim_store              = 2 joins
--   snowflake: fact + product + brand + store + city + province = 5 joins
SELECT b.country_of_origin, pr.province_name, SUM(f.amount) AS revenue
FROM sf_fact_sales f
JOIN sf_product p ON p.product_key = f.product_key
JOIN sf_brand b ON b.brand_key = p.brand_key
JOIN sf_store s ON s.store_key = f.store_key
JOIN sf_city ci ON ci.city_key = s.city_key
JOIN sf_province pr ON pr.province_key = ci.province_key
GROUP BY b.country_of_origin, pr.province_name ORDER BY 1, 2;

DROP VIEW dim_product_flat;
DROP TABLE sf_fact_sales;
DROP TABLE sf_product;
DROP TABLE sf_brand;
DROP TABLE sf_category;
DROP TABLE sf_store;
DROP TABLE sf_city;
DROP TABLE sf_province;
DROP TABLE sf_date;
