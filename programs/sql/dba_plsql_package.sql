-- Course: CSC414 Database Administration
-- Unit 3: Managing Database Objects - Package
-- A PL/SQL package: the specification (public interface: types, constants,
-- procedures, functions, exceptions) and the body (implementation and private
-- helpers), package state, overloading, and a bulk operation with FORALL.
-- Dialect: Oracle Database 19c PL/SQL
-- Run: sqlplus hr/hr@orclpdb1 @dba_plsql_package.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

SET SERVEROUTPUT ON

CREATE TABLE pk_account (acc_no NUMBER PRIMARY KEY, holder VARCHAR2(30),
                         balance NUMBER(12,2) CHECK (balance >= 0));
CREATE TABLE pk_txn (txn_id NUMBER GENERATED ALWAYS AS IDENTITY, acc_no NUMBER,
                     kind VARCHAR2(10), amount NUMBER(12,2), txn_time DATE DEFAULT SYSDATE);
INSERT INTO pk_account VALUES (101, 'Hari', 10000);
INSERT INTO pk_account VALUES (102, 'Sita', 5000);
INSERT INTO pk_account VALUES (103, 'Gopal', 0);
COMMIT;

-- ===== Specification: what other programs can see =====
CREATE OR REPLACE PACKAGE bank_pkg AS
    c_min_balance CONSTANT NUMBER := 0;
    e_insufficient_funds EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_insufficient_funds, -20100);

    TYPE t_acc_list IS TABLE OF pk_account.acc_no%TYPE;

    PROCEDURE deposit  (p_acc IN NUMBER, p_amount IN NUMBER);
    PROCEDURE withdraw (p_acc IN NUMBER, p_amount IN NUMBER);
    PROCEDURE transfer (p_from IN NUMBER, p_to IN NUMBER, p_amount IN NUMBER);
    FUNCTION  balance_of (p_acc IN NUMBER) RETURN NUMBER;
    FUNCTION  balance_of (p_holder IN VARCHAR2) RETURN NUMBER;   -- overloaded
    PROCEDURE add_interest (p_accounts IN t_acc_list, p_rate IN NUMBER);
    FUNCTION  txn_count RETURN NUMBER;                            -- package state
END bank_pkg;
/

-- ===== Body: the implementation =====
CREATE OR REPLACE PACKAGE BODY bank_pkg AS
    g_txn_count NUMBER := 0;                  -- private, persists for the session

    PROCEDURE log_txn (p_acc NUMBER, p_kind VARCHAR2, p_amount NUMBER) IS   -- private
    BEGIN
        INSERT INTO pk_txn (acc_no, kind, amount) VALUES (p_acc, p_kind, p_amount);
        g_txn_count := g_txn_count + 1;
    END log_txn;

    PROCEDURE deposit (p_acc IN NUMBER, p_amount IN NUMBER) IS
    BEGIN
        UPDATE pk_account SET balance = balance + p_amount WHERE acc_no = p_acc;
        log_txn(p_acc, 'DEPOSIT', p_amount);
    END deposit;

    PROCEDURE withdraw (p_acc IN NUMBER, p_amount IN NUMBER) IS
        v_bal NUMBER;
    BEGIN
        SELECT balance INTO v_bal FROM pk_account WHERE acc_no = p_acc FOR UPDATE;
        IF v_bal - p_amount < c_min_balance THEN
            RAISE_APPLICATION_ERROR(-20100, 'Insufficient funds in ' || p_acc);
        END IF;
        UPDATE pk_account SET balance = balance - p_amount WHERE acc_no = p_acc;
        log_txn(p_acc, 'WITHDRAW', p_amount);
    END withdraw;

    PROCEDURE transfer (p_from IN NUMBER, p_to IN NUMBER, p_amount IN NUMBER) IS
    BEGIN
        SAVEPOINT before_transfer;
        withdraw(p_from, p_amount);
        deposit(p_to, p_amount);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO before_transfer;
            RAISE;
    END transfer;

    FUNCTION balance_of (p_acc IN NUMBER) RETURN NUMBER IS
        v_bal NUMBER;
    BEGIN
        SELECT balance INTO v_bal FROM pk_account WHERE acc_no = p_acc;
        RETURN v_bal;
    END balance_of;

    FUNCTION balance_of (p_holder IN VARCHAR2) RETURN NUMBER IS
        v_bal NUMBER;
    BEGIN
        SELECT SUM(balance) INTO v_bal FROM pk_account WHERE holder = p_holder;
        RETURN v_bal;
    END balance_of;

    PROCEDURE add_interest (p_accounts IN t_acc_list, p_rate IN NUMBER) IS
    BEGIN
        FORALL i IN 1 .. p_accounts.COUNT          -- one bulk statement, not a loop of statements
            UPDATE pk_account SET balance = ROUND(balance * (1 + p_rate / 100), 2)
            WHERE acc_no = p_accounts(i);
        g_txn_count := g_txn_count + SQL%ROWCOUNT;
    END add_interest;

    FUNCTION txn_count RETURN NUMBER IS
    BEGIN
        RETURN g_txn_count;
    END txn_count;
END bank_pkg;
/
SHOW ERRORS

-- ===== Using the package =====
BEGIN
    bank_pkg.transfer(101, 102, 2500);
    bank_pkg.deposit(103, 1000);
    bank_pkg.add_interest(bank_pkg.t_acc_list(101, 102, 103), 5);
    DBMS_OUTPUT.PUT_LINE('Hari balance: ' || bank_pkg.balance_of(101));
    DBMS_OUTPUT.PUT_LINE('Sita balance: ' || bank_pkg.balance_of('Sita'));
    DBMS_OUTPUT.PUT_LINE('Operations this session: ' || bank_pkg.txn_count);
    COMMIT;
END;
/

-- Catching the package's named exception
BEGIN
    bank_pkg.transfer(103, 101, 999999);
EXCEPTION
    WHEN bank_pkg.e_insufficient_funds THEN
        DBMS_OUTPUT.PUT_LINE('Transfer refused: ' || SQLERRM);
END;
/

-- Package functions in SQL
SELECT acc_no, holder, bank_pkg.balance_of(acc_no) AS balance FROM pk_account;

-- Dictionary
SELECT object_name, object_type, status FROM user_objects WHERE object_name = 'BANK_PKG';
SELECT procedure_name, overload FROM user_procedures WHERE object_name = 'BANK_PKG';
-- Grant only the interface to an application user:
-- GRANT EXECUTE ON bank_pkg TO app_user;

DROP PACKAGE bank_pkg;          -- drops spec and body
DROP TABLE pk_txn PURGE;
DROP TABLE pk_account PURGE;
