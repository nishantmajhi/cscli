-- Course: CSC265 Database Management System
-- Unit 6: SQL - a UNIVERSITY database (Silberschatz, Korth & Sudarshan)
-- Schema: department, instructor, student, course, prereq, section, teaches,
-- takes, advisor. Followed by many practice queries of increasing difficulty.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_university_schema_queries.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS advisor;
DROP TABLE IF EXISTS takes;
DROP TABLE IF EXISTS teaches;
DROP TABLE IF EXISTS section;
DROP TABLE IF EXISTS prereq;
DROP TABLE IF EXISTS course;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS instructor;
DROP TABLE IF EXISTS department;

CREATE TABLE department (dept_name VARCHAR(20) PRIMARY KEY, building VARCHAR(15),
                         budget NUMERIC(12,2) CHECK (budget > 0));
CREATE TABLE instructor (id VARCHAR(5) PRIMARY KEY, name VARCHAR(20) NOT NULL,
                         dept_name VARCHAR(20) REFERENCES department ON DELETE SET NULL,
                         salary NUMERIC(8,2) CHECK (salary > 29000));
CREATE TABLE student (id VARCHAR(5) PRIMARY KEY, name VARCHAR(20) NOT NULL,
                      dept_name VARCHAR(20) REFERENCES department ON DELETE SET NULL,
                      tot_cred NUMERIC(3,0) CHECK (tot_cred >= 0));
CREATE TABLE course (course_id VARCHAR(8) PRIMARY KEY, title VARCHAR(50),
                     dept_name VARCHAR(20) REFERENCES department ON DELETE SET NULL,
                     credits NUMERIC(2,0) CHECK (credits > 0));
CREATE TABLE prereq (course_id VARCHAR(8) REFERENCES course ON DELETE CASCADE,
                     prereq_id VARCHAR(8) REFERENCES course,
                     PRIMARY KEY (course_id, prereq_id));
CREATE TABLE section (course_id VARCHAR(8) REFERENCES course ON DELETE CASCADE,
                      sec_id VARCHAR(8), semester VARCHAR(6)
                      CHECK (semester IN ('Fall','Winter','Spring','Summer')),
                      year NUMERIC(4,0), building VARCHAR(15), room_number VARCHAR(7),
                      PRIMARY KEY (course_id, sec_id, semester, year));
CREATE TABLE teaches (id VARCHAR(5) REFERENCES instructor ON DELETE CASCADE,
                      course_id VARCHAR(8), sec_id VARCHAR(8), semester VARCHAR(6), year NUMERIC(4,0),
                      PRIMARY KEY (id, course_id, sec_id, semester, year),
                      FOREIGN KEY (course_id, sec_id, semester, year) REFERENCES section ON DELETE CASCADE);
CREATE TABLE takes (id VARCHAR(5) REFERENCES student ON DELETE CASCADE,
                    course_id VARCHAR(8), sec_id VARCHAR(8), semester VARCHAR(6), year NUMERIC(4,0),
                    grade VARCHAR(2),
                    PRIMARY KEY (id, course_id, sec_id, semester, year),
                    FOREIGN KEY (course_id, sec_id, semester, year) REFERENCES section ON DELETE CASCADE);
CREATE TABLE advisor (s_id VARCHAR(5) PRIMARY KEY REFERENCES student (id) ON DELETE CASCADE,
                      i_id VARCHAR(5) REFERENCES instructor (id) ON DELETE SET NULL);

INSERT INTO department VALUES ('Biology','Watson',90000),('Comp. Sci.','Taylor',100000),
 ('Elec. Eng.','Taylor',85000),('Finance','Painter',120000),('History','Painter',50000),
 ('Music','Packard',80000),('Physics','Watson',70000);
INSERT INTO instructor VALUES ('10101','Srinivasan','Comp. Sci.',65000),('12121','Wu','Finance',90000),
 ('15151','Mozart','Music',40000),('22222','Einstein','Physics',95000),('32343','El Said','History',60000),
 ('33456','Gold','Physics',87000),('45565','Katz','Comp. Sci.',75000),('58583','Califieri','History',62000),
 ('76543','Singh','Finance',80000),('76766','Crick','Biology',72000),('83821','Brandt','Comp. Sci.',92000),
 ('98345','Kim','Elec. Eng.',80000);
INSERT INTO course VALUES ('BIO-101','Intro. to Biology','Biology',4),('BIO-301','Genetics','Biology',4),
 ('BIO-399','Computational Biology','Biology',3),('CS-101','Intro. to Computer Science','Comp. Sci.',4),
 ('CS-190','Game Design','Comp. Sci.',4),('CS-315','Robotics','Comp. Sci.',3),
 ('CS-319','Image Processing','Comp. Sci.',3),('CS-347','Database System Concepts','Comp. Sci.',3),
 ('EE-181','Intro. to Digital Systems','Elec. Eng.',3),('FIN-201','Investment Banking','Finance',3),
 ('HIS-351','World History','History',3),('MU-199','Music Video Production','Music',3),
 ('PHY-101','Physical Principles','Physics',4);
