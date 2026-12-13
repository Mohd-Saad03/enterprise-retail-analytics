/*
Module: Business Exception Investigation
Purpose: Establish evidence-based cleaning rules
*/

USE Enterprise_Retail_Analytics;
GO

-- =============================================
-- 1. SOURCE COUNTS AND DATE RANGES
-- =============================================

SELECT
    SourceSheet,
    COUNT_BIG(*) AS TotalRecords,
    MIN(InvoiceDate) AS EarliestDate,
    MAX(InvoiceDate) AS LatestDate,

    SUM(CASE WHEN InvoiceDate IS NULL
        THEN 1 ELSE 0 END) AS InvalidDates

FROM clean.vw_StandardizedTransactions
GROUP BY SourceSheet
ORDER BY SourceSheet;


-- =============================================
-- 2. TRANSACTION CLASSIFICATION INVESTIGATION
-- =============================================

SELECT
    IsCancellation,

    CASE
        WHEN Quantity < 0 THEN 'Negative'
        WHEN Quantity > 0 THEN 'Positive'
        WHEN Quantity = 0 THEN 'Zero'
        ELSE 'Invalid'
    END AS QuantityType,

    CASE
        WHEN UnitPrice < 0 THEN 'Negative'
        WHEN UnitPrice > 0 THEN 'Positive'
        WHEN UnitPrice = 0 THEN 'Zero'
        ELSE 'Invalid'
    END AS PriceType,

    COUNT_BIG(*) AS TotalRecords,
    SUM(LineAmount) AS TotalLineAmount

FROM clean.vw_StandardizedTransactions

GROUP BY
    IsCancellation,

    CASE
        WHEN Quantity < 0 THEN 'Negative'
        WHEN Quantity > 0 THEN 'Positive'
        WHEN Quantity = 0 THEN 'Zero'
        ELSE 'Invalid'
    END,

    CASE
        WHEN UnitPrice < 0 THEN 'Negative'
        WHEN UnitPrice > 0 THEN 'Positive'
        WHEN UnitPrice = 0 THEN 'Zero'
        ELSE 'Invalid'
    END

ORDER BY IsCancellation, QuantityType, PriceType;


-- =============================================
-- 3. INVESTIGATE NEGATIVE PRICES
-- =============================================

SELECT
    InvoiceNumber,
    StockCode,
    ProductDescription,
    Quantity,
    UnitPrice,
    LineAmount,
    InvoiceDate

FROM clean.vw_StandardizedTransactions
WHERE UnitPrice < 0
ORDER BY UnitPrice;


-- =============================================
-- 4. NEGATIVE QUANTITIES WITHOUT CANCELLATION
-- =============================================

SELECT TOP (20)
    InvoiceNumber,
    StockCode,
    ProductDescription,
    Quantity,
    UnitPrice,
    LineAmount

FROM clean.vw_StandardizedTransactions
WHERE Quantity < 0
  AND IsCancellation = 0

ORDER BY ABS(Quantity) DESC;


-- =============================================
-- 5. ZERO PRICE TRANSACTIONS
-- =============================================

SELECT TOP (15)
    StockCode,
    ProductDescription,
    COUNT_BIG(*) AS TotalRecords,
    SUM(Quantity) AS TotalQuantity

FROM clean.vw_StandardizedTransactions
WHERE UnitPrice = 0

GROUP BY StockCode, ProductDescription
ORDER BY TotalRecords DESC;


-- =============================================
-- 6. EXTREME TRANSACTION VALUES
-- =============================================

SELECT TOP (15)
    InvoiceNumber,
    StockCode,
    ProductDescription,
    Quantity,
    UnitPrice,
    LineAmount,
    IsCancellation

FROM clean.vw_StandardizedTransactions

ORDER BY ABS(LineAmount) DESC;


-- =============================================
-- 7. INVESTIGATE CROSS-SOURCE DUPLICATES
-- =============================================

WITH DuplicateGroups AS
(
    SELECT
        InvoiceNumber,
        StockCode,
        ProductDescription,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country,

        COUNT_BIG(*) AS Occurrences,
        COUNT(DISTINCT SourceSheet) AS SourceCount

    FROM clean.vw_StandardizedTransactions

    GROUP BY
        InvoiceNumber,
        StockCode,
        ProductDescription,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country

    HAVING COUNT_BIG(*) > 1
)

SELECT
    CASE
        WHEN SourceCount > 1
        THEN 'Across source sheets'
        ELSE 'Within one source sheet'
    END AS DuplicateType,

    COUNT_BIG(*) AS DuplicateGroups,

    SUM(Occurrences) AS RecordsInGroups,

    SUM(Occurrences - 1) AS PotentialExcessRecords

FROM DuplicateGroups

GROUP BY
    CASE
        WHEN SourceCount > 1
        THEN 'Across source sheets'
        ELSE 'Within one source sheet'
    END;
