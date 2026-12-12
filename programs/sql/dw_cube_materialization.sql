-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 4: Data Cube Computation - Full Cube, Iceberg Cube, Partial Materialization
-- Materializing cuboids as MATERIALIZED VIEWs: the full cube stored in one
-- summary table, an iceberg cube (only cells with count >= min_sup), selected
-- cuboids for partial materialization, answering a query from a finer
-- materialized cuboid instead of the base table, refresh after new facts,
-- and the size of the cube lattice (number of cells per cuboid).
-- Dialect: PostgreSQL (MATERIALIZED VIEW, GROUPING SETS/CUBE, REFRESH CONCURRENTLY)
-- Run: psql -d testdb -f dw_cube_materialization.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dw_mat CASCADE;
CREATE SCHEMA dw_mat;
SET search_path TO dw_mat;

-- Base fact table (the base cuboid) generated with 2000 rows
CREATE TABLE fact_sales (
    sale_id  SERIAL PRIMARY KEY,
    year     INTEGER, quarter TEXT, item TEXT, city TEXT, customer_type TEXT,
    units    INTEGER, revenue NUMERIC(10,2)
);
INSERT INTO fact_sales (year, quarter, item, city, customer_type, units, revenue)
SELECT 2023 + (g % 2),
       'Q' || (1 + g % 4),
       (ARRAY['Laptop','Mobile','Tablet','Printer','Camera'])[1 + g % 5],
       (ARRAY['Kathmandu','Pokhara','Lalitpur','Butwal','Dharan','Jumla'])[1 + (g * 7) % 6],
       CASE WHEN g % 3 = 0 THEN 'business' ELSE 'retail' END,
       1 + g % 4,
       (1 + g % 4) * (100 + (g % 5) * 50)
FROM generate_series(1, 2000) AS g;
-- a few rare combinations to make the iceberg condition interesting
INSERT INTO fact_sales (year, quarter, item, city, customer_type, units, revenue)
VALUES (2024,'Q1','Drone','Jumla','business',1,900), (2024,'Q2','Drone','Jumla','retail',1,950);

-- ===== 1. Full cube materialized: all 2^4 = 16 cuboids of (year, item, city, customer_type)
CREATE MATERIALIZED VIEW mv_full_cube AS
SELECT GROUPING(year, item, city, customer_type) AS cuboid_id,
       year, item, city, customer_type,
       COUNT(*) AS cnt, SUM(units) AS units, SUM(revenue) AS revenue
FROM fact_sales
GROUP BY CUBE (year, item, city, customer_type);
CREATE INDEX ON mv_full_cube (cuboid_id);

-- Size of each cuboid (cells) - the curse of dimensionality in numbers
SELECT cuboid_id, COUNT(*) AS cells FROM mv_full_cube GROUP BY cuboid_id ORDER BY cuboid_id;
SELECT COUNT(*) AS total_cells_in_full_cube, (SELECT COUNT(*) FROM fact_sales) AS base_rows
FROM mv_full_cube;

-- Any OLAP query is now a lookup: revenue per item (cuboid "item" = bits 1011 = 11)
SELECT item, revenue FROM mv_full_cube WHERE cuboid_id = 11 ORDER BY revenue DESC;

-- ===== 2. Iceberg cube: keep only cells whose support (count) >= 50
CREATE MATERIALIZED VIEW mv_iceberg_cube AS
SELECT GROUPING(item, city, customer_type) AS cuboid_id,
       item, city, customer_type, COUNT(*) AS cnt, SUM(revenue) AS revenue
FROM fact_sales
GROUP BY CUBE (item, city, customer_type)
HAVING COUNT(*) >= 50;
SELECT (SELECT COUNT(*) FROM (SELECT 1 FROM fact_sales GROUP BY CUBE (item, city, customer_type)) a)
           AS full_cells,
       (SELECT COUNT(*) FROM mv_iceberg_cube) AS iceberg_cells;
-- The rare 'Drone' cells are pruned (support 1 or 2)
SELECT * FROM mv_iceberg_cube WHERE item = 'Drone';

-- ===== 3. Partial materialization: store only selected cuboids
CREATE MATERIALIZED VIEW mv_item_city_quarter AS
SELECT item, city, quarter, year, COUNT(*) AS cnt, SUM(revenue) AS revenue
FROM fact_sales GROUP BY item, city, quarter, year;
CREATE UNIQUE INDEX ux_mv_icq ON mv_item_city_quarter (item, city, quarter, year);

CREATE MATERIALIZED VIEW mv_item_year AS
SELECT item, year, SUM(revenue) AS revenue FROM fact_sales GROUP BY item, year;
CREATE UNIQUE INDEX ux_mv_iy ON mv_item_year (item, year);

-- A coarser query answered from the finer materialized cuboid (fewer rows
-- to scan than the base table); results must equal the base-table answer
SELECT city, SUM(revenue) AS revenue FROM mv_item_city_quarter GROUP BY city ORDER BY city;
SELECT city, SUM(revenue) AS revenue FROM fact_sales           GROUP BY city ORDER BY city;
SELECT (SELECT COUNT(*) FROM mv_item_city_quarter) AS rows_in_mv,
       (SELECT COUNT(*) FROM fact_sales)          AS rows_in_base;
-- AVG is not distributive: rebuild it from SUM and COUNT (algebraic measure)
SELECT item, ROUND(SUM(revenue) / SUM(cnt), 2) AS avg_sale
FROM mv_item_city_quarter GROUP BY item ORDER BY item;

-- ===== 4. Maintenance: new facts arrive -> refresh
INSERT INTO fact_sales (year, quarter, item, city, customer_type, units, revenue)
VALUES (2024,'Q4','Laptop','Pokhara','retail',3,4500);
SELECT revenue FROM mv_item_year WHERE item = 'Laptop' AND year = 2024;   -- stale
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_item_year;     -- needs the unique index; readers not blocked
REFRESH MATERIALIZED VIEW mv_item_city_quarter;
REFRESH MATERIALIZED VIEW mv_full_cube;
REFRESH MATERIALIZED VIEW mv_iceberg_cube;
SELECT revenue FROM mv_item_year WHERE item = 'Laptop' AND year = 2024;   -- current

-- Catalog: which summaries exist and how big they are
SELECT matviewname, pg_size_pretty(pg_relation_size(format('%I.%I', schemaname, matviewname)::regclass)) AS size
FROM pg_matviews WHERE schemaname = 'dw_mat' ORDER BY matviewname;

SET search_path TO public;
DROP SCHEMA dw_mat CASCADE;