INSERT INTO prereq VALUES ('BIO-301','BIO-101'),('BIO-399','BIO-101'),('CS-190','CS-101'),
 ('CS-315','CS-101'),('CS-319','CS-101'),('CS-347','CS-101'),('EE-181','PHY-101');
INSERT INTO section VALUES ('BIO-101','1','Summer',2017,'Painter','514'),('BIO-301','1','Summer',2018,'Painter','514'),
 ('CS-101','1','Fall',2017,'Packard','101'),('CS-101','1','Spring',2018,'Packard','101'),
 ('CS-190','1','Spring',2017,'Taylor','3128'),('CS-190','2','Spring',2017,'Taylor','3128'),
 ('CS-315','1','Spring',2018,'Watson','120'),('CS-319','1','Spring',2018,'Watson','100'),
 ('CS-319','2','Spring',2018,'Taylor','3128'),('CS-347','1','Fall',2017,'Taylor','3128'),
 ('EE-181','1','Spring',2017,'Taylor','3128'),('FIN-201','1','Spring',2018,'Packard','101'),
 ('HIS-351','1','Spring',2018,'Painter','514'),('MU-199','1','Spring',2018,'Packard','101'),
 ('PHY-101','1','Fall',2017,'Watson','100');
INSERT INTO teaches VALUES ('10101','CS-101','1','Fall',2017),('10101','CS-315','1','Spring',2018),
 ('10101','CS-347','1','Fall',2017),('12121','FIN-201','1','Spring',2018),('15151','MU-199','1','Spring',2018),
 ('22222','PHY-101','1','Fall',2017),('32343','HIS-351','1','Spring',2018),('45565','CS-101','1','Spring',2018),
 ('45565','CS-319','1','Spring',2018),('76766','BIO-101','1','Summer',2017),('76766','BIO-301','1','Summer',2018),
 ('83821','CS-190','1','Spring',2017),('83821','CS-190','2','Spring',2017),('83821','CS-319','2','Spring',2018),
 ('98345','EE-181','1','Spring',2017);
INSERT INTO student VALUES ('00128','Zhang','Comp. Sci.',102),('12345','Shankar','Comp. Sci.',32),
 ('19991','Brandt','History',80),('23121','Chavez','Finance',110),('44553','Peltier','Physics',56),
 ('45678','Levy','Physics',46),('54321','Williams','Comp. Sci.',54),('55739','Sanchez','Music',38),
 ('70557','Snow','Physics',0),('76543','Brown','Comp. Sci.',58),('76653','Aoi','Elec. Eng.',60),
 ('98765','Bourikas','Elec. Eng.',98),('98988','Tanaka','Biology',120);
INSERT INTO takes VALUES ('00128','CS-101','1','Fall',2017,'A'),('00128','CS-347','1','Fall',2017,'A-'),
 ('12345','CS-101','1','Fall',2017,'C'),('12345','CS-190','2','Spring',2017,'A'),
 ('12345','CS-315','1','Spring',2018,'A'),('12345','CS-347','1','Fall',2017,'A'),
 ('19991','HIS-351','1','Spring',2018,'B'),('23121','FIN-201','1','Spring',2018,'C+'),
 ('44553','PHY-101','1','Fall',2017,'B-'),('45678','CS-101','1','Fall',2017,'F'),
 ('45678','CS-101','1','Spring',2018,'B+'),('45678','CS-319','1','Spring',2018,'B'),
 ('54321','CS-101','1','Fall',2017,'A-'),('54321','CS-190','2','Spring',2017,'B+'),
 ('55739','MU-199','1','Spring',2018,'A-'),('76543','CS-101','1','Fall',2017,'A'),
 ('76543','CS-319','2','Spring',2018,'A'),('76653','EE-181','1','Spring',2017,'C'),
 ('98765','CS-101','1','Fall',2017,'C-'),('98765','CS-315','1','Spring',2018,'B'),
 ('98988','BIO-101','1','Summer',2017,'A'),('98988','BIO-301','1','Summer',2018,NULL);
INSERT INTO advisor VALUES ('00128','45565'),('12345','10101'),('23121','76543'),('44553','22222'),
 ('45678','22222'),('76543','45565'),('76653','98345'),('98765','98345'),('98988','76766');

-- 1. Names of instructors in Comp. Sci. earning more than 70000
SELECT name FROM instructor WHERE dept_name = 'Comp. Sci.' AND salary > 70000;

