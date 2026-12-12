-- Course: CSC265 Database Management System
-- Unit 6: SQL - Complex Retrieval Queries (nested queries)
-- Scalar subqueries, IN / NOT IN, EXISTS / NOT EXISTS, correlated subqueries,
-- subqueries in FROM (derived tables) and in the SELECT list.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_subqueries.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS enrolls;
DROP TABLE IF EXISTS course;
DROP TABLE IF EXISTS student;

CREATE TABLE student (
    sid    INTEGER PRIMARY KEY,
    name   VARCHAR(20),
    dept   VARCHAR(10),
    gpa    NUMERIC(3,2)
);
CREATE TABLE course (
    cid     VARCHAR(8) PRIMARY KEY,
    title   VARCHAR(30),
    credits INTEGER
);
CREATE TABLE enrolls (
    sid    INTEGER REFERENCES student(sid),
    cid    VARCHAR(8) REFERENCES course(cid),
    marks  INTEGER,
    PRIMARY KEY (sid, cid)
);

INSERT INTO student VALUES (1,'Aayush','CSIT',3.6),(2,'Bimala','CSIT',3.1),
  (3,'Chandan','BIT',2.9),(4,'Diya','BIT',3.8),(5,'Ekta','CSIT',2.5);
INSERT INTO course VALUES ('CSC265','DBMS',3),('CSC266','AI',3),
  ('CSC264','OS',3),('CSC262','Web',3);
INSERT INTO enrolls VALUES (1,'CSC265',85),(1,'CSC266',78),(1,'CSC264',90),
  (1,'CSC262',70),(2,'CSC265',65),(2,'CSC266',72),(3,'CSC265',55),
  (4,'CSC265',92),(4,'CSC264',88),(4,'CSC262',95),(4,'CSC266',80);

-- 1. Scalar subquery (returns one value): students above the average GPA
SELECT name, gpa FROM student
WHERE gpa > (SELECT AVG(gpa) FROM student);

-- 2. IN: students enrolled in DBMS
SELECT name FROM student
WHERE sid IN (SELECT sid FROM enrolls WHERE cid = 'CSC265');

-- 3. NOT IN: courses nobody from BIT takes
SELECT title FROM course
WHERE cid NOT IN (SELECT e.cid FROM enrolls e JOIN student s ON s.sid = e.sid
                  WHERE s.dept = 'BIT');

-- 4. EXISTS: students who have at least one enrollment
SELECT name FROM student s
WHERE EXISTS (SELECT 1 FROM enrolls e WHERE e.sid = s.sid);

-- 5. NOT EXISTS: students with no enrollment (Ekta)
SELECT name FROM student s
WHERE NOT EXISTS (SELECT 1 FROM enrolls e WHERE e.sid = s.sid);

-- 6. Correlated subquery: the inner query is re-evaluated for each outer row.
--    Students whose GPA is the highest in their own department
SELECT name, dept, gpa FROM student s1
WHERE gpa = (SELECT MAX(gpa) FROM student s2 WHERE s2.dept = s1.dept);

-- 7. Correlated: enrollments where the marks exceed that course's average
SELECT e.sid, e.cid, e.marks FROM enrolls e
WHERE e.marks > (SELECT AVG(e2.marks) FROM enrolls e2 WHERE e2.cid = e.cid)
ORDER BY e.cid;

-- 8. Division with double NOT EXISTS: students who take ALL courses
--    "there is no course that the student does not take"
SELECT name FROM student s
WHERE NOT EXISTS (
    SELECT * FROM course c
    WHERE NOT EXISTS (SELECT * FROM enrolls e
                      WHERE e.sid = s.sid AND e.cid = c.cid));

-- 9. Subquery in FROM (derived table): average marks per student, then filter
SELECT t.name, t.avg_marks
FROM (SELECT s.name, AVG(e.marks) AS avg_marks
      FROM student s JOIN enrolls e ON e.sid = s.sid
      GROUP BY s.sid, s.name) AS t
WHERE t.avg_marks >= 80;

-- 10. Subquery in the SELECT list: number of courses per student
SELECT name,
       (SELECT COUNT(*) FROM enrolls e WHERE e.sid = s.sid) AS num_courses
FROM student s
ORDER BY num_courses DESC;

-- 11. Comparison with a row from a subquery: student(s) with the top marks in DBMS
SELECT s.name, e.marks FROM student s JOIN enrolls e ON e.sid = s.sid
WHERE e.cid = 'CSC265'
  AND e.marks = (SELECT MAX(marks) FROM enrolls WHERE cid = 'CSC265');

-- 12. Subqueries in UPDATE / DELETE also work (see dbms_dml_insert_update_delete.sql).
--     ANY / ALL comparisons are shown in dbms_subquery_any_all.sql.
