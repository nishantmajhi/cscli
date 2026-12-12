-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 6: Object Database Standards - ODMG Object Model, ODL and OQL
-- The COMPANY schema written in ODL (as comments), its mapping to SQL
-- (class -> table, attribute -> column, relationship with inverse -> FK or
-- junction table, extent -> table, struct -> composite type) and OQL queries
-- side by side with their SQL equivalents: path expressions, collections,
-- quantifiers, grouping, and element()/flatten.
-- Dialect: PostgreSQL (composite types, arrays, FILTER, ALL/ANY)
-- Run: psql -d testdb -f dood_odl_oql_examples.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dood_odl CASCADE;
CREATE SCHEMA dood_odl;
SET search_path TO dood_odl;

/* ODL schema
   class Department (extent departments key dnumber) {
       attribute string dname;  attribute short dnumber;
       attribute set<string> locations;
       relationship set<Employee> has_emps inverse Employee::works_for;
       relationship Employee manager inverse Employee::manages;
       relationship set<Project> controls inverse Project::controlled_by; };
   class Employee (extent employees key ssn) {
       attribute string name; attribute string ssn; attribute float salary;
       attribute struct Address {string city; string street;} address;
       relationship Department works_for inverse Department::has_emps;
       relationship Department manages inverse Department::manager;
       relationship set<Project> works_on inverse Project::has_workers;
       float age(); };
   class Project (extent projects key pnumber) {
       attribute string pname; attribute short pnumber;
       relationship Department controlled_by inverse Department::controls;
       relationship set<Employee> has_workers inverse Employee::works_on; };
*/

CREATE TYPE address_t AS (city TEXT, street TEXT);                       -- struct
CREATE TABLE departments (dnumber SMALLINT PRIMARY KEY, dname TEXT NOT NULL,
                          locations TEXT[]);                              -- set<string>
CREATE TABLE employees (ssn TEXT PRIMARY KEY, name TEXT, salary NUMERIC, birth DATE,
                        address address_t,
                        works_for SMALLINT REFERENCES departments);       -- 1:N relationship
ALTER TABLE departments ADD COLUMN manager TEXT UNIQUE REFERENCES employees; -- 1:1
CREATE TABLE projects (pnumber SMALLINT PRIMARY KEY, pname TEXT,
                       controlled_by SMALLINT REFERENCES departments);    -- 1:N
CREATE TABLE works_on (ssn TEXT REFERENCES employees, pnumber SMALLINT REFERENCES projects,
                       hours NUMERIC, PRIMARY KEY (ssn, pnumber));         -- M:N with inverse
-- Operation age() -> function
CREATE FUNCTION age(e employees) RETURNS INTEGER LANGUAGE sql STABLE AS
  $$ SELECT EXTRACT(YEAR FROM age(CURRENT_DATE, e.birth))::INTEGER $$;

INSERT INTO departments (dnumber, dname, locations) VALUES
  (1,'Headquarters',ARRAY['Houston']), (4,'Administration',ARRAY['Stafford']),
  (5,'Research',ARRAY['Bellaire','Sugarland','Houston']);
INSERT INTO employees VALUES
  ('888665555','James Borg',55000,'1937-11-10',ROW('Houston','450 Stone'),1),
  ('333445555','Franklin Wong',40000,'1955-12-08',ROW('Houston','638 Voss'),5),
  ('123456789','John Smith',30000,'1965-01-09',ROW('Houston','731 Fondren'),5),
  ('453453453','Joyce English',25000,'1972-07-31',ROW('Houston','5631 Rice'),5),
  ('987654321','Jennifer Wallace',43000,'1941-06-20',ROW('Bellaire','291 Berry'),4),
  ('999887777','Alicia Zelaya',25000,'1968-01-19',ROW('Spring','3321 Castle'),4);
UPDATE departments SET manager = CASE dnumber WHEN 1 THEN '888665555'
                     WHEN 4 THEN '987654321' WHEN 5 THEN '333445555' END;
INSERT INTO projects VALUES (1,'ProductX',5),(2,'ProductY',5),(10,'Computerization',4),(20,'Reorganization',1);
INSERT INTO works_on VALUES ('123456789',1,32.5),('123456789',2,7.5),('453453453',1,20),
  ('453453453',2,20),('333445555',2,10),('333445555',10,10),('333445555',20,10),
  ('999887777',10,30),('987654321',20,15),('888665555',20,NULL);

-- Q1  OQL: select e.name from e in employees where e.works_for.dname = 'Research'
SELECT e.name FROM employees e JOIN departments d ON d.dnumber = e.works_for
WHERE d.dname = 'Research' ORDER BY e.name;

-- Q2  OQL: departments.manager.name   (path expression on a whole extent)
SELECT m.name FROM departments d JOIN employees m ON m.ssn = d.manager ORDER BY d.dnumber;

-- Q3  OQL: select struct(name: e.name, city: e.address.city) from e in employees where e.salary > 35000
SELECT e.name, (e.address).city FROM employees e WHERE e.salary > 35000;

-- Q4  OQL: select p.pname from d in departments, p in d.controls where d.dname = 'Research'
SELECT p.pname FROM departments d JOIN projects p ON p.controlled_by = d.dnumber
WHERE d.dname = 'Research';

-- Q5  OQL: count(select e from e in employees where e.works_for.dnumber = 5)
SELECT COUNT(*) FROM employees WHERE works_for = 5;

-- Q6  OQL: for all e in (select e from e in employees where e.works_for.dname='Research') : e.salary >= 25000
SELECT 25000 <= ALL (SELECT salary FROM employees WHERE works_for = 5) AS all_research_paid_25k;

-- Q7  OQL: exists e in employees : e.address.city = 'Spring'
SELECT EXISTS (SELECT 1 FROM employees e WHERE (e.address).city = 'Spring') AS someone_in_spring;

-- Q8  OQL: select d.dname, avg_sal: avg(select p.e.salary from p in partition)
--          from e in employees group by d: e.works_for having count(partition) > 1
SELECT d.dname, ROUND(AVG(e.salary), 2) AS avg_sal, COUNT(*) AS n
FROM employees e JOIN departments d ON d.dnumber = e.works_for
GROUP BY d.dname HAVING COUNT(*) > 1;

-- Q9  OQL: element(select d from d in departments where d.dname = 'Research')
--      (exactly one result, otherwise an exception)
SELECT (SELECT dnumber FROM departments WHERE dname = 'Research') AS research_dnumber;

-- Q10 OQL: flatten(select e.works_on from e in employees)  -> set of projects
SELECT DISTINCT p.pname FROM works_on w JOIN projects p ON p.pnumber = w.pnumber ORDER BY 1;

-- Q11 OQL: select e.name from e in employees where 'Houston' in e.works_for.locations
SELECT e.name FROM employees e JOIN departments d ON d.dnumber = e.works_for
WHERE 'Houston' = ANY (d.locations) ORDER BY e.name;

-- Q12 OQL: select e.name, e.age() from e in employees order by e.age() desc
SELECT e.name, age(e) AS age FROM employees e ORDER BY age(e) DESC;

-- Q13 OQL: the inverse relationship navigated both ways is the same join
SELECT e.name, array_agg(p.pname ORDER BY p.pname) AS works_on
FROM employees e JOIN works_on w ON w.ssn = e.ssn JOIN projects p ON p.pnumber = w.pnumber
GROUP BY e.name ORDER BY e.name;

SET search_path TO public;
DROP SCHEMA dood_odl CASCADE;
