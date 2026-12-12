-- Course: CSC480 Distributed and Object Oriented Database
-- Unit 5: Encapsulation of Operations, Methods and Persistence
-- Encapsulation in an object-relational DBMS: the object's state lives in a
-- private schema that users cannot touch; its interface is a set of methods
-- (SECURITY DEFINER functions) in a public schema - constructor, observer
-- and mutator methods that enforce the class invariants. Users get EXECUTE
-- only. Persistence: objects created through the interface are stored.
-- Dialect: PostgreSQL (schemas, SECURITY DEFINER, roles)
-- Run: psql -d testdb -f dood_encapsulation_methods.sql   (as a superuser or CREATEROLE user)
-- Checked on: PostgreSQL 18 parser + PL/pgSQL parser (syntax only; no server available)

DROP SCHEMA IF EXISTS account_api CASCADE;
DROP SCHEMA IF EXISTS account_private CASCADE;
DROP ROLE IF EXISTS bank_teller;
CREATE SCHEMA account_private;       -- hidden state ("private attributes")
CREATE SCHEMA account_api;           -- visible interface ("public methods")
CREATE ROLE bank_teller LOGIN PASSWORD 'Teller#2024';

CREATE TABLE account_private.account (
    acc_no   SERIAL PRIMARY KEY,
    owner    TEXT NOT NULL,
    balance  NUMERIC(12,2) NOT NULL DEFAULT 0,
    history  TEXT[] NOT NULL DEFAULT '{}'
);

-- Constructor
CREATE FUNCTION account_api.open_account(p_owner TEXT, p_initial NUMERIC)
RETURNS INTEGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = account_private, pg_temp AS $$
DECLARE
    v_no INTEGER;
BEGIN
    IF p_initial < 500 THEN
        RAISE EXCEPTION 'minimum opening deposit is 500';
    END IF;
    INSERT INTO account (owner, balance, history)
    VALUES (p_owner, p_initial, ARRAY['open ' || p_initial]) RETURNING acc_no INTO v_no;
    RETURN v_no;
END;
$$;

-- Mutators: the invariant "balance >= 0" can only be broken from inside
CREATE FUNCTION account_api.deposit(p_acc INTEGER, p_amt NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql SECURITY DEFINER SET search_path = account_private, pg_temp AS $$
DECLARE
    v_bal NUMERIC;
BEGIN
    IF p_amt <= 0 THEN RAISE EXCEPTION 'amount must be positive'; END IF;
    UPDATE account SET balance = balance + p_amt, history = history || ('deposit ' || p_amt)
    WHERE acc_no = p_acc RETURNING balance INTO v_bal;
    IF NOT FOUND THEN RAISE EXCEPTION 'no account %', p_acc; END IF;
    RETURN v_bal;
END;
$$;

CREATE FUNCTION account_api.withdraw(p_acc INTEGER, p_amt NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql SECURITY DEFINER SET search_path = account_private, pg_temp AS $$
DECLARE
    v_bal NUMERIC;
BEGIN
    SELECT balance INTO v_bal FROM account WHERE acc_no = p_acc FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'no account %', p_acc; END IF;
    IF p_amt <= 0 OR p_amt > v_bal THEN
        RAISE EXCEPTION 'invalid withdrawal % (balance %)', p_amt, v_bal;
    END IF;
    UPDATE account SET balance = balance - p_amt, history = history || ('withdraw ' || p_amt)
    WHERE acc_no = p_acc RETURNING balance INTO v_bal;
    RETURN v_bal;
END;
$$;

-- Observer: exposes only what the interface chooses (not the history)
CREATE FUNCTION account_api.get_balance(p_acc INTEGER)
RETURNS NUMERIC LANGUAGE sql STABLE SECURITY DEFINER SET search_path = account_private, pg_temp AS
  $$ SELECT balance FROM account WHERE acc_no = p_acc $$;

-- Access control = encapsulation boundary
REVOKE ALL ON SCHEMA account_private FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA account_api FROM PUBLIC;
GRANT USAGE ON SCHEMA account_api TO bank_teller;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA account_api TO bank_teller;

-- Use the object only through its methods
SET ROLE bank_teller;
SELECT account_api.open_account('Asha', 1000)  AS acc;      -- returns 1
SELECT account_api.deposit(1, 250)             AS after_deposit;
SELECT account_api.withdraw(1, 200)            AS after_withdraw;
SELECT account_api.get_balance(1)              AS balance;
-- EXPECTED ERROR: invalid withdrawal (invariant protected by the method)
SELECT account_api.withdraw(1, 99999);
-- EXPECTED ERROR: permission denied for schema account_private (state is hidden)
UPDATE account_private.account SET balance = 1000000 WHERE acc_no = 1;
RESET ROLE;

-- The owner can see the persistent state, including the private history
SELECT acc_no, owner, balance, history FROM account_private.account;

DROP SCHEMA account_api CASCADE;
DROP SCHEMA account_private CASCADE;
DROP ROLE bank_teller;
