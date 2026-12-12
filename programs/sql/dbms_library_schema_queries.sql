-- Course: CSC265 Database Management System
-- Unit 6: SQL - a LIBRARY management database (lab exercise)
-- Tables for books, authors (M:N), members, copies and loans; views and
-- queries for availability, overdue and late loans, and borrowing statistics.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL; dates kept as
--          'YYYY-MM-DD' text so the same comparisons work in both)
-- Run: sqlite3 -header -column :memory: < dbms_library_schema_queries.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP VIEW IF EXISTS available_copies;
DROP TABLE IF EXISTS loan;
DROP TABLE IF EXISTS copy;
DROP TABLE IF EXISTS book_author;
DROP TABLE IF EXISTS author;
DROP TABLE IF EXISTS book;
DROP TABLE IF EXISTS member;

CREATE TABLE book (
    book_id   INTEGER PRIMARY KEY,
    title     VARCHAR(60) NOT NULL,
    publisher VARCHAR(30),
    year      INTEGER CHECK (year > 1450),
    category  VARCHAR(20)
);
CREATE TABLE author (author_id INTEGER PRIMARY KEY, name VARCHAR(40) NOT NULL);
CREATE TABLE book_author (                  -- M:N between book and author
    book_id   INTEGER REFERENCES book(book_id) ON DELETE CASCADE,
    author_id INTEGER REFERENCES author(author_id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, author_id)
);
CREATE TABLE copy (                         -- physical copies of a book
    copy_id   INTEGER PRIMARY KEY,
    book_id   INTEGER NOT NULL REFERENCES book(book_id),
    shelf     VARCHAR(5)
);
CREATE TABLE member (
    member_id   INTEGER PRIMARY KEY,
    name        VARCHAR(30) NOT NULL,
    member_type VARCHAR(10) DEFAULT 'student' CHECK (member_type IN ('student','faculty')),
    joined      DATE
);
CREATE TABLE loan (
    loan_id     INTEGER PRIMARY KEY,
    copy_id     INTEGER NOT NULL REFERENCES copy(copy_id),
    member_id   INTEGER NOT NULL REFERENCES member(member_id),
    issue_date  DATE NOT NULL,
    due_date    DATE NOT NULL,
    return_date DATE,                       -- NULL = not yet returned
    CHECK (due_date > issue_date)
);

INSERT INTO book VALUES (1,'Fundamentals of Database Systems','Pearson',2016,'Database'),
 (2,'Database System Concepts','McGraw-Hill',2010,'Database'),
 (3,'Introduction to Algorithms','MIT Press',2009,'Algorithms'),
 (4,'Computer Networks','Pearson',2010,'Networks'),
 (5,'Operating System Concepts','Wiley',2012,'OS');
INSERT INTO author VALUES (1,'Ramez Elmasri'),(2,'Shamkant Navathe'),(3,'Abraham Silberschatz'),
 (4,'Henry Korth'),(5,'S. Sudarshan'),(6,'Thomas Cormen'),(7,'Andrew Tanenbaum'),(8,'Peter Galvin');
INSERT INTO book_author VALUES (1,1),(1,2),(2,3),(2,4),(2,5),(3,6),(4,7),(5,3),(5,8);
INSERT INTO copy VALUES (101,1,'A1'),(102,1,'A1'),(103,2,'A2'),(104,3,'B1'),
                        (105,3,'B1'),(106,4,'C1'),(107,5,'C2');
INSERT INTO member VALUES (1,'Aarati','student','2023-01-10'),(2,'Bhupendra','faculty','2020-07-01'),
 (3,'Chetana','student','2024-02-15'),(4,'Dinesh','student','2024-03-01');
INSERT INTO loan VALUES
 (1,101,1,'2024-05-01','2024-05-15','2024-05-14'),
 (2,104,1,'2024-05-20','2024-06-03','2024-06-10'),
 (3,103,2,'2024-06-01','2024-07-01',NULL),
 (4,106,3,'2024-06-05','2024-06-19',NULL),
 (5,102,3,'2024-06-10','2024-06-24','2024-06-20'),
 (6,107,1,'2024-06-15','2024-06-29',NULL),
 (7,105,2,'2024-04-01','2024-05-01','2024-04-25');

