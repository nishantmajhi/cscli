-- Course: CSC265 Database Management System
-- Unit 7: Functional Dependencies; 1NF, 2NF, 3NF and BCNF
-- Walks one unnormalized table through 1NF -> 2NF -> 3NF -> BCNF, showing the
-- tables before and after, an SQL test for whether an FD holds, the update
-- anomaly, and a check that each decomposition is lossless (natural join).
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_normalization_1nf_to_bcnf.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS report_unf;
DROP TABLE IF EXISTS report_1nf;
DROP TABLE IF EXISTS student_2nf;
DROP TABLE IF EXISTS course_2nf;
DROP TABLE IF EXISTS result_2nf;
DROP TABLE IF EXISTS student_3nf;
DROP TABLE IF EXISTS program_3nf;
DROP TABLE IF EXISTS teaches;
DROP TABLE IF EXISTS student_teacher;
DROP TABLE IF EXISTS teacher_subject;

-- ===== UNNORMALIZED: repeating group "courses" stored in one column =====
CREATE TABLE report_unf (
    roll_no   INTEGER,
    name      VARCHAR(20),
    program   VARCHAR(10),
    hod       VARCHAR(20),          -- head of the program
    courses   VARCHAR(80)           -- "code:title:grade, ..."  (not atomic!)
);
INSERT INTO report_unf VALUES
 (1,'Asha','CSIT','Dr. Rai','CSC265:DBMS:A, CSC266:AI:B'),
 (2,'Bibek','CSIT','Dr. Rai','CSC265:DBMS:B'),
 (3,'Chandra','BIT','Dr. Joshi','CSC265:DBMS:A, BIT201:Web:A');
SELECT * FROM report_unf;

-- ===== 1NF: every attribute atomic; one row per (student, course) =====
-- Key: (roll_no, course_code)
CREATE TABLE report_1nf (
    roll_no      INTEGER,
    name         VARCHAR(20),
    program      VARCHAR(10),
    hod          VARCHAR(20),
    course_code  VARCHAR(8),
    course_title VARCHAR(20),
    grade        CHAR(1),
    PRIMARY KEY (roll_no, course_code)
);
INSERT INTO report_1nf VALUES
 (1,'Asha','CSIT','Dr. Rai','CSC265','DBMS','A'),
 (1,'Asha','CSIT','Dr. Rai','CSC266','AI','B'),
 (2,'Bibek','CSIT','Dr. Rai','CSC265','DBMS','B'),
 (3,'Chandra','BIT','Dr. Joshi','CSC265','DBMS','A'),
 (3,'Chandra','BIT','Dr. Joshi','BIT201','Web','A');
SELECT * FROM report_1nf;

-- Functional dependencies in REPORT_1NF:
--   FD1: roll_no, course_code -> grade                 (full dependency)
--   FD2: roll_no -> name, program, hod                 (PARTIAL: part of key)
--   FD3: course_code -> course_title                   (PARTIAL)
--   FD4: program -> hod                                (TRANSITIVE via program)
-- SQL test for X -> Y: no X value may appear with two different Y values.
SELECT 'roll_no -> name' AS fd,
       CASE WHEN EXISTS (SELECT roll_no FROM report_1nf GROUP BY roll_no
                         HAVING COUNT(DISTINCT name) > 1)
            THEN 'violated' ELSE 'holds' END AS status
UNION ALL
SELECT 'program -> hod',
       CASE WHEN EXISTS (SELECT program FROM report_1nf GROUP BY program
                         HAVING COUNT(DISTINCT hod) > 1)
            THEN 'violated' ELSE 'holds' END
UNION ALL
SELECT 'course_title -> grade',
       CASE WHEN EXISTS (SELECT course_title FROM report_1nf GROUP BY course_title
                         HAVING COUNT(DISTINCT grade) > 1)
            THEN 'violated' ELSE 'holds' END;

-- Update anomaly in 1NF: changing CSIT's HOD must touch 3 rows; if we
-- change only one, the data becomes inconsistent.
UPDATE report_1nf SET hod = 'Dr. Shrestha' WHERE roll_no = 1 AND course_code = 'CSC265';
SELECT DISTINCT program, hod FROM report_1nf WHERE program = 'CSIT';   -- two HODs!
UPDATE report_1nf SET hod = 'Dr. Rai' WHERE program = 'CSIT';          -- undo

-- ===== 2NF: remove partial dependencies (every non-key attribute fully
-- depends on the WHOLE key) =====
CREATE TABLE student_2nf AS SELECT DISTINCT roll_no, name, program, hod FROM report_1nf;
CREATE TABLE course_2nf  AS SELECT DISTINCT course_code, course_title FROM report_1nf;
CREATE TABLE result_2nf  AS SELECT roll_no, course_code, grade FROM report_1nf;
SELECT * FROM student_2nf;
SELECT * FROM course_2nf;
SELECT * FROM result_2nf;

-- ===== 3NF: remove transitive dependency roll_no -> program -> hod =====
CREATE TABLE student_3nf AS SELECT roll_no, name, program FROM student_2nf;
CREATE TABLE program_3nf AS SELECT DISTINCT program, hod FROM student_2nf;
SELECT * FROM student_3nf;
SELECT * FROM program_3nf;    -- HOD now stored once per program

-- Lossless-join check: joining the 3NF tables gives back exactly REPORT_1NF.
SELECT COUNT(*) AS rows_in_1nf FROM report_1nf;
SELECT COUNT(*) AS rows_that_differ FROM (
    SELECT s.roll_no, s.name, s.program, p.hod, c.course_code, c.course_title, r.grade
    FROM result_2nf r
    JOIN student_3nf s ON s.roll_no = r.roll_no
    JOIN program_3nf p ON p.program = s.program
    JOIN course_2nf  c ON c.course_code = r.course_code
    EXCEPT
    SELECT * FROM report_1nf
) AS diff;                    -- 0 rows differ -> lossless

-- ===== BCNF: every determinant must be a candidate key =====
-- TEACHES(student, subject, teacher) with FDs:
--   {student, subject} -> teacher     (key)
--   teacher -> subject                (each teacher teaches one subject)
-- It is in 3NF (subject is prime) but NOT in BCNF: teacher is not a key.
CREATE TABLE teaches (student VARCHAR(10), subject VARCHAR(10), teacher VARCHAR(10),
                      PRIMARY KEY (student, subject));
INSERT INTO teaches VALUES ('Asha','DBMS','Mr. KC'),('Asha','AI','Ms. Lama'),
  ('Bibek','DBMS','Mr. KC'),('Chandra','DBMS','Mr. Pant'),('Chandra','AI','Ms. Lama');
SELECT * FROM teaches;
-- Anomaly: "Mr. KC teaches DBMS" is repeated; deleting Asha and Bibek's DBMS
-- rows would lose the fact that Mr. KC teaches DBMS.

-- BCNF decomposition on the violating FD teacher -> subject:
CREATE TABLE teacher_subject AS SELECT DISTINCT teacher, subject FROM teaches;
CREATE TABLE student_teacher AS SELECT student, teacher FROM teaches;
SELECT * FROM teacher_subject;
SELECT * FROM student_teacher;
-- Lossless (common attribute teacher is a key of teacher_subject):
SELECT st.student, ts.subject, st.teacher
FROM student_teacher st JOIN teacher_subject ts ON ts.teacher = st.teacher
ORDER BY st.student, ts.subject;
-- Price paid: FD {student, subject} -> teacher is no longer enforceable inside
-- one table (BCNF decomposition is not always dependency preserving).
