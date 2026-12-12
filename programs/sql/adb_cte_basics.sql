-- Course: CSC475 Advanced Database
-- Unit 1: SQL and Advanced Features - Common Table Expressions (WITH clause)
-- Non-recursive CTEs: naming a subquery, using several CTEs that build on
-- each other, reusing a CTE twice, and CTEs with data-modifying statements.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < adb_cte_basics.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customer;

CREATE TABLE customer (cid INTEGER PRIMARY KEY, name VARCHAR(20), city VARCHAR(15));
CREATE TABLE orders (oid INTEGER PRIMARY KEY, cid INTEGER REFERENCES customer(cid),
                     order_date DATE, amount NUMERIC(10,2));

INSERT INTO customer VALUES (1,'Abhishek','Kathmandu'),(2,'Bandana','Pokhara'),
  (3,'Chiranjibi','Kathmandu'),(4,'Durga','Butwal'),(5,'Elisha','Pokhara');
INSERT INTO orders VALUES (1,1,'2024-01-03',1200),(2,1,'2024-01-20',800),(3,2,'2024-01-25',5000),
  (4,3,'2024-02-02',300),(5,3,'2024-02-10',450),(6,3,'2024-02-28',2500),(7,4,'2024-03-05',700),
  (8,2,'2024-03-07',1500),(9,1,'2024-03-15',3000);

-- 1. A single CTE: total spending per customer, then filter on it
WITH spending AS (
    SELECT cid, SUM(amount) AS total, COUNT(*) AS num_orders
    FROM orders GROUP BY cid
)
SELECT c.name, s.total, s.num_orders
FROM customer c JOIN spending s ON s.cid = c.cid
WHERE s.total > 2000
ORDER BY s.total DESC;

-- 2. Several CTEs, each using the previous ones (reads top to bottom
--    instead of nested subqueries inside out)
WITH spending AS (
    SELECT cid, SUM(amount) AS total FROM orders GROUP BY cid
),
city_total AS (
    SELECT c.city, SUM(s.total) AS city_spending
    FROM customer c JOIN spending s ON s.cid = c.cid
    GROUP BY c.city
),
overall AS (
    SELECT SUM(city_spending) AS grand_total FROM city_total
)
SELECT ct.city, ct.city_spending,
       ROUND(100.0 * ct.city_spending / o.grand_total, 1) AS percent_of_total
FROM city_total ct CROSS JOIN overall o
ORDER BY ct.city_spending DESC;

-- 3. The same CTE referenced twice: customers who spent above average
WITH spending AS (
    SELECT cid, SUM(amount) AS total FROM orders GROUP BY cid
)
SELECT c.name, s.total
FROM spending s JOIN customer c ON c.cid = s.cid
WHERE s.total > (SELECT AVG(total) FROM spending);

-- 4. Monthly report with a CTE for the month key
WITH monthly AS (
    SELECT SUBSTR(CAST(order_date AS VARCHAR(10)), 1, 7) AS month, amount FROM orders
)
SELECT month, COUNT(*) AS orders, SUM(amount) AS revenue, MAX(amount) AS biggest
FROM monthly GROUP BY month ORDER BY month;

-- 5. Customers with no orders, using a CTE of "active" customer ids
WITH active AS (SELECT DISTINCT cid FROM orders)
SELECT name FROM customer WHERE cid NOT IN (SELECT cid FROM active);

-- 6. A CTE feeding a DELETE (SQLite and PostgreSQL both allow WITH before DELETE)
WITH small_orders AS (SELECT oid FROM orders WHERE amount < 500)
DELETE FROM orders WHERE oid IN (SELECT oid FROM small_orders);
SELECT COUNT(*) AS orders_left FROM orders;

-- PostgreSQL extra (not in SQLite): data-modifying CTEs with RETURNING, e.g.
--   WITH moved AS (DELETE FROM orders WHERE order_date < '2024-02-01' RETURNING *)
--   INSERT INTO orders_archive SELECT * FROM moved;
-- Recursive CTEs are in adb_recursive_queries.sql.