-- A view: copies that are not currently on loan
CREATE VIEW available_copies AS
    SELECT c.copy_id, b.title, c.shelf
    FROM copy c JOIN book b ON b.book_id = c.book_id
    WHERE NOT EXISTS (SELECT 1 FROM loan l
                      WHERE l.copy_id = c.copy_id AND l.return_date IS NULL);

-- 1. Books with all their authors (string aggregation differs per DBMS:
--    SQLite group_concat / PostgreSQL string_agg), so list one row per author
SELECT b.title, a.name AS author
FROM book b JOIN book_author ba ON ba.book_id = b.book_id
JOIN author a ON a.author_id = ba.author_id ORDER BY b.title, a.name;

-- 2. Copies available right now
SELECT * FROM available_copies ORDER BY copy_id;

-- 3. Books currently issued and who has them
SELECT m.name, b.title, l.issue_date, l.due_date
FROM loan l JOIN member m ON m.member_id = l.member_id
JOIN copy c ON c.copy_id = l.copy_id JOIN book b ON b.book_id = c.book_id
WHERE l.return_date IS NULL ORDER BY l.due_date;

-- 4. Overdue loans as of 2024-06-25 (not returned and past due date)
SELECT l.loan_id, m.name, l.due_date
FROM loan l JOIN member m ON m.member_id = l.member_id
WHERE l.return_date IS NULL AND l.due_date < '2024-06-25';

-- 5. Late returns (returned after the due date)
SELECT l.loan_id, m.name, l.due_date, l.return_date
FROM loan l JOIN member m ON m.member_id = l.member_id
WHERE l.return_date > l.due_date;

-- 6. Number of loans per member, including members who never borrowed
SELECT m.name, COUNT(l.loan_id) AS loans
FROM member m LEFT JOIN loan l ON l.member_id = m.member_id
GROUP BY m.member_id, m.name ORDER BY loans DESC, m.name;

-- 7. Most borrowed book(s)
SELECT b.title, COUNT(*) AS times_borrowed
FROM loan l JOIN copy c ON c.copy_id = l.copy_id JOIN book b ON b.book_id = c.book_id
GROUP BY b.book_id, b.title
HAVING COUNT(*) = (SELECT MAX(cnt) FROM (SELECT COUNT(*) AS cnt FROM loan l2
                   JOIN copy c2 ON c2.copy_id = l2.copy_id GROUP BY c2.book_id) AS t);

-- 8. Books never borrowed
SELECT title FROM book b
WHERE NOT EXISTS (SELECT 1 FROM copy c JOIN loan l ON l.copy_id = c.copy_id
                  WHERE c.book_id = b.book_id);

-- 9. Authors who wrote more than one book in the library
SELECT a.name, COUNT(*) AS books FROM author a
JOIN book_author ba ON ba.author_id = a.author_id
GROUP BY a.author_id, a.name HAVING COUNT(*) > 1;

-- 10. Members who have borrowed at least one Database book
SELECT DISTINCT m.name FROM member m
JOIN loan l ON l.member_id = m.member_id JOIN copy c ON c.copy_id = l.copy_id
JOIN book b ON b.book_id = c.book_id WHERE b.category = 'Database';

-- 11. Issue a book (transaction): only if the copy is available
BEGIN;
INSERT INTO loan (loan_id, copy_id, member_id, issue_date, due_date)
SELECT 8, 104, 4, '2024-06-25', '2024-07-09'
WHERE EXISTS (SELECT 1 FROM available_copies WHERE copy_id = 104);
COMMIT;
-- 12. Return a book
UPDATE loan SET return_date = '2024-06-26' WHERE loan_id = 4;
SELECT * FROM available_copies ORDER BY copy_id;

-- 13. Copies per shelf and how many are out
SELECT c.shelf, COUNT(*) AS copies,
       SUM(CASE WHEN EXISTS (SELECT 1 FROM loan l WHERE l.copy_id = c.copy_id
                             AND l.return_date IS NULL) THEN 1 ELSE 0 END) AS on_loan
FROM copy c GROUP BY c.shelf ORDER BY c.shelf;
