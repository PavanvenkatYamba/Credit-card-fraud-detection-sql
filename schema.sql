-- ============================================================
-- PROJECT : Credit Card Fraud Detection
-- FILE    : schema.sql
-- DESC    : Database setup, table creation, views
-- TOOL    : MySQL 8.0
-- ============================================================

-- Step 1: Create database
CREATE DATABASE IF NOT EXISTS fraud_project;
USE fraud_project;

-- Step 2: Create main transactions table (31 columns from Kaggle dataset)
CREATE TABLE IF NOT EXISTS transactions (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  time_elapsed DECIMAL(10,2),
  v1  DECIMAL(10,6), v2  DECIMAL(10,6), v3  DECIMAL(10,6),
  v4  DECIMAL(10,6), v5  DECIMAL(10,6), v6  DECIMAL(10,6),
  v7  DECIMAL(10,6), v8  DECIMAL(10,6), v9  DECIMAL(10,6),
  v10 DECIMAL(10,6), v11 DECIMAL(10,6), v12 DECIMAL(10,6),
  v13 DECIMAL(10,6), v14 DECIMAL(10,6), v15 DECIMAL(10,6),
  v16 DECIMAL(10,6), v17 DECIMAL(10,6), v18 DECIMAL(10,6),
  v19 DECIMAL(10,6), v20 DECIMAL(10,6), v21 DECIMAL(10,6),
  v22 DECIMAL(10,6), v23 DECIMAL(10,6), v24 DECIMAL(10,6),
  v25 DECIMAL(10,6), v26 DECIMAL(10,6), v27 DECIMAL(10,6),
  v28 DECIMAL(10,6),
  amount       DECIMAL(12,2),
  is_fraud     TINYINT(1),
  user_id      INT
);

-- Step 3: Add simulated user_id (5,000 users across 284,807 transactions)
-- NOTE: user_id is simulated because the original dataset is anonymized.
-- In production, genuine user IDs would improve model accuracy significantly.
SET SQL_SAFE_UPDATES = 0;
UPDATE transactions SET user_id = (id MOD 5000) + 1 WHERE id BETWEEN 1 AND 50000;
UPDATE transactions SET user_id = (id MOD 5000) + 1 WHERE id BETWEEN 50001 AND 100000;
UPDATE transactions SET user_id = (id MOD 5000) + 1 WHERE id BETWEEN 100001 AND 150000;
UPDATE transactions SET user_id = (id MOD 5000) + 1 WHERE id BETWEEN 150001 AND 200000;
UPDATE transactions SET user_id = (id MOD 5000) + 1 WHERE id BETWEEN 200001 AND 250000;
UPDATE transactions SET user_id = (id MOD 5000) + 1 WHERE id BETWEEN 250001 AND 284807;
SET SQL_SAFE_UPDATES = 1;

-- Step 4: Create user baselines view (legitimate transactions only)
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

-- Step 5: Create fraud summary view
CREATE OR REPLACE VIEW fraud_summary AS
SELECT
  SUM(is_fraud = 1)                                   AS total_fraud_txns,
  SUM(is_fraud = 0)                                   AS total_legit_txns,
  ROUND(SUM(CASE WHEN is_fraud=1 THEN amount END), 2) AS total_fraud_amount,
  ROUND(AVG(CASE WHEN is_fraud=1 THEN amount END), 2) AS avg_fraud_amount,
  ROUND(AVG(CASE WHEN is_fraud=0 THEN amount END), 2) AS avg_legit_amount,
  ROUND(SUM(is_fraud=1) * 100.0 / COUNT(*), 3)        AS fraud_rate_pct
FROM transactions;
