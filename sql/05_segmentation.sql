-- =============================================================================
-- 05_segmentation.sql  --  RFM segmentation using window functions.
-- =============================================================================
-- Skills practiced : NTILE() OVER (...), ROW_NUMBER(), RANK(),
--                    multi-CTE pipelines, joining a base table to its own
--                    ranked summary.  Window functions are the #1 SQL
--                    interview topic for analyst roles — this file is a
--                    deliberate showcase.
-- Business question: "Which customers are most valuable and most engaged
--                    right now, and how do those tiers convert?"
--
-- RFM definition:
--   Recency   — lower is better (smaller Recency = more recent visit).
--   Frequency — higher is better (TotalPurchases).
--   Monetary  — higher is better (TotalSpending).
--
-- NTILE(5) sorts customers into 5 equal-size buckets per dimension, then
-- we combine the three scores into a single RFM tier.
-- =============================================================================

-- 1) Per-customer RFM scores from window functions.
WITH rfm AS (
    SELECT
        ID,
        Recency,
        TotalPurchases,
        TotalSpending,
        Response,

        -- For Recency, smaller is better, so order DESC and the bottom
        -- ntile (1) gets the worst (most days since last visit).
        -- We flip with `6 - ntile` so that 5 always means "best".
        6 - NTILE(5) OVER (ORDER BY Recency)                AS r_score,
        NTILE(5) OVER (ORDER BY TotalPurchases)             AS f_score,
        NTILE(5) OVER (ORDER BY TotalSpending)              AS m_score
    FROM customers_features
),
labelled AS (
    SELECT
        rfm.*,
        r_score + f_score + m_score                          AS rfm_total,
        CASE
            WHEN r_score + f_score + m_score >= 13 THEN 'Champion'
            WHEN r_score + f_score + m_score >= 10 THEN 'Loyal'
            WHEN r_score + f_score + m_score >=  7 THEN 'Potential'
            WHEN r_score + f_score + m_score >=  4 THEN 'At Risk'
            ELSE                                        'Hibernating'
        END                                                  AS rfm_segment
    FROM rfm
)
SELECT
    rfm_segment,
    COUNT(*)                                AS n_customers,
    ROUND(AVG(Recency), 1)                  AS avg_recency_days,
    ROUND(AVG(TotalPurchases), 1)           AS avg_purchases,
    ROUND(AVG(TotalSpending), 0)            AS avg_spending,
    ROUND(100.0 * AVG(Response), 2)         AS response_rate_pct
FROM labelled
GROUP BY rfm_segment
ORDER BY response_rate_pct DESC;


-- 2) Top 10 customers overall, ranked by total RFM score, with a tie-
--    breaker on Monetary. Demonstrates RANK() vs ROW_NUMBER():
--    RANK leaves gaps when there are ties; ROW_NUMBER never ties.
WITH rfm AS (
    SELECT
        ID,
        Recency,
        TotalPurchases,
        TotalSpending,
        Income,
        Response,
        6 - NTILE(5) OVER (ORDER BY Recency)         AS r_score,
        NTILE(5) OVER (ORDER BY TotalPurchases)      AS f_score,
        NTILE(5) OVER (ORDER BY TotalSpending)       AS m_score
    FROM customers_features
)
SELECT
    ID,
    Income,
    Recency,
    TotalPurchases,
    TotalSpending,
    Response,
    r_score + f_score + m_score                                       AS rfm_total,
    RANK()       OVER (ORDER BY r_score + f_score + m_score DESC,
                                TotalSpending DESC)                   AS rfm_rank,
    ROW_NUMBER() OVER (ORDER BY r_score + f_score + m_score DESC,
                                TotalSpending DESC)                   AS rfm_row
FROM rfm
ORDER BY rfm_row
LIMIT 10;


-- 3) Within each Education group, who are the top 3 spenders?  Classic
--    "top-N per group" pattern using a partitioned ROW_NUMBER().
WITH ranked AS (
    SELECT
        Education,
        ID,
        Income,
        TotalSpending,
        Response,
        ROW_NUMBER() OVER (
            PARTITION BY Education
            ORDER BY TotalSpending DESC
        ) AS rn
    FROM customers_features
)
SELECT Education, ID, Income, TotalSpending, Response
FROM ranked
WHERE rn <= 3
ORDER BY Education, TotalSpending DESC;


-- 4) For each customer, the running average spending of everyone at or
--    below their income level — a quick way to ask "how does this
--    customer's spending compare to peers earning the same or less?"
--    Window aggregate with a frame clause.
SELECT
    ID,
    Income,
    TotalSpending,
    ROUND(
        AVG(TotalSpending) OVER (
            ORDER BY Income
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )
    , 0) AS avg_spending_so_far
FROM customers_features
ORDER BY Income
LIMIT 10;
