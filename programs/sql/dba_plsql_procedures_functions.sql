-- Course: CSC414 Database Administration
-- Unit 3: Introduction of PL/SQL, Stored Procedure, Functions
-- PL/SQL block structure (DECLARE-BEGIN-EXCEPTION-END), variables with
-- %TYPE/%ROWTYPE, control structures, explicit cursors, predefined and
-- user-defined exceptions, stored procedures with IN/OUT parameters, and
-- stored functions used in SQL.
-- Dialect: Oracle Database 19c PL/SQL (SQL*Plus)
-- Run: sqlplus hr/hr@orclpdb1 @dba_plsql_procedures_functions.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

SET SERVEROUTPUT ON

CREATE TABLE pl_emp (
    empno  NUMBER PRIMARY KEY,
    ename  VARCHAR2(20),
    job    VARCHAR2(15),
    salary NUMBER(10,2),
    deptno NUMBER
);
INSERT INTO pl_emp VALUES (1, 'Asha',   'MANAGER', 80000, 10);
INSERT INTO pl_emp VALUES (2, 'Bikash', 'CLERK',   30000, 10);
INSERT INTO pl_emp VALUES (3, 'Chhiri', 'ANALYST', 55000, 20);
INSERT INTO pl_emp VALUES (4, 'Dawa',   'CLERK',   28000, 20);
COMMIT;

-- 1. Anonymous block: variables, SELECT INTO, IF, loops
DECLARE
    v_name   pl_emp.ename%TYPE;
    v_sal    pl_emp.salary%TYPE;
    v_total  NUMBER := 0;
BEGIN
    SELECT ename, salary INTO v_name, v_sal FROM pl_emp WHERE empno = 1;
    IF v_sal > 50000 THEN
        DBMS_OUTPUT.PUT_LINE(v_name || ' is a high earner');
    ELSIF v_sal > 30000 THEN
        DBMS_OUTPUT.PUT_LINE(v_name || ' is a mid earner');
    ELSE
        DBMS_OUTPUT.PUT_LINE(v_name || ' is a low earner');
    END IF;

    FOR i IN 1 .. 5 LOOP            -- numeric FOR loop
        v_total := v_total + i;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Sum 1..5 = ' || v_total);
END;
/

-- 2. Explicit cursor with %ROWTYPE and cursor attributes
DECLARE
    CURSOR c_emp IS SELECT * FROM pl_emp ORDER BY salary DESC;
    r c_emp%ROWTYPE;
BEGIN
    OPEN c_emp;
    LOOP
        FETCH c_emp INTO r;
        EXIT WHEN c_emp%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(RPAD(r.ename, 10) || r.salary);
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Rows fetched: ' || c_emp%ROWCOUNT);
    CLOSE c_emp;
END;
/

-- 3. Exceptions: predefined (NO_DATA_FOUND, TOO_MANY_ROWS) and user-defined
DECLARE
    v_name pl_emp.ename%TYPE;
    e_bad_salary EXCEPTION;
    v_sal NUMBER := -5;
BEGIN
    BEGIN
        SELECT ename INTO v_name FROM pl_emp WHERE empno = 99;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('No employee 99');
    END;
    BEGIN
        SELECT ename INTO v_name FROM pl_emp WHERE job = 'CLERK';
    EXCEPTION
        WHEN TOO_MANY_ROWS THEN DBMS_OUTPUT.PUT_LINE('More than one clerk');
    END;
    IF v_sal < 0 THEN
        RAISE e_bad_salary;
    END IF;
EXCEPTION
    WHEN e_bad_salary THEN DBMS_OUTPUT.PUT_LINE('Salary cannot be negative');
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- 4. Stored procedure with IN and OUT parameters
CREATE OR REPLACE PROCEDURE raise_salary (
    p_empno   IN  pl_emp.empno%TYPE,
    p_percent IN  NUMBER DEFAULT 10,
    p_new_sal OUT pl_emp.salary%TYPE
) AS
BEGIN
    IF p_percent <= 0 OR p_percent > 50 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Raise must be between 0 and 50 percent');
    END IF;
    UPDATE pl_emp SET salary = salary * (1 + p_percent / 100)
    WHERE empno = p_empno
    RETURNING salary INTO p_new_sal;
    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Employee ' || p_empno || ' not found');
    END IF;
END raise_salary;
/
SHOW ERRORS

DECLARE
    v_new NUMBER;
BEGIN
    raise_salary(2, 15, v_new);                              -- positional
    DBMS_OUTPUT.PUT_LINE('New salary: ' || v_new);
    raise_salary(p_empno => 4, p_new_sal => v_new);          -- named, default 10%
    DBMS_OUTPUT.PUT_LINE('New salary: ' || v_new);
    COMMIT;
END;
/
-- From SQL*Plus:  VARIABLE s NUMBER   EXEC raise_salary(3, 5, :s)   PRINT s

-- 5. Stored function, callable from SQL
CREATE OR REPLACE FUNCTION annual_tax (p_monthly IN NUMBER) RETURN NUMBER
    DETERMINISTIC
AS
    v_yearly NUMBER := p_monthly * 12;
BEGIN
    RETURN CASE
             WHEN v_yearly <= 500000 THEN v_yearly * 0.01
             WHEN v_yearly <= 700000 THEN 5000 + (v_yearly - 500000) * 0.10
             ELSE 25000 + (v_yearly - 700000) * 0.20
           END;
END annual_tax;
/
SELECT ename, salary, annual_tax(salary) AS tax FROM pl_emp ORDER BY tax DESC;

-- 6. Function returning a value computed with a cursor FOR loop
CREATE OR REPLACE FUNCTION dept_payroll (p_deptno IN NUMBER) RETURN NUMBER AS
    v_total NUMBER := 0;
BEGIN
    FOR r IN (SELECT salary FROM pl_emp WHERE deptno = p_deptno) LOOP
        v_total := v_total + r.salary;
    END LOOP;
    RETURN v_total;
END;
/
SELECT dept_payroll(10) AS d10, dept_payroll(20) AS d20 FROM dual;

-- 7. Dictionary: stored code, status and errors
SELECT object_name, object_type, status FROM user_objects
WHERE object_type IN ('PROCEDURE', 'FUNCTION');
SELECT text FROM user_source WHERE name = 'ANNUAL_TAX' ORDER BY line;
ALTER PROCEDURE raise_salary COMPILE;

DROP FUNCTION dept_payroll;
DROP FUNCTION annual_tax;
DROP PROCEDURE raise_salary;
DROP TABLE pl_emp PURGE;
