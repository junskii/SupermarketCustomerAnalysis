# Supermarket Customer Analysis

Predicting which supermarket customers will accept a marketing campaign, and
turning that into actionable segmentation.

**Stack:** Python · pandas · scikit-learn · SHAP · scipy / statsmodels · seaborn · DuckDB (SQL companion)

---

## Executive Summary

A supermarket's marketing campaigns convert only ~15% of customers, and the
business cannot tell in advance who the other 85% are. This project cleans
the raw customer file, identifies which behaviours actually predict campaign
acceptance (prior engagement and spending, not age), and builds a
cross-validated model that ranks customers by predicted probability of
responding (PR-AUC 0.58–0.61, well above the 15% baseline). Segmenting the
same customers with K-Means surfaces one small group — 9% of the base — that
converts at **3.6× the average rate**. So what: campaign budget should be
allocated by predicted probability and by segment, not blasted at everyone
equally. Now what: the recommendations below turn this into a targeting
rule the business can act on, with the model's calibration and limitations
stated honestly rather than oversold.

## Problem

A supermarket runs five marketing campaigns plus a final pilot campaign
(`Response`). Only ~15% of customers say yes. The business questions:

1. *Which customer characteristics correlate with campaign acceptance?*
2. *Can we predict per-customer probability of acceptance?*
3. *Are there distinct customer segments we should treat differently?*

## Dataset

