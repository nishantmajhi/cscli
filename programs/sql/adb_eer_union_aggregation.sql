-- Course: CSC475 Advanced Database
-- Unit 1: Enhanced ER Model - Union Types (Categories) and Aggregation
-- Maps an EER category (OWNER is a subset of the union PERSON u BANK u
-- COMPANY) using a surrogate key, and an aggregation (a relationship that
-- takes part in another relationship) to relations, then queries them.
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < adb_eer_union_aggregation.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS registered_vehicle;
DROP TABLE IF EXISTS person;
DROP TABLE IF EXISTS bank;
DROP TABLE IF EXISTS company;
DROP TABLE IF EXISTS owner;
DROP TABLE IF EXISTS monitors;
DROP TABLE IF EXISTS works_on;
DROP TABLE IF EXISTS manager;
DROP TABLE IF EXISTS project;
DROP TABLE IF EXISTS employee;

-- ===== Union type / category =====
-- The superclasses have DIFFERENT keys, so a surrogate key owner_id is created
-- for the category and added as a foreign key to every superclass.
CREATE TABLE owner (
    owner_id   INTEGER PRIMARY KEY,
    owner_type VARCHAR(7) CHECK (owner_type IN ('PERSON','BANK','COMPANY'))
);
CREATE TABLE person  (ssn VARCHAR(10) PRIMARY KEY, name VARCHAR(20), driver_license VARCHAR(10),
                      owner_id INTEGER UNIQUE REFERENCES owner(owner_id));
CREATE TABLE bank    (bname VARCHAR(20) PRIMARY KEY, baddress VARCHAR(30),
                      owner_id INTEGER UNIQUE REFERENCES owner(owner_id));
CREATE TABLE company (cname VARCHAR(20) PRIMARY KEY, caddress VARCHAR(30),
                      owner_id INTEGER UNIQUE REFERENCES owner(owner_id));
CREATE TABLE registered_vehicle (
    vehicle_id   VARCHAR(12) PRIMARY KEY,
    model        VARCHAR(20),
    owner_id     INTEGER NOT NULL REFERENCES owner(owner_id),
    purchase_date DATE
);

INSERT INTO owner VALUES (1,'PERSON'),(2,'BANK'),(3,'COMPANY'),(4,'PERSON');
INSERT INTO person VALUES ('P-01','Ramesh','DL-111',1),('P-02','Sunita','DL-222',4),
                          ('P-03','Kamal','DL-333',NULL);   -- a person who owns nothing
INSERT INTO bank VALUES ('Nabil Bank','Kathmandu',2);
INSERT INTO company VALUES ('Sajha Yatayat','Lalitpur',3);
INSERT INTO registered_vehicle VALUES ('BA-1-PA-11','Hyundai i20',1,'2022-03-01'),
  ('BA-2-KHA-22','Tata Bus',3,'2019-08-15'),('BA-3-CHA-33','Toyota Hilux',2,'2021-01-10'),
  ('BA-4-JA-44','Honda Shine',4,'2023-06-30'),('BA-5-PA-55','Tata Bus',3,'2020-02-02');

-- Who owns each vehicle? The owner may come from any of the three superclasses.
SELECT v.vehicle_id, v.model, o.owner_type,
       COALESCE(p.name, b.bname, c.cname) AS owner_name
FROM registered_vehicle v
JOIN owner o ON o.owner_id = v.owner_id
LEFT JOIN person  p ON p.owner_id = o.owner_id
LEFT JOIN bank    b ON b.owner_id = o.owner_id
LEFT JOIN company c ON c.owner_id = o.owner_id
ORDER BY v.vehicle_id;

-- Partial category: persons that are NOT owners
SELECT name FROM person WHERE owner_id IS NULL;

-- ===== Aggregation =====
-- EMPLOYEE --works_on-- PROJECT is treated as one higher-level entity, which
-- a MANAGER monitors. The aggregated relationship's key (ssn, pno) becomes the
-- foreign key of MONITORS.
CREATE TABLE employee (ssn INTEGER PRIMARY KEY, ename VARCHAR(20));
CREATE TABLE project  (pno INTEGER PRIMARY KEY, pname VARCHAR(20));
CREATE TABLE manager  (mid INTEGER PRIMARY KEY, mname VARCHAR(20));
CREATE TABLE works_on (ssn INTEGER REFERENCES employee(ssn),
                       pno INTEGER REFERENCES project(pno),
                       hours INTEGER,
                       PRIMARY KEY (ssn, pno));
CREATE TABLE monitors (mid INTEGER REFERENCES manager(mid),
                       ssn INTEGER, pno INTEGER,
                       since DATE,
                       PRIMARY KEY (mid, ssn, pno),
                       FOREIGN KEY (ssn, pno) REFERENCES works_on(ssn, pno));

INSERT INTO employee VALUES (1,'Asha'),(2,'Bijay'),(3,'Chandra');
INSERT INTO project VALUES (10,'Metro Rail'),(20,'Smart Grid');
INSERT INTO manager VALUES (100,'Dr. Pokharel'),(200,'Er. Gurung');
INSERT INTO works_on VALUES (1,10,20),(2,10,15),(2,20,25),(3,20,30);
INSERT INTO monitors VALUES (100,1,10,'2024-01-01'),(100,2,10,'2024-01-01'),(200,3,20,'2024-02-01');

-- Which (employee, project) assignments does each manager monitor?
SELECT m.mname, e.ename, p.pname, w.hours, mo.since
FROM monitors mo
JOIN manager m  ON m.mid = mo.mid
JOIN works_on w ON w.ssn = mo.ssn AND w.pno = mo.pno
JOIN employee e ON e.ssn = w.ssn
JOIN project p  ON p.pno = w.pno
ORDER BY m.mname, e.ename;

-- Assignments not monitored by anybody
SELECT e.ename, p.pname FROM works_on w
JOIN employee e ON e.ssn = w.ssn JOIN project p ON p.pno = w.pno
WHERE NOT EXISTS (SELECT 1 FROM monitors mo WHERE mo.ssn = w.ssn AND mo.pno = w.pno);
