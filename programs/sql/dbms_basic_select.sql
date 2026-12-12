-- Course: CSC265 Database Management System
-- Unit 6: SQL - Basic Retrieval Queries
-- SELECT-FROM-WHERE with projection, aliases, arithmetic, DISTINCT, ORDER BY,
-- comparison/logical operators, LIKE, BETWEEN, IN and LIMIT.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_basic_select.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS book;

CREATE TABLE book (
    isbn       VARCHAR(13) PRIMARY KEY,
    title      VARCHAR(60) NOT NULL,
    author     VARCHAR(40),
    publisher  VARCHAR(30),
    pub_year   INTEGER,
    price      NUMERIC(8,2),
    category   VARCHAR(20)
);

INSERT INTO book VALUES
 ('9780133970777', 'Fundamentals of Database Systems', 'Elmasri',     'Pearson',      2016, 1450.00, 'Database'),
 ('9780073523323', 'Database System Concepts',         'Silberschatz','McGraw-Hill',  2010, 1200.00, 'Database'),
 ('9780262033848', 'Introduction to Algorithms',       'Cormen',      'MIT Press',    2009, 1800.00, 'Algorithms'),
 ('9780131103627', 'The C Programming Language',       'Kernighan',   'Prentice Hall',1988,  650.00, 'Programming'),
 ('9780132350884', 'Clean Code',                       'Martin',      'Prentice Hall',2008,  900.00, 'Programming'),
 ('9780072465631', 'Database Management Systems',      'Ramakrishnan','McGraw-Hill',  2002, 1100.00, 'Database'),
 ('9780136042594', 'Artificial Intelligence',          'Russell',     'Pearson',      2009, 1650.00, 'AI'),
 ('9781118063330', 'Operating System Concepts',        'Silberschatz','Wiley',        2012, 1300.00, 'OS');

-- 1. All columns, all rows
SELECT * FROM book;

-- 2. Projection: only some columns, with column aliases
SELECT title AS book_title, author AS written_by FROM book;

-- 3. Arithmetic in the select list: price with 13% VAT
SELECT title, price, price * 1.13 AS price_with_vat FROM book;

-- 4. DISTINCT removes duplicate rows from the result
SELECT DISTINCT publisher FROM book;
SELECT DISTINCT category, publisher FROM book ORDER BY category;

-- 5. WHERE with comparison and logical operators
SELECT title, price FROM book WHERE price > 1200 AND category = 'Database';
SELECT title, pub_year FROM book WHERE pub_year < 2000 OR category = 'AI';
SELECT title FROM book WHERE NOT (category = 'Database');

-- 6. BETWEEN (inclusive range)
SELECT title, pub_year FROM book WHERE pub_year BETWEEN 2008 AND 2010;

-- 7. IN (membership in a list) and NOT IN
SELECT title, publisher FROM book WHERE publisher IN ('Pearson', 'Wiley');
SELECT title, category FROM book WHERE category NOT IN ('Database', 'Programming');

-- 8. LIKE pattern matching:  %  = any sequence,  _ = exactly one character
SELECT title FROM book WHERE title LIKE 'Database%';     -- starts with
SELECT title FROM book WHERE title LIKE '%Concepts';     -- ends with
SELECT title FROM book WHERE title LIKE '%ing%';         -- contains
SELECT author FROM book WHERE author LIKE '_a%';         -- 2nd letter is 'a'

-- 9. ORDER BY: ascending is the default; DESC for descending; several keys
SELECT title, price FROM book ORDER BY price DESC;
SELECT category, title, price FROM book ORDER BY category ASC, price DESC;

-- 10. ORDER BY a column position or alias
SELECT title, price * 1.13 AS vat_price FROM book ORDER BY vat_price;

-- 11. LIMIT / OFFSET: top-3 most expensive, then the next 3
--     (standard SQL: FETCH FIRST 3 ROWS ONLY; Oracle 12c+ uses the same)
SELECT title, price FROM book ORDER BY price DESC LIMIT 3;
SELECT title, price FROM book ORDER BY price DESC LIMIT 3 OFFSET 3;
