-- Course: CSC475 Advanced Database
-- Unit 5: Deductive Database Concepts (Datalog rules as SQL views)
-- Facts are stored tables (the extensional database); rules are views (the
-- intensional database). Recursive rules such as ancestor and same-generation
-- become WITH RECURSIVE views; negation is NOT EXISTS (stratified).
-- Dialect: standard SQL WITH RECURSIVE (portable: SQLite and PostgreSQL)
-- Run: sqlite3 -header -column :memory: < adb_deductive_database.sql
-- Checked on: SQLite 3.45 (executed); PostgreSQL 18 parser (syntax only)

DROP VIEW IF EXISTS ancestor;
DROP VIEW IF EXISTS sibling;
DROP VIEW IF EXISTS grandparent;
DROP VIEW IF EXISTS same_generation;
DROP VIEW IF EXISTS childless;
DROP TABLE IF EXISTS parent;
DROP TABLE IF EXISTS person;

-- Facts:   parent(X, Y): X is a parent of Y.      person(X, gender).
CREATE TABLE person (name VARCHAR(10) PRIMARY KEY, gender CHAR(1));
CREATE TABLE parent (par VARCHAR(10), child VARCHAR(10), PRIMARY KEY (par, child));
INSERT INTO person VALUES ('ram','M'),('sita','F'),('lav','M'),('kush','M'),('maya','F'),
  ('hari','M'),('gita','F'),('arun','M'),('bina','F'),('chet','M');
INSERT INTO parent VALUES ('ram','lav'),('sita','lav'),('ram','kush'),('sita','kush'),
  ('lav','hari'),('maya','hari'),('lav','gita'),('kush','arun'),('hari','bina'),('arun','chet');

-- Rule: grandparent(X, Z) :- parent(X, Y), parent(Y, Z).
CREATE VIEW grandparent AS
    SELECT p1.par AS gp, p2.child AS gc FROM parent p1 JOIN parent p2 ON p1.child = p2.par;

-- Rule: sibling(X, Y) :- parent(P, X), parent(P, Y), X <> Y.
CREATE VIEW sibling AS
    SELECT DISTINCT a.child AS x, b.child AS y
    FROM parent a JOIN parent b ON a.par = b.par AND a.child <> b.child;

-- Recursive rules:
--   ancestor(X, Y) :- parent(X, Y).
--   ancestor(X, Y) :- parent(X, Z), ancestor(Z, Y).
CREATE VIEW ancestor AS
    WITH RECURSIVE anc(a, d) AS (
        SELECT par, child FROM parent
        UNION
        SELECT p.par, anc.d FROM parent p JOIN anc ON p.child = anc.a
    )
    SELECT a, d FROM anc;

-- Same generation (classic Datalog example):
--   sg(X, X) :- person(X).
--   sg(X, Y) :- parent(XP, X), sg(XP, YP), parent(YP, Y).
CREATE VIEW same_generation AS
    WITH RECURSIVE sg(x, y) AS (
        SELECT name, name FROM person
        UNION
        SELECT p1.child, p2.child
        FROM sg JOIN parent p1 ON p1.par = sg.x JOIN parent p2 ON p2.par = sg.y
    )
    SELECT x, y FROM sg WHERE x <> y;

-- Negation (stratified): childless(X) :- person(X), NOT parent(X, _).
CREATE VIEW childless AS
    SELECT name FROM person p WHERE NOT EXISTS (SELECT 1 FROM parent WHERE par = p.name);

-- Queries ("goals")
-- ?- grandparent(ram, Z).
SELECT gc FROM grandparent WHERE gp = 'ram' ORDER BY gc;
-- ?- sibling(lav, Y).
SELECT y FROM sibling WHERE x = 'lav';
-- ?- ancestor(X, chet).
SELECT a AS ancestor_of_chet FROM ancestor WHERE d = 'chet' ORDER BY a;
-- ?- ancestor(ram, Y).   (all descendants of ram)
SELECT d AS descendant_of_ram FROM ancestor WHERE a = 'ram' ORDER BY d;
-- ?- same_generation(bina, Y).   (cousins and other same-level relatives)
SELECT y FROM same_generation WHERE x = 'bina';
-- ?- childless(X), person(X, 'F').
SELECT c.name FROM childless c JOIN person p ON p.name = c.name WHERE p.gender = 'F';
-- Derived rule with a constant: ?- ancestor(X, Y), person(X, 'F').  (female ancestors)
SELECT DISTINCT a.a AS female_ancestor, a.d FROM ancestor a
JOIN person p ON p.name = a.a WHERE p.gender = 'F' ORDER BY 1, 2;
-- Adding a new fact changes every derived relation automatically
INSERT INTO parent VALUES ('chet', 'dev');
INSERT INTO person VALUES ('dev', 'M');
SELECT COUNT(*) AS ancestors_of_dev FROM ancestor WHERE d = 'dev';
