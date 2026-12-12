-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 4: Data Cube Technology - the CUBE operator, ROLLUP and GROUPING SETS
-- One query computes many cuboids of the lattice: GROUP BY ROLLUP (a
-- hierarchy: year > quarter > month), CUBE (all 2^n group-bys of item, city,
-- quarter), arbitrary GROUPING SETS, the GROUPING() function to tell a
-- subtotal NULL from a data NULL, labelling "ALL" rows, and partial cubes.
-- Dialect: PostgreSQL 9.5+ (GROUPING SETS / ROLLUP / CUBE are SQL:1999; also
--          in Oracle, SQL Server, DB2; MySQL has only WITH ROLLUP; SQLite none)
-- Run: psql -d testdb -f dw_grouping_sets_rollup_cube.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dw_cube CASCADE;
CREATE SCHEMA dw_cube;
SET search_path TO dw_cube;

CREATE TABLE sales (
    year INTEGER, quarter TEXT, month INTEGER,
    item TEXT, city TEXT, units INTEGER, revenue NUMERIC(10,2)
);
INSERT INTO sales VALUES
 (2024,'Q1',1,'Laptop','Kathmandu',10,800),(2024,'Q1',2,'Laptop','Pokhara',4,320),
 (2024,'Q1',3,'Mobile','Kathmandu',30,750),(2024,'Q2',4,'Laptop','Kathmandu',7,560),
 (2024,'Q2',6,'Mobile','Pokhara',25,625),(2024,'Q3',7,'Mobile','Kathmandu',18,450),
 (2024,'Q3',9,'Laptop','Pokhara',6,480),(2024,'Q4',10,'Mobile','Kathmandu',40,1000),
 (2025,'Q1',1,'Laptop','Kathmandu',12,900),(2025,'Q1',2,'Mobile','Pokhara',22,550),
 (2025,'Q1',3,'Tablet',NULL,5,250);     -- city unknown: a real NULL in the data

-- 1. ROLLUP along the time hierarchy: (year,quarter,month), (year,quarter), (year), ()
SELECT year, quarter, month, SUM(revenue) AS revenue
FROM sales
GROUP BY ROLLUP (year, quarter, month)
ORDER BY year NULLS LAST, quarter NULLS LAST, month NULLS LAST;

-- 2. CUBE over item x city: (item,city), (item), (city), ()  = 2^2 cuboids
SELECT item, city, SUM(units) AS units, SUM(revenue) AS revenue
FROM sales
GROUP BY CUBE (item, city)
ORDER BY item NULLS LAST, city NULLS LAST;

-- 3. GROUPING() distinguishes the subtotal NULL from the NULL city in the data
SELECT CASE WHEN GROUPING(item) = 1 THEN 'ALL' ELSE item END AS item,
       CASE WHEN GROUPING(city) = 1 THEN 'ALL'
            ELSE COALESCE(city, '(unknown)') END              AS city,
       GROUPING(item, city)                                   AS grouping_id,  -- bit vector
       SUM(revenue)                                           AS revenue
FROM sales
GROUP BY CUBE (item, city)
ORDER BY grouping_id, item, city;

-- 4. The whole 3-D lattice: CUBE(item, city, quarter) = 8 cuboids; cells per cuboid
--    (GROUPING(item, city, quarter) is a bit vector: 0 = base cuboid, 7 = apex)
SELECT g AS cuboid_id,
       CASE g WHEN 0 THEN '(item, city, quarter)' WHEN 1 THEN '(item, city)'
              WHEN 2 THEN '(item, quarter)'       WHEN 3 THEN '(item)'
              WHEN 4 THEN '(city, quarter)'       WHEN 5 THEN '(city)'
              WHEN 6 THEN '(quarter)'             ELSE '() apex' END AS cuboid,
       COUNT(*) AS cells
FROM (SELECT GROUPING(item, city, quarter) AS g
      FROM sales GROUP BY CUBE (item, city, quarter)) t
GROUP BY g ORDER BY g;

-- 5. GROUPING SETS: exactly the cuboids you ask for (here: per item, per city, grand total)
SELECT item, city, SUM(revenue) AS revenue
FROM sales
GROUP BY GROUPING SETS ((item), (city), ())
ORDER BY item NULLS LAST, city NULLS LAST;

-- 6. Partial cube: year is always grouped, CUBE only on item and city
SELECT year, item, city, SUM(revenue) AS revenue
FROM sales
GROUP BY year, CUBE (item, city)
ORDER BY year, item NULLS LAST, city NULLS LAST;

-- 7. Composite columns in ROLLUP: (year, quarter) treated as one unit
SELECT year, quarter, item, SUM(revenue) AS revenue
FROM sales
GROUP BY ROLLUP ((year, quarter), item)
ORDER BY year NULLS LAST, quarter NULLS LAST, item NULLS LAST;

-- 8. Equivalences, for reference:
--   ROLLUP(a,b,c) = GROUPING SETS((a,b,c),(a,b),(a),())
--   CUBE(a,b)     = GROUPING SETS((a,b),(a),(b),())
-- Iceberg condition on a cube with HAVING (only cells with revenue >= 1000)
SELECT item, city, SUM(revenue) AS revenue
FROM sales GROUP BY CUBE (item, city) HAVING SUM(revenue) >= 1000
ORDER BY revenue DESC;

SET search_path TO public;
DROP SCHEMA dw_cube CASCADE;
