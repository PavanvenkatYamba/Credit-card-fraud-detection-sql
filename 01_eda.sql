-- ============================================================
-- PROJECT : Credit Card Fraud Detection
-- FILE    : 01_eda.sql
-- DESC    : Exploratory Data Analysis
-- TOOL    : MySQL 8.0
-- ============================================================
USE fraud_project;

-- ── QUERY 1: Overall fraud rate ──────────────────────────────
-- Finding: Only 0.173% of transactions are fraud (492 out of 284,807)
-- This extreme imbalance is the core challenge in fraud detection
SELECT
  is_fraud,
  COUNT(*)                                             AS total_txns,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 3)  AS pct_of_total,
  ROUND(SUM(amount), 2)                                AS total_amount
FROM transactions
GROUP BY is_fraud;

/*
RESULT:
is_fraud | total_txns | pct_of_total | total_amount
0        | 284,315    | 99.827%      | $25,102,462
1        | 492        | 0.173%       | $60,127
*/

-- ── QUERY 2: Fraud vs legit amount comparison ────────────────
-- Finding: Fraud transactions avg $122 vs $88 legit — 38% higher
-- Max fraud = $2,125 (criminals avoid triggering bank limits)
SELECT
  is_fraud,
  ROUND(AVG(amount), 2) AS avg_amount,
  ROUND(MIN(amount), 2) AS min_amount,
  ROUND(MAX(amount), 2) AS max_amount,
  COUNT(*)              AS total_count
FROM transactions
GROUP BY is_fraud;

/*
RESULT:
is_fraud | avg_amount | min_amount | max_amount | total_count
0        | $88.29     | $0.00      | $25,691    | 284,315
1        | $122.21    | $0.00      | $2,125     | 492
*/

-- ── QUERY 3: Fraud rate by transaction size bucket ───────────
-- Finding: Large ($1k+) = 0.293% fraud — highest risk bucket
-- Finding: Micro (<$10) = 0.256% — confirms card testing pattern
-- Finding: Small ($10-$100) = safest at 0.087% fraud rate
SELECT
  CASE
    WHEN amount < 10   THEN 'micro (under $10)'
    WHEN amount < 100  THEN 'small ($10-$100)'
    WHEN amount < 1000 THEN 'medium ($100-$1k)'
    ELSE                    'large ($1k+)'
  END                                                  AS amount_bucket,
  COUNT(*)                                             AS total_txns,
  SUM(is_fraud)                                        AS fraud_count,
  ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 3)           AS fraud_rate_pct
FROM transactions
GROUP BY amount_bucket
ORDER BY fraud_rate_pct DESC;

/*
RESULT:
bucket             | total   | fraud | fraud_rate
large ($1k+)       | 3,069   | 9     | 0.293%
micro (under $10)  | 97,314  | 249   | 0.256%
medium ($100-$1k)  | 54,316  | 121   | 0.223%
small ($10-$100)   | 130,108 | 113   | 0.087%
*/

-- ── QUERY 4: Fraud rate by hour of day (top 10) ──────────────
-- Finding: Hour 26 has 2.055% fraud rate — 12x above average
-- Finding: 2AM-4AM consistently most dangerous (cardholders asleep)
-- Finding: Coordinated fraud attack visible on Day 2 (hours 24-28)
SELECT
  FLOOR(time_elapsed / 3600)                           AS hour_of_day,
  COUNT(*)                                             AS total_txns,
  SUM(is_fraud)                                        AS fraud_count,
  ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 3)           AS fraud_rate_pct
FROM transactions
GROUP BY hour_of_day
ORDER BY fraud_rate_pct DESC
LIMIT 10;

/*
RESULT:
hour | total | fraud | fraud_rate
26   | 1,752 | 36    | 2.055%
28   | 1,127 | 17    | 1.508%
2    | 1,576 | 21    | 1.332%
3    | 1,821 | 13    | 0.714%
7    | 3,368 | 23    | 0.683%
*/
