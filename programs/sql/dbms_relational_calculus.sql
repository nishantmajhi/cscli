-- Course: CSC265 Database Management System
-- Unit 5: The Tuple Relational Calculus and the Domain Relational Calculus
-- Calculus expressions (in comments) translated to SQL: the existential
-- quantifier becomes EXISTS, the universal quantifier becomes NOT EXISTS ... NOT.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_relational_calculus.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS sailor;
DROP TABLE IF EXISTS boat;
DROP TABLE IF EXISTS reserves;

CREATE TABLE sailor   (sid INTEGER PRIMARY KEY, sname VARCHAR(15), rating INTEGER, age NUMERIC(4,1));
CREATE TABLE boat     (bid INTEGER PRIMARY KEY, bname VARCHAR(15), color VARCHAR(10));
CREATE TABLE reserves (sid INTEGER, bid INTEGER, day DATE, PRIMARY KEY (sid, bid, day));

INSERT INTO sailor VALUES (22,'Dustin',7,45),(29,'Brutus',1,33),(31,'Lubber',8,55.5),
  (32,'Andy',8,25.5),(58,'Rusty',10,35),(64,'Horatio',7,35),(71,'Zorba',10,16),
  (74,'Horatio',9,35),(85,'Art',3,25.5),(95,'Bob',3,63.5);
INSERT INTO boat VALUES (101,'Interlake','blue'),(102,'Interlake','red'),
  (103,'Clipper','green'),(104,'Marine','red');
INSERT INTO reserves VALUES (22,101,'2024-10-10'),(22,102,'2024-10-10'),
  (22,103,'2024-10-08'),(22,104,'2024-10-07'),(31,102,'2024-11-10'),
  (31,103,'2024-11-06'),(31,104,'2024-11-12'),(64,101,'2024-09-05'),
  (64,102,'2024-09-08'),(74,103,'2024-09-08');

-- Q1 (TRC): { s | sailor(s) AND s.rating > 7 }
SELECT s.* FROM sailor s WHERE s.rating > 7;

-- Q2 (TRC): { s.sname | sailor(s) AND (EXISTS r)(reserves(r) AND r.sid = s.sid AND r.bid = 103) }
SELECT s.sname FROM sailor s
WHERE EXISTS (SELECT * FROM reserves r WHERE r.sid = s.sid AND r.bid = 103);

-- Q3 (TRC): names of sailors who reserved a red boat
-- { s.sname | sailor(s) AND (EXISTS r)(EXISTS b)(reserves(r) AND boat(b)
--             AND r.sid = s.sid AND r.bid = b.bid AND b.color = 'red') }
SELECT s.sname FROM sailor s
WHERE EXISTS (SELECT * FROM reserves r, boat b
              WHERE r.sid = s.sid AND r.bid = b.bid AND b.color = 'red');

-- Q4 (TRC, universal quantifier): sailors who reserved ALL boats
-- { s | sailor(s) AND (FORALL b)(boat(b) -> (EXISTS r)(reserves(r)
--                    AND r.sid = s.sid AND r.bid = b.bid)) }
-- FORALL x P(x)  ==  NOT EXISTS x (NOT P(x))
SELECT s.sname FROM sailor s
WHERE NOT EXISTS (
    SELECT * FROM boat b
    WHERE NOT EXISTS (SELECT * FROM reserves r
                      WHERE r.sid = s.sid AND r.bid = b.bid));

-- Q5 (TRC): sailors who reserved all RED boats
-- (FORALL b)(NOT boat(b) OR b.color <> 'red' OR (EXISTS r)(...))
SELECT s.sname FROM sailor s
WHERE NOT EXISTS (
    SELECT * FROM boat b
    WHERE b.color = 'red'
      AND NOT EXISTS (SELECT * FROM reserves r
                      WHERE r.sid = s.sid AND r.bid = b.bid));

-- Q6 (DRC): { <N> | (EXISTS I, T, A)(<I, N, T, A> IN sailor AND T > 7
--                    AND (EXISTS B, D)(<I, B, D> IN reserves AND B = 103)) }
-- In DRC each variable ranges over a column value (domain), not a whole tuple.
SELECT DISTINCT s.sname FROM sailor s, reserves r
WHERE s.rating > 7 AND s.sid = r.sid AND r.bid = 103;

-- Q7 (DRC): { <I, N, T, A> | <I, N, T, A> IN sailor AND
--             NOT (EXISTS B, D)(<I, B, D> IN reserves) }  -- sailors with no reservation
SELECT * FROM sailor s
WHERE NOT EXISTS (SELECT * FROM reserves r WHERE r.sid = s.sid);

-- Q8 (safety): { t | NOT sailor(t) } is UNSAFE (infinite answer) and has no
-- SQL equivalent; every SQL query ranges only over finite stored tables.