- **Source:** [Marketing Campaign dataset (Kaggle)](https://www.kaggle.com/datasets/imakash3011/customer-personality-analysis)
- **Shape (raw):** 2,240 rows × 29 columns
- **Shape (after cleaning):** 2,212 rows × 27 columns
- **Target:** `Response` (1 = accepted last campaign, 0 = did not)
- **Positive class rate:** 15.05%

## Data Quality Issues Found and Fixed

| Issue | Action |
|---|---|
| 3 customers with `Year_Birth` ∈ {1893, 1899, 1900} (implied age 114–121) | Dropped |
| 1 customer with `Income = 666,666` (typo) | Dropped (avoids winsorizing valid high earners) |
| `Marital_Status` values `Absurd`, `YOLO`, `Alone` (7 rows total) | Collapsed into `Other` |
| `Z_CostContact`, `Z_Revenue` constant columns | Dropped |
| 24 missing `Income` values (~1%) | Dropped |
| `Dt_Customer` snapshot reference produced `Tenure_Years = 0` → `CLV = inf` | Snapshot moved to `max(Dt_Customer) + 30d`; `CLV` floored at 0.25 years |

## Methodology

1. **Cleaning** — single linear pipeline, no re-assignment.
2. **Feature engineering** — `Age`, `Children`, `TotalSpending`,
   `TotalPurchases`, `AvgTransactionValue`, `Tenure_Years`, `CLV`,
   `TotalCampaignsAccepted`, channel-share features.
3. **EDA** — univariate + responder-vs-non-responder comparisons.
4. **Inferential statistics** — Welch's t-test *and* Mann-Whitney U for every
   numeric variable, Cohen's *d* / Cramér's *V* for effect size,
   Benjamini–Hochberg correction across the family of tests.
5. **Modeling** — Logistic Regression + Random Forest, stratified split,
   `class_weight="balanced"`, evaluated with ROC-AUC and PR-AUC (not accuracy),
   validated with 5-fold stratified cross-validation, tuned with
   `GridSearchCV`, interpreted with SHAP, and checked for probability
   calibration.
6. **Segmentation** — K-Means on standardized behavioural features,
   `k` chosen by elbow + silhouette.

## Key Findings

### Significant predictors of `Response` (ranked by Cohen's *d*, after BH correction)

| Variable | Cohen's *d* | Effect | Responder mean | Non-responder mean |
|---|---:|---|---:|---:|
| `TotalCampaignsAccepted` | **1.32** | Large | 0.99 | 0.18 |
| `TotalSpending` | 0.77 | Medium | \$986 | \$540 |
| `MntWines` | 0.71 | Medium | \$503 | \$270 |
| `MntMeatProducts` | 0.68 | Medium | \$294 | \$145 |
| `NumCatalogPurchases` | 0.63 | Medium | 4.20 | 2.40 |
| `Recency` | −0.57 | Medium | 35.3 days | 51.5 days |
| `TotalPurchases` | 0.46 | Small | 15.4 | 12.1 |
| `Income` | 0.46 | Small | \$60,210 | \$50,497 |
| `CLV` | 0.29 | Small | \$1,049 | \$732 |

**Not significant** (after BH correction): `Age`, `NumWebVisitsMonth`.
The original notebook implied `Age` would matter; it does not. SHAP
confirms this at the individual-prediction level, not just on average.

### Response rate by category

- **Education:** PhD 21.0% › Master 15.3% › Graduation 13.6% › 2n Cycle 11.1% › Basic 3.7%
- **Marital_Status:** Widow 23.7% › Single 22.6% › Divorced 20.8% › Married 11.4% › Together 10.5%

### Predictive model performance

5-fold stratified cross-validation on the training set (more reliable than a
single split):

| Model | CV ROC-AUC | CV PR-AUC |
|---|---:|---:|
| Logistic Regression | 0.897 ± 0.014 | 0.650 ± 0.046 |
| Random Forest | 0.897 ± 0.025 | 0.650 ± 0.076 |

`GridSearchCV` (optimizing PR-AUC) picked `C=0.1` for Logistic Regression and
`n_estimators=200, max_depth=10, min_samples_leaf=5` for Random Forest — but
on the held-out test set, the tuned models performed **within noise of the
untuned defaults** (ROC-AUC change: −0.002 to −0.004; PR-AUC change: −0.005
to −0.013). Honest takeaway: the hand-picked defaults were already close to
optimal for this dataset size; tuning is worth doing but should not be
assumed to help.

| Model (tuned, 25% holdout) | ROC-AUC | PR-AUC | Recall (positive class) |
|---|---:|---:|---:|
| Logistic Regression | **0.883** | 0.578 | 0.771 |
| Random Forest | 0.874 | **0.597** | 0.639 |

PR-AUC matters more than accuracy here because the positive class is rare:
a "always say no" model would score 85% accuracy but is useless.

**Calibration** (Brier score, lower is better; 0.128 = "predict the 15% base
rate for everyone"):

| Model | Brier score | Calibrated? |
|---|---:|---|
| Logistic Regression | 0.133 | Worse than the naive baseline — ranks well but its probabilities should not be read literally |
| Random Forest | **0.118** | Better than the naive baseline — safer to act on `predict_proba` directly |

This is a case where the model with the *lower* PR-AUC (Random Forest) is
actually the safer choice if the business wants to use predicted
probabilities as-is, e.g. "contact everyone above 40%" — Logistic
Regression would need probability recalibration first.

### Customer segments (K-Means, k = 4)

| Segment | Size | Income | TotalSpending | Past campaigns | Response rate |
|---|---:|---:|---:|---:|---:|
| **High-Value Loyal** | 202 | \$80k | \$1,640 | 1.97 | **54.5%** |
| Established Spenders | 765 | \$69k | \$1,055 | 0.17 | 12.3% |
| Web-Active Budget | 588 | \$34k | \$209 | 0.11 | 16.0% |
| Low-Engagement | 657 | \$39k | \$125 | 0.11 | 5.3% |

The smallest segment converts at **3.6× the baseline rate** — that is where
campaign budget should go first.

## Recommendations

1. **Score and rank, do not rule.** Use `predict_proba` to score every
   customer and target the top decile. This beats any single-variable rule.
2. **Use Random Forest if acting on probabilities directly**, Logistic
   Regression if only the ranking matters — their calibration differs even
   though their ranking quality (ROC-AUC) is similar.
3. **Prior engagement is the single best signal.** Customers who accepted any
   prior campaign convert at far above baseline — design a loyalty / VIP
   track for this group.
4. **Exclude the *Low-Engagement* segment from broad campaigns** to save
   spend, or design a separate reactivation offer for them.
5. **Do not claim uplift without measurement.** Any "+X%" projection must
   come from a holdout-evaluated model or an A/B test.

## Repo Structure

```
SupermarketCustomerAnalysis/
├── notebooks/
│   └── SupermarketCustomer.ipynb          # main analysis (run top-to-bottom)
├── data/
│   ├── SupermarketCustomers.csv           # raw data (tab-separated)
│   └── Supermarket Customers Data Dictionary.pdf
├── sql/                                   # SQL re-implementation (DuckDB)
│   ├── 00_setup.sql        ... 05_segmentation.sql
│   └── README.md
├── requirements.txt                       # pinned versions
├── .pre-commit-config.yaml                # ruff lint/format on commit
├── .gitignore
├── README.md
└── LEARNING_ROADMAP.md                    # personal learning plan
```

## SQL Companion

The same cleaning, EDA, and segmentation steps are re-implemented in pure
SQL under [`sql/`](sql/README.md), running on DuckDB (no server install,
just `pip install duckdb`). It exists to show the analysis is reproducible
in the language hiring managers test for — including window functions,
CTEs, and conditional aggregates. See [`sql/README.md`](sql/README.md) for
the file-by-file skill map and a notebook ↔ SQL cross-check.

## How to Run

```bash
pip install -r requirements.txt
jupyter notebook notebooks/SupermarketCustomer.ipynb
```

The CSV is **tab-separated** (`sep="\t"`). The notebook is designed to run
top-to-bottom in a single pass and produces `data/cleaned_supermarket_data.csv`
with the engineered features and segment labels.

## Limitations

- All customer enrollment dates fall within a single 12-month window, so
  `Tenure_Years` has limited variance.
- The `Response` target reflects a single campaign at one point in time;
  cross-campaign generalization should be validated with new data before any
  production use.
- Segmentation here is descriptive, not causal — segments respond
  *differently*, but we have not shown that targeting them causes a lift.
- Hyperparameter tuning did not beat hand-picked defaults on this dataset
  size (~1,700 training rows); do not assume `GridSearchCV` always helps.
- Logistic Regression's probabilities are not well calibrated out of the
  box — they rank customers correctly but should not be read as literal
  percentages without recalibration (e.g. Platt scaling).

## License

Educational use.
