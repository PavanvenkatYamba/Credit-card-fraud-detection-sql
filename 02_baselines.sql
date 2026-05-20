-- ============================================================
-- PROJECT : Credit Card Fraud Detection
-- FILE    : 02_baselines.sql
-- DESC    : User behavioral baseline creation and verification
-- TOOL    : MySQL 8.0
-- ============================================================
USE fraud_project;

-- ── QUERY 1: Create user baselines view ──────────────────────
-- Baseline uses ONLY legitimate transactions (is_fraud = 0)
-- Including fraud transactions would corrupt the "normal" reference
-- HAVING COUNT(*) >= 5 ensures statistical reliability per user
CREATE OR REPLACE VIEW user_baselines AS
SELECT
  user_id,
  COUNT(*)              AS total_txns,
  ROUND(AVG(amount), 2) AS avg_spend,
  ROUND(STD(amount), 2) AS stddev_spend,
  ROUND(MIN(amount), 2) AS min_spend,
  ROUND(MAX(amount), 2) AS max_spend
FROM transactions
WHERE is_fraud = 0
GROUP BY user_id
HAVING COUNT(*) >= 5;

-- ── QUERY 2: Verify baseline coverage ────────────────────────
-- All 5,000 simulated users have sufficient transaction history
SELECT
  COUNT(DISTINCT user_id)     AS users_with_baseline,
  ROUND(AVG(avg_spend), 2)    AS overall_avg_spend,
  ROUND(AVG(stddev_spend), 2) AS avg_volatility,
  MIN(total_txns)             AS min_txns_per_user,
  MAX(total_txns)             AS max_txns_per_user
FROM user_baselines;

/*
RESULT:
users_with_baseline | overall_avg_spend | avg_volatility | min_txns | max_txns
5,000               | $88.29            | $198.94        | 54       | 57

Key insight: avg_volatility ($198.94) > avg_spend ($88.29)
This means spending patterns vary widely — high std dev
makes z-score detection meaningful for outlier identification
*/

-- ── QUERY 3: Sample baseline for specific users ──────────────
-- Inspect individual user spending profiles
SELECT *
FROM user_baselines
ORDER BY avg_spend DESC
LIMIT 10;
