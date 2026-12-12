-- ============================================================================
-- PesaPap growth analytics: SQL queries (SQLite dialect)
-- Tables: users(user_id PK), transactions(txn_id PK, user_id FK), experiment(user_id PK/FK)
--
-- DATA RULE: the validation query shows that ~31% of transactions are dated
-- BEFORE the user's signup_date, which is impossible. Every analytical query
-- below (a-h) therefore uses the CTE `valid_txns`, which keeps only rows with
-- txn_date >= signup_date. Only the validation query reads the raw table.
--
-- Each statement starts with a "-- Query <id>" line so the notebook can load it.
-- ============================================================================


-- Query V: Validation. How many transactions happen before the user signed up,
-- how many users and how much money does that affect, and is it material?
SELECT
    COUNT(*)                                                        AS total_txns,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)     AS txns_before_signup,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)
          / COUNT(*), 2)                                            AS pct_txns_before_signup,
    COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date
                        THEN t.user_id END)                         AS users_affected,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END) AS kes_before_signup,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END)
          / SUM(t.amount), 2)                                       AS pct_value_before_signup
FROM transactions AS t
JOIN users        AS u ON u.user_id = t.user_id;


-- Query a: What is the headline size of the business? Registered users, active
-- users, activation rate, valid transactions, total payment volume (TPV) and
-- average transaction value.
WITH valid_txns AS (
    SELECT t.*
    FROM transactions AS t
    JOIN users        AS u ON u.user_id = t.user_id
    WHERE t.txn_date >= u.signup_date
)
SELECT
    (SELECT COUNT(*) FROM users)                                    AS registered_users,
    COUNT(DISTINCT v.user_id)                                       AS active_users,
    ROUND(100.0 * COUNT(DISTINCT v.user_id)
          / (SELECT COUNT(*) FROM users), 1)                        AS activation_rate_pct,
    COUNT(*)                                                        AS valid_txns,
    SUM(v.amount)                                                   AS tpv_kes,
    ROUND(AVG(v.amount), 0)                                         AS avg_txn_value_kes
FROM valid_txns AS v;


-- Query b: Which products drive volume? Transactions, TPV, average ticket and
-- each product's share of total transactions and of total TPV.
WITH valid_txns AS (
    SELECT t.*
    FROM transactions AS t
    JOIN users        AS u ON u.user_id = t.user_id
    WHERE t.txn_date >= u.signup_date
)
SELECT
    v.product                                                       AS product,
    COUNT(*)                                                        AS txns,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)              AS pct_of_txns,
    SUM(v.amount)                                                   AS tpv_kes,
    ROUND(100.0 * SUM(v.amount) / SUM(SUM(v.amount)) OVER (), 1)    AS pct_of_tpv,
    ROUND(AVG(v.amount), 0)                                         AS avg_txn_value_kes
FROM valid_txns AS v
GROUP BY v.product
ORDER BY tpv_kes DESC;


-- Query c: Which counties are strongest? Registered users, activation rate and
-- TPV per registered user by county.
WITH valid_txns AS (
    SELECT t.*
    FROM transactions AS t
    JOIN users        AS u ON u.user_id = t.user_id
    WHERE t.txn_date >= u.signup_date
),
user_totals AS (
    SELECT user_id, COUNT(*) AS txns, SUM(amount) AS tpv
    FROM valid_txns
    GROUP BY user_id
)
SELECT
    u.county                                                        AS county,
    COUNT(*)                                                        AS registered_users,
    COUNT(ut.user_id)                                               AS active_users,
    ROUND(100.0 * COUNT(ut.user_id) / COUNT(*), 1)                  AS activation_rate_pct,
    COALESCE(SUM(ut.tpv), 0)                                        AS tpv_kes,
    ROUND(1.0 * COALESCE(SUM(ut.tpv), 0) / COUNT(*), 0)             AS tpv_per_registered_user_kes
FROM users AS u
LEFT JOIN user_totals AS ut ON ut.user_id = u.user_id
GROUP BY u.county
ORDER BY tpv_kes DESC;


-- Query d: Which acquisition channels bring the most valuable users?
-- Registered users, activation rate, transactions per active user and TPV per
-- registered user by channel.
WITH valid_txns AS (
    SELECT t.*
    FROM transactions AS t
    JOIN users        AS u ON u.user_id = t.user_id
    WHERE t.txn_date >= u.signup_date
),
user_totals AS (
    SELECT user_id, COUNT(*) AS txns, SUM(amount) AS tpv
    FROM valid_txns
    GROUP BY user_id
)
SELECT
    u.acquisition_channel                                           AS acquisition_channel,
    COUNT(*)                                                        AS registered_users,
    COUNT(ut.user_id)                                               AS active_users,
    ROUND(100.0 * COUNT(ut.user_id) / COUNT(*), 1)                  AS activation_rate_pct,
    ROUND(1.0 * COALESCE(SUM(ut.txns), 0) / NULLIF(COUNT(ut.user_id), 0), 2) AS txns_per_active_user,
    COALESCE(SUM(ut.tpv), 0)                                        AS tpv_kes,
    ROUND(1.0 * COALESCE(SUM(ut.tpv), 0) / COUNT(*), 0)             AS tpv_per_registered_user_kes
FROM users AS u
LEFT JOIN user_totals AS ut ON ut.user_id = u.user_id
GROUP BY u.acquisition_channel
ORDER BY tpv_per_registered_user_kes DESC;


