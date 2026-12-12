-- Course: CSC265 Database Management System
-- Unit 6: SQL - INSERT, DELETE, and UPDATE Statements
-- Data Manipulation Language: single/multi-row INSERT, INSERT ... SELECT,
-- UPDATE with expressions and subqueries, DELETE with conditions.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_dml_insert_update_delete.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS alumni;
DROP TABLE IF EXISTS student;

CREATE TABLE student (
    roll_no   INTEGER PRIMARY KEY,
    name      VARCHAR(30) NOT NULL,
    program   VARCHAR(10),
    semester  INTEGER,
    gpa       NUMERIC(3,2)
);

-- 1. INSERT with values for every column, in table order
INSERT INTO student VALUES (1, 'Anil', 'CSIT', 4, 3.20);

-- 2. INSERT naming the columns (omitted columns become NULL / DEFAULT)
INSERT INTO student (roll_no, name, program) VALUES (2, 'Binita', 'CSIT');

-- 3. Multi-row INSERT
INSERT INTO student (roll_no, name, program, semester, gpa) VALUES
    (3, 'Chirag', 'BIT',  4, 2.85),
    (4, 'Deepa',  'CSIT', 8, 3.75),
    (5, 'Esha',   'BCA',  8, 3.10),
    (6, 'Firoj',  'CSIT', 8, 2.40);

SELECT * FROM student;

-- 4. INSERT ... SELECT copies rows from a query into another table
CREATE TABLE alumni (
    roll_no INTEGER PRIMARY KEY,
    name    VARCHAR(30),
    gpa     NUMERIC(3,2)
);
INSERT INTO alumni (roll_no, name, gpa)
    SELECT roll_no, name, gpa FROM student WHERE semester = 8;

SELECT * FROM alumni;

-- 5. UPDATE a single row
UPDATE student SET semester = 4, gpa = 3.00 WHERE roll_no = 2;

-- 6. UPDATE several columns of many rows using an expression
--    (everyone in semester 4 moves to semester 5)
UPDATE student SET semester = semester + 1 WHERE semester = 4;

-- 7. UPDATE with CASE: different change for different rows
UPDATE student
SET gpa = CASE
            WHEN gpa < 2.50 THEN gpa + 0.10   -- grace marks
            ELSE gpa
          END;

-- 8. UPDATE using a subquery: give the top scorer a note in program
UPDATE student SET program = program || '*'
WHERE gpa = (SELECT MAX(gpa) FROM student);

SELECT * FROM student ORDER BY roll_no;

-- 9. DELETE rows matching a condition
DELETE FROM student WHERE gpa < 2.60;

-- 10. DELETE using a subquery: remove students who are already alumni
DELETE FROM student WHERE roll_no IN (SELECT roll_no FROM alumni);

SELECT * FROM student ORDER BY roll_no;

-- 11. DELETE without WHERE empties the table (the table itself remains)
DELETE FROM alumni;
SELECT COUNT(*) AS alumni_left FROM alumni;
