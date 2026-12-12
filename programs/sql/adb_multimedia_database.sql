-- Course: CSC475 Advanced Database
-- Unit 5: Multimedia Database Concepts
-- Storing media as BLOBs (BYTEA) with descriptive metadata, content-based
-- retrieval using feature vectors (colour histograms) and Euclidean distance
-- for similarity search, and keyword/annotation-based retrieval.
-- Dialect: PostgreSQL
-- Run: psql -d testdb -f adb_multimedia_database.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_media CASCADE;
CREATE SCHEMA adb_media;
SET search_path TO adb_media;

CREATE TABLE media (
    media_id   SERIAL PRIMARY KEY,
    title      TEXT NOT NULL,
    mime_type  TEXT CHECK (mime_type IN ('image/png','image/jpeg','audio/mpeg','video/mp4')),
    content    BYTEA,                    -- the binary object itself (BLOB)
    size_bytes INTEGER GENERATED ALWAYS AS (octet_length(content)) STORED,
    width      INTEGER,
    height     INTEGER,
    duration_s NUMERIC(8,2),             -- audio / video only
    tags       TEXT[],                   -- annotations for keyword search
    histogram  REAL[]                    -- feature vector: share of red, green, blue, dark, bright
);

-- Tiny fake binary contents (in practice loaded by the application or
-- pg_read_binary_file on the server)
INSERT INTO media (title, mime_type, content, width, height, tags, histogram) VALUES
 ('Everest sunrise', 'image/jpeg', '\xFFD8FFE000104A464946'::BYTEA, 1920, 1080,
  ARRAY['mountain','sunrise','snow'], ARRAY[0.45, 0.15, 0.20, 0.05, 0.15]::REAL[]),
 ('Phewa lake',      'image/jpeg', '\xFFD8FFE1001845786966'::BYTEA, 1280, 720,
  ARRAY['lake','boat','pokhara'],    ARRAY[0.10, 0.25, 0.45, 0.05, 0.15]::REAL[]),
 ('Rhododendron',    'image/png',  '\x89504E470D0A1A0A'::BYTEA,    800, 600,
  ARRAY['flower','red','forest'],    ARRAY[0.60, 0.25, 0.05, 0.05, 0.05]::REAL[]),
 ('Annapurna dusk',  'image/jpeg', '\xFFD8FFDB0043000806'::BYTEA,  1920, 1080,
  ARRAY['mountain','sunset','snow'], ARRAY[0.40, 0.10, 0.25, 0.15, 0.10]::REAL[]);
INSERT INTO media (title, mime_type, content, duration_s, tags) VALUES
 ('Resham Firiri', 'audio/mpeg', '\x494433030000'::BYTEA, 215.5, ARRAY['folk','song','nepali']);

-- 1. Metadata queries (attribute-based retrieval)
SELECT media_id, title, mime_type, size_bytes, width || 'x' || height AS resolution
FROM media ORDER BY media_id;
SELECT title FROM media WHERE mime_type LIKE 'image/%' AND width >= 1280;

-- 2. Annotation / keyword retrieval
SELECT title FROM media WHERE tags && ARRAY['snow', 'lake'];

-- 3. Inspect the binary: first bytes identify the format ("magic number")
SELECT title, encode(substring(content FROM 1 FOR 4), 'hex') AS magic FROM media;

-- 4. Content-based retrieval: images most similar to "Everest sunrise" by
--    Euclidean distance between colour histograms (feature vectors)
CREATE FUNCTION euclidean(a REAL[], b REAL[]) RETURNS DOUBLE PRECISION
LANGUAGE sql IMMUTABLE AS $$
    SELECT sqrt(sum((x - y) ^ 2)) FROM unnest(a, b) AS t(x, y);
$$;

SELECT m.title, ROUND(euclidean(m.histogram, q.histogram)::NUMERIC, 4) AS distance
FROM media m, (SELECT histogram FROM media WHERE title = 'Everest sunrise') q
WHERE m.histogram IS NOT NULL AND m.title <> 'Everest sunrise'
ORDER BY distance;

-- 5. Query by example: user supplies a histogram ("mostly red picture")
SELECT title, ROUND(euclidean(histogram, ARRAY[0.7, 0.2, 0.05, 0.0, 0.05]::REAL[])::NUMERIC, 4) AS distance
FROM media WHERE histogram IS NOT NULL ORDER BY distance LIMIT 2;

-- 6. Range (threshold) similarity query
SELECT a.title, b.title
FROM media a JOIN media b ON a.media_id < b.media_id
WHERE euclidean(a.histogram, b.histogram) < 0.2;

-- Large objects can also be stored outside the row with the lo_* API
-- (lo_import / lo_export), or as files whose path is kept in the table.
-- Real systems index feature vectors with multidimensional indexes
-- (e.g. the pgvector extension's IVFFlat/HNSW indexes).

SET search_path TO public;
DROP SCHEMA adb_media CASCADE;
