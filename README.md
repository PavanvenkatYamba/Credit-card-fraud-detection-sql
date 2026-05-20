# Credit Card Fraud Detection — SQL Analytics

## Business Problem
Payment fraud costs the global banking industry **$32 billion+** annually.
This project builds a SQL-based fraud detection system that identifies
anomalous transactions using per-user behavioral baselines, z-score
anomaly detection, and velocity analysis — on 284,807 real credit card transactions.

---

## Dataset
- **Source:** [Kaggle — Credit Card Fraud Detection by ULB](https://www.kaggle.com/datasets/mlg-ulb/creditcardfraud)
- **Size:** 284,807 transactions | 31 columns
- **Columns:** Time, V1–V28 (PCA-anonymized), Amount, Class
- **Fraud cases:** 492 (0.173% of total)

---

## Key Findings

### Finding 1 — Fraud Rate & Scale
| Metric | Legit | Fraud |
|--------|-------|-------|
| Transactions | 284,315 | 492 |
| % of total | 99.827% | 0.173% |
| Total amount | $25,102,462 | $60,127 |

### Finding 2 — Amount Analysis
- Fraud transactions average **$122.21** vs **$88.29** for legit — **38% higher**
- Maximum fraud transaction = **$2,125** (criminals deliberately avoid bank alert limits)
- Both fraud and legit have $0 minimum — confirms **card testing pattern**

### Finding 3 — Transaction Size Risk
| Bucket | Total | Fraud | Fraud Rate |
|--------|-------|-------|------------|
| Large ($1k+) | 3,069 | 9 | **0.293%** |
| Micro (<$10) | 97,314 | 249 | **0.256%** |
| Medium ($100-$1k) | 54,316 | 121 | 0.223% |
| Small ($10-$100) | 130,108 | 113 | 0.087% |

> Micro transactions have 2nd highest fraud rate — confirms **card testing fraud pattern**
> (criminals make tiny charges first to verify the card works before making large purchases)

### Finding 4 — Time Pattern
| Hour | Total | Fraud | Fraud Rate |
|------|-------|-------|------------|
| Hour 26 | 1,752 | 36 | **2.055%** |
| Hour 28 | 1,127 | 17 | 1.508% |
| Hour 2 (2AM) | 1,576 | 21 | 1.332% |

> 2AM–4AM fraud rate is **12x above the dataset average**
> Recommendation: Apply stricter verification (OTP) for late-night transactions

### Finding 5 — Z-Score Detection
- Top fraud transaction: **$2,125 with z-score of 28.81** (28 standard deviations above normal)
- Model correctly flagged the 2 highest z-score transactions as real fraud ✅

### Finding 6 — Velocity Analysis
- **User 4773:** $26,037 across 5 transactions — **50x their normal $523 average** 🚨
- **User 3467:** $20,318 across 5 transactions — **49x their normal $400 average** 🚨

---

## SQL Techniques Demonstrated
| Technique | Used In |
|-----------|---------|
| Window functions (PARTITION BY, ROWS BETWEEN) | Detection, Velocity |
| CTEs (Common Table Expressions) | Detection, Evaluation |
| STD(), AVG(), ROUND() | Baselines |
| NULLIF (division-by-zero prevention) | Z-score calculation |
| CASE WHEN risk tiering | Detection |
| SUM(condition) boolean counting | Precision/Recall |
| FLOOR() for time bucketing | EDA |
| CREATE VIEW | Baselines, Summary |
| Batch UPDATE with MOD | User ID simulation |

---

## Project Structure
```
fraud-detection-sql/
├── README.md
├── schema.sql           ← Database setup, table, views
├── 01_eda.sql           ← Exploratory data analysis (4 queries)
├── 02_baselines.sql     ← User behavioral baselines
├── 03_detection.sql     ← Z-score flagging + velocity detection
└── 04_evaluation.sql    ← Precision/recall evaluation
```

---

## Limitation & Real-World Note
> User IDs were simulated (id MOD 5000) because the original dataset is anonymized.
> In a real bank database with genuine user IDs, per-user baselines would reflect
> actual spending history — significantly improving recall beyond the 4.67% achieved here.
> The z-score framework is sound; input data quality determines output accuracy.
> This mirrors the real-world challenge fraud analysts face with anonymized data.

---

## Tools Used
- **MySQL 8.0** — All queries and analysis
- **MySQL Workbench** — Query execution and data import
- **Dataset:** Kaggle (ULB Machine Learning Group)

---

## Resume Summary
Built a SQL fraud detection analytics system on 284,807 real credit card transactions.
Engineered per-user behavioral baselines using STD() and window functions, applied
z-score anomaly detection across 4 risk tiers, and identified velocity-based burst
spending patterns (50x normal spend flagged). Evaluated model performance using
precision/recall metrics. Tools: MySQL 8.0 · MySQL Workbench.
