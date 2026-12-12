-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 1: Data Warehouse Modeling - Fact Constellation (Galaxy) Schema
-- Two fact tables, SALES and SHIPPING, share conformed dimensions (date,
-- item, location). Shows drill-across: aggregate each fact separately to the
-- common grain, then join the results (never join two fact tables directly).
-- Also a periodic snapshot fact (inventory) with a semi-additive measure.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dw_fact_constellation.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS fc_sales;
DROP TABLE IF EXISTS fc_shipping;
DROP TABLE IF EXISTS fc_inventory;
DROP TABLE IF EXISTS fc_date;
DROP TABLE IF EXISTS fc_item;
DROP TABLE IF EXISTS fc_location;
DROP TABLE IF EXISTS fc_shipper;

-- Conformed dimensions (shared, same keys and meaning in every fact)
CREATE TABLE fc_date     (date_key INTEGER PRIMARY KEY, month VARCHAR(7), quarter VARCHAR(7));
CREATE TABLE fc_item     (item_key INTEGER PRIMARY KEY, item_name VARCHAR(30), type VARCHAR(20));
CREATE TABLE fc_location (location_key INTEGER PRIMARY KEY, city VARCHAR(20), province VARCHAR(20));
-- Dimension used by only one fact
CREATE TABLE fc_shipper  (shipper_key INTEGER PRIMARY KEY, shipper_name VARCHAR(20), shipper_type VARCHAR(10));

-- Fact 1: sales (transaction grain)
CREATE TABLE fc_sales (
    date_key INTEGER REFERENCES fc_date, item_key INTEGER REFERENCES fc_item,
    location_key INTEGER REFERENCES fc_location,
    units_sold INTEGER, dollars_sold DECIMAL(12,2));
-- Fact 2: shipping (shared date, item; from/to locations; own shipper dimension)
CREATE TABLE fc_shipping (
    date_key INTEGER REFERENCES fc_date, item_key INTEGER REFERENCES fc_item,
    shipper_key INTEGER REFERENCES fc_shipper,
    from_location INTEGER REFERENCES fc_location, to_location INTEGER REFERENCES fc_location,
    units_shipped INTEGER, dollars_cost DECIMAL(12,2));
-- Fact 3: inventory periodic snapshot (stock on hand at month end)
CREATE TABLE fc_inventory (
    date_key INTEGER REFERENCES fc_date, item_key INTEGER REFERENCES fc_item,
    location_key INTEGER REFERENCES fc_location, qty_on_hand INTEGER);

INSERT INTO fc_date VALUES (1,'2024-01','2024-Q1'),(2,'2024-02','2024-Q1'),(3,'2024-03','2024-Q1'),(4,'2024-04','2024-Q2');
INSERT INTO fc_item VALUES (1,'Laptop','Computer'),(2,'Printer','Peripheral'),(3,'Mouse','Peripheral');
INSERT INTO fc_location VALUES (1,'Kathmandu','Bagmati'),(2,'Pokhara','Gandaki'),(3,'Biratnagar','Koshi');
INSERT INTO fc_shipper VALUES (1,'Sajha Cargo','road'),(2,'Buddha Air Cargo','air');
INSERT INTO fc_sales VALUES
 (1,1,1,10,800000),(1,3,1,50,50000),(2,1,2,4,320000),(2,2,1,6,90000),
 (3,1,1,8,640000),(3,3,2,30,30000),(4,2,3,5,75000),(4,1,3,3,240000);
INSERT INTO fc_shipping VALUES
 (1,1,1,1,2,6,6000),(1,3,1,1,2,40,2000),(2,2,2,1,3,10,9000),
 (3,1,2,1,3,5,7500),(3,3,1,1,2,25,1200),(4,1,1,2,3,2,3000);
INSERT INTO fc_inventory VALUES
 (1,1,1,20),(2,1,1,14),(3,1,1,9),(1,3,1,200),(2,3,1,180),(3,3,1,150),
 (1,1,2,5),(2,1,2,8),(3,1,2,3);

-- Drill-across: sales vs shipping per item and quarter.
-- Aggregate each fact to the common grain FIRST, then join on conformed keys.
WITH s AS (
    SELECT d.quarter, i.item_name, SUM(f.units_sold) AS units_sold
    FROM fc_sales f JOIN fc_date d ON d.date_key = f.date_key
    JOIN fc_item i ON i.item_key = f.item_key
    GROUP BY d.quarter, i.item_name),
sh AS (
    SELECT d.quarter, i.item_name, SUM(f.units_shipped) AS units_shipped,
           SUM(f.dollars_cost) AS ship_cost
    FROM fc_shipping f JOIN fc_date d ON d.date_key = f.date_key
    JOIN fc_item i ON i.item_key = f.item_key
    GROUP BY d.quarter, i.item_name)
SELECT COALESCE(s.quarter, sh.quarter) AS quarter,
       COALESCE(s.item_name, sh.item_name) AS item,
       COALESCE(s.units_sold, 0) AS units_sold,
       COALESCE(sh.units_shipped, 0) AS units_shipped,
       COALESCE(sh.ship_cost, 0) AS ship_cost
FROM s LEFT JOIN sh ON sh.quarter = s.quarter AND sh.item_name = s.item_name
UNION
SELECT sh.quarter, sh.item_name, 0, sh.units_shipped, sh.ship_cost
FROM sh WHERE NOT EXISTS (SELECT 1 FROM s WHERE s.quarter = sh.quarter AND s.item_name = sh.item_name)
ORDER BY 1, 2;

-- WRONG way (for contrast): joining the two facts row-by-row multiplies rows
SELECT 'naive fact-to-fact join' AS method, SUM(s.units_sold) AS laptop_units_sold_q1
FROM fc_sales s JOIN fc_shipping sh ON sh.item_key = s.item_key
JOIN fc_date d ON d.date_key = s.date_key
WHERE s.item_key = 1 AND d.quarter = '2024-Q1'
UNION ALL
SELECT 'correct', SUM(units_sold) FROM fc_sales s JOIN fc_date d ON d.date_key = s.date_key
WHERE s.item_key = 1 AND d.quarter = '2024-Q1';

-- Shipping-only analysis with its own dimension and role-playing location
SELECT sp.shipper_type, lf.city AS from_city, lt.city AS to_city, SUM(f.units_shipped) AS units
FROM fc_shipping f
JOIN fc_shipper sp  ON sp.shipper_key = f.shipper_key
JOIN fc_location lf ON lf.location_key = f.from_location
JOIN fc_location lt ON lt.location_key = f.to_location
GROUP BY sp.shipper_type, lf.city, lt.city ORDER BY 1, 2, 3;

-- Semi-additive measure: stock can be summed over items/locations,
-- but over TIME use the closing (last) value or the average, not the sum.
SELECT i.item_name,
       SUM(v.qty_on_hand) AS wrong_sum_over_months,
       ROUND(AVG(v.qty_on_hand), 1) AS avg_month_end_stock,
       SUM(CASE WHEN v.date_key = 3 THEN v.qty_on_hand ELSE 0 END) AS closing_stock_q1
FROM fc_inventory v JOIN fc_item i ON i.item_key = v.item_key
GROUP BY i.item_name ORDER BY i.item_name;

DROP TABLE fc_sales;
DROP TABLE fc_shipping;
DROP TABLE fc_inventory;
DROP TABLE fc_date;
DROP TABLE fc_item;
DROP TABLE fc_location;
DROP TABLE fc_shipper;
