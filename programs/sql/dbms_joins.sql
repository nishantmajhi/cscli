-- Course: CSC265 Database Management System
-- Unit 6: SQL - Complex Retrieval Queries (joined tables)
-- INNER, LEFT, RIGHT and FULL OUTER joins, self join, CROSS join, NATURAL
-- join, JOIN ... USING, theta (non-equi) join and multi-table joins.
-- Dialect: standard SQL (SQLite >= 3.39 needed for RIGHT/FULL JOIN; PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_joins.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS employee;
DROP TABLE IF EXISTS department;
DROP TABLE IF EXISTS salary_grade;

CREATE TABLE department (
    dept_no   INTEGER PRIMARY KEY,
    dept_name VARCHAR(20)
);

CREATE TABLE employee (
    emp_id    INTEGER PRIMARY KEY,
    name      VARCHAR(20),
    salary    INTEGER,
    dept_no   INTEGER,            -- may be NULL (not yet assigned)
    manager   INTEGER             -- emp_id of the manager (self reference)
);

CREATE TABLE salary_grade (
    grade     CHAR(1),
    low_sal   INTEGER,
    high_sal  INTEGER
);

INSERT INTO department VALUES (10,'Research'),(20,'Sales'),(30,'HR'),(40,'Legal');
INSERT INTO employee VALUES
    (1,'Arjun',90000,10,NULL),(2,'Bina',60000,10,1),(3,'Chet',55000,20,1),
    (4,'Dolma',40000,20,3),(5,'Eric',30000,NULL,3);
INSERT INTO salary_grade VALUES ('A',70001,99999),('B',50001,70000),('C',0,50000);

-- 1. INNER JOIN: only matching pairs (Eric has no dept; HR/Legal have no staff)
SELECT e.name, d.dept_name
FROM employee e INNER JOIN department d ON e.dept_no = d.dept_no;

-- 1b. The same join in the old "comma" style with the condition in WHERE
SELECT e.name, d.dept_name
FROM employee e, department d
WHERE e.dept_no = d.dept_no;

-- 2. LEFT OUTER JOIN: every employee, NULL dept_name for Eric
SELECT e.name, d.dept_name
FROM employee e LEFT JOIN department d ON e.dept_no = d.dept_no;

-- 3. RIGHT OUTER JOIN: every department, NULL name for HR and Legal
SELECT e.name, d.dept_name
FROM employee e RIGHT JOIN department d ON e.dept_no = d.dept_no;

-- 4. FULL OUTER JOIN: unmatched rows from both sides
SELECT e.name, d.dept_name
FROM employee e FULL OUTER JOIN department d ON e.dept_no = d.dept_no;

-- 5. Anti-join with LEFT JOIN: departments with no employees
SELECT d.dept_name
FROM department d LEFT JOIN employee e ON e.dept_no = d.dept_no
WHERE e.emp_id IS NULL;

-- 6. SELF JOIN: each employee with the name of his/her manager
SELECT w.name AS employee, m.name AS manager
FROM employee w LEFT JOIN employee m ON w.manager = m.emp_id;

-- 7. CROSS JOIN: Cartesian product (5 employees x 4 departments = 20 rows)
SELECT COUNT(*) AS cartesian_rows FROM employee CROSS JOIN department;
SELECT e.name, d.dept_name FROM employee e CROSS JOIN department d
WHERE e.emp_id = 1;

-- 8. NATURAL JOIN: joins on all columns with the same name (here dept_no);
--    the common column appears only once
SELECT name, dept_no, dept_name FROM employee NATURAL JOIN department;

-- 9. JOIN ... USING (column): like NATURAL JOIN but you choose the columns
SELECT name, dept_name FROM employee JOIN department USING (dept_no);

-- 10. Theta (non-equi) join: grade of each employee by salary range
SELECT e.name, e.salary, g.grade
FROM employee e JOIN salary_grade g
  ON e.salary BETWEEN g.low_sal AND g.high_sal
ORDER BY e.salary DESC;

-- 11. Three-way join: employee, department and manager's department
SELECT w.name, d.dept_name, m.name AS manager, md.dept_name AS manager_dept
FROM employee w
JOIN department d   ON w.dept_no = d.dept_no
JOIN employee m     ON w.manager = m.emp_id
JOIN department md  ON m.dept_no = md.dept_no;
