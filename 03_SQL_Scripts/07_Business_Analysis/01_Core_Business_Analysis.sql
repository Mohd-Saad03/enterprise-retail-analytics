USE Enterprise_Retail_Analytics;
GO

-- =============================================
-- 1. EXECUTIVE KPI SUMMARY
-- =============================================

SELECT
    SUM(CASE
        WHEN TransactionType = 'Sale'
        THEN LineAmount ELSE 0
    END) AS GrossSales,

    SUM(CASE
        WHEN TransactionType = 'Cancellation'
        THEN ABS(LineAmount) ELSE 0
    END) AS CancellationValue,

    SUM(LineAmount) AS NetSales,

    COUNT(DISTINCT CASE
        WHEN TransactionType = 'Sale'
        THEN InvoiceNumber
    END) AS TotalOrders,

    COUNT(DISTINCT CASE
        WHEN TransactionType = 'Sale'
        THEN CustomerID
    END) AS IdentifiedCustomers,

    SUM(CASE
        WHEN TransactionType = 'Sale'
        THEN LineAmount ELSE 0
    END) /

    NULLIF(COUNT(DISTINCT CASE
        WHEN TransactionType = 'Sale'
        THEN InvoiceNumber
    END), 0) AS AverageOrderValue

FROM rpt.vw_SalesTransactions;


-- =============================================
-- 2. MONTH-OVER-MONTH SALES GROWTH
-- =============================================

WITH MonthlyComparison AS
(
    SELECT
        YearMonth,
        NetSales,

        LAG(NetSales) OVER
        (
            ORDER BY YearMonth
        ) AS PreviousMonthSales

    FROM rpt.vw_MonthlySales
)

SELECT
    YearMonth,
    NetSales,
    PreviousMonthSales,

    CAST(
        100.0 *
        (CAST(NetSales AS DECIMAL(28,4)) -
         CAST(PreviousMonthSales AS DECIMAL(28,4))) /
        NULLIF(
            CAST(PreviousMonthSales AS DECIMAL(28,4)), 0
        )
        AS DECIMAL(12,2)
    ) AS MonthlyGrowthPercentage

FROM MonthlyComparison

ORDER BY YearMonth;


-- =============================================
-- 3. TOP 10 PRODUCTS BY NET TRANSACTION VALUE
-- =============================================

WITH ProductSales AS
(
    SELECT
        StockCode,
        ProductDescription,
        SUM(LineAmount) AS NetSales

    FROM rpt.vw_SalesTransactions

    WHERE IsSpecialCodeCandidate = 0

    GROUP BY StockCode, ProductDescription
),

RankedProducts AS
(
    SELECT
        *,

        DENSE_RANK() OVER
        (
            ORDER BY NetSales DESC
        ) AS ProductRank

    FROM ProductSales
)

SELECT *
FROM RankedProducts
WHERE ProductRank <= 10
ORDER BY ProductRank, StockCode;


-- =============================================
-- 4. COUNTRY CONTRIBUTION ANALYSIS
-- =============================================

WITH CountrySales AS
(
    SELECT
        CountryName,
        SUM(LineAmount) AS NetSales

    FROM rpt.vw_SalesTransactions

    GROUP BY CountryName
)

SELECT
    CountryName,
    NetSales,

    CAST(
        100.0 * CAST(NetSales AS DECIMAL(28,4)) /
        NULLIF(
            CAST(SUM(NetSales) OVER () AS DECIMAL(28,4)), 0
        )
        AS DECIMAL(12,2)
    ) AS SalesContributionPercentage

FROM CountrySales
ORDER BY NetSales DESC;


-- =============================================
-- 5. REPEAT CUSTOMER ANALYSIS
-- =============================================

WITH CustomerOrders AS
(
    SELECT
        CustomerID,
        COUNT(DISTINCT InvoiceNumber) AS TotalOrders

    FROM rpt.vw_SalesTransactions

    WHERE TransactionType = 'Sale'
      AND CustomerID IS NOT NULL

    GROUP BY CustomerID
)

SELECT
    COUNT(*) AS IdentifiedCustomers,

    SUM(CASE
        WHEN TotalOrders > 1
        THEN 1 ELSE 0
    END) AS RepeatCustomers,

    SUM(CASE
        WHEN TotalOrders = 1
        THEN 1 ELSE 0
    END) AS OneTimeCustomers,

    CAST(
        100.0 *
        SUM(CASE
            WHEN TotalOrders > 1
            THEN 1 ELSE 0
        END) /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS RepeatCustomerPercentage

FROM CustomerOrders;
