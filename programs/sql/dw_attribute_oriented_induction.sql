-- Course: CSC410 Data Warehousing and Data Mining
-- Unit 4: Data Generalization by Attribute-Oriented Induction (AOI)
-- AOI on a student relation (Han & Kamber style): collect the task-relevant
-- data, remove attributes with too many distinct values and no hierarchy
-- (name), generalize the others by climbing concept hierarchies (city ->
-- country, birth date -> age range, GPA -> grade band), merge identical
-- generalized tuples with a count, and present the prime relation with
-- t-weights and a class comparison (graduate vs undergraduate, d-weights).
-- Dialect: standard SQL (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < dw_attribute_oriented_induction.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS city_hierarchy;
DROP TABLE IF EXISTS major_hierarchy;

CREATE TABLE student (name VARCHAR(20), gender CHAR(1), major VARCHAR(12), birth_city VARCHAR(15),
                      birth_year INTEGER, residence VARCHAR(15), gpa DECIMAL(3,2), status VARCHAR(10));
-- Concept hierarchies stored as tables
CREATE TABLE city_hierarchy  (city VARCHAR(15) PRIMARY KEY, country VARCHAR(15));
CREATE TABLE major_hierarchy (major VARCHAR(12) PRIMARY KEY, field VARCHAR(12));

INSERT INTO city_hierarchy VALUES ('Kathmandu','Nepal'),('Pokhara','Nepal'),('Butwal','Nepal'),
  ('Delhi','India'),('Mumbai','India'),('Toronto','Canada'),('Vancouver','Canada');
INSERT INTO major_hierarchy VALUES ('CSIT','Science'),('Physics','Science'),('Chemistry','Science'),
  ('Economics','Business'),('Accounting','Business'),('Music','Arts');
INSERT INTO student VALUES
 ('Asha','F','CSIT','Kathmandu',2000,'Kathmandu',3.67,'graduate'),
 ('Bikash','M','Physics','Pokhara',1998,'Kathmandu',3.70,'graduate'),
 ('Chandra','M','CSIT','Delhi',1997,'Lalitpur',3.83,'graduate'),
 ('Dipa','F','Chemistry','Toronto',1996,'Kathmandu',3.50,'graduate'),
 ('Eka','M','CSIT','Mumbai',1999,'Kathmandu',3.90,'graduate'),
 ('Firoj','M','Physics','Butwal',1999,'Butwal',3.52,'graduate'),
 ('Gita','F','Music','Vancouver',2004,'Pokhara',2.90,'undergrad'),
 ('Hari','M','Economics','Pokhara',2005,'Pokhara',3.10,'undergrad'),
 ('Indra','M','CSIT','Kathmandu',2004,'Kathmandu',3.40,'undergrad'),
 ('Januka','F','Accounting','Butwal',2005,'Butwal',2.75,'undergrad'),
 ('Kiran','M','Physics','Delhi',2004,'Kathmandu',3.20,'undergrad');

-- Step 1: distinct-value counts decide what to remove or generalize
-- (attribute threshold = 3 distinct values here)
SELECT COUNT(DISTINCT name) AS name_vals, COUNT(DISTINCT major) AS major_vals,
       COUNT(DISTINCT birth_city) AS city_vals, COUNT(DISTINCT birth_year) AS year_vals,
       COUNT(DISTINCT residence) AS residence_vals, COUNT(DISTINCT gpa) AS gpa_vals
FROM student WHERE status = 'graduate';
-- name: many values, no hierarchy -> REMOVE
-- residence: no hierarchy defined here, not task-relevant -> REMOVE
-- major -> field, birth_city -> country, birth_year -> age range, gpa -> band: GENERALIZE

-- Step 2: generalize and merge identical tuples (count = accumulated support)
SELECT s.gender, m.field AS major, c.country AS birth_country,
       CASE WHEN 2024 - s.birth_year BETWEEN 16 AND 20 THEN '16..20'
            WHEN 2024 - s.birth_year BETWEEN 21 AND 25 THEN '21..25'
            ELSE '26..30' END AS age_range,
       CASE WHEN s.gpa >= 3.75 THEN 'excellent'
            WHEN s.gpa >= 3.50 THEN 'very good'
            WHEN s.gpa >= 3.00 THEN 'good' ELSE 'fair' END AS gpa_band,
       COUNT(*) AS cnt
FROM student s
JOIN major_hierarchy m ON m.major = s.major
JOIN city_hierarchy c  ON c.city  = s.birth_city
WHERE s.status = 'graduate'
GROUP BY 1, 2, 3, 4, 5
ORDER BY cnt DESC, 1, 2, 3;

-- Step 3: climb further (country -> {Nepal, foreign}) when there are still
-- too many tuples; drop gender to reach the generalization threshold.
-- Present with t-weight = count / total (typicality of each rule)
WITH g AS (
    SELECT m.field AS major,
           CASE WHEN c.country = 'Nepal' THEN 'Nepal' ELSE 'foreign' END AS birth_place,
           CASE WHEN s.gpa >= 3.50 THEN 'very good+' ELSE 'below 3.5' END AS gpa_band
    FROM student s
    JOIN major_hierarchy m ON m.major = s.major
    JOIN city_hierarchy c  ON c.city  = s.birth_city
    WHERE s.status = 'graduate')
SELECT major, birth_place, gpa_band, COUNT(*) AS cnt,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM g), 1) AS t_weight_pct
FROM g GROUP BY major, birth_place, gpa_band ORDER BY cnt DESC, birth_place;

-- Step 4: class comparison (target = graduate, contrasting = undergrad)
-- d-weight = share of a generalized tuple that belongs to each class
WITH g AS (
    SELECT s.status, m.field AS major,
           CASE WHEN c.country = 'Nepal' THEN 'Nepal' ELSE 'foreign' END AS birth_place
    FROM student s
    JOIN major_hierarchy m ON m.major = s.major
    JOIN city_hierarchy c  ON c.city  = s.birth_city)
SELECT major, birth_place,
       SUM(CASE WHEN status = 'graduate'  THEN 1 ELSE 0 END) AS graduate_cnt,
       SUM(CASE WHEN status = 'undergrad' THEN 1 ELSE 0 END) AS undergrad_cnt,
       ROUND(100.0 * SUM(CASE WHEN status = 'graduate' THEN 1 ELSE 0 END) / COUNT(*), 1) AS d_weight_grad_pct
FROM g GROUP BY major, birth_place ORDER BY major, birth_place;

-- Quantitative characteristic rule read off the result, e.g.
--   graduate(x) => (major = Science AND birth_place = Nepal) [t: ...%]
--               OR (major = Science AND birth_place = foreign) [t: ...%]

DROP TABLE student;
DROP TABLE city_hierarchy;
DROP TABLE major_hierarchy;
