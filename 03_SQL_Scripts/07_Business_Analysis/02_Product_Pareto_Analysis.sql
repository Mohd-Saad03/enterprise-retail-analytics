/* Project: Enterprise Retail Analytics
   Product Pareto analysis using gross positive sales.
   Non-product candidates excluded by existing heuristic.
   Ties ordered deterministically by StockCode. */
USE Enterprise_Retail_Analytics;
GO
SET NOCOUNT ON;
DROP TABLE IF EXISTS #ProductPareto;

;WITH ProductTotals AS
(
    SELECT StockCode, ProductDescription,
           SUM(LineAmount) AS GrossSales
    FROM rpt.vw_SalesTransactions
    WHERE TransactionType = 'Sale'
      AND IsSpecialCodeCandidate = 0
    GROUP BY StockCode, ProductDescription
    HAVING SUM(LineAmount) > 0
), RankedProducts AS
(
    SELECT *,
        ROW_NUMBER() OVER (ORDER BY GrossSales DESC, StockCode) AS ProductRank,
        SUM(GrossSales) OVER () AS TotalGrossSales,
        SUM(GrossSales) OVER
        (ORDER BY GrossSales DESC, StockCode ROWS UNBOUNDED PRECEDING) AS CumulativeSales
    FROM ProductTotals
)
SELECT *,
       CAST(CAST(CumulativeSales AS DECIMAL(28,4)) /
            NULLIF(CAST(TotalGrossSales AS DECIMAL(28,4)),0) AS DECIMAL(18,10)) AS CumulativeShare
INTO #ProductPareto
FROM RankedProducts;

-- 1. Highest contributing stock codes
SELECT TOP (20) ProductRank, StockCode, ProductDescription, GrossSales,
       CAST(CumulativeShare * 100 AS DECIMAL(8,2)) AS CumulativeSalesPct
FROM #ProductPareto ORDER BY ProductRank;

-- 2. Minimum number of stock codes needed to reach 80% of gross sales
SELECT COUNT(*) AS TotalSellingStockCodes,
       MIN(CASE WHEN CumulativeShare >= 0.8 THEN ProductRank END) AS StockCodesFor80Pct,
       CAST(100.0 * MIN(CASE WHEN CumulativeShare >= 0.8 THEN ProductRank END)
            / NULLIF(COUNT(*),0) AS DECIMAL(8,2)) AS PercentageOfStockCodes,
       MAX(TotalGrossSales) AS EligibleGrossSales
FROM #ProductPareto;

-- 3. RFM customer segment summary (historical, fixed-period segmentation)
WITH Segments AS
(
    SELECT CustomerSegment, COUNT_BIG(*) AS TotalCustomers,
           SUM(MonetaryValue) AS GrossPurchaseValue
    FROM rpt.vw_CustomerRFM
    GROUP BY CustomerSegment
)
SELECT *, CAST(100.0 * TotalCustomers / NULLIF(SUM(TotalCustomers) OVER (),0)
              AS DECIMAL(8,2)) AS CustomerSharePct,
       CAST(100.0 * CAST(GrossPurchaseValue AS DECIMAL(28,4)) /
            NULLIF(CAST(SUM(GrossPurchaseValue) OVER () AS DECIMAL(28,4)),0)
            AS DECIMAL(8,2)) AS GrossPurchaseSharePct
FROM Segments ORDER BY GrossPurchaseValue DESC;

SELECT COUNT_BIG(*) AS SegmentedCustomers FROM rpt.vw_CustomerRFM;
DROP TABLE IF EXISTS #ProductPareto;
