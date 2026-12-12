-- Course: CSC475 Advanced Database
-- Unit 1: SQL and Advanced Features - Stored Procedures
-- CREATE PROCEDURE / CALL, IN and INOUT parameters, validation with RAISE,
-- transaction control (COMMIT inside a procedure), batch processing, and
-- the difference between a procedure and a function.
-- Dialect: PostgreSQL 11+ (PL/pgSQL)
-- Run: psql -d testdb -f adb_stored_procedures.sql
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS adb_proc CASCADE;
CREATE SCHEMA adb_proc;
SET search_path TO adb_proc;

CREATE TABLE account (acc_no INTEGER PRIMARY KEY, holder VARCHAR(20),
                      balance NUMERIC(12,2) NOT NULL CHECK (balance >= 0));
CREATE TABLE txn_log (log_id SERIAL PRIMARY KEY, acc_no INTEGER, kind VARCHAR(10),
                      amount NUMERIC(12,2), logged_at TIMESTAMP DEFAULT now());
INSERT INTO account VALUES (1,'Hari',10000),(2,'Sita',5000),(3,'Ram',0);

-- 1. A procedure that performs a fund transfer. Procedures return no value;
--    they are invoked with CALL and may manage transactions.
CREATE PROCEDURE transfer(p_from INTEGER, p_to INTEGER, p_amount NUMERIC)
LANGUAGE plpgsql AS $$
DECLARE
    v_balance NUMERIC;
BEGIN
    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'amount must be positive, got %', p_amount;
    END IF;

    SELECT balance INTO v_balance FROM account WHERE acc_no = p_from FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'account % does not exist', p_from;
    END IF;
    IF v_balance < p_amount THEN
        RAISE EXCEPTION 'insufficient balance in account % (has %, needs %)',
                        p_from, v_balance, p_amount;
    END IF;

    UPDATE account SET balance = balance - p_amount WHERE acc_no = p_from;
    UPDATE account SET balance = balance + p_amount WHERE acc_no = p_to;
    INSERT INTO txn_log (acc_no, kind, amount) VALUES (p_from, 'debit', p_amount),
                                                      (p_to, 'credit', p_amount);
    RAISE NOTICE 'transferred % from % to %', p_amount, p_from, p_to;
END;
$$;

CALL transfer(1, 2, 2500);
SELECT * FROM account ORDER BY acc_no;
-- EXPECTED ERROR: insufficient balance (the whole CALL is rolled back)
CALL transfer(3, 1, 100);

-- 2. INOUT parameter: the procedure hands a value back to the caller
CREATE PROCEDURE count_rich(IN p_limit NUMERIC, INOUT p_count INTEGER DEFAULT NULL)
LANGUAGE plpgsql AS $$
BEGIN
    SELECT COUNT(*) INTO p_count FROM account WHERE balance >= p_limit;
END;
$$;
CALL count_rich(5000);            -- psql prints p_count

-- 3. Transaction control inside a procedure: commit every row separately so
--    a failure late in the batch keeps the earlier work (only allowed when
--    CALL is not itself inside an explicit transaction block).
CREATE PROCEDURE add_interest(p_rate NUMERIC)
LANGUAGE plpgsql AS $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN SELECT acc_no FROM account ORDER BY acc_no LOOP
        UPDATE account SET balance = ROUND(balance * (1 + p_rate / 100), 2)
        WHERE acc_no = r.acc_no;
        INSERT INTO txn_log (acc_no, kind, amount) VALUES (r.acc_no, 'interest', p_rate);
        COMMIT;
    END LOOP;
END;
$$;
CALL add_interest(5);
SELECT * FROM account ORDER BY acc_no;
SELECT acc_no, kind, amount FROM txn_log ORDER BY log_id;

-- 4. Procedure that calls another procedure, with an exception handler that
--    turns errors into log entries instead of aborting
CREATE PROCEDURE try_transfer(p_from INTEGER, p_to INTEGER, p_amount NUMERIC)
LANGUAGE plpgsql AS $$
BEGIN
    CALL transfer(p_from, p_to, p_amount);
EXCEPTION
    WHEN OTHERS THEN
        INSERT INTO txn_log (acc_no, kind, amount) VALUES (p_from, 'failed', p_amount);
        RAISE NOTICE 'transfer failed: %', SQLERRM;
END;
$$;
CALL try_transfer(3, 1, 99999);
SELECT acc_no, kind, amount FROM txn_log WHERE kind = 'failed';

-- Procedure vs function:
--   * a FUNCTION returns a value and can be used inside SELECT; it cannot COMMIT.
--   * a PROCEDURE is run with CALL, returns values only through INOUT/OUT
--     parameters, and can COMMIT / ROLLBACK.

DROP PROCEDURE try_transfer(INTEGER, INTEGER, NUMERIC);
SET search_path TO public;
DROP SCHEMA adb_proc CASCADE;
