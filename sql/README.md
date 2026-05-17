# SQL Companion

A SQL re-implementation of the analysis in `SupermarketCustomer.ipynb`,
intentionally redundant: the goal is to show the same answers can be reached
in pure SQL, and to demonstrate the SQL skills hiring managers ask about in
data-analyst interviews (CTEs, window functions, conditional aggregates,
top-N-per-group).

## Engine

[DuckDB](https://duckdb.org/) — embedded, zero setup. The dataset is small
(2,240 rows) so there is no reason to stand up a Postgres server.

```bash
pip install duckdb        # or: pip install -r ../requirements.txt
```

## How to run

Two equivalent paths:

**1. DuckDB CLI** (recommended if you have it installed):

```bash
cd <repo root>
duckdb sql/analysis.duckdb < sql/00_setup.sql
duckdb sql/analysis.duckdb < sql/01_data_quality.sql
duckdb sql/analysis.duckdb < sql/02_features.sql
duckdb sql/analysis.duckdb < sql/03_eda.sql
duckdb sql/analysis.duckdb < sql/04_responder_vs_non.sql
duckdb sql/analysis.duckdb < sql/05_segmentation.sql
```

**2. Python** (no CLI install needed):

```python
import duckdb
con = duckdb.connect("sql/analysis.duckdb")
for f in [
    "sql/00_setup.sql",
    "sql/02_features.sql",          # 01 is read-only, can be skipped
]:
    con.execute(open(f).read())

# Then query interactively
con.sql("SELECT * FROM customers_features LIMIT 5").show()
```

Files **must be run in numeric order the first time** — later scripts depend
on tables/views created by `00_setup.sql` and `02_features.sql`. After the
initial run, the DuckDB file persists and you can re-query freely.

## File map

| File | What it does | SQL skills showcased |
|---|---|---|
| `00_setup.sql` | Ingest the tab-separated CSV, build `customers_raw` and the cleaned `customers` table. | `CREATE TABLE AS SELECT`, `read_csv_auto`, multi-condition `WHERE`, `CASE WHEN` for category normalisation. |
| `01_data_quality.sql` | Audit the raw file: missingness, junk categories, constant columns, target balance. Read-only. | `COUNT(*) FILTER (WHERE …)`, `COUNT(DISTINCT …)`, `UNION ALL`, percentage with `SUM(COUNT(*)) OVER ()`. |
| `02_features.sql` | Build the `customers_features` view with `Age`, `TotalSpending`, `Tenure_Years`, `CLV`, `TotalCampaignsAccepted`, `Income_Bucket`. | `CREATE VIEW`, scalar-subquery `snapshot`, `DATE_DIFF`, `GREATEST(...)` to avoid divide-by-zero. |
| `03_eda.sql` | Response rate overall, by Education, by Marital_Status, by Income bucket, by past-campaign count, by Children. | `GROUP BY` + `AVG(target)`, `HAVING`, ordering by computed column. |
| `04_responder_vs_non.sql` | Per-feature means for responders vs non-responders + a hand-rolled Cohen's d for `TotalSpending`. | Conditional aggregation with `FILTER`, `UNPIVOT` for long-format reporting, derived-table self-join for effect size. |
| `05_segmentation.sql` | RFM segmentation with `NTILE(5)`, top-N customers globally and per Education group, running average of spending by income. | **`NTILE`, `RANK`, `ROW_NUMBER`, `OVER (PARTITION BY …)`, window frames** — the highest-leverage SQL interview topic. |

## Cross-check against the Python notebook

Running the SQL files end-to-end reproduces the headline numbers from
`SupermarketCustomer.ipynb` exactly:

| Metric | Notebook | SQL |
|---|---:|---:|
| Cleaned row count | 2,212 | 2,212 |
| Overall response rate | 15.05% | 15.05% |
| PhD response rate | 21.04% | 21.04% |
| Basic response rate | 3.70% | 3.70% |
| Widow response rate | 23.68% | 23.68% |
| TotalSpending — responder mean | \$986 | \$986 |
| TotalSpending — non-responder mean | \$540 | \$540 |
| Cohen's d on TotalSpending | 0.77 | 0.77 |

If these stop matching after a future change, one of the two implementations
has drifted.

## What SQL deliberately does *not* cover

- **Statistical tests** (Welch's t, Mann-Whitney U, Chi-square, BH correction).
  SQL can produce the inputs (group means, variances, contingency tables);
  the test itself stays in `scipy`/`statsmodels` in the notebook.
- **Predictive modelling** (Logistic Regression, Random Forest, K-Means).
  These are model-fit operations and live in `scikit-learn`.

The split is intentional: SQL for *what is in the data*, Python for *what
the data implies*.
