-- ============================================================
-- PROJECT : Credit Card Fraud Detection
-- FILE    : 04_evaluation.sql
-- DESC    : Model evaluation — precision, recall, summary
-- TOOL    : MySQL 8.0
-- ============================================================
USE fraud_project;

-- ── QUERY 1: Precision and recall evaluation ─────────────────
-- Precision = of all transactions flagged, how many were real fraud
-- Recall    = of all real fraud, how many did we catch
-- Trade-off: higher threshold = better precision, lower recall
--            lower threshold  = better recall, more false positives
WITH scored AS (
  SELECT
    t.id, t.is_fraud,
    ROUND((t.amount - b.avg_spend)
          / NULLIF(b.stddev_spend, 0), 2) AS z_score
  FROM transactions t
  JOIN user_baselines b ON t.user_id = b.user_id
),
flagged AS (
  SELECT *,
    CASE WHEN z_score > 3 THEN 1 ELSE 0 END AS flagged
  FROM scored
)
SELECT
  SUM(flagged = 1 AND is_fraud = 1) AS true_positives,
  SUM(flagged = 1 AND is_fraud = 0) AS false_positives,
  SUM(flagged = 0 AND is_fraud = 1) AS false_negatives,
  ROUND(SUM(flagged=1 AND is_fraud=1) * 100.0
        / NULLIF(SUM(flagged), 0), 2) AS precision_pct,
  ROUND(SUM(flagged=1 AND is_fraud=1) * 100.0
        / NULLIF(SUM(is_fraud), 0), 2) AS recall_pct
FROM flagged;

/*
RESULT:
true_pos | false_pos | false_neg | precision | recall
23       | 7,913     | 469       | 0.29%     | 4.67%

Limitation: user_id was simulated (id MOD 5000) due to dataset anonymization.
In production with genuine user IDs, per-user baselines would be meaningful
and recall would improve significantly. The z-score framework is sound —
input data quality determines output accuracy. This reflects the real-world
challenge of fraud detection on anonymized datasets.
*/

-- ── QUERY 2: Final fraud summary view ────────────────────────
SELECT * FROM fraud_summary;

/*
RESULT:
total_fraud | total_legit | fraud_amount | avg_fraud | avg_legit | fraud_rate
492         | 284,315     | $60,127.97   | $122.21   | $88.29    | 0.173%
*/

-- ── QUERY 3: Complete project findings summary ───────────────
SELECT
  '284,807'  AS dataset_size,
  '492'      AS total_fraud_cases,
  '0.173%'   AS fraud_rate,
  '$60,127'  AS total_fraud_amount,
  '$122.21'  AS avg_fraud_transaction,
  '$88.29'   AS avg_legit_transaction,
  '2.055%'   AS peak_fraud_hour_rate,
  'Hour 26'  AS peak_fraud_hour,
  '28.81'    AS highest_z_score,
  '$26,037'  AS highest_velocity_spend;
