-- [validation] Data Validation: Quantify invalid transactions occurring before user signup_date and check orphaned user_ids
SELECT
    COUNT(*) AS total_raw_txns,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS pre_signup_txns,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS pre_signup_pct,
    SUM(CASE WHEN u.user_id IS NULL THEN 1 ELSE 0 END) AS orphaned_user_txns,
    SUM(CASE WHEN t.txn_date >= u.signup_date THEN 1 ELSE 0 END) AS valid_txns
FROM transactions AS t
LEFT JOIN users AS u
    ON t.user_id = u.user_id;

-- [question_a] Question A: Overall platform summary — total registered users, active transacting users, valid transactions, total GTV (KES), and average transaction value
SELECT
    (SELECT COUNT(*) FROM users) AS total_registered_users,
    COUNT(DISTINCT t.user_id) AS active_transacting_users,
    COUNT(t.txn_id) AS valid_transactions,
    ROUND(SUM(t.amount), 2) AS total_gtv_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM valid_transactions AS t;

-- [question_b] Question B: Transaction volume, active users, total GTV, and revenue share by product
SELECT
    t.product,
    COUNT(t.txn_id) AS txn_count,
    COUNT(DISTINCT t.user_id) AS unique_users,
    ROUND(SUM(t.amount), 2) AS total_gtv_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes,
    ROUND(100.0 * SUM(t.amount) / (SELECT SUM(amount) FROM valid_transactions), 2) AS gtv_share_pct
FROM valid_transactions AS t
GROUP BY t.product
ORDER BY total_gtv_kes DESC;

-- [question_c] Question C: User base, active transacting users, and GTV performance across counties
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS registered_users,
    COUNT(DISTINCT t.user_id) AS active_users,
    COUNT(t.txn_id) AS valid_txns,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_gtv_kes,
    ROUND(COALESCE(SUM(t.amount), 0) / COUNT(DISTINCT u.user_id), 2) AS arpu_kes
FROM users AS u
LEFT JOIN valid_transactions AS t
    ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY total_gtv_kes DESC;

-- [question_d] Question D: Acquisition channel efficiency — registered users, activation rate (%), total GTV, and ARPU
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS registered_users,
    COUNT(DISTINCT t.user_id) AS activated_users,
    ROUND(100.0 * COUNT(DISTINCT t.user_id) / COUNT(DISTINCT u.user_id), 2) AS activation_rate_pct,
    COUNT(t.txn_id) AS valid_txns,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_gtv_kes,
    ROUND(COALESCE(SUM(t.amount), 0) / COUNT(DISTINCT u.user_id), 2) AS arpu_kes
FROM users AS u
LEFT JOIN valid_transactions AS t
    ON u.user_id = t.user_id
GROUP BY u.acquisition_channel
ORDER BY total_gtv_kes DESC;

-- [question_e] Question E: Monthly Active Users (MAU), valid transaction volume, and monthly GTV trend
SELECT
    SUBSTR(t.txn_date, 1, 7) AS txn_month,
    COUNT(DISTINCT t.user_id) AS mau,
    COUNT(t.txn_id) AS txn_count,
    ROUND(SUM(t.amount), 2) AS monthly_gtv_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM valid_transactions AS t
GROUP BY SUBSTR(t.txn_date, 1, 7)
ORDER BY txn_month;

-- [question_f] Question F: Top 10 highest-value PesaPap users by cumulative valid GTV
SELECT
    u.user_id,
    u.county,
    u.acquisition_channel,
    u.signup_date,
    COUNT(t.txn_id) AS txn_count,
    ROUND(SUM(t.amount), 2) AS total_gtv_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM users AS u
INNER JOIN valid_transactions AS t
    ON u.user_id = t.user_id
GROUP BY u.user_id, u.county, u.acquisition_channel, u.signup_date
ORDER BY total_gtv_kes DESC
LIMIT 10;

-- [question_g] Question G (CTE + CASE WHEN + LAG): Month-over-Month (MoM) GTV growth rate and performance classification
WITH monthly_metrics AS (
    SELECT
        SUBSTR(txn_date, 1, 7) AS txn_month,
        COUNT(DISTINCT user_id) AS mau,
        COUNT(txn_id) AS txn_count,
        ROUND(SUM(amount), 2) AS monthly_gtv
    FROM valid_transactions
    GROUP BY SUBSTR(txn_date, 1, 7)
),
mom_comparison AS (
    SELECT
        txn_month,
        mau,
        txn_count,
        monthly_gtv,
        LAG(monthly_gtv) OVER (ORDER BY txn_month) AS prev_month_gtv
    FROM monthly_metrics
)
SELECT
    txn_month,
    mau,
    txn_count,
    monthly_gtv,
    prev_month_gtv,
    ROUND(100.0 * (monthly_gtv - prev_month_gtv) / prev_month_gtv, 2) AS mom_growth_pct,
    CASE
        WHEN prev_month_gtv IS NULL THEN 'Baseline Month'
        WHEN txn_month = '2026-06' THEN 'Incomplete Month (Cutoff Jun 13)'
        WHEN monthly_gtv > prev_month_gtv THEN 'MoM Growth'
        ELSE 'MoM Contraction'
    END AS growth_status
FROM mom_comparison
ORDER BY txn_month;

-- [question_h] Question H (CTE + CASE WHEN + LAG): User repeat-transaction cadence and inter-transaction day intervals
WITH ordered_txns AS (
    SELECT
        user_id,
        txn_id,
        txn_date,
        amount,
        LAG(txn_date) OVER (PARTITION BY user_id ORDER BY txn_date, txn_id) AS prev_txn_date,
        LAG(amount) OVER (PARTITION BY user_id ORDER BY txn_date, txn_id) AS prev_amount
    FROM valid_transactions
),
interval_classified AS (
    SELECT
        user_id,
        txn_id,
        txn_date,
        amount,
        CAST(JULIANDAY(txn_date) - JULIANDAY(prev_txn_date) AS INTEGER) AS days_since_prev_txn,
        CASE
            WHEN prev_txn_date IS NULL THEN '1. First Transaction'
            WHEN JULIANDAY(txn_date) - JULIANDAY(prev_txn_date) <= 7 THEN '2. Fast Repeat (0-7 days)'
            WHEN JULIANDAY(txn_date) - JULIANDAY(prev_txn_date) <= 30 THEN '3. Monthly Repeat (8-30 days)'
            ELSE '4. Dormant Return (>30 days)'
        END AS repeat_cadence
    FROM ordered_txns
)
SELECT
    repeat_cadence,
    COUNT(*) AS txn_count,
    COUNT(DISTINCT user_id) AS unique_users,
    ROUND(AVG(days_since_prev_txn), 1) AS avg_gap_days,
    ROUND(AVG(amount), 2) AS avg_txn_value_kes,
    ROUND(SUM(amount), 2) AS total_gtv_kes
FROM interval_classified
GROUP BY repeat_cadence
ORDER BY repeat_cadence;
