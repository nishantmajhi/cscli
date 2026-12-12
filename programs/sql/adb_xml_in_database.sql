-- Course: CSC475 Advanced Database
-- Unit 5: Advanced Database Models and Applications (XML data in the database)
-- The XML data type, well-formedness checking, XPath queries, shredding XML
-- into rows with XMLTABLE, and publishing relational data as XML with the
-- SQL/XML functions XMLELEMENT, XMLATTRIBUTES, XMLFOREST and XMLAGG.
-- Dialect: PostgreSQL built with libxml (the default for distribution packages)
-- Run: psql -d testdb -f adb_xml_in_database.sql
-- Checked on: PostgreSQL 18 parser (syntax only; no server available here)

DROP SCHEMA IF EXISTS adb_xml CASCADE;
CREATE SCHEMA adb_xml;
SET search_path TO adb_xml;

CREATE TABLE catalog (id SERIAL PRIMARY KEY, doc XML);

INSERT INTO catalog (doc) VALUES (XMLPARSE(DOCUMENT
'<library>
   <book isbn="9780133970777" year="2016">
     <title>Fundamentals of Database Systems</title>
     <author>Elmasri</author><author>Navathe</author>
     <price currency="NPR">1450</price>
   </book>
   <book isbn="9780073523323" year="2010">
     <title>Database System Concepts</title>
     <author>Silberschatz</author><author>Korth</author><author>Sudarshan</author>
     <price currency="NPR">1200</price>
   </book>
   <book isbn="9780262033848" year="2009">
     <title>Introduction to Algorithms</title>
     <author>Cormen</author>
     <price currency="NPR">1800</price>
   </book>
 </library>'));

-- 1. Well-formedness: the XML type rejects malformed text
SELECT xml_is_well_formed('<a><b></a>') AS bad, xml_is_well_formed('<a><b/></a>') AS good;
-- EXPECTED ERROR: invalid XML content
INSERT INTO catalog (doc) VALUES ('<unclosed>');

-- 2. XPath: returns an array of matching nodes / values
SELECT xpath('/library/book/title/text()', doc) AS titles FROM catalog;
SELECT xpath('count(/library/book)', doc) AS number_of_books FROM catalog;
SELECT xpath('/library/book[price > 1300]/@isbn', doc) AS expensive_isbns FROM catalog;
SELECT xpath_exists('/library/book[author="Cormen"]', doc) AS has_cormen FROM catalog;

-- 3. XMLTABLE: shred XML into a relational result (one row per book)
SELECT x.*
FROM catalog,
     XMLTABLE('/library/book' PASSING doc
              COLUMNS isbn    TEXT    PATH '@isbn',
                      year    INTEGER PATH '@year',
                      title   TEXT    PATH 'title',
                      price   NUMERIC PATH 'price',
                      authors INTEGER PATH 'count(author)') AS x
ORDER BY x.year;

-- Store the shredded data in a normal table
CREATE TABLE book AS
SELECT x.isbn, x.title, x.year, x.price
FROM catalog, XMLTABLE('/library/book' PASSING doc
              COLUMNS isbn TEXT PATH '@isbn', title TEXT PATH 'title',
                      year INTEGER PATH '@year', price NUMERIC PATH 'price') AS x;

-- 4. Publishing: relational rows -> XML
SELECT XMLELEMENT(NAME book,
                  XMLATTRIBUTES(isbn AS isbn, year AS year),
                  XMLFOREST(title AS title, price AS price))
FROM book ORDER BY year;

-- All books in one document with XMLAGG
SELECT XMLELEMENT(NAME catalog,
                  XMLAGG(XMLELEMENT(NAME item, XMLATTRIBUTES(isbn AS id), title)
                         ORDER BY title)) AS catalog_xml
FROM book;

-- 5. Whole tables / queries as XML
SELECT query_to_xml('SELECT isbn, title FROM adb_xml.book WHERE year > 2009', TRUE, FALSE, '');

-- 6. Serializing back to text
SELECT XMLSERIALIZE(CONTENT XMLELEMENT(NAME note, 'hello') AS TEXT) AS as_text;

SET search_path TO public;
DROP SCHEMA adb_xml CASCADE;
