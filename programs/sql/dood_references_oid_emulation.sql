-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 5/6: Relationships via References; Object-Relational Features
-- Emulating object references (REF) in a relational system: OID-valued
-- attributes, single-valued and multi-valued references (arrays of OIDs),
-- inverse relationships kept consistent by triggers, navigation by path
-- expressions written as joins, dangling references, and DEREF as a function.
-- Dialect: PostgreSQL (arrays, PL/pgSQL triggers)
-- Run: psql -d testdb -f dood_references_oid_emulation.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS dood_ref CASCADE;
CREATE SCHEMA dood_ref;
SET search_path TO dood_ref;

-- One global OID generator, like an OODBMS object store
CREATE SEQUENCE oid_seq START 1000;

CREATE TABLE department (
    oid_     BIGINT PRIMARY KEY DEFAULT nextval('oid_seq'),
    dname    TEXT NOT NULL,
    has_emps BIGINT[] DEFAULT '{}'          -- multi-valued reference (inverse of works_for)
);
CREATE TABLE employee (
    oid_      BIGINT PRIMARY KEY DEFAULT nextval('oid_seq'),
    name      TEXT NOT NULL,
    works_for BIGINT REFERENCES department(oid_),   -- single-valued reference
    supervisor BIGINT REFERENCES employee(oid_)     -- self reference
);

-- Keep the inverse relationship works_for <-> has_emps consistent
CREATE FUNCTION maintain_inverse() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') AND OLD.works_for IS NOT NULL THEN
        UPDATE department SET has_emps = array_remove(has_emps, OLD.oid_) WHERE oid_ = OLD.works_for;
    END IF;
    IF TG_OP IN ('INSERT', 'UPDATE') AND NEW.works_for IS NOT NULL THEN
        UPDATE department SET has_emps = array_append(has_emps, NEW.oid_) WHERE oid_ = NEW.works_for;
    END IF;
    RETURN NULL;
END;
$$;
CREATE TRIGGER trg_inverse AFTER INSERT OR UPDATE OF works_for OR DELETE ON employee
    FOR EACH ROW EXECUTE FUNCTION maintain_inverse();

INSERT INTO department (dname) VALUES ('Research'), ('Admin');
INSERT INTO employee (name, works_for) VALUES ('Borg', (SELECT oid_ FROM department WHERE dname = 'Admin'));
INSERT INTO employee (name, works_for, supervisor)
SELECT v.n, d.oid_, b.oid_
FROM (VALUES ('Wong'), ('Smith'), ('Zelaya')) AS v(n)
JOIN department d ON d.dname = CASE WHEN v.n = 'Zelaya' THEN 'Admin' ELSE 'Research' END
CROSS JOIN (SELECT oid_ FROM employee WHERE name = 'Borg') b;

SELECT * FROM department ORDER BY oid_;
SELECT * FROM employee ORDER BY oid_;

-- Path expression  e.works_for.dname  and  e.supervisor.works_for.dname
SELECT e.name, d.dname AS works_for_dname, sd.dname AS supervisors_dept
FROM employee e
LEFT JOIN department d  ON d.oid_ = e.works_for
LEFT JOIN employee   s  ON s.oid_ = e.supervisor
LEFT JOIN department sd ON sd.oid_ = s.works_for
ORDER BY e.name;

-- Navigating the multi-valued reference d.has_emps
SELECT d.dname, e.name
FROM department d CROSS JOIN LATERAL unnest(d.has_emps) AS r(emp_oid)
JOIN employee e ON e.oid_ = r.emp_oid
ORDER BY d.dname, e.name;

-- Moving an employee updates both sides
UPDATE employee SET works_for = (SELECT oid_ FROM department WHERE dname = 'Admin') WHERE name = 'Smith';
SELECT dname, has_emps FROM department ORDER BY oid_;

-- DEREF: turn an OID into the referenced object (as a row value)
CREATE FUNCTION deref_emp(p_oid BIGINT) RETURNS employee LANGUAGE sql STABLE AS
  $$ SELECT * FROM employee WHERE oid_ = p_oid $$;
SELECT (deref_emp(e.supervisor)).name AS boss, e.name FROM employee e WHERE e.supervisor IS NOT NULL;

-- Dangling references: arrays cannot carry FOREIGN KEYs, so check them
UPDATE department SET has_emps = array_append(has_emps, 999999) WHERE dname = 'Research';
SELECT d.dname, r.emp_oid AS dangling_oid
FROM department d CROSS JOIN LATERAL unnest(d.has_emps) r(emp_oid)
WHERE NOT EXISTS (SELECT 1 FROM employee e WHERE e.oid_ = r.emp_oid);

-- The single-valued reference is protected by its FOREIGN KEY:
-- EXPECTED ERROR: insert or update violates foreign key constraint
INSERT INTO employee (name, works_for) VALUES ('Ghost', 424242);

SET search_path TO public;
DROP SCHEMA dood_ref CASCADE;
