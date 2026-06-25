-- ============================================================
-- Bank Customer Risk & Profitability Dashboard
-- Step 2: Create raw tables
-- ============================================================

DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id        INTEGER PRIMARY KEY,
    age                INTEGER,
    gender             TEXT,
    region             TEXT,
    employment_status  TEXT,
    annual_income      NUMERIC,
    credit_score       INTEGER,
    customer_since     DATE,
    segment            TEXT
);

CREATE TABLE loans (
    loan_id             INTEGER PRIMARY KEY,
    customer_id         INTEGER REFERENCES customers(customer_id),
    loan_type           TEXT,
    loan_amount         NUMERIC,
    interest_rate       NUMERIC,
    term_months         INTEGER,
    origination_date    DATE,
    outstanding_balance NUMERIC,
    dti_ratio           NUMERIC,
    status              TEXT,
    is_default          INTEGER
);

CREATE TABLE transactions (
    transaction_id    INTEGER PRIMARY KEY,
    customer_id       INTEGER REFERENCES customers(customer_id),
    transaction_date  DATE,
    transaction_type  TEXT,
    amount            NUMERIC,
    channel           TEXT
);
