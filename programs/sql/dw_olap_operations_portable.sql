-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 1/4: OLAP Operations - Roll-up, Drill-down, Slice, Dice, Pivot
-- The classic OLAP operations on a small sales cube (time x item x location)
-- written in plain SQL: roll-up climbs a hierarchy (city -> province, month ->
-- quarter) or drops a dimension, drill-down does the reverse, slice fixes one
-- dimension value, dice selects a sub-cube, pivot rotates rows into columns
-- (CASE and the SQL:2003 FILTER clause), plus a ROLLUP emulated with UNION ALL.
-- Dialect: standard SQL (portable: SQLite 3.30+ and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dw_olap_operations_portable.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS cube_sales;
-- A denormalised base cuboid (one row per month, item, city)
CREATE TABLE cube_sales (
    year INTEGER, quarter VARCHAR(2), month INTEGER,
    item_type VARCHAR(12), item VARCHAR(12),
    province VARCHAR(10), city VARCHAR(12),
    units INTEGER, revenue INTEGER
);
INSERT INTO cube_sales VALUES
 (2024,'Q1',1,'Computer','Laptop','Bagmati','Kathmandu',10,800),
 (2024,'Q1',2,'Computer','Laptop','Gandaki','Pokhara',4,320),
 (2024,'Q1',3,'Phone','Mobile','Bagmati','Lalitpur',20,500),
 (2024,'Q1',1,'Phone','Mobile','Bagmati','Kathmandu',30,750),
 (2024,'Q2',4,'Computer','Laptop','Bagmati','Kathmandu',7,560),
 (2024,'Q2',5,'Computer','Desktop','Gandaki','Pokhara',3,180),
 (2024,'Q2',6,'Phone','Mobile','Gandaki','Pokhara',25,625),
 (2024,'Q3',7,'Phone','Mobile','Bagmati','Lalitpur',18,450),
 (2024,'Q3',8,'Computer','Desktop','Bagmati','Kathmandu',5,300),
 (2024,'Q3',9,'Computer','Laptop','Gandaki','Pokhara',6,480),
 (2024,'Q4',10,'Phone','Mobile','Bagmati','Kathmandu',40,1000),
 (2024,'Q4',12,'Computer','Laptop','Bagmati','Lalitpur',9,720);

-- Base view: revenue by quarter, item_type, city
SELECT quarter, item_type, city, SUM(revenue) AS revenue
FROM cube_sales GROUP BY quarter, item_type, city ORDER BY 1, 2, 3;

-- ROLL-UP on location (city -> province)
SELECT quarter, item_type, province, SUM(revenue) AS revenue
FROM cube_sales GROUP BY quarter, item_type, province ORDER BY 1, 2, 3;

-- ROLL-UP by dimension reduction (drop location entirely)
SELECT quarter, item_type, SUM(revenue) AS revenue
FROM cube_sales GROUP BY quarter, item_type ORDER BY 1, 2;

-- DRILL-DOWN on time (quarter -> month) for one quarter
SELECT quarter, month, item_type, SUM(revenue) AS revenue
FROM cube_sales WHERE quarter = 'Q1'
GROUP BY quarter, month, item_type ORDER BY 2, 3;

-- DRILL-DOWN on item (item_type -> item)
SELECT item_type, item, SUM(units) AS units, SUM(revenue) AS revenue
FROM cube_sales GROUP BY item_type, item ORDER BY 1, 2;

-- SLICE: fix one dimension (time = Q1) -> a 2-D sub-cube item_type x city
SELECT item_type, city, SUM(revenue) AS revenue
FROM cube_sales WHERE quarter = 'Q1' GROUP BY item_type, city ORDER BY 1, 2;

-- DICE: select on two or more dimensions -> a smaller 3-D sub-cube
SELECT quarter, item_type, city, SUM(revenue) AS revenue
FROM cube_sales
WHERE quarter IN ('Q1', 'Q2') AND item_type IN ('Computer', 'Phone')
  AND city IN ('Kathmandu', 'Pokhara')
GROUP BY quarter, item_type, city ORDER BY 1, 2, 3;

-- PIVOT (rotate): quarters become columns - with CASE ...
SELECT item_type,
       SUM(CASE WHEN quarter = 'Q1' THEN revenue ELSE 0 END) AS q1,
       SUM(CASE WHEN quarter = 'Q2' THEN revenue ELSE 0 END) AS q2,
       SUM(CASE WHEN quarter = 'Q3' THEN revenue ELSE 0 END) AS q3,
       SUM(CASE WHEN quarter = 'Q4' THEN revenue ELSE 0 END) AS q4,
       SUM(revenue) AS total
FROM cube_sales GROUP BY item_type ORDER BY item_type;
-- ... or with FILTER (SQL:2003; SQLite 3.30+, PostgreSQL 9.4+); NULL = no sales
SELECT city,
       SUM(revenue) FILTER (WHERE item_type = 'Computer') AS computer,
       SUM(revenue) FILTER (WHERE item_type = 'Phone')    AS phone
FROM cube_sales GROUP BY city ORDER BY city;

-- ROLLUP(province, city) emulated with UNION ALL (portable; see
-- dw_grouping_sets_rollup_cube.sql for the native GROUP BY ROLLUP)
SELECT province, city, SUM(revenue) AS revenue, 0 AS lvl FROM cube_sales GROUP BY province, city
UNION ALL
SELECT province, '(all cities)', SUM(revenue), 1 FROM cube_sales GROUP BY province
UNION ALL
SELECT '(all)', '(all cities)', SUM(revenue), 2 FROM cube_sales
ORDER BY lvl, province, city;

-- Share of total (a typical OLAP computed measure)
SELECT province, SUM(revenue) AS revenue,
       ROUND(100.0 * SUM(revenue) / (SELECT SUM(revenue) FROM cube_sales), 1) AS pct_of_total
FROM cube_sales GROUP BY province ORDER BY province;

DROP TABLE cube_sales;
