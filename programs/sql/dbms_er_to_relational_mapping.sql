-- Course: CSC265 Database Management System
-- Unit 3: ER Model / Unit 7: Relational Database Design Using ER-to-Relational Mapping
-- The 7-step ER-to-relational mapping algorithm (Elmasri & Navathe) applied to a
-- small COMPANY ER diagram: strong and weak entities, 1:1, 1:N, M:N, multivalued
-- attributes, composite attributes and a ternary relationship.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_er_to_relational_mapping.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

-- ER diagram (in words):
--   EMPLOYEE(Ssn, Name(Fname, Lname), Bdate, Salary)       strong entity
--   DEPARTMENT(Dnumber, Dname, {Locations})                 multivalued Locations
--   PROJECT(Pnumber, Pname)                                 strong entity
--   DEPENDENT(Dep_name, Sex, Relationship)  weak, owner EMPLOYEE via DEPENDENTS_OF
--   MANAGES      EMPLOYEE 1 : 1 DEPARTMENT  (attribute Start_date, total on DEPARTMENT)
--   WORKS_FOR    EMPLOYEE N : 1 DEPARTMENT
--   SUPERVISION  EMPLOYEE N : 1 EMPLOYEE    (recursive, roles supervisor/supervisee)
--   CONTROLS     DEPARTMENT 1 : N PROJECT
--   WORKS_ON     EMPLOYEE M : N PROJECT     (attribute Hours)
--   SUPPLY       SUPPLIER, PART, PROJECT    ternary (attribute Quantity)

DROP TABLE IF EXISTS supply;
DROP TABLE IF EXISTS part;
DROP TABLE IF EXISTS supplier;
DROP TABLE IF EXISTS works_on;
DROP TABLE IF EXISTS dependent;
DROP TABLE IF EXISTS dept_locations;
DROP TABLE IF EXISTS project;
DROP TABLE IF EXISTS employee;
DROP TABLE IF EXISTS department;

-- Step 1: each STRONG entity type -> a relation with all simple attributes.
--         Composite attribute Name is flattened into Fname, Lname.
-- Step 3: 1:1 MANAGES -> foreign-key approach: put Mgr_ssn (+ Start_date)
--         in DEPARTMENT, the side with TOTAL participation.
CREATE TABLE department (
    dnumber        INTEGER PRIMARY KEY,
    dname          VARCHAR(20) NOT NULL UNIQUE,
    mgr_ssn        CHAR(9),               -- FK to employee; circular, so in PostgreSQL add it later:
                                          -- ALTER TABLE department ADD FOREIGN KEY (mgr_ssn) REFERENCES employee(ssn);
    mgr_start_date DATE
);

-- Step 4: 1:N WORKS_FOR -> FK dno in EMPLOYEE (the N side).
--         1:N recursive SUPERVISION -> FK super_ssn in EMPLOYEE.
CREATE TABLE employee (
    ssn       CHAR(9) PRIMARY KEY,
    fname     VARCHAR(15) NOT NULL,
    lname     VARCHAR(15) NOT NULL,
    bdate     DATE,
    salary    NUMERIC(10,2),
    super_ssn CHAR(9) REFERENCES employee(ssn),
    dno       INTEGER REFERENCES department(dnumber)
);

-- Step 4 again: 1:N CONTROLS -> FK dnum in PROJECT.
CREATE TABLE project (
    pnumber INTEGER PRIMARY KEY,
    pname   VARCHAR(20) NOT NULL UNIQUE,
    dnum    INTEGER NOT NULL REFERENCES department(dnumber)
);

-- Step 2: WEAK entity DEPENDENT -> relation whose PK is the owner's key
--         plus the partial key; ON DELETE CASCADE (existence dependency).
CREATE TABLE dependent (
    essn           CHAR(9) REFERENCES employee(ssn) ON DELETE CASCADE,
    dependent_name VARCHAR(15),
    sex            CHAR(1),
    relationship   VARCHAR(10),
    PRIMARY KEY (essn, dependent_name)
);

-- Step 5: M:N WORKS_ON -> new relation; PK = both FKs; relationship
--         attribute Hours goes here.
CREATE TABLE works_on (
    essn  CHAR(9) REFERENCES employee(ssn),
    pno   INTEGER REFERENCES project(pnumber),
    hours NUMERIC(4,1),
    PRIMARY KEY (essn, pno)
);

-- Step 6: MULTIVALUED attribute Locations -> new relation; PK = owner key + value.
CREATE TABLE dept_locations (
    dnumber   INTEGER REFERENCES department(dnumber),
    dlocation VARCHAR(20),
    PRIMARY KEY (dnumber, dlocation)
);

-- Step 7: n-ary (ternary) SUPPLY -> new relation with FKs to all participants.
CREATE TABLE supplier (sname VARCHAR(15) PRIMARY KEY);
CREATE TABLE part     (part_no INTEGER PRIMARY KEY, part_name VARCHAR(15));
CREATE TABLE supply (
    sname    VARCHAR(15) REFERENCES supplier(sname),
    part_no  INTEGER REFERENCES part(part_no),
    proj_no  INTEGER REFERENCES project(pnumber),
    quantity INTEGER,
    PRIMARY KEY (sname, part_no, proj_no)
);

-- Sample data
INSERT INTO department VALUES (1,'Headquarters','888665555','1981-06-19'),
                              (5,'Research','333445555','1988-05-22');
INSERT INTO employee VALUES
 ('888665555','James','Borg','1937-11-10',55000,NULL,1),
 ('333445555','Franklin','Wong','1955-12-08',40000,'888665555',5),
 ('123456789','John','Smith','1965-01-09',30000,'333445555',5);
INSERT INTO project VALUES (1,'ProductX',5),(20,'Reorganization',1);
INSERT INTO dependent VALUES ('333445555','Alice','F','Daughter'),
                             ('123456789','Michael','M','Son');
INSERT INTO works_on VALUES ('123456789',1,32.5),('333445555',1,10),('888665555',20,NULL);
INSERT INTO dept_locations VALUES (1,'Houston'),(5,'Bellaire'),(5,'Sugarland'),(5,'Houston');
INSERT INTO supplier VALUES ('Acme'),('Globex');
INSERT INTO part VALUES (7,'Bolt'),(8,'Nut');
INSERT INTO supply VALUES ('Acme',7,1,500),('Globex',8,1,300),('Acme',8,20,100);

-- Queries that "walk" the mapped relationships
-- Manager of each department (1:1)
SELECT d.dname, e.fname || ' ' || e.lname AS manager
FROM department d JOIN employee e ON e.ssn = d.mgr_ssn;

-- Supervisor of each employee (recursive 1:N)
SELECT e.fname AS employee, s.fname AS supervisor
FROM employee e LEFT JOIN employee s ON s.ssn = e.super_ssn;

-- Locations of each department (multivalued attribute)
SELECT d.dname, l.dlocation FROM department d
JOIN dept_locations l ON l.dnumber = d.dnumber ORDER BY d.dname, l.dlocation;

-- Dependents with their owner (weak entity)
SELECT e.fname, dp.dependent_name, dp.relationship
FROM dependent dp JOIN employee e ON e.ssn = dp.essn;

-- Ternary relationship: who supplies which part to which project
SELECT s.sname, p.part_name, pr.pname, s.quantity
FROM supply s JOIN part p ON p.part_no = s.part_no
JOIN project pr ON pr.pnumber = s.proj_no;
