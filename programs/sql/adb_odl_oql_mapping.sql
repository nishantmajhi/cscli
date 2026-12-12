-- Course: CSC475 Advanced Database
-- Unit 2: The ODMG Object Model, ODL, OQL and Object Database Conceptual Design
-- An ODL schema (in comments) for a university is mapped to object-relational
-- PostgreSQL: classes -> typed tables, extents -> tables, relationships with
-- inverses -> keys/arrays, operations -> functions. Each OQL query is shown
-- with its equivalent SQL.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f adb_odl_oql_mapping.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

/* ODL schema (ODMG 3.0)
   class Department (extent departments key dname) {
       attribute string dname;
       relationship set<Faculty> has_faculty inverse Faculty::works_in;
       relationship set<Course>  offers      inverse Course::offered_by;
   };
   class Person (extent persons) {
       attribute string name;
       attribute struct Address {string city; string zip;} address;
   };
   class Faculty extends Person (extent faculty) {
       attribute float salary;
       relationship Department works_in inverse Department::has_faculty;
       float give_raise(in float pct);
   };
   class Course (extent courses key cno) {
       attribute string cno;  attribute string title;
       relationship Department offered_by inverse Department::offers;
       relationship set<Student> has_students inverse Student::registered_in;
   };
   class Student extends Person (extent students key sid) {
       attribute string sid;  attribute set<string> phones;
       relationship set<Course> registered_in inverse Course::has_students;
       float gpa();
   };
*/

DROP SCHEMA IF EXISTS adb_odl CASCADE;
CREATE SCHEMA adb_odl;
SET search_path TO adb_odl;

CREATE TYPE address_t AS (city VARCHAR(20), zip VARCHAR(6));          -- struct Address

CREATE TABLE departments (dname VARCHAR(20) PRIMARY KEY);              -- extent + key
CREATE TABLE persons (obj_id SERIAL PRIMARY KEY, name VARCHAR(30), address address_t);
CREATE TABLE faculty (salary NUMERIC(10,2),                            -- extends Person
                      works_in VARCHAR(20) REFERENCES departments) INHERITS (persons);
CREATE TABLE students (sid VARCHAR(6) UNIQUE, phones TEXT[]) INHERITS (persons);
CREATE TABLE courses (cno VARCHAR(8) PRIMARY KEY, title VARCHAR(30),
                      offered_by VARCHAR(20) REFERENCES departments);
-- M:N relationship registered_in / has_students (inverse pair) -> one table
CREATE TABLE registered_in (sid VARCHAR(6) REFERENCES students(sid),
                            cno VARCHAR(8) REFERENCES courses, grade NUMERIC(3,1),
                            PRIMARY KEY (sid, cno));

INSERT INTO departments VALUES ('CS'), ('Math');
INSERT INTO faculty (name, address, salary, works_in) VALUES
  ('Dr. Adhikari', ROW('Kathmandu','44600'), 120000, 'CS'),
  ('Dr. Bhandari', ROW('Lalitpur','44700'),  95000, 'Math');
INSERT INTO students (name, address, sid, phones) VALUES
  ('Kriti', ROW('Kathmandu','44600'), 'S1', ARRAY['9841111111']),
  ('Laxman', ROW('Pokhara','33700'), 'S2', ARRAY['9856222222','061333333']);
INSERT INTO courses VALUES ('CSC475','Advanced Database','CS'),('MTH101','Calculus','Math');
INSERT INTO registered_in VALUES ('S1','CSC475',3.7),('S1','MTH101',3.3),('S2','CSC475',2.7);

-- Operations (methods) as functions
CREATE FUNCTION give_raise(f faculty, pct NUMERIC) RETURNS NUMERIC LANGUAGE sql AS $$
    SELECT f.salary * (1 + pct / 100);
$$;
CREATE FUNCTION gpa(s students) RETURNS NUMERIC LANGUAGE sql STABLE AS $$
    SELECT ROUND(AVG(grade), 2) FROM registered_in r WHERE r.sid = s.sid;
$$;

-- OQL Q1:  select f.name from f in faculty where f.salary > 100000
SELECT f.name FROM faculty f WHERE f.salary > 100000;

-- OQL Q2 (path expression through a relationship):
--   select c.title from c in courses where c.offered_by.dname = "CS"
SELECT c.title FROM courses c JOIN departments d ON d.dname = c.offered_by WHERE d.dname = 'CS';

-- OQL Q3 (navigating a set-valued relationship):
--   select struct(student: s.name, course: c.title)
--   from s in students, c in s.registered_in
SELECT s.name AS student, c.title AS course
FROM students s JOIN registered_in r ON r.sid = s.sid JOIN courses c ON c.cno = r.cno;

-- OQL Q4 (calling an operation):  select s.name, s.gpa() from s in students
SELECT s.name, gpa(s) FROM students s;

-- OQL Q5 (struct attribute):  select p.name from p in persons where p.address.city = "Kathmandu"
--   (persons extent includes faculty and students: substitutability)
SELECT p.name FROM persons p WHERE (p.address).city = 'Kathmandu';

-- OQL Q6 (aggregate over a collection):
--   count(select c from c in courses where c.offered_by.dname = "CS")
SELECT COUNT(*) FROM courses WHERE offered_by = 'CS';

-- OQL Q7 (group by with partition):
--   select dept, avg_sal: avg(select p.f.salary from p in partition)
--   from f in faculty group by dept: f.works_in.dname
SELECT works_in AS dept, AVG(salary) AS avg_sal FROM faculty GROUP BY works_in;

-- OQL Q8 (quantifier):  for all c in s.registered_in: c.offered_by.dname = "CS"
SELECT s.name FROM students s
WHERE NOT EXISTS (SELECT 1 FROM registered_in r JOIN courses c ON c.cno = r.cno
                  WHERE r.sid = s.sid AND c.offered_by <> 'CS');

-- OQL Q9 (element of a set attribute):  select s.name from s in students where "061333333" in s.phones
SELECT s.name FROM students s WHERE '061333333' = ANY (s.phones);

-- Operation with parameter: f.give_raise(10)
SELECT name, salary, give_raise(f, 10) AS after_raise FROM faculty f;

-- Language binding (ODMG C++/Java binding) would map these classes to
-- persistent programming-language classes; in SQL systems the analogue is
-- an ORM or embedded SQL / JDBC.

SET search_path TO public;
DROP SCHEMA adb_odl CASCADE;
