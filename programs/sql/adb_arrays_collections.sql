-- Course: CSC475 Advanced Database
-- Unit 2: Object Database Concepts - Collection Types (arrays)
-- Array columns (the SQL collection type), array literals and constructors,
-- indexing and slicing, containment operators, UNNEST (flattening a
-- collection) and ARRAY_AGG (nesting), arrays of composite objects, GIN index.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f adb_arrays_collections.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_array CASCADE;
CREATE SCHEMA adb_array;
SET search_path TO adb_array;

CREATE TABLE student (
    sid      INTEGER PRIMARY KEY,
    name     VARCHAR(20),
    phones   TEXT[],               -- multivalued attribute stored in one column
    marks    INTEGER[],            -- ordered list
    hobbies  TEXT[] DEFAULT '{}'
);

INSERT INTO student VALUES
 (1, 'Anjali', ARRAY['9841000001','014400001'], ARRAY[78, 85, 92], '{music,chess}'),
 (2, 'Bishal', '{"9851000002"}',               '{65, 70, 58}',    '{football}'),
 (3, 'Chandni', ARRAY['9861000003'],            ARRAY[90, 95, 88], ARRAY['chess','reading','music']);

-- 1. Indexing (1-based) and slicing
SELECT name, phones[1] AS primary_phone, marks[2:3] AS last_two_marks FROM student;

-- 2. Size of a collection
SELECT name, cardinality(marks) AS n_marks, array_length(hobbies, 1) AS n_hobbies FROM student;

-- 3. Membership: value = ANY(array); containment @>; overlap &&
SELECT name FROM student WHERE 'chess' = ANY (hobbies);
SELECT name FROM student WHERE hobbies @> ARRAY['chess','music'];   -- has both
SELECT name FROM student WHERE hobbies && ARRAY['football','reading']; -- has either
SELECT name FROM student WHERE 60 > ALL (marks) OR 90 <= ALL (marks);

-- 4. Modifying collections
UPDATE student SET hobbies = array_append(hobbies, 'coding') WHERE sid = 2;
UPDATE student SET hobbies = array_remove(hobbies, 'music') WHERE sid = 1;
UPDATE student SET marks[4] = 81 WHERE sid = 1;          -- grow the array
SELECT sid, hobbies, marks FROM student ORDER BY sid;

-- 5. UNNEST: turn a collection into rows (like flattening a nested relation)
SELECT s.name, h.hobby FROM student s, unnest(s.hobbies) AS h(hobby) ORDER BY h.hobby;
-- Average of each student's marks via unnest
SELECT s.name, ROUND(AVG(m), 2) AS avg_mark
FROM student s CROSS JOIN LATERAL unnest(s.marks) AS m GROUP BY s.name ORDER BY avg_mark DESC;
-- WITH ORDINALITY gives the position of each element
SELECT s.name, t.pos, t.mark
FROM student s, unnest(s.marks) WITH ORDINALITY AS t(mark, pos) WHERE s.sid = 1;

-- 6. ARRAY_AGG: collect rows into a collection (nesting)
SELECT h.hobby, array_agg(s.name ORDER BY s.name) AS students
FROM student s, unnest(s.hobbies) AS h(hobby) GROUP BY h.hobby ORDER BY h.hobby;

-- 7. Array of composite objects: a nested table of courses inside a student
CREATE TYPE course_t AS (code VARCHAR(8), credits INTEGER);
CREATE TABLE enrolment (sid INTEGER PRIMARY KEY, courses course_t[]);
INSERT INTO enrolment VALUES
 (1, ARRAY[ROW('CSC475',3)::course_t, ROW('CSC480',3)::course_t]),
 (2, ARRAY[ROW('CSC410',3)::course_t]);
SELECT e.sid, c.code, c.credits FROM enrolment e, unnest(e.courses) AS c;
SELECT sid, (SELECT SUM(c.credits) FROM unnest(courses) AS c) AS total_credits FROM enrolment;

-- 8. Multidimensional array (matrix)
SELECT ARRAY[[1,2,3],[4,5,6]] AS matrix, (ARRAY[[1,2,3],[4,5,6]])[2][3] AS element_2_3;

-- 9. A GIN index makes @>, <@ and && searches fast on large tables
CREATE INDEX idx_student_hobbies ON student USING gin (hobbies);
EXPLAIN SELECT name FROM student WHERE hobbies @> ARRAY['chess'];

-- 10. Array <-> string conversion
SELECT array_to_string(phones, ' / ') AS phone_list,
       string_to_array('a,b,c', ',') AS from_string FROM student WHERE sid = 1;

SET search_path TO public;
DROP SCHEMA adb_array CASCADE;
