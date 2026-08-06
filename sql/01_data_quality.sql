-- =============================================================================
-- 01_data_quality.sql  --  Audit the raw file before cleaning.
-- =============================================================================
-- Skills practiced : COUNT(*) FILTER (WHERE ...), CASE expressions inside
--                    aggregates, UNION ALL for "long-format" reports,
--                    NULL handling.
-- Business question: "What is actually wrong with this file? Show the
--                    problems with numbers so a stakeholder can sign off
--                    on the cleaning rules before we apply them."
-- =============================================================================

-- 1) Row count and the columns DuckDB inferred.
SELECT 'raw rows' AS metric, COUNT(*) AS value FROM customers_raw;

-- 2) Missingness per column that the notebook flagged. COUNT(*) FILTER (...)
--    is the SQL-standard way to do conditional aggregates — much cleaner
--    than COUNT(CASE WHEN ... THEN 1 END).
SELECT
    COUNT(*) FILTER (WHERE Income          IS NULL) AS missing_income,
    COUNT(*) FILTER (WHERE Marital_Status  IS NULL) AS missing_marital,
    COUNT(*) FILTER (WHERE Dt_Customer     IS NULL) AS missing_dt_customer,
    COUNT(*) FILTER (WHERE Year_Birth      IS NULL) AS missing_year_birth
FROM customers_raw;

-- 3) Year_Birth outliers: anyone older than 90 in 2014 is almost certainly
--    a data-entry error. List them so the analyst can see, not just count.
SELECT ID, Year_Birth, 2014 - Year_Birth AS implied_age_in_2014
FROM customers_raw
WHERE Year_Birth < 1940
ORDER BY Year_Birth;

-- 4) Income outliers: separate "weird typo" from "real high earner".
SELECT
    'Income = 666,666 (typo)' AS issue,
    COUNT(*)                   AS rows_affected
FROM customers_raw
WHERE Income = 666666
UNION ALL
SELECT
    'Income > 200,000 (review manually)' AS issue,
    COUNT(*)                              AS rows_affected
FROM customers_raw
WHERE Income > 200000 AND Income <> 666666;

-- 5) Junk categories in Marital_Status. These are 7 rows total but each
--    one is a category of its own and would pollute group-by reports.
SELECT
    Marital_Status,
    COUNT(*) AS n
FROM customers_raw
GROUP BY Marital_Status
ORDER BY n DESC;

-- 6) Constant columns carry zero information. Verify that Z_CostContact
--    and Z_Revenue are truly constant before we drop them.
SELECT
    COUNT(DISTINCT Z_CostContact) AS distinct_z_costcontact,
    COUNT(DISTINCT Z_Revenue)     AS distinct_z_revenue,
    MIN(Z_CostContact)            AS z_costcontact_value,
    MIN(Z_Revenue)                AS z_revenue_value
FROM customers_raw;

-- 7) Class balance of the target. 85/15 is imbalanced — important for
--    later modelling choices (don't optimise for accuracy).
SELECT
    Response,
    COUNT(*)                                                        AS n,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)              AS pct
FROM customers_raw
GROUP BY Response
ORDER BY Response;
