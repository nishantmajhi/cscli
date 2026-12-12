-- Course: CSC265 Database Management System
-- Unit 3: Subclasses, Superclasses, Specialization and Generalization
-- Mapping an EER specialization to relations: option 8A (superclass + one
-- table per subclass), 8B (subclass tables only), 8C (single table with a type
-- attribute, disjoint) and 8D (single table with boolean flags, overlapping).
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dbms_specialization_mapping.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

-- EER: EMPLOYEE(Ssn, Name, Salary) is specialized on Job_type into
--      SECRETARY(Typing_speed), ENGINEER(Eng_type), TECHNICIAN(Tgrade)
--      -- disjoint (d), partial participation.

DROP TABLE IF EXISTS a_secretary;
DROP TABLE IF EXISTS a_engineer;
DROP TABLE IF EXISTS a_employee;
DROP TABLE IF EXISTS b_car;
DROP TABLE IF EXISTS b_truck;
DROP TABLE IF EXISTS c_employee;
DROP TABLE IF EXISTS d_part;

-- ---------- Option 8A: multiple relations, superclass and subclasses ----------
-- Works for any specialization (total/partial, disjoint/overlapping).
CREATE TABLE a_employee (ssn INTEGER PRIMARY KEY, name VARCHAR(20), salary INTEGER);
CREATE TABLE a_secretary (ssn INTEGER PRIMARY KEY REFERENCES a_employee(ssn),
                          typing_speed INTEGER);
CREATE TABLE a_engineer  (ssn INTEGER PRIMARY KEY REFERENCES a_employee(ssn),
                          eng_type VARCHAR(15));
INSERT INTO a_employee VALUES (1,'Sita',30000),(2,'Ram',50000),(3,'Gopal',45000);
INSERT INTO a_secretary VALUES (1, 70);
INSERT INTO a_engineer VALUES (2, 'Civil');
-- An engineer's full record needs a join (inherited attributes are in the superclass):
SELECT e.ssn, e.name, e.salary, g.eng_type
FROM a_employee e JOIN a_engineer g ON g.ssn = e.ssn;
-- Employees in no subclass (partial specialization):
SELECT name FROM a_employee e
WHERE NOT EXISTS (SELECT 1 FROM a_secretary s WHERE s.ssn = e.ssn)
  AND NOT EXISTS (SELECT 1 FROM a_engineer g WHERE g.ssn = e.ssn);

-- ---------- Option 8B: relations for subclasses only ----------
-- Only for TOTAL specialization (every vehicle is a car or a truck), best if disjoint.
CREATE TABLE b_car   (vehicle_id INTEGER PRIMARY KEY, license_no VARCHAR(10),
                      price INTEGER, max_speed INTEGER, no_of_passengers INTEGER);
CREATE TABLE b_truck (vehicle_id INTEGER PRIMARY KEY, license_no VARCHAR(10),
                      price INTEGER, no_of_axles INTEGER, tonnage NUMERIC(5,1));
INSERT INTO b_car VALUES (1,'BA1PA1234',3500000,180,5);
INSERT INTO b_truck VALUES (2,'NA2KHA999',6000000,3,10.5);
-- The superclass VEHICLE is recovered with an outer union:
SELECT vehicle_id, license_no, price, 'car' AS kind FROM b_car
UNION ALL
SELECT vehicle_id, license_no, price, 'truck' FROM b_truck;

-- ---------- Option 8C: single relation with one type attribute ----------
-- For DISJOINT subclasses; many NULLs if subclasses have many attributes.
CREATE TABLE c_employee (
    ssn          INTEGER PRIMARY KEY,
    name         VARCHAR(20),
    salary       INTEGER,
    job_type     VARCHAR(12) CHECK (job_type IN ('Secretary','Engineer','Technician')),
    typing_speed INTEGER,
    eng_type     VARCHAR(15),
    tgrade       INTEGER,
    -- subclass attributes may only be filled for the matching type
    CHECK (job_type = 'Secretary'  OR typing_speed IS NULL),
    CHECK (job_type = 'Engineer'   OR eng_type IS NULL),
    CHECK (job_type = 'Technician' OR tgrade IS NULL)
);
INSERT INTO c_employee VALUES (1,'Sita',30000,'Secretary',70,NULL,NULL),
                              (2,'Ram',50000,'Engineer',NULL,'Civil',NULL),
                              (3,'Gopal',45000,NULL,NULL,NULL,NULL);
SELECT name, job_type FROM c_employee;

-- ---------- Option 8D: single relation with several Boolean type flags ----------
-- For OVERLAPPING subclasses: a PART can be both manufactured and purchased.
CREATE TABLE d_part (
    part_no        INTEGER PRIMARY KEY,
    description    VARCHAR(20),
    mflag          INTEGER CHECK (mflag IN (0,1)),    -- is MANUFACTURED_PART
    drawing_no     VARCHAR(10),
    pflag          INTEGER CHECK (pflag IN (0,1)),    -- is PURCHASED_PART
    supplier_name  VARCHAR(20),
    list_price     INTEGER
);
INSERT INTO d_part VALUES (1,'Gear',1,'D-17',0,NULL,NULL),
                          (2,'Screw',0,NULL,1,'Acme',5),
                          (3,'Shaft',1,'D-21',1,'Globex',900);
SELECT description FROM d_part WHERE mflag = 1 AND pflag = 1;   -- overlap
