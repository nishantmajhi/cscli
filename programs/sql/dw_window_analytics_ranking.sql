-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 4: Data Cube Technology / OLAP analytics with SQL window functions
-- Analytic queries a warehouse front end runs: ranking (RANK, DENSE_RANK,
-- ROW_NUMBER, top-N per group), running totals and moving averages over the
-- time dimension, period-over-period change (LAG), share of parent level,
-- and quartile bucketing (NTILE) for ABC analysis.
-- Dialect: standard SQL:2003 window functions (portable: SQLite 3.28+ and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dw_window_analytics_ranking.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS monthly_sales;
CREATE TABLE monthly_sales (month INTEGER, region VARCHAR(10), product VARCHAR(12), revenue INTEGER);
INSERT INTO monthly_sales VALUES
 (1,'East','Laptop',800),(1,'East','Mobile',750),(1,'West','Laptop',320),(1,'West','Mobile',400),
 (2,'East','Laptop',650),(2,'East','Mobile',900),(2,'West','Laptop',500),(2,'West','Mobile',380),
 (3,'East','Laptop',720),(3,'East','Mobile',880),(3,'West','Laptop',610),(3,'West','Mobile',610),
 (4,'East','Laptop',940),(4,'East','Mobile',700),(4,'West','Laptop',450),(4,'West','Mobile',520);

-- 1. Ranking products within each region by total revenue (ties shown)
SELECT region, product, SUM(revenue) AS revenue,
       RANK()       OVER (PARTITION BY region ORDER BY SUM(revenue) DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY SUM(revenue) DESC)                     AS overall_dense_rank
FROM monthly_sales GROUP BY region, product ORDER BY region, rnk;

-- 2. Top-1 region/product per month (ROW_NUMBER breaks ties deterministically)
SELECT month, region, product, revenue FROM (
    SELECT m.*, ROW_NUMBER() OVER (PARTITION BY month ORDER BY revenue DESC, region, product) AS rn
    FROM monthly_sales m) t
WHERE rn = 1 ORDER BY month;

-- 3. Running total (cumulative) and 3-month moving average per region
SELECT region, month, SUM(revenue) AS revenue,
       SUM(SUM(revenue)) OVER (PARTITION BY region ORDER BY month
                               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total,
       ROUND(AVG(SUM(revenue)) OVER (PARTITION BY region ORDER BY month
                               ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS moving_avg_3m
FROM monthly_sales GROUP BY region, month ORDER BY region, month;

-- 4. Month-over-month change with LAG
SELECT month, total, prev_total, total - prev_total AS change,
       ROUND(100.0 * (total - prev_total) / prev_total, 1) AS pct_change
FROM (SELECT month, SUM(revenue) AS total,
             LAG(SUM(revenue)) OVER (ORDER BY month) AS prev_total
      FROM monthly_sales GROUP BY month) t
ORDER BY month;

-- 5. Share of the parent level (product share within region, region share of total)
SELECT region, product, SUM(revenue) AS revenue,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (PARTITION BY region), 1) AS pct_of_region,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1)                    AS pct_of_total
FROM monthly_sales GROUP BY region, product ORDER BY region, product;

-- 6. ABC analysis: bucket the 16 cells into quartiles by revenue
SELECT month, region, product, revenue,
       NTILE(4) OVER (ORDER BY revenue DESC) AS quartile,
       CASE NTILE(4) OVER (ORDER BY revenue DESC) WHEN 1 THEN 'A' WHEN 2 THEN 'B' ELSE 'C' END AS abc_class
FROM monthly_sales ORDER BY revenue DESC, month, region, product;

-- 7. First/last value in a window: best month for each region
SELECT DISTINCT region,
       FIRST_VALUE(month) OVER (PARTITION BY region ORDER BY total DESC, month) AS best_month,
       FIRST_VALUE(total) OVER (PARTITION BY region ORDER BY total DESC, month) AS best_total
FROM (SELECT region, month, SUM(revenue) AS total FROM monthly_sales GROUP BY region, month) t
ORDER BY region;

DROP TABLE monthly_sales;
