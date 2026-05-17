-- =============================================================================
-- 04_responder_vs_non.sql  --  Per-feature comparison between the two groups.
-- =============================================================================
-- Skills practiced : conditional aggregation with FILTER, scalar-subquery
--                    composition, simple pooled standard deviation, JOINs
--                    of derived tables to bolt extra columns side-by-side.
-- Business question: "Which numeric features differ most between
--                    responders and non-responders?"
--
-- Note: SQL cannot run a Welch's t-test natively (the notebook handles
--       that with scipy). What SQL can do — and what the analyst usually
--       needs first — is the descriptive comparison: group means, the
--       difference, and a back-of-envelope effect size. The t-test is then
--       a 5-line follow-up in Python; the heavy lifting is here.
-- =============================================================================

-- 1) Side-by-side group means for every "signal" feature in the notebook.
--    Reading top to bottom tells you direction (positive = responders are
--    higher) and rough magnitude.
WITH means AS (
    SELECT
        AVG(Income)                    FILTER (WHERE Response = 1) AS resp_income,
        AVG(Income)                    FILTER (WHERE Response = 0) AS non_income,

        AVG(TotalSpending)             FILTER (WHERE Response = 1) AS resp_spending,
        AVG(TotalSpending)             FILTER (WHERE Response = 0) AS non_spending,

        AVG(MntWines)                  FILTER (WHERE Response = 1) AS resp_wines,
        AVG(MntWines)                  FILTER (WHERE Response = 0) AS non_wines,

        AVG(MntMeatProducts)           FILTER (WHERE Response = 1) AS resp_meat,
        AVG(MntMeatProducts)           FILTER (WHERE Response = 0) AS non_meat,

        AVG(NumCatalogPurchases)       FILTER (WHERE Response = 1) AS resp_catalog,
        AVG(NumCatalogPurchases)       FILTER (WHERE Response = 0) AS non_catalog,

        AVG(Recency)                   FILTER (WHERE Response = 1) AS resp_recency,
        AVG(Recency)                   FILTER (WHERE Response = 0) AS non_recency,

        AVG(TotalCampaignsAccepted)    FILTER (WHERE Response = 1) AS resp_cmps,
        AVG(TotalCampaignsAccepted)    FILTER (WHERE Response = 0) AS non_cmps
    FROM customers_features
)
SELECT
    feature,
    ROUND(responder_mean, 2)            AS responder_mean,
    ROUND(non_responder_mean, 2)        AS non_responder_mean,
    ROUND(responder_mean - non_responder_mean, 2)   AS diff,
    ROUND(100.0 * (responder_mean - non_responder_mean)
                / NULLIF(non_responder_mean, 0), 1) AS pct_lift
FROM means
UNPIVOT (
    (responder_mean, non_responder_mean)
    FOR feature IN (
        (resp_income,   non_income)     AS 'Income',
        (resp_spending, non_spending)   AS 'TotalSpending',
        (resp_wines,    non_wines)      AS 'MntWines',
        (resp_meat,     non_meat)       AS 'MntMeatProducts',
        (resp_catalog,  non_catalog)    AS 'NumCatalogPurchases',
        (resp_recency,  non_recency)    AS 'Recency',
        (resp_cmps,     non_cmps)       AS 'TotalCampaignsAccepted'
    )
)
ORDER BY ABS(responder_mean - non_responder_mean) DESC;

-- 2) Cohen's d for TotalSpending. Cohen's d = (mean1 - mean2) / pooled_sd.
--    Implementing it here shows that any "effect size" in stats class is
--    just basic SQL arithmetic on top of GROUP BY.
WITH stats AS (
    SELECT
        Response,
        COUNT(*)             AS n,
        AVG(TotalSpending)   AS mean_x,
        VAR_SAMP(TotalSpending) AS var_x
    FROM customers_features
    GROUP BY Response
)
SELECT
    ROUND(r.mean_x - n.mean_x, 2)                                AS mean_diff,
    ROUND(
        (r.mean_x - n.mean_x) /
        SQRT(((r.n - 1) * r.var_x + (n.n - 1) * n.var_x)
             / (r.n + n.n - 2))
    , 3)                                                          AS cohens_d_totalspending
FROM stats r
JOIN stats n ON r.Response = 1 AND n.Response = 0;
