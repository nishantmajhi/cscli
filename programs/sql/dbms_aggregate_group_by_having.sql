-- Course: CSC265 Database Management System
-- Unit 6: SQL - Complex Retrieval Queries (aggregate functions, grouping)
-- COUNT, SUM, AVG, MIN, MAX; GROUP BY one or more columns; HAVING versus
-- WHERE; COUNT(DISTINCT); aggregates over joins.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_aggregate_group_by_having.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS sale;
DROP TABLE IF EXISTS salesman;

CREATE TABLE salesman (
    sid    INTEGER PRIMARY KEY,
    name   VARCHAR(20),
    city   VARCHAR(20)
);

CREATE TABLE sale (
    sale_id  INTEGER PRIMARY KEY,
    sid      INTEGER REFERENCES salesman(sid),
    product  VARCHAR(20),
    qty      INTEGER,
    amount   NUMERIC(10,2),
    sale_date DATE
);

INSERT INTO salesman VALUES (1,'Prakash','Kathmandu'),(2,'Rita','Pokhara'),
                            (3,'Suman','Kathmandu'),(4,'Tara','Biratnagar');

INSERT INTO sale VALUES
 (1,1,'Laptop',2,180000,'2024-01-05'),(2,1,'Mouse',10,8000,'2024-01-07'),
 (3,2,'Laptop',1,95000,'2024-01-10'),(4,2,'Printer',3,45000,'2024-02-01'),
 (5,3,'Mouse',25,20000,'2024-02-03'),(6,3,'Laptop',3,270000,'2024-02-15'),
 (7,1,'Printer',1,15000,'2024-03-01'),(8,2,'Mouse',5,4000,'2024-03-09'),
 (9,3,'Printer',2,30000,'2024-03-20');

-- 1. Aggregates over the whole table (one result row)
SELECT COUNT(*) AS num_sales, SUM(amount) AS total, AVG(amount) AS average,
       MIN(amount) AS smallest, MAX(amount) AS largest
FROM sale;

-- 2. COUNT(DISTINCT col)
SELECT COUNT(DISTINCT product) AS different_products FROM sale;

-- 3. GROUP BY: one result row per group
SELECT product, COUNT(*) AS times_sold, SUM(qty) AS units, SUM(amount) AS revenue
FROM sale
GROUP BY product
ORDER BY revenue DESC;

-- 4. GROUP BY several columns
SELECT sid, product, SUM(amount) AS revenue
FROM sale
GROUP BY sid, product
ORDER BY sid, product;

-- 5. WHERE filters rows BEFORE grouping; HAVING filters groups AFTER
--    Products whose revenue from sales above 10000 exceeds 100000:
SELECT product, SUM(amount) AS big_revenue
FROM sale
WHERE amount > 10000
GROUP BY product
HAVING SUM(amount) > 100000;

-- 6. HAVING with COUNT: salesmen with at least 3 sales
SELECT sid, COUNT(*) AS n FROM sale GROUP BY sid HAVING COUNT(*) >= 3;

-- 7. Aggregation over a join: revenue per city
SELECT m.city, COUNT(s.sale_id) AS num_sales, SUM(s.amount) AS revenue
FROM salesman m JOIN sale s ON m.sid = s.sid
GROUP BY m.city;

-- 8. LEFT JOIN + COUNT(column) to include salesmen with no sales (Tara: 0)
SELECT m.name, COUNT(s.sale_id) AS num_sales, COALESCE(SUM(s.amount), 0) AS revenue
FROM salesman m LEFT JOIN sale s ON m.sid = s.sid
GROUP BY m.sid, m.name
ORDER BY revenue DESC;

-- 9. Grouping by an expression: monthly revenue (first 7 chars of the date)
SELECT SUBSTR(CAST(sale_date AS VARCHAR(10)), 1, 7) AS month, SUM(amount) AS revenue
FROM sale
GROUP BY SUBSTR(CAST(sale_date AS VARCHAR(10)), 1, 7)
ORDER BY month;

-- 10. Comparing a group to an overall aggregate (subquery in HAVING):
--     salesmen whose total is above the average total per salesman
SELECT sid, SUM(amount) AS total
FROM sale
GROUP BY sid
HAVING SUM(amount) > (SELECT AVG(t) FROM (SELECT SUM(amount) AS t
                                          FROM sale GROUP BY sid) AS per_salesman);

-- Rule to remember: every non-aggregated column in SELECT must appear in GROUP BY.
