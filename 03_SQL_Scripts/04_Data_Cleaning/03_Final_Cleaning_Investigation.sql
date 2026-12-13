/*
Project: Enterprise Retail Analytics
Module: Final Cleaning Investigation
Author: Mohd Saad Ansari
Purpose: Establish final transaction cleaning rules
*/

USE Enterprise_Retail_Analytics;
GO

SET NOCOUNT ON;

-- 1. Identify duplicates across source worksheets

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

        COUNT_BIG(*) AS TotalOccurrences,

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
        THEN 'Cross-source duplicates'
        ELSE 'Within-source duplicates'
    END AS DuplicateType,

    COUNT_BIG(*) AS DuplicateGroups,

    SUM(TotalOccurrences) AS TotalRecords,

    SUM(TotalOccurrences - 1)
        AS PotentialExcessRecords

FROM DuplicateGroups
GROUP BY SourceCount;


-- 2. Investigate negative-price transactions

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


-- 3. Investigate unusual cancellation transactions

SELECT
    InvoiceNumber,
    StockCode,
    ProductDescription,
    Quantity,
    UnitPrice,
    LineAmount
FROM clean.vw_StandardizedTransactions
WHERE IsCancellation = 1
  AND Quantity > 0;


-- 4. Investigate possible non-product stock codes

SELECT TOP (30)
    StockCode,
    ProductDescription,
    COUNT_BIG(*) AS TransactionLines,
    SUM(LineAmount) AS TotalAmount
FROM clean.vw_StandardizedTransactions
WHERE StockCode NOT LIKE '[0-9]%'
GROUP BY
    StockCode,
    ProductDescription
ORDER BY ABS(SUM(LineAmount)) DESC;