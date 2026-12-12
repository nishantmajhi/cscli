-- Course: CSC475 Advanced Database
-- Unit 4: NOSQL Systems - Document-based stores (JSON inside an RDBMS)
-- Storing schemaless JSON documents in a JSONB column, the -> ->> #> @> ?
-- operators, JSON path queries, updating documents with jsonb_set, building
-- JSON from relational rows, expanding JSON arrays to rows, and a GIN index.
-- Dialect: PostgreSQL (JSONB; SQL/JSON path)
-- Run: psql -d testdb -f adb_json_document_store.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_json CASCADE;
CREATE SCHEMA adb_json;
SET search_path TO adb_json;

-- A "collection" of documents: each row is one document with its own shape
CREATE TABLE products (id SERIAL PRIMARY KEY, doc JSONB NOT NULL);

INSERT INTO products (doc) VALUES
 ('{"name": "Laptop", "brand": "Dell", "price": 95000,
    "specs": {"ram_gb": 16, "cpu": "i7"}, "tags": ["electronics", "computer"],
    "reviews": [{"user": "ram", "stars": 5}, {"user": "sita", "stars": 4}]}'),
 ('{"name": "Phone", "brand": "Samsung", "price": 45000,
    "specs": {"ram_gb": 8, "camera_mp": 108}, "tags": ["electronics", "mobile"],
    "reviews": [{"user": "hari", "stars": 3}]}'),
 ('{"name": "Rice Cooker", "brand": "Baltra", "price": 4500,
    "tags": ["kitchen"], "warranty_years": 2}');

-- 1. -> returns JSON, ->> returns text; #>> follows a path
SELECT doc->>'name' AS name, doc->'specs' AS specs_json,
       doc#>>'{specs,ram_gb}' AS ram, (doc->>'price')::INTEGER AS price
FROM products;

-- 2. Filtering on document content
SELECT doc->>'name' FROM products WHERE (doc->>'price')::INTEGER < 50000;
SELECT doc->>'name' FROM products WHERE doc ? 'warranty_years';          -- key exists
SELECT doc->>'name' FROM products WHERE doc @> '{"brand": "Dell"}';      -- containment
SELECT doc->>'name' FROM products WHERE doc->'tags' ? 'mobile';          -- array element

-- 3. SQL/JSON path language
SELECT doc->>'name' FROM products WHERE doc @? '$.reviews[*] ? (@.stars >= 5)';
SELECT doc->>'name' AS name,
       jsonb_path_query_array(doc, '$.reviews[*].user') AS reviewers
FROM products;

-- 4. Expanding nested arrays into rows (unnesting a document)
SELECT p.doc->>'name' AS product, r->>'user' AS reviewer, (r->>'stars')::INTEGER AS stars
FROM products p, jsonb_array_elements(p.doc->'reviews') AS r;
SELECT p.doc->>'name' AS product, ROUND(AVG((r->>'stars')::NUMERIC), 2) AS avg_stars
FROM products p, jsonb_array_elements(p.doc->'reviews') AS r
GROUP BY p.doc->>'name';

-- 5. Listing keys and their types (schema discovery)
SELECT DISTINCT key, jsonb_typeof(doc->key) AS type
FROM products, jsonb_object_keys(doc) AS key ORDER BY key;

-- 6. Updating documents
UPDATE products SET doc = jsonb_set(doc, '{price}', '89000') WHERE doc->>'name' = 'Laptop';
UPDATE products SET doc = doc || '{"in_stock": true}';                  -- add a field
UPDATE products SET doc = doc - 'warranty_years' WHERE id = 3;          -- remove a field
UPDATE products SET doc = jsonb_set(doc, '{reviews}',
       COALESCE(doc->'reviews', '[]') || '[{"user": "gita", "stars": 5}]')
WHERE doc->>'name' = 'Phone';                                           -- append to array
SELECT id, jsonb_pretty(doc) FROM products ORDER BY id;

-- 7. From relational rows to JSON (e.g. for a REST API)
CREATE TABLE customer (cid INTEGER PRIMARY KEY, name TEXT, city TEXT);
INSERT INTO customer VALUES (1, 'Bikash', 'Kathmandu'), (2, 'Anita', 'Pokhara');
SELECT row_to_json(c) FROM customer c;
SELECT jsonb_build_object('id', cid, 'name', name, 'address', jsonb_build_object('city', city))
FROM customer;
SELECT jsonb_agg(c ORDER BY c.cid) AS all_customers FROM customer c;

-- 8. From JSON to relational rows
SELECT * FROM jsonb_to_recordset('[{"a": 1, "b": "x"}, {"a": 2, "b": "y"}]') AS t(a INTEGER, b TEXT);

-- 9. GIN index for containment / existence queries on large collections
CREATE INDEX idx_products_doc ON products USING gin (doc);
CREATE INDEX idx_products_price ON products (((doc->>'price')::INTEGER));   -- expression index
EXPLAIN SELECT * FROM products WHERE doc @> '{"brand": "Samsung"}';

-- 10. Partial schema enforcement with a CHECK constraint
ALTER TABLE products ADD CONSTRAINT doc_has_name CHECK (doc ? 'name');
-- EXPECTED ERROR: violates check constraint "doc_has_name"
INSERT INTO products (doc) VALUES ('{"brand": "NoName"}');

SET search_path TO public;
DROP SCHEMA adb_json CASCADE;
