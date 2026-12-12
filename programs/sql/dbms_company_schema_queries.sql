-- Course: CSC265 Database Management System
-- Unit 4-6: The COMPANY relational schema (Elmasri & Navathe) and SQL queries
-- Builds the textbook COMPANY database with its sample state and answers the
-- classic textbook queries (Q0-Q28 style) using every SQL feature from Unit 6.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_company_schema_queries.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS dependent;
DROP TABLE IF EXISTS works_on;
DROP TABLE IF EXISTS project;
DROP TABLE IF EXISTS dept_locations;
DROP TABLE IF EXISTS employee;
DROP TABLE IF EXISTS department;

CREATE TABLE department (
    dname          VARCHAR(15) NOT NULL UNIQUE,
    dnumber        INTEGER PRIMARY KEY,
    mgr_ssn        CHAR(9),
    mgr_start_date DATE
);
CREATE TABLE employee (
    fname     VARCHAR(15) NOT NULL,
    minit     CHAR(1),
    lname     VARCHAR(15) NOT NULL,
    ssn       CHAR(9) PRIMARY KEY,
    bdate     DATE,
    address   VARCHAR(30),
    sex       CHAR(1),
    salary    NUMERIC(10,2),
    super_ssn CHAR(9) REFERENCES employee(ssn),
    dno       INTEGER NOT NULL REFERENCES department(dnumber)
);
CREATE TABLE dept_locations (
    dnumber   INTEGER REFERENCES department(dnumber),
    dlocation VARCHAR(15),
    PRIMARY KEY (dnumber, dlocation)
);
CREATE TABLE project (
    pname     VARCHAR(15) NOT NULL UNIQUE,
    pnumber   INTEGER PRIMARY KEY,
    plocation VARCHAR(15),
    dnum      INTEGER NOT NULL REFERENCES department(dnumber)
);
CREATE TABLE works_on (
    essn  CHAR(9) REFERENCES employee(ssn),
    pno   INTEGER REFERENCES project(pnumber),
    hours NUMERIC(3,1),
    PRIMARY KEY (essn, pno)
);
CREATE TABLE dependent (
    essn           CHAR(9) REFERENCES employee(ssn),
    dependent_name VARCHAR(15),
    sex            CHAR(1),
    bdate          DATE,
    relationship   VARCHAR(8),
    PRIMARY KEY (essn, dependent_name)
);

INSERT INTO department VALUES ('Research',5,'333445555','1988-05-22'),
  ('Administration',4,'987654321','1995-01-01'),('Headquarters',1,'888665555','1981-06-19');
INSERT INTO employee VALUES
 ('James','E','Borg','888665555','1937-11-10','450 Stone, Houston, TX','M',55000,NULL,1),
 ('Franklin','T','Wong','333445555','1955-12-08','638 Voss, Houston, TX','M',40000,'888665555',5),
 ('Jennifer','S','Wallace','987654321','1941-06-20','291 Berry, Bellaire, TX','F',43000,'888665555',4),
 ('John','B','Smith','123456789','1965-01-09','731 Fondren, Houston, TX','M',30000,'333445555',5),
 ('Alicia','J','Zelaya','999887777','1968-01-19','3321 Castle, Spring, TX','F',25000,'987654321',4),
 ('Ramesh','K','Narayan','666884444','1962-09-15','975 Fire Oak, Humble, TX','M',38000,'333445555',5),
 ('Joyce','A','English','453453453','1972-07-31','5631 Rice, Houston, TX','F',25000,'333445555',5),
 ('Ahmad','V','Jabbar','987987987','1969-03-29','980 Dallas, Houston, TX','M',25000,'987654321',4);
INSERT INTO dept_locations VALUES (1,'Houston'),(4,'Stafford'),(5,'Bellaire'),(5,'Sugarland'),(5,'Houston');
INSERT INTO project VALUES ('ProductX',1,'Bellaire',5),('ProductY',2,'Sugarland',5),
  ('ProductZ',3,'Houston',5),('Computerization',10,'Stafford',4),
  ('Reorganization',20,'Houston',1),('Newbenefits',30,'Stafford',4);
INSERT INTO works_on VALUES ('123456789',1,32.5),('123456789',2,7.5),('666884444',3,40.0),
  ('453453453',1,20.0),('453453453',2,20.0),('333445555',2,10.0),('333445555',3,10.0),
  ('333445555',10,10.0),('333445555',20,10.0),('999887777',30,30.0),('999887777',10,10.0),
  ('987987987',10,35.0),('987987987',30,5.0),('987654321',30,20.0),('987654321',20,15.0),
  ('888665555',20,NULL);
INSERT INTO dependent VALUES ('333445555','Alice','F','1986-04-05','Daughter'),
  ('333445555','Theodore','M','1983-10-25','Son'),('333445555','Joy','F','1958-05-03','Spouse'),
  ('987654321','Abner','M','1942-02-28','Spouse'),('123456789','Michael','M','1988-01-04','Son'),
  ('123456789','Alice','F','1988-12-30','Daughter'),('123456789','Elizabeth','F','1967-05-05','Spouse');

-- Q0: birth date and address of 'John B. Smith'
SELECT bdate, address FROM employee
WHERE fname = 'John' AND minit = 'B' AND lname = 'Smith';

-- Q1: name and address of all employees who work for 'Research'
SELECT fname, lname, address FROM employee, department
WHERE dname = 'Research' AND dnumber = dno;

-- Q2: for every project located in 'Stafford': number, controlling dept, manager's
--     last name, address and birth date
SELECT pnumber, dnum, lname, address, bdate
FROM project, department, employee
WHERE dnum = dnumber AND mgr_ssn = ssn AND plocation = 'Stafford';

