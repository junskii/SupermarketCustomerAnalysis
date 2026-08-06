# Data Analyst Roadmap — 2026

A personal learning plan to take this portfolio from *bootcamp-grade* to
*hireable-grade*. Ordered by impact on a typical 2026 DA job description.

---

## 1. SQL (partially done — keep building)

A SQL re-implementation of this project now lives under [`sql/`](sql/README.md)
using DuckDB: cleaning, EDA, responder-vs-non comparison, and an RFM
segmentation built with `NTILE`, `RANK`, and `ROW_NUMBER`. That covers the
"can you reproduce the analysis in SQL" interview question. Still to do:

- **Practice on real problems**, not your own data:
  [DataLemur](https://datalemur.com), [StrataScratch](https://www.stratascratch.com),
  LeetCode database. Target 30 medium+ problems before you start applying.
- **Stretch topics:** recursive CTEs, `LAG`/`LEAD`, `PERCENTILE_CONT`,
  pivot/unpivot, query optimisation (`EXPLAIN`).
- **One real Postgres project**: move beyond DuckDB by deploying a small
  schema to Supabase or Neon — the interview question "have you used a real
  database" expects a yes.

## 2. Statistics — beyond p-values

You already use Cohen's *d* and Cramér's *V* (good). Next:

- **Assumptions of every test** you run — write them in markdown *before*
  running the test. (You will be asked this in interviews.)
- **Non-parametric tests** (Mann-Whitney, Kruskal-Wallis) for skewed data.
- **Multiple-testing corrections** (Bonferroni, Benjamini–Hochberg).
- **A/B testing**: sample size, power, MDE, sequential testing pitfalls.
  Read: Kohavi, Tang & Xu, *Trustworthy Online Controlled Experiments*.
- **Bayesian basics**: priors, posteriors, why "this version is 73% likely
  to be better" is more useful than `p = 0.04`.

## 3. ML for analysts

You now have classification + clustering in the portfolio. Extend with:

- **Cross-validation** properly (`StratifiedKFold`), not just one split.
- **Hyperparameter tuning** (`GridSearchCV` / `Optuna`).
- **Imbalanced learning**: cost-sensitive learning, SMOTE — and when *not*
  to use SMOTE.
- **Model interpretation**: SHAP values for tree models.
- **Calibration**: do your probabilities actually match observed rates?
- **One regression project**: predict a continuous outcome (price, demand,
  churn-time). Right now you only have a classification project.

## 4. Visualization & BI

The notebook charts are functional. Production work needs more.

- **Dashboards**: build one real Tableau Public or Power BI dashboard from
  this dataset and embed a working link in the README — not just a badge.
- **Chart choice**: read Cole Knaflic, *Storytelling with Data* — when to
  use which chart, what to remove.
- **Plotly / Altair**: interactive charts inside notebooks for stakeholders.

## 5. Storytelling

Recruiters spend ~30 seconds on a portfolio. Every project needs:

- **One-paragraph executive summary** at the top — what, so what, now what.
- **Findings with numbers**, not adjectives. "Top decile responds at 3.6×
  baseline" beats "high-value segment responds significantly more".
- **Honest limitations section** — the fastest way to look senior.

## 6. Engineering hygiene

- **Reproducibility**: `requirements.txt` (now present), pinned versions,
  one-command run.
- **Folder layout** when projects grow: `data/`, `notebooks/`, `src/`,
  `reports/`.
- **Version control**: meaningful commits, branches per feature, PR
  descriptions that explain *why* not just *what*.
- **Pre-commit hooks**: `black`, `ruff`, `nbstripout` so notebooks do not
  bloat git with output diffs.
- **Virtual environments**: `venv` or `uv` — never `pip install` system-wide
  again.

## 7. Domain breadth

Recruiters look for *range*. After this project (retail/marketing), build
one in each of two other domains:

- **Finance / fraud** — class imbalance plus regulatory framing.
- **Operations / logistics** — time series and forecasting.
- **Product analytics** — funnel analysis, cohort retention, A/B test
  readout.

## 8. Communication & soft skills

- **Read** your own analyses out loud in plain English. If a sentence
  contains "leverage" or "synergy", rewrite it.
- **Practice mock interviews** with a friend or with [Pramp](https://pramp.com).
- **Write one short blog post** per project — even on Medium / dev.to. The
  habit of writing forces you to think clearly.

---

## Suggested 90-day schedule

| Weeks | Focus | Deliverable |
|---|---|---|
| 1–2 | SQL fundamentals + window functions | 20 problems solved on DataLemur |
| 3–4 | ~~Re-implement this project in SQL~~ ✅ done in `sql/`. Next: 10 advanced window problems. | Solved problems committed to a notes repo |
| 5–6 | A/B testing theory + a simulated A/B project | Notebook + writeup |
| 7–8 | Time-series forecasting project (new dataset) | Repo with README, models, dashboard |
| 9–10 | Build a real Tableau / Power BI dashboard on this dataset | Live link in README |
| 11–12 | Polish all three projects: storytelling, READMEs, blog posts | Three portfolio pieces ready for applications |

## Honest opinion

With the `sql/` folder added, the SQL gap is no longer "missing entirely"
— it is now "needs more reps". The remaining biggest gap is **a real
interactive dashboard** (Tableau Public or Power BI) with a live link in
the README. The modeling, segmentation, *and* SQL we have now close the
analytical side; the dashboard closes the production side.
