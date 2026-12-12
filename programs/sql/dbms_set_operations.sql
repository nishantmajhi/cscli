-- Course: CSC265 Database Management System
-- Unit 5/6: Set operations in relational algebra and SQL
-- UNION, UNION ALL, INTERSECT and EXCEPT (MINUS in Oracle); the operands must
-- be union-compatible (same number of columns with compatible types).
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_set_operations.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS depositor;
DROP TABLE IF EXISTS borrower;

CREATE TABLE depositor (customer VARCHAR(20), account_no INTEGER);
CREATE TABLE borrower  (customer VARCHAR(20), loan_no    INTEGER);

INSERT INTO depositor VALUES ('Hari',101),('Gita',102),('Shyam',103),('Hari',104),('Maya',105);
INSERT INTO borrower  VALUES ('Gita',201),('Ramesh',202),('Hari',203),('Kamal',204);

-- 1. UNION: customers with an account OR a loan (duplicates removed)
SELECT customer FROM depositor
UNION
SELECT customer FROM borrower
ORDER BY customer;

-- 2. UNION ALL keeps duplicates (Hari appears 3 times)
SELECT customer FROM depositor
UNION ALL
SELECT customer FROM borrower
ORDER BY customer;

-- 3. INTERSECT: customers with both an account AND a loan
SELECT customer FROM depositor
INTERSECT
SELECT customer FROM borrower;

-- 4. EXCEPT (set difference): customers with an account but NO loan
--    Oracle spells this MINUS.
SELECT customer FROM depositor
EXCEPT
SELECT customer FROM borrower
ORDER BY customer;

-- 5. Difference in the other direction gives a different answer
SELECT customer FROM borrower
EXCEPT
SELECT customer FROM depositor
ORDER BY customer;

-- 6. Union of different tables with a constant column to label the source
SELECT customer, 'account' AS kind, account_no AS number FROM depositor
UNION
SELECT customer, 'loan',  loan_no FROM borrower
ORDER BY customer, kind;

-- 7. INTERSECT and EXCEPT written with IN / NOT IN (same result)
SELECT DISTINCT customer FROM depositor
WHERE customer IN (SELECT customer FROM borrower);
SELECT DISTINCT customer FROM depositor
WHERE customer NOT IN (SELECT customer FROM borrower)
ORDER BY customer;

-- 8. Symmetric difference: (A - B) UNION (B - A)
SELECT customer FROM (SELECT customer FROM depositor
                      EXCEPT SELECT customer FROM borrower) AS a_minus_b
UNION
SELECT customer FROM (SELECT customer FROM borrower
                      EXCEPT SELECT customer FROM depositor) AS b_minus_a
ORDER BY customer;
