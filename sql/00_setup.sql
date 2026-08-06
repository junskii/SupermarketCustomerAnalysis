-- =============================================================================
-- 00_setup.sql  --  Load raw CSV and produce a cleaned table.
-- =============================================================================
-- Skills practiced : CREATE TABLE AS SELECT, file ingestion, type casting,
--                    CASE WHEN, multi-condition WHERE, intentional
--                    column projection.
-- Business question: "Can we get from a messy 2,240-row CSV to a trustworthy
--                    analysis table in one reproducible step?"
--
-- Cleaning rules (must match SupermarketCustomer.ipynb so SQL == Python):
--   * Drop 3 rows with Year_Birth < 1940  (implied age 110+ in 2014).
--   * Drop 1 row with Income = 666666     (typo, not a real high earner).
--   * Drop 24 rows with Income IS NULL    (~1% of the file).
--   * Collapse Marital_Status values {'Absurd','YOLO','Alone'} into 'Other'.
--   * Drop the constant columns Z_CostContact and Z_Revenue (no information).
--
-- Expected result: customers_raw = 2,240 rows ; customers = 2,212 rows.
-- =============================================================================

-- Raw layer: read the tab-separated file as-is, no transformations.
CREATE OR REPLACE TABLE customers_raw AS
SELECT *
FROM read_csv_auto(
    'data/SupermarketCustomers.csv',
    sep = '\t',
    header = true
);

-- Cleaned layer: filtered rows, normalised categories, parsed dates,
-- and Z_* constant columns dropped via explicit column list.
CREATE OR REPLACE TABLE customers AS
SELECT
    ID,
    Year_Birth,
    Education,
    CASE
        WHEN Marital_Status IN ('Absurd', 'YOLO', 'Alone') THEN 'Other'
        ELSE Marital_Status
    END                                            AS Marital_Status,
    Income,
    Kidhome,
    Teenhome,
    Dt_Customer,         -- DuckDB's read_csv_auto already parses DD-MM-YYYY to DATE
    Recency,
    MntWines,
    MntFruits,
    MntMeatProducts,
    MntFishProducts,
    MntSweetProducts,
    MntGoldProds,
    NumDealsPurchases,
    NumWebPurchases,
    NumCatalogPurchases,
    NumStorePurchases,
    NumWebVisitsMonth,
    AcceptedCmp1,
    AcceptedCmp2,
    AcceptedCmp3,
    AcceptedCmp4,
    AcceptedCmp5,
    Complain,
    Response
FROM customers_raw
WHERE Year_Birth   >= 1940
  AND Income       IS NOT NULL
  AND Income       <> 666666;

-- Sanity check: print both row counts side by side.
SELECT
    (SELECT COUNT(*) FROM customers_raw) AS raw_rows,
    (SELECT COUNT(*) FROM customers)     AS clean_rows,
    (SELECT COUNT(*) FROM customers_raw)
        - (SELECT COUNT(*) FROM customers) AS rows_dropped;