-- Q8: each employee's name and the name of his/her immediate supervisor
SELECT e.fname, e.lname, s.fname AS super_fname, s.lname AS super_lname
FROM employee e, employee s WHERE e.super_ssn = s.ssn;

-- Q12: employees whose address is in Houston
SELECT fname, lname FROM employee WHERE address LIKE '%Houston%';

-- Q13: salaries after a 10% raise for everyone on 'ProductX'
SELECT e.fname, e.lname, 1.1 * e.salary AS increased_sal
FROM employee e, works_on w, project p
WHERE e.ssn = w.essn AND w.pno = p.pnumber AND p.pname = 'ProductX';

-- Q14: employees in dept 5 with salary between 30000 and 40000
SELECT * FROM employee WHERE (salary BETWEEN 30000 AND 40000) AND dno = 5;

-- Q15: employees and projects they work on, ordered by dept, last, first name
SELECT d.dname, e.lname, e.fname, p.pname
FROM department d, employee e, works_on w, project p
WHERE d.dnumber = e.dno AND e.ssn = w.essn AND w.pno = p.pnumber
ORDER BY d.dname DESC, e.lname ASC, e.fname ASC;

-- Q4: project numbers that involve 'Smith' as a worker or as dept manager
SELECT DISTINCT pnumber FROM project, department, employee
WHERE dnum = dnumber AND mgr_ssn = ssn AND lname = 'Smith'
UNION
SELECT DISTINCT pnumber FROM project, works_on, employee
WHERE pnumber = pno AND essn = ssn AND lname = 'Smith';

-- Q16: employees who have a dependent with the same first name and sex
SELECT e.fname, e.lname FROM employee e
WHERE e.ssn IN (SELECT d.essn FROM dependent d
                WHERE e.fname = d.dependent_name AND e.sex = d.sex);

-- Q6: employees with no dependents
SELECT fname, lname FROM employee
WHERE NOT EXISTS (SELECT * FROM dependent WHERE ssn = essn);

-- Q7: managers who have at least one dependent
SELECT fname, lname FROM employee
WHERE EXISTS (SELECT * FROM dependent WHERE ssn = essn)
  AND EXISTS (SELECT * FROM department WHERE ssn = mgr_ssn);

-- Q3: employees who work on ALL projects controlled by department 5
SELECT fname, lname FROM employee
WHERE NOT EXISTS (SELECT * FROM project p WHERE p.dnum = 5
                  AND NOT EXISTS (SELECT * FROM works_on w
                                  WHERE w.essn = ssn AND w.pno = p.pnumber));

-- Q18: employees who have no supervisor
SELECT fname, lname FROM employee WHERE super_ssn IS NULL;

-- Q19: sum, max, min and average salary
SELECT SUM(salary) AS total_sal, MAX(salary) AS highest_sal,
       MIN(salary) AS lowest_sal, AVG(salary) AS average_sal
FROM employee;

-- Q20: the same for the 'Research' department
SELECT SUM(salary), MAX(salary), MIN(salary), AVG(salary)
FROM employee JOIN department ON dno = dnumber WHERE dname = 'Research';

-- Q21/Q22: number of employees in the company / in 'Research'
SELECT COUNT(*) AS company_size FROM employee;
SELECT COUNT(*) AS research_size FROM employee, department
WHERE dno = dnumber AND dname = 'Research';

-- Q23: number of distinct salary values
SELECT COUNT(DISTINCT salary) AS distinct_salaries FROM employee;

-- Q5: employees with two or more dependents
SELECT lname, fname FROM employee
WHERE (SELECT COUNT(*) FROM dependent WHERE ssn = essn) >= 2;

-- Q24: for each department, number of employees and average salary
SELECT dno, COUNT(*) AS num_emp, AVG(salary) AS avg_sal
FROM employee GROUP BY dno;

-- Q25: for each project, number of employees working on it
SELECT pnumber, pname, COUNT(*) AS workers
FROM project, works_on WHERE pnumber = pno GROUP BY pnumber, pname;

-- Q26: projects on which more than two employees work
SELECT pnumber, pname, COUNT(*) AS workers
FROM project, works_on WHERE pnumber = pno
GROUP BY pnumber, pname HAVING COUNT(*) > 2;

-- Q27: for each project, number of employees from department 5 on it
SELECT pnumber, pname, COUNT(*) AS dept5_workers
FROM project, works_on, employee
WHERE pnumber = pno AND ssn = essn AND dno = 5
GROUP BY pnumber, pname;

-- Q28: for each department with more than 2 employees, the number of its
--      employees earning more than 40000  (note where each condition goes)
SELECT dno, COUNT(*) AS well_paid FROM employee
WHERE salary > 40000
  AND dno IN (SELECT dno FROM employee GROUP BY dno HAVING COUNT(*) > 2)
GROUP BY dno;

-- Extra: employees earning more than every employee of department 5 (without ALL)
SELECT lname, salary FROM employee
WHERE salary > (SELECT MAX(salary) FROM employee WHERE dno = 5);

-- Extra: total hours per employee, including those with none (outer join)
SELECT e.fname, e.lname, COALESCE(SUM(w.hours), 0) AS total_hours
FROM employee e LEFT JOIN works_on w ON w.essn = e.ssn
GROUP BY e.ssn, e.fname, e.lname ORDER BY total_hours DESC;

-- Update examples from the textbook (U1-U6 style)
UPDATE project SET plocation = 'Bellaire', dnum = 5 WHERE pnumber = 10;
UPDATE employee SET salary = salary * 1.1 WHERE dno = 5;
DELETE FROM works_on WHERE essn = '453453453' AND pno = 2;
SELECT pnumber, plocation, dnum FROM project WHERE pnumber = 10;
SELECT fname, salary FROM employee WHERE dno = 5 ORDER BY salary DESC;
