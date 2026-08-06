-- =============================================================================
-- 02_features.sql  --  Feature engineering on top of the cleaned table.
-- =============================================================================
-- Skills practiced : VIEW vs TABLE, derived columns, scalar subquery for a
--                    snapshot date, GREATEST() to floor a divisor and
--                    avoid divide-by-zero, CASE WHEN for bucketing.
-- Business question: "What per-customer features describe spending,
--                    engagement, lifecycle, and prior campaign affinity?"
--
-- Output: a view  customers_features  used by every later script.
-- =============================================================================

-- A view (not a table) so it always reflects the latest cleaned data.
-- DuckDB allows scalar subqueries inside SELECT, which lets us define the
-- snapshot date inline without a separate variable.
CREATE OR REPLACE VIEW customers_features AS
WITH snapshot AS (
    -- "Today" for tenure purposes: the latest enrolment date + 30 days,
    -- so even the most recent sign-up has a non-zero tenure.
    SELECT MAX(Dt_Customer) + INTERVAL 30 DAY AS snapshot_date
    FROM customers
)
SELECT
    c.*,

    -- ---- Demographic ----
    2014 - c.Year_Birth                                              AS Age,
    c.Kidhome + c.Teenhome                                           AS Children,

    -- ---- Spending ----
    c.MntWines + c.MntFruits + c.MntMeatProducts
      + c.MntFishProducts + c.MntSweetProducts + c.MntGoldProds      AS TotalSpending,

    -- ---- Purchase frequency ----
    c.NumDealsPurchases + c.NumWebPurchases
      + c.NumCatalogPurchases + c.NumStorePurchases                  AS TotalPurchases,

    -- ---- Lifecycle / tenure ----
    -- Difference in days, divided by 365.25 to get fractional years.
    DATE_DIFF('day', c.Dt_Customer, s.snapshot_date) / 365.25        AS Tenure_Years,

    -- ---- CLV  =  spending per year of tenure ----
    -- GREATEST(tenure, 0.25) is the SQL equivalent of the notebook's
    -- "floor at 3 months" — prevents inf/NaN when tenure is tiny.
    (c.MntWines + c.MntFruits + c.MntMeatProducts
      + c.MntFishProducts + c.MntSweetProducts + c.MntGoldProds)
      / GREATEST(
            DATE_DIFF('day', c.Dt_Customer, s.snapshot_date) / 365.25,
            0.25
        )                                                            AS CLV,

    -- ---- Past-campaign affinity ----
    c.AcceptedCmp1 + c.AcceptedCmp2 + c.AcceptedCmp3
      + c.AcceptedCmp4 + c.AcceptedCmp5                              AS TotalCampaignsAccepted,

    -- ---- Income bucket (used in the response-rate-by-income section) ----
    CASE
        WHEN c.Income < 35000 THEN 'Low'
        WHEN c.Income < 70000 THEN 'Mid'
        ELSE                       'High'
    END                                                              AS Income_Bucket

FROM customers   c
CROSS JOIN snapshot s;


-- Sanity check: the engineered columns exist and the snapshot fix worked
-- (Tenure_Years > 0 for every row, CLV is finite for every row).
SELECT
    COUNT(*)                                              AS n,
    MIN(Tenure_Years)                                     AS min_tenure_years,
    MAX(Tenure_Years)                                     AS max_tenure_years,
    ROUND(AVG(TotalSpending), 2)                          AS avg_total_spending,
    ROUND(AVG(CLV), 2)                                    AS avg_clv,
    COUNT(*) FILTER (WHERE CLV IS NULL OR NOT isfinite(CLV)) AS bad_clv_rows
FROM customers_features;
