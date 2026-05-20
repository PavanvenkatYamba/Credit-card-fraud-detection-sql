-- ============================================================
-- PROJECT : Credit Card Fraud Detection
-- FILE    : 03_detection.sql
-- DESC    : Z-score anomaly detection + velocity analysis
-- TOOL    : MySQL 8.0
-- ============================================================
USE fraud_project;

-- ── QUERY 1: Z-score fraud flagging with risk tiers ──────────
-- Z-score measures how many standard deviations a transaction
-- is above the user's normal spending baseline
-- NULLIF(stddev,0) prevents division-by-zero for flat spenders
-- Risk tiers: critical(>5σ), high(>3σ), medium(>2σ)
WITH scored AS (
  SELECT
    t.id,
    t.user_id,
    t.amount,
    t.is_fraud,
    b.avg_spend,
    b.stddev_spend,
    ROUND(
      (t.amount - b.avg_spend) / NULLIF(b.stddev_spend, 0)
    , 2) AS z_score
  FROM transactions t
  JOIN user_baselines b ON t.user_id = b.user_id
)
SELECT *,
  CASE
    WHEN z_score > 5 THEN 'critical'
    WHEN z_score > 3 THEN 'high'
    WHEN z_score > 2 THEN 'medium'
    ELSE                  'normal'
  END AS risk_level
FROM scored
WHERE z_score > 2
ORDER BY z_score DESC
LIMIT 20;

/*
TOP RESULTS:
id=176050 | user=1051 | amount=$2,125 | is_fraud=1 | z=28.81 → CRITICAL ✅ CAUGHT
id=81610  | user=1611 | amount=$1,389 | is_fraud=1 | z=17.62 → CRITICAL ✅ CAUGHT
id=274772 | user=4773 | amount=$25,691| is_fraud=0 | z=7.48  → FALSE POSITIVE

Key insight: Top 2 highest z-scores are REAL fraud — model works
False positives exist because legitimate large purchases also spike z-scores
*/

-- ── QUERY 2: Velocity detection — burst spending pattern ─────
-- Detects multiple large transactions in a short time window
-- Classic fraud pattern: test charge → rapid large purchases
-- ROWS BETWEEN 4 PRECEDING looks at last 5 transactions per user
SELECT
  user_id,
  id,
  amount,
  time_elapsed,
  COUNT(*) OVER (
    PARTITION BY user_id
    ORDER BY time_elapsed
    ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
  )                                                    AS txns_last_5,
  ROUND(SUM(amount) OVER (
    PARTITION BY user_id
    ORDER BY time_elapsed
    ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
  ), 2)                                                AS spend_last_5_txns
FROM transactions
ORDER BY spend_last_5_txns DESC
LIMIT 10;

/*
TOP RESULTS:
user=4773 | spend_last_5=$26,037 | normal_avg=$523  → 50x normal 🚨
user=3467 | spend_last_5=$20,318 | normal_avg=$400  → 49x normal 🚨
user=1298 | spend_last_5=$19,013 | consistently high 🚨
*/
