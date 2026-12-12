-- Course: CSC265 Database Management System
-- Unit 6: SQL - Basic Retrieval Queries (expressions in queries)
-- String functions, numeric functions, CAST, CASE expressions (simple and
-- searched) and string concatenation, as used in everyday lab queries.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_scalar_functions_case.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS result;
CREATE TABLE result (
    roll_no INTEGER PRIMARY KEY,
    name    VARCHAR(30),
    email   VARCHAR(40),
    marks   NUMERIC(5,2)
);
INSERT INTO result VALUES (1,'  ram bahadur ','RAM@Gmail.com',78.456),
  (2,'Sita Kumari','sita@yahoo.com',91.2),(3,'hari prasad','hari@tu.edu.np',45.5),
  (4,'Gita','gita@tu.edu.np',32.75),(5,'Shyam Kumar','shyam@gmail.com',60);

-- 1. String functions
SELECT name,
       UPPER(name)            AS upper_name,
       LOWER(email)           AS lower_email,
       LENGTH(name)           AS len,
       TRIM(name)             AS trimmed,
       SUBSTR(TRIM(name), 1, 3) AS first3,
       REPLACE(email, '.com', '.np') AS replaced
FROM result;

-- 2. Concatenation with ||
SELECT roll_no || ' - ' || TRIM(name) AS label FROM result;

-- 3. Finding text: position of '@' and the domain part of the e-mail
--    (SQLite: INSTR; PostgreSQL: POSITION('@' IN email) or STRPOS)
--    Portable alternative using LIKE:
SELECT name, email FROM result WHERE LOWER(email) LIKE '%@gmail.com';

-- 4. Numeric functions
SELECT marks,
       ROUND(marks)        AS rounded,
       ROUND(marks, 1)     AS one_decimal,
       ABS(marks - 50)     AS distance_from_50,
       marks * 2 + 1       AS arithmetic,
       CAST(marks AS INTEGER) AS as_integer
FROM result;

-- 5. Integer vs decimal division (a common surprise)
SELECT 7 / 2 AS integer_division, 7.0 / 2 AS decimal_division, 7 % 2 AS remainder;

-- 6. Searched CASE: assign a division from marks
SELECT TRIM(name) AS name, marks,
       CASE
           WHEN marks >= 80 THEN 'Distinction'
           WHEN marks >= 60 THEN 'First Division'
           WHEN marks >= 45 THEN 'Second Division'
           WHEN marks >= 40 THEN 'Third Division'
           ELSE 'Fail'
       END AS division
FROM result
ORDER BY marks DESC;

-- 7. Simple CASE: decode a value
SELECT roll_no,
       CASE roll_no % 2 WHEN 0 THEN 'even roll' ELSE 'odd roll' END AS parity
FROM result;

-- 8. CASE inside an aggregate: counting by category in one pass
SELECT SUM(CASE WHEN marks >= 40 THEN 1 ELSE 0 END) AS passed,
       SUM(CASE WHEN marks <  40 THEN 1 ELSE 0 END) AS failed,
       ROUND(AVG(marks), 2) AS average
FROM result;

-- 9. CASE in ORDER BY: custom sort order (failed students first)
SELECT TRIM(name) AS name, marks FROM result
ORDER BY CASE WHEN marks < 40 THEN 0 ELSE 1 END, name;

-- 10. Clean up messy data with an UPDATE using functions
UPDATE result SET name = TRIM(name), email = LOWER(email);
SELECT * FROM result;