-- 2. Instructor names with the titles of courses they have taught
SELECT name, title FROM instructor
NATURAL JOIN teaches JOIN course USING (course_id);

-- 3. Instructors who earn more than SOME instructor in Biology (rewrite of > SOME)
SELECT DISTINCT t.name FROM instructor t, instructor s
WHERE t.salary > s.salary AND s.dept_name = 'Biology';

-- 4. Courses taught in Fall 2017 OR Spring 2018 / in both / Fall 2017 but not Spring 2018
SELECT course_id FROM section WHERE semester = 'Fall' AND year = 2017
UNION SELECT course_id FROM section WHERE semester = 'Spring' AND year = 2018;
SELECT course_id FROM section WHERE semester = 'Fall' AND year = 2017
INTERSECT SELECT course_id FROM section WHERE semester = 'Spring' AND year = 2018;
SELECT course_id FROM section WHERE semester = 'Fall' AND year = 2017
EXCEPT SELECT course_id FROM section WHERE semester = 'Spring' AND year = 2018;

-- 5. Average salary per department, only departments above 42000
SELECT dept_name, AVG(salary) AS avg_salary FROM instructor
GROUP BY dept_name HAVING AVG(salary) > 42000 ORDER BY avg_salary DESC;

-- 6. Number of instructors who taught in Spring 2018
SELECT COUNT(DISTINCT id) AS spring_2018_teachers FROM teaches
WHERE semester = 'Spring' AND year = 2018;

-- 7. Department(s) with the largest budget
SELECT dept_name FROM department WHERE budget = (SELECT MAX(budget) FROM department);

-- 8. Students who have taken ALL Biology courses (none, since BIO-399 never taken)
SELECT s.id, s.name FROM student s
WHERE NOT EXISTS (SELECT course_id FROM course WHERE dept_name = 'Biology'
                  EXCEPT
                  SELECT t.course_id FROM takes t WHERE t.id = s.id);

-- 9. Courses offered at most once in 2017
SELECT c.course_id FROM course c
WHERE 1 >= (SELECT COUNT(*) FROM section r WHERE r.course_id = c.course_id AND r.year = 2017);

-- 10. Each department with its number of instructors (scalar subquery in SELECT)
SELECT dept_name,
       (SELECT COUNT(*) FROM instructor i WHERE i.dept_name = d.dept_name) AS num_instructors
FROM department d;

-- 11. Students with their advisor (students without advisor included)
SELECT s.name AS student, i.name AS advisor
FROM student s LEFT JOIN advisor a ON a.s_id = s.id
LEFT JOIN instructor i ON i.id = a.i_id ORDER BY s.name;

-- 12. Grade points: GPA per student using a CASE grade-to-points mapping
SELECT t.id, s.name,
       ROUND(SUM(c.credits * CASE t.grade WHEN 'A' THEN 4.0 WHEN 'A-' THEN 3.7
                 WHEN 'B+' THEN 3.3 WHEN 'B' THEN 3.0 WHEN 'B-' THEN 2.7 WHEN 'C+' THEN 2.3
                 WHEN 'C' THEN 2.0 WHEN 'C-' THEN 1.7 ELSE 0 END)
             / SUM(c.credits), 2) AS gpa
FROM takes t JOIN course c ON c.course_id = t.course_id
JOIN student s ON s.id = t.id
WHERE t.grade IS NOT NULL
GROUP BY t.id, s.name ORDER BY gpa DESC;

-- 13. Prerequisites of every course (self-relationship) with titles
SELECT c.title AS course, p.title AS requires
FROM prereq r JOIN course c ON c.course_id = r.course_id
JOIN course p ON p.course_id = r.prereq_id;

-- 14. Rooms used by more than one section in the same semester and year
SELECT building, room_number, semester, year, COUNT(*) AS sections
FROM section GROUP BY building, room_number, semester, year HAVING COUNT(*) > 1;

-- 15. Instructors who have never taught a course
SELECT name FROM instructor i
WHERE NOT EXISTS (SELECT * FROM teaches t WHERE t.id = i.id);

-- 16. Update with CASE: 3% raise up to 70000, 5% raise above 70000
UPDATE instructor SET salary = CASE WHEN salary <= 70000 THEN salary * 1.03
                                    ELSE salary * 1.05 END;
SELECT name, salary FROM instructor ORDER BY salary DESC;

-- 17. Recompute tot_cred from takes (passing grades only)
UPDATE student SET tot_cred = (
    SELECT COALESCE(SUM(c.credits), 0) FROM takes t JOIN course c ON c.course_id = t.course_id
    WHERE t.id = student.id AND t.grade <> 'F' AND t.grade IS NOT NULL);
SELECT id, name, tot_cred FROM student ORDER BY tot_cred DESC;
