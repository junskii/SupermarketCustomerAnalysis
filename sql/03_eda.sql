-- =============================================================================
-- 03_eda.sql  --  Exploratory analysis: response rates by category & bucket.
-- =============================================================================
-- Skills practiced : GROUP BY, HAVING, percentage calculations with
--                    AVG(target)*100, ORDER BY computed column,
--                    multi-column reporting with ROUND().
-- Business question: "Which groups of customers respond above baseline?"
--
-- Numbers below must match SupermarketCustomer.ipynb:
--   overall response rate            = 15.05%
--   Education response: PhD          ≈ 21.0%
--   Education response: Basic        ≈  3.7%
--   Marital_Status response: Widow   ≈ 23.7%
-- =============================================================================

-- 1) Overall response rate. AVG of a 0/1 column == the proportion of 1s,
--    which is the standard SQL way to express a rate.
SELECT
    COUNT(*)                                AS n_customers,
    SUM(Response)                           AS n_responders,
    ROUND(100.0 * AVG(Response), 2)         AS response_rate_pct
FROM customers_features;

-- 2) Response rate by Education. Sorted by rate, not by alphabet, so the
--    answer to "which education group converts best?" is the first row.
SELECT
    Education,
    COUNT(*)                                AS n,
    SUM(Response)                           AS responders,
    ROUND(100.0 * AVG(Response), 2)         AS response_rate_pct
FROM customers_features
GROUP BY Education
ORDER BY response_rate_pct DESC;

-- 3) Response rate by Marital_Status. HAVING filters out tiny groups
--    whose rate is statistically meaningless. Here we keep groups with
--    at least 30 customers — a common rule of thumb for stable means.
SELECT
    Marital_Status,
    COUNT(*)                                AS n,
    SUM(Response)                           AS responders,
    ROUND(100.0 * AVG(Response), 2)         AS response_rate_pct
FROM customers_features
GROUP BY Marital_Status
HAVING COUNT(*) >= 30
ORDER BY response_rate_pct DESC;

-- 4) Response rate by Income_Bucket. Demonstrates that bucketed numeric
--    features behave like categorical features in SQL.
SELECT
    Income_Bucket,
    COUNT(*)                                AS n,
    ROUND(AVG(Income), 0)                   AS avg_income,
    ROUND(AVG(TotalSpending), 0)            AS avg_spending,
    ROUND(100.0 * AVG(Response), 2)         AS response_rate_pct
FROM customers_features
GROUP BY Income_Bucket
ORDER BY avg_income;

-- 5) Response rate by number of prior campaigns accepted. This single
--    feature has the strongest separation in the data (Cohen's d ~ 1.32
--    in the notebook), and the pattern should be monotonic.
SELECT
    TotalCampaignsAccepted,
    COUNT(*)                                AS n,
    ROUND(100.0 * AVG(Response), 2)         AS response_rate_pct
FROM customers_features
GROUP BY TotalCampaignsAccepted
ORDER BY TotalCampaignsAccepted;

-- 6) Response rate by Children (Kidhome + Teenhome). Used in the
--    notebook to show that having kids dampens response.
SELECT
    Children,
    COUNT(*)                                AS n,
    ROUND(100.0 * AVG(Response), 2)         AS response_rate_pct
FROM customers_features
GROUP BY Children
ORDER BY Children;
