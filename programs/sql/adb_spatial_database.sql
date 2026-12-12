-- Course: CSC475 Advanced Database
-- Unit 5: Spatial Database Concepts
-- Spatial data types (point, box, circle, polygon, path), spatial operators
-- (distance <->, containment @>, overlap &&), range queries, nearest-neighbour
-- (k-NN) queries, a spatial join and an R-tree-like GiST index.
-- Dialect: PostgreSQL built-in geometric types (no PostGIS needed; PostGIS
--          equivalents are shown in comments)
-- Run: psql -d testdb -f adb_spatial_database.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_spatial CASCADE;
CREATE SCHEMA adb_spatial;
SET search_path TO adb_spatial;

-- Coordinates are on a flat (x, y) grid in km for simplicity.
CREATE TABLE place (id SERIAL PRIMARY KEY, name TEXT, kind TEXT, location POINT);
CREATE TABLE district (name TEXT PRIMARY KEY, boundary POLYGON);
CREATE TABLE road (name TEXT, route PATH);

INSERT INTO place (name, kind, location) VALUES
 ('Bir Hospital',      'hospital', POINT(5, 5)),
 ('Teaching Hospital', 'hospital', POINT(4, 9)),
 ('Patan Hospital',    'hospital', POINT(6, 2)),
 ('Ratna Park',        'park',     POINT(5, 6)),
 ('Bhaktapur Durbar',  'heritage', POINT(15, 4)),
 ('TU Kirtipur',       'college',  POINT(1, 1)),
 ('Amrit Campus',      'college',  POINT(4, 7));

INSERT INTO district VALUES
 ('Kathmandu', POLYGON '((0,3),(10,3),(10,12),(0,12))'),
 ('Lalitpur',  POLYGON '((0,-2),(10,-2),(10,3),(0,3))'),
 ('Bhaktapur', POLYGON '((10,0),(20,0),(20,8),(10,8))');

INSERT INTO road VALUES ('Ring Road', PATH '[(0,0),(10,0),(10,10),(0,10)]'),
                        ('Arniko Highway', PATH '[(5,5),(15,4),(25,3)]');

-- 1. Distance between two points  (PostGIS: ST_Distance)
SELECT a.name, b.name, ROUND((a.location <-> b.location)::NUMERIC, 2) AS km
FROM place a, place b WHERE a.name = 'Ratna Park' AND b.kind = 'hospital' ORDER BY km;

-- 2. Range query: places inside a rectangle (window query)
SELECT name FROM place WHERE location <@ BOX '((3,4),(6,8))';

-- 3. Within-distance query: places within 3 km of Ratna Park (circle)
SELECT name FROM place WHERE location <@ CIRCLE(POINT(5, 6), 3) AND name <> 'Ratna Park';

-- 4. Point-in-polygon spatial join: which district is each place in?
--    (PostGIS: ST_Contains(d.boundary, p.location))
SELECT p.name, d.name AS district
FROM place p JOIN district d ON d.boundary @> p.location ORDER BY d.name, p.name;

-- 5. k-nearest neighbours: 2 hospitals closest to TU Kirtipur
SELECT name, ROUND((location <-> POINT(1, 1))::NUMERIC, 2) AS km
FROM place WHERE kind = 'hospital' ORDER BY location <-> POINT(1, 1) LIMIT 2;

-- 6. Area, centre and bounding box of regions; do two regions touch/overlap?
SELECT name, area(box(boundary)) AS bbox_area, center(box(boundary)) AS bbox_centre
FROM district;
SELECT a.name, b.name, a.boundary && b.boundary AS bounding_boxes_overlap
FROM district a, district b WHERE a.name < b.name;

-- 7. Length of a road (polyline)
SELECT name, ROUND(length(route)::NUMERIC, 2) AS km FROM road;

-- 8. Spatial aggregation: number of places per district and kind
SELECT d.name, p.kind, COUNT(*) FROM place p JOIN district d ON d.boundary @> p.location
GROUP BY d.name, p.kind ORDER BY d.name, p.kind;

-- 9. GiST index (an R-tree-like structure) accelerates <@, @>, && and <-> (k-NN)
CREATE INDEX idx_place_location ON place USING gist (location);
CREATE INDEX idx_district_boundary ON district USING gist (boundary);
SET enable_seqscan = off;          -- tiny table; force the index for demonstration
EXPLAIN SELECT name FROM place ORDER BY location <-> POINT(1, 1) LIMIT 2;
RESET enable_seqscan;

-- With PostGIS (real-world lat/long on a spheroid) the same ideas read:
--   CREATE TABLE place (name TEXT, geom geography(Point, 4326));
--   SELECT name FROM place WHERE ST_DWithin(geom, ST_MakePoint(85.32, 27.70)::geography, 3000);

SET search_path TO public;
DROP SCHEMA adb_spatial CASCADE;
