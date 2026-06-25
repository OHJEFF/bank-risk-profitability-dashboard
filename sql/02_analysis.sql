-- ============================================================
-- Bank Customer Risk & Profitability Dashboard
-- SQL Analysis Script
-- Author: [WEN JIE OH]
-- Database: PostgreSQL 16
-- ============================================================
-- This script analyses a simulated retail-banking portfolio
-- (5,000 customers, 6,259 loans, 50,028 transactions) to assess
-- credit risk, loan exposure, customer profitability and
-- expected loss.
-- ============================================================


-- ============================================================
-- Q1. Default rate by employment status
-- Business question: which customer group is most likely to default?
-- ============================================================
SELECT
    c.employment_status,
    COUNT(l.loan_id)                           AS total_loans,
    SUM(l.is_default)                          AS defaulted_loans,
    ROUND(AVG(l.is_default)::numeric * 100, 2) AS default_rate_pct
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
GROUP BY c.employment_status
ORDER BY default_rate_pct DESC;


-- ============================================================
-- Q2. Default rate and loan exposure by product type
-- Business question: which product carries the most risk / exposure?
-- ============================================================
SELECT
    loan_type,
    COUNT(*)                                   AS total_loans,
    ROUND(AVG(is_default)::numeric * 100, 2)   AS default_rate_pct,
    ROUND(SUM(outstanding_balance), 0)         AS total_exposure,
    ROUND(AVG(outstanding_balance), 0)         AS avg_exposure
FROM loans
GROUP BY loan_type
ORDER BY total_exposure DESC;


-- ============================================================
-- Q3. Default rate by credit-score band
-- Business question: is credit score a valid predictor of default?
-- ============================================================
SELECT
    CASE
        WHEN c.credit_score < 580 THEN '1. Poor (<580)'
        WHEN c.credit_score < 670 THEN '2. Fair (580-669)'
        WHEN c.credit_score < 740 THEN '3. Good (670-739)'
        ELSE '4. Excellent (740+)'
    END AS credit_band,
    COUNT(l.loan_id)                           AS total_loans,
    ROUND(AVG(l.is_default)::numeric * 100, 2) AS default_rate_pct
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
GROUP BY credit_band
ORDER BY credit_band;


-- ============================================================
-- Q4. Customer-level aggregation
-- Business question: total borrowing, exposure and default flag per customer.
-- LEFT JOIN keeps customers with no loans; COALESCE cleans NULLs.
-- ============================================================
SELECT
    c.customer_id,
    c.segment,
    c.credit_score,
    COUNT(l.loan_id)                        AS num_loans,
    COALESCE(SUM(l.loan_amount), 0)         AS total_borrowed,
    COALESCE(SUM(l.outstanding_balance), 0) AS total_exposure,
    MAX(l.is_default)                       AS ever_defaulted
FROM customers c
LEFT JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.segment, c.credit_score
ORDER BY total_exposure DESC;


-- ============================================================
-- Q5. Revenue contribution by customer segment
-- Revenue = fees + interest paid by the customer.
-- ============================================================
SELECT
    c.segment,
    COUNT(DISTINCT c.customer_id)                AS num_customers,
    ROUND(SUM(CASE WHEN t.transaction_type IN ('Fee','Interest')
                   THEN ABS(t.amount) ELSE 0 END), 0) AS total_revenue,
    ROUND(SUM(CASE WHEN t.transaction_type IN ('Fee','Interest')
                   THEN ABS(t.amount) ELSE 0 END)
          / COUNT(DISTINCT c.customer_id), 2)    AS revenue_per_customer
FROM customers c
JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.segment
ORDER BY total_revenue DESC;


-- ============================================================
-- Q6. Expected Loss by product  (EL = PD x LGD x EAD)
-- Industry-standard credit-risk metric.
--   PD  = historical default rate
--   LGD = 45% (industry assumption)
--   EAD = outstanding balance
-- ============================================================
SELECT
    loan_type,
    ROUND(AVG(is_default)::numeric, 4)                 AS pd_estimate,
    0.45                                               AS lgd_assumption,
    ROUND(SUM(outstanding_balance), 0)                 AS total_ead,
    ROUND(AVG(is_default)::numeric * 0.45
          * SUM(outstanding_balance), 0)               AS expected_loss
FROM loans
GROUP BY loan_type
ORDER BY expected_loss DESC;


-- ============================================================
-- Q7. High-risk customer watchlist
-- Definition: credit score < 580 AND total exposure > 100,000.
-- Actionable list for the risk team.
-- ============================================================
SELECT
    c.customer_id,
    c.segment,
    c.credit_score,
    COUNT(l.loan_id)                    AS num_loans,
    ROUND(SUM(l.outstanding_balance),0) AS total_exposure,
    MAX(l.is_default)                   AS ever_defaulted
FROM customers c
JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.segment, c.credit_score
HAVING c.credit_score < 580
   AND SUM(l.outstanding_balance) > 100000
ORDER BY total_exposure DESC;
