-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 5: Complex Objects - Type Constructors set, list, bag, array; Structured vs Unstructured
-- A complex (composite) object: a DEPARTMENT with a set of locations, a list
-- of projects (ordered), each project with a nested list of workers - built
-- with arrays of composite types; querying inside collections (unnest,
-- ANY, containment @>), bag vs set semantics, and an unstructured part (JSONB).
-- Dialect: PostgreSQL (arrays, composite types, JSONB)
-- Run: psql -d testdb -f dood_collections_complex_objects.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS dood_coll CASCADE;
CREATE SCHEMA dood_coll;
SET search_path TO dood_coll;

CREATE TYPE worker_t  AS (ssn TEXT, name TEXT, hours NUMERIC(4,1));
CREATE TYPE project_t AS (pname TEXT, budget NUMERIC, workers worker_t[]);

-- CHECK constraints may not contain subqueries, so wrap the test in a function
CREATE FUNCTION is_set(a TEXT[]) RETURNS BOOLEAN LANGUAGE sql IMMUTABLE AS
  $$ SELECT cardinality(a) = (SELECT COUNT(DISTINCT x) FROM unnest(a) AS x) $$;

CREATE TABLE department (
    dnumber   INTEGER PRIMARY KEY,
    dname     TEXT,
    locations TEXT[],                 -- set (kept without duplicates by a check below)
    projects  project_t[],            -- list: order is meaningful
    extra     JSONB,                  -- unstructured / semi-structured part
    CONSTRAINT locations_is_set CHECK (is_set(locations))
);

INSERT INTO department VALUES
 (5, 'Research', ARRAY['Bellaire','Sugarland','Houston'],
  ARRAY[ ROW('ProductX', 50000, ARRAY[ROW('123','John',32.5)::worker_t, ROW('453','Joyce',20)::worker_t])::project_t,
         ROW('ProductY', 75000, ARRAY[ROW('123','John',7.5)::worker_t, ROW('333','Franklin',10)::worker_t])::project_t ],
  '{"phone": "713-555-0100", "head_photo": "dept5.jpg", "tags": ["lab", "r&d"]}'),
 (4, 'Administration', ARRAY['Stafford'],
  ARRAY[ ROW('Newbenefits', 20000, ARRAY[ROW('987','Jennifer',20)::worker_t])::project_t ],
  '{"phone": "713-555-0200"}');

-- EXPECTED ERROR: duplicate in a SET-valued attribute
INSERT INTO department (dnumber, dname, locations) VALUES (9, 'Dup', ARRAY['A','A']);

-- Navigate the complex object
SELECT dname, locations[1] AS first_location, cardinality(projects) AS n_projects,
       (projects[1]).pname AS first_project
FROM department ORDER BY dnumber;

-- Flatten (unnest) the nested collections: dept -> project -> worker
SELECT d.dname, p.pname, w.name, w.hours
FROM department d
CROSS JOIN LATERAL unnest(d.projects) AS p
CROSS JOIN LATERAL unnest(p.workers)  AS w
ORDER BY d.dname, p.pname, w.name;

-- Membership and containment queries on collections
SELECT dname FROM department WHERE 'Houston' = ANY (locations);
SELECT dname FROM department WHERE locations @> ARRAY['Bellaire','Houston'];

-- Bag vs set: the multiset of worker names keeps duplicates (John twice)
SELECT array_agg(w.name ORDER BY w.name)                 AS bag_of_workers,
       array_agg(DISTINCT w.name ORDER BY w.name)        AS set_of_workers
FROM department d, unnest(d.projects) p, unnest(p.workers) w
WHERE d.dnumber = 5;

-- Aggregation inside the object: total hours per project
SELECT d.dname, p.pname, (SELECT SUM(w.hours) FROM unnest(p.workers) w) AS total_hours
FROM department d, unnest(d.projects) p ORDER BY 1, 2;

-- Update part of a complex object: append a location, add a project to the list
UPDATE department SET locations = array_append(locations, 'Katy') WHERE dnumber = 5;
UPDATE department
SET projects = projects || ROW('ProductZ', 10000, ARRAY[]::worker_t[])::project_t
WHERE dnumber = 5;
SELECT dname, locations, cardinality(projects) FROM department WHERE dnumber = 5;

-- Unstructured part: query the JSONB document
SELECT dname, extra->>'phone' AS phone, extra->'tags' AS tags
FROM department WHERE extra ? 'head_photo';

-- Build a complex object back from flat relations (nesting) as JSON
SELECT jsonb_pretty(jsonb_build_object('dept', dname, 'projects',
       (SELECT jsonb_agg(jsonb_build_object('name', p.pname,
                 'workers', (SELECT jsonb_agg(w.name) FROM unnest(p.workers) w)))
        FROM unnest(projects) p)))
FROM department WHERE dnumber = 4;

SET search_path TO public;
DROP SCHEMA dood_coll CASCADE;
