-- Course: CSC475 Advanced Database
-- Unit 1: SQL and Advanced Features - Stored Functions
-- SQL-language and PL/pgSQL functions: parameters and defaults, variables,
-- IF/CASE, loops, %TYPE/%ROWTYPE, exceptions, functions returning a table
-- (RETURNS TABLE / SETOF) and using functions inside queries.
-- Dialect: PostgreSQL (PL/pgSQL)
-- Run: psql -d testdb -f adb_plpgsql_functions.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS adb_func CASCADE;
CREATE SCHEMA adb_func;
SET search_path TO adb_func;

CREATE TABLE employee (emp_id INTEGER PRIMARY KEY, name VARCHAR(20),
                       dept VARCHAR(10), salary NUMERIC(10,2), join_date DATE);
INSERT INTO employee VALUES (1,'Aakash','IT',75000,'2015-04-01'),(2,'Bimala','IT',52000,'2020-08-15'),
  (3,'Chhatra','HR',43000,'2018-01-10'),(4,'Dristi','HR',61000,'2012-11-20'),
  (5,'Emon','Sales',39000,'2023-02-01');

-- 1. A simple SQL function (body is a single query)
CREATE FUNCTION annual_salary(monthly NUMERIC) RETURNS NUMERIC
LANGUAGE sql IMMUTABLE AS $$
    SELECT monthly * 12;
$$;
SELECT name, annual_salary(salary) FROM employee;

-- 2. PL/pgSQL with variables, IF/ELSIF and a default parameter
CREATE FUNCTION tax_amount(income NUMERIC, rebate NUMERIC DEFAULT 0)
RETURNS NUMERIC LANGUAGE plpgsql AS $$
DECLARE
    taxable NUMERIC := income - rebate;
    tax     NUMERIC := 0;
BEGIN
    IF taxable <= 500000 THEN
        tax := taxable * 0.01;
    ELSIF taxable <= 700000 THEN
        tax := 5000 + (taxable - 500000) * 0.10;
    ELSE
        tax := 25000 + (taxable - 700000) * 0.20;
    END IF;
    RETURN ROUND(tax, 2);
END;
$$;
SELECT name, salary * 12 AS yearly, tax_amount(salary * 12) AS tax,
       tax_amount(salary * 12, 100000) AS tax_with_rebate
FROM employee;

-- 3. Loops: WHILE and FOR over an integer range
CREATE FUNCTION factorial(n INTEGER) RETURNS NUMERIC LANGUAGE plpgsql AS $$
DECLARE
    result NUMERIC := 1;
BEGIN
    IF n < 0 THEN
        RAISE EXCEPTION 'factorial of negative number % is undefined', n;
    END IF;
    FOR i IN 2..n LOOP
        result := result * i;
    END LOOP;
    RETURN result;
END;
$$;
SELECT factorial(5) AS f5, factorial(20) AS f20;

CREATE FUNCTION is_prime(n INTEGER) RETURNS BOOLEAN LANGUAGE plpgsql AS $$
DECLARE
    d INTEGER := 2;
BEGIN
    IF n < 2 THEN RETURN FALSE; END IF;
    WHILE d * d <= n LOOP
        IF n % d = 0 THEN RETURN FALSE; END IF;
        d := d + 1;
    END LOOP;
    RETURN TRUE;
END;
$$;
SELECT n FROM generate_series(1, 50) AS n WHERE is_prime(n);

-- 4. %TYPE and %ROWTYPE, SELECT INTO, NOT FOUND, OUT parameters
CREATE FUNCTION employee_info(p_id employee.emp_id%TYPE,
                              OUT emp_name VARCHAR, OUT years_served INTEGER)
LANGUAGE plpgsql AS $$
DECLARE
    rec employee%ROWTYPE;
BEGIN
    SELECT * INTO rec FROM employee WHERE emp_id = p_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'employee % not found', p_id;
    END IF;
    emp_name := rec.name;
    years_served := EXTRACT(YEAR FROM AGE(DATE '2026-01-01', rec.join_date));
END;
$$;
SELECT * FROM employee_info(4);

-- 5. Exception handling inside a function
CREATE FUNCTION safe_divide(a NUMERIC, b NUMERIC) RETURNS NUMERIC
LANGUAGE plpgsql AS $$
BEGIN
    RETURN a / b;
EXCEPTION
    WHEN division_by_zero THEN
        RAISE NOTICE 'division by zero, returning NULL';
        RETURN NULL;
END;
$$;
SELECT safe_divide(10, 4) AS ok, safe_divide(10, 0) AS by_zero;

-- 6. A table function: RETURNS TABLE, used in FROM like a table
CREATE FUNCTION dept_employees(p_dept VARCHAR)
RETURNS TABLE (emp_name VARCHAR, emp_salary NUMERIC, rank_in_dept BIGINT)
LANGUAGE sql STABLE AS $$
    SELECT name, salary, RANK() OVER (ORDER BY salary DESC)
    FROM employee WHERE dept = p_dept;
$$;
SELECT * FROM dept_employees('IT');

-- 7. RETURNS SETOF with RETURN NEXT inside a loop
CREATE FUNCTION salary_bands() RETURNS SETOF TEXT LANGUAGE plpgsql AS $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN SELECT name, salary FROM employee ORDER BY salary DESC LOOP
        RETURN NEXT r.name || ': ' ||
            CASE WHEN r.salary >= 60000 THEN 'high'
                 WHEN r.salary >= 45000 THEN 'medium' ELSE 'low' END;
    END LOOP;
    RETURN;
END;
$$;
SELECT * FROM salary_bands();

-- 8. Functions in WHERE and GROUP BY
SELECT dept, SUM(tax_amount(salary * 12)) AS dept_tax
FROM employee GROUP BY dept ORDER BY dept_tax DESC;

-- Listing and dropping functions
SELECT routine_name, data_type FROM information_schema.routines
WHERE routine_schema = 'adb_func' ORDER BY routine_name;
DROP FUNCTION safe_divide(NUMERIC, NUMERIC);

SET search_path TO public;
DROP SCHEMA adb_func CASCADE;
