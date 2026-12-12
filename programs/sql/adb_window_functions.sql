-- Course: CSC475 Advanced Database
-- Unit 1: SQL and Advanced Features - Window (Analytic) Functions
-- OVER (PARTITION BY ... ORDER BY ...): ROW_NUMBER, RANK, DENSE_RANK, NTILE,
-- PERCENT_RANK, LAG/LEAD, FIRST_VALUE/LAST_VALUE, running totals, moving
-- averages with frames, share of a group total, and top-N per group.
-- Dialect: standard SQL:2003 (portable: SQLite >= 3.25 and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < adb_window_functions.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS sales;
CREATE TABLE sales (
    region  VARCHAR(10),
    month   INTEGER,
    rep     VARCHAR(10),
    amount  INTEGER
);
INSERT INTO sales VALUES
 ('East',1,'Anil',500),('East',2,'Anil',700),('East',3,'Anil',650),
 ('East',1,'Bina',800),('East',2,'Bina',700),('East',3,'Bina',900),
 ('West',1,'Chet',400),('West',2,'Chet',450),('West',3,'Chet',300),
 ('West',1,'Diya',600),('West',2,'Diya',600),('West',3,'Diya',750);

-- 1. Aggregate as a window: every row keeps its detail AND sees the group total
SELECT region, rep, month, amount,
       SUM(amount) OVER (PARTITION BY region) AS region_total,
       ROUND(100.0 * amount / SUM(amount) OVER (PARTITION BY region), 1) AS pct_of_region
FROM sales ORDER BY region, rep, month;

-- 2. Ranking functions: differences show up on ties (700, 700 in East)
SELECT region, rep, month, amount,
       ROW_NUMBER() OVER (PARTITION BY region ORDER BY amount DESC) AS row_num,
       RANK()       OVER (PARTITION BY region ORDER BY amount DESC) AS rnk,
       DENSE_RANK() OVER (PARTITION BY region ORDER BY amount DESC) AS dense_rnk,
       NTILE(3)     OVER (PARTITION BY region ORDER BY amount DESC) AS tercile
FROM sales ORDER BY region, amount DESC;

-- 3. Top-2 sales per region (window function in a subquery, filter outside)
SELECT region, rep, month, amount FROM (
    SELECT s.*, ROW_NUMBER() OVER (PARTITION BY region ORDER BY amount DESC) AS rn
    FROM sales s
) t WHERE rn <= 2 ORDER BY region, rn;

-- 4. Running total per rep (default frame: from partition start to current row)
SELECT rep, month, amount,
       SUM(amount) OVER (PARTITION BY rep ORDER BY month) AS running_total
FROM sales ORDER BY rep, month;

-- 5. LAG / LEAD: compare with the previous / next month
SELECT rep, month, amount,
       LAG(amount)  OVER (PARTITION BY rep ORDER BY month) AS prev_month,
       amount - LAG(amount) OVER (PARTITION BY rep ORDER BY month) AS change,
       LEAD(amount, 1, 0) OVER (PARTITION BY rep ORDER BY month) AS next_month_or_0
FROM sales ORDER BY rep, month;

-- 6. Moving average over a 2-row frame (current and previous row)
SELECT rep, month, amount,
       AVG(amount) OVER (PARTITION BY rep ORDER BY month
                         ROWS BETWEEN 1 PRECEDING AND CURRENT ROW) AS moving_avg_2
FROM sales ORDER BY rep, month;

-- 7. FIRST_VALUE / LAST_VALUE (LAST_VALUE needs the full frame!)
SELECT rep, month, amount,
       FIRST_VALUE(amount) OVER w AS first_month,
       LAST_VALUE(amount)  OVER (PARTITION BY rep ORDER BY month
                                 ROWS BETWEEN UNBOUNDED PRECEDING
                                 AND UNBOUNDED FOLLOWING) AS last_month
FROM sales
WINDOW w AS (PARTITION BY rep ORDER BY month)
ORDER BY rep, month;

-- 8. Monthly company total and each month's rank (window over an aggregate)
SELECT month, SUM(amount) AS total,
       RANK() OVER (ORDER BY SUM(amount) DESC) AS month_rank,
       SUM(SUM(amount)) OVER (ORDER BY month) AS cumulative
FROM sales GROUP BY month ORDER BY month;

-- 9. PERCENT_RANK and CUME_DIST over all rows
SELECT rep, month, amount,
       ROUND(CAST(PERCENT_RANK() OVER (ORDER BY amount) AS NUMERIC), 2) AS pct_rank,
       ROUND(CAST(CUME_DIST() OVER (ORDER BY amount) AS NUMERIC), 2) AS cume_dist
FROM sales ORDER BY amount;
