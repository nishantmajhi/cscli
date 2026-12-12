-- Course: CSC475 Advanced Database
-- Unit 1: SQL and Advanced Features - Cursors
-- SQL-level cursors (DECLARE / FETCH / MOVE / CLOSE inside a transaction),
-- explicit PL/pgSQL cursors (OPEN-FETCH-EXIT WHEN NOT FOUND-CLOSE), cursors
-- with parameters, implicit FOR-loop cursors, and UPDATE ... WHERE CURRENT OF.
-- Dialect: PostgreSQL (PL/pgSQL)
-- Run: psql -d testdb -f adb_cursors.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS adb_cursor CASCADE;
CREATE SCHEMA adb_cursor;
SET search_path TO adb_cursor;

CREATE TABLE student (roll INTEGER PRIMARY KEY, name VARCHAR(20), marks INTEGER, grade CHAR(2));
INSERT INTO student (roll, name, marks) VALUES (1,'Anu',88),(2,'Bikash',72),(3,'Chandra',45),
  (4,'Diksha',91),(5,'Eklavya',63),(6,'Furba',38);

-- 1. SQL-level cursor: process a large result a few rows at a time
BEGIN;
DECLARE stud_cur SCROLL CURSOR FOR SELECT roll, name, marks FROM student ORDER BY roll;
FETCH 2 FROM stud_cur;          -- rows 1, 2
FETCH NEXT FROM stud_cur;       -- row 3
MOVE FORWARD 1 IN stud_cur;     -- skip row 4
FETCH NEXT FROM stud_cur;       -- row 5
FETCH PRIOR FROM stud_cur;      -- back to row 4 (needs SCROLL)
FETCH LAST FROM stud_cur;       -- row 6
CLOSE stud_cur;
COMMIT;

-- 2. Explicit cursor in PL/pgSQL: the classic OPEN / LOOP FETCH / CLOSE pattern
CREATE FUNCTION assign_grades() RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE
    cur CURSOR FOR SELECT roll, marks FROM student FOR UPDATE;
    v_roll  student.roll%TYPE;
    v_marks student.marks%TYPE;
    n INTEGER := 0;
BEGIN
    OPEN cur;
    LOOP
        FETCH cur INTO v_roll, v_marks;
        EXIT WHEN NOT FOUND;                 -- no more rows
        UPDATE student
        SET grade = CASE WHEN v_marks >= 90 THEN 'A+' WHEN v_marks >= 80 THEN 'A'
                         WHEN v_marks >= 70 THEN 'B+' WHEN v_marks >= 60 THEN 'B'
                         WHEN v_marks >= 50 THEN 'C'  WHEN v_marks >= 40 THEN 'D'
                         ELSE 'F' END
        WHERE CURRENT OF cur;                -- update the row the cursor is on
        n := n + 1;
    END LOOP;
    CLOSE cur;
    RETURN n;
END;
$$;
SELECT assign_grades() AS rows_graded;
SELECT * FROM student ORDER BY roll;

-- 3. Parameterized cursor
CREATE FUNCTION names_above(p_min INTEGER) RETURNS TEXT LANGUAGE plpgsql AS $$
DECLARE
    cur CURSOR (lim INTEGER) FOR SELECT name FROM student WHERE marks > lim ORDER BY marks DESC;
    r RECORD;
    result TEXT := '';
BEGIN
    OPEN cur(p_min);
    LOOP
        FETCH cur INTO r;
        EXIT WHEN NOT FOUND;
        result := result || r.name || ' ';
    END LOOP;
    CLOSE cur;
    RETURN trim(result);
END;
$$;
SELECT names_above(70) AS toppers;

-- 4. Implicit cursor: FOR rec IN query LOOP (opens, fetches and closes for you)
CREATE FUNCTION class_report() RETURNS SETOF TEXT LANGUAGE plpgsql AS $$
DECLARE
    rec RECORD;
    running INTEGER := 0;
BEGIN
    FOR rec IN SELECT name, marks FROM student ORDER BY marks DESC LOOP
        running := running + rec.marks;
        RETURN NEXT format('%-8s %3s  running total %s', rec.name, rec.marks, running);
    END LOOP;
END;
$$;
SELECT * FROM class_report();

-- 5. A function that returns an open cursor (refcursor) to the caller
CREATE FUNCTION failing_students() RETURNS refcursor LANGUAGE plpgsql AS $$
DECLARE
    c refcursor := 'fail_cur';
BEGIN
    OPEN c FOR SELECT roll, name, marks FROM student WHERE grade = 'F';
    RETURN c;
END;
$$;
BEGIN;
SELECT failing_students();
FETCH ALL FROM fail_cur;
COMMIT;

SET search_path TO public;
DROP SCHEMA adb_cursor CASCADE;