-- Query e: Who are the 10 highest-value users? User, county, channel, number of
-- transactions and total TPV (useful for VIP / concentration checks).
WITH valid_txns AS (
    SELECT t.*
    FROM transactions AS t
    JOIN users        AS u ON u.user_id = t.user_id
    WHERE t.txn_date >= u.signup_date
)
SELECT
    u.user_id                                                       AS user_id,
    u.county                                                        AS county,
    u.acquisition_channel                                           AS acquisition_channel,
    COUNT(*)                                                        AS txns,
    SUM(v.amount)                                                   AS tpv_kes
FROM valid_txns AS v
JOIN users      AS u ON u.user_id = v.user_id
GROUP BY u.user_id, u.county, u.acquisition_channel
ORDER BY tpv_kes DESC
LIMIT 10;


-- Query f: How is activity trending by month? Monthly active users (MAU),
-- transactions and TPV. January starts on the 15th and June ends on the 13th,
-- so those two months are flagged as partial.
WITH valid_txns AS (
    SELECT t.*
    FROM transactions AS t
    JOIN users        AS u ON u.user_id = t.user_id
    WHERE t.txn_date >= u.signup_date
)
SELECT
    STRFTIME('%Y-%m', v.txn_date)                                   AS txn_month,
    CASE WHEN STRFTIME('%Y-%m', v.txn_date) IN ('2026-01', '2026-06')
         THEN 'partial' ELSE 'full' END                             AS month_coverage,
    COUNT(DISTINCT v.user_id)                                       AS monthly_active_users,
    COUNT(*)                                                        AS txns,
    SUM(v.amount)                                                   AS tpv_kes,
    ROUND(1.0 * COUNT(*) / COUNT(DISTINCT v.user_id), 2)            AS txns_per_active_user
FROM valid_txns AS v
GROUP BY STRFTIME('%Y-%m', v.txn_date)
ORDER BY txn_month;


-- Query g: How fast is TPV growing month over month, and is each month a
-- growth, decline or flat month? Uses a CTE, LAG and CASE WHEN. Growth within
-- +/-2% is labelled Flat. Months touching the data edges are flagged partial.
WITH valid_txns AS (
    SELECT t.*
    FROM transactions AS t
    JOIN users        AS u ON u.user_id = t.user_id
    WHERE t.txn_date >= u.signup_date
),
monthly AS (
    SELECT
        STRFTIME('%Y-%m', v.txn_date) AS txn_month,
        COUNT(*)                      AS txns,
        SUM(v.amount)                 AS tpv_kes
    FROM valid_txns AS v
    GROUP BY STRFTIME('%Y-%m', v.txn_date)
)
SELECT
    m.txn_month                                                     AS txn_month,
    m.tpv_kes                                                       AS tpv_kes,
    LAG(m.tpv_kes) OVER (ORDER BY m.txn_month)                      AS prev_month_tpv_kes,
    ROUND(100.0 * (m.tpv_kes - LAG(m.tpv_kes) OVER (ORDER BY m.txn_month))
          / LAG(m.tpv_kes) OVER (ORDER BY m.txn_month), 1)          AS mom_growth_pct,
    CASE
        WHEN LAG(m.tpv_kes) OVER (ORDER BY m.txn_month) IS NULL THEN 'First month'
        WHEN 100.0 * (m.tpv_kes - LAG(m.tpv_kes) OVER (ORDER BY m.txn_month))
             / LAG(m.tpv_kes) OVER (ORDER BY m.txn_month) >  2     THEN 'Growth'
        WHEN 100.0 * (m.tpv_kes - LAG(m.tpv_kes) OVER (ORDER BY m.txn_month))
             / LAG(m.tpv_kes) OVER (ORDER BY m.txn_month) < -2     THEN 'Decline'
        ELSE 'Flat'
    END                                                             AS trend_label,
    CASE WHEN m.txn_month IN ('2026-01', '2026-06')
         THEN 'partial month' ELSE 'full month' END                 AS coverage
FROM monthly AS m
ORDER BY m.txn_month;


-- Query h: How soon do users come back? For every transaction, use LAG to get
-- the same user's previous transaction date, bucket the gap with CASE WHEN and
-- count transactions per bucket (repeat-usage rhythm).
WITH valid_txns AS (
    SELECT t.*
    FROM transactions AS t
    JOIN users        AS u ON u.user_id = t.user_id
    WHERE t.txn_date >= u.signup_date
),
gaps AS (
    SELECT
        v.user_id,
        v.txn_id,
        v.txn_date,
        JULIANDAY(v.txn_date)
          - JULIANDAY(LAG(v.txn_date) OVER (PARTITION BY v.user_id
                                            ORDER BY v.txn_date, v.txn_id)) AS days_since_prev_txn
    FROM valid_txns AS v
),
bucketed AS (
    SELECT
        g.*,
        CASE
            WHEN g.days_since_prev_txn IS NULL THEN '0. First transaction'
            WHEN g.days_since_prev_txn <= 7    THEN '1. Within 7 days'
            WHEN g.days_since_prev_txn <= 30   THEN '2. 8-30 days'
            WHEN g.days_since_prev_txn <= 60   THEN '3. 31-60 days'
            ELSE '4. Over 60 days'
        END AS gap_bucket
    FROM gaps AS g
)
SELECT
    b.gap_bucket                                                    AS gap_bucket,
    COUNT(*)                                                        AS txns,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)              AS pct_of_txns,
    COUNT(DISTINCT b.user_id)                                       AS users
FROM bucketed AS b
GROUP BY b.gap_bucket
ORDER BY b.gap_bucket;
