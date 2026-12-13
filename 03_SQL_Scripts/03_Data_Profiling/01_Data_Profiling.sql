/*
Project: Enterprise Retail Sales & Customer Analytics
Module: Data Profiling and Quality Assessment
Author: Mohd Saad Ansari
Date: 12 December 2026

Purpose:
Identify data quality issues before transformation.
No permanent source data is modified.
*/

USE Enterprise_Retail_Analytics;
GO

SET NOCOUNT ON;

-- =============================================
-- 1. DATASET OVERVIEW
-- =============================================

SELECT
    COUNT_BIG(*) AS TotalRecords,
    COUNT(DISTINCT Invoice) AS DistinctInvoices,
    COUNT(DISTINCT StockCode) AS DistinctStockCodes,
    COUNT(DISTINCT NULLIF(TRIM(CustomerID), ''))
        AS IdentifiedCustomers,
    COUNT(DISTINCT TRIM(REPLACE(Country, CHAR(13), '')))
        AS DistinctCountries
FROM stg.RetailTransactions;


-- =============================================
-- 2. MISSING VALUE ANALYSIS
-- =============================================

SELECT
    COUNT_BIG(*) AS TotalRecords,

    COUNT_BIG(*) - COUNT_BIG(NULLIF(TRIM(Invoice), ''))
        AS MissingInvoice,

    COUNT_BIG(*) - COUNT_BIG(NULLIF(TRIM(StockCode), ''))
        AS MissingStockCode,

    COUNT_BIG(*) - COUNT_BIG(NULLIF(TRIM(Description), ''))
        AS MissingDescription,

    COUNT_BIG(*) - COUNT_BIG(NULLIF(TRIM(Quantity), ''))
        AS MissingQuantity,

    COUNT_BIG(*) - COUNT_BIG(NULLIF(TRIM(InvoiceDate), ''))
        AS MissingInvoiceDate,

    COUNT_BIG(*) - COUNT_BIG(NULLIF(TRIM(Price), ''))
        AS MissingPrice,

    COUNT_BIG(*) - COUNT_BIG(NULLIF(TRIM(CustomerID), ''))
        AS MissingCustomerID,

    COUNT_BIG(*) - COUNT_BIG(
        NULLIF(TRIM(REPLACE(Country, CHAR(13), '')), '')
    ) AS MissingCountry

FROM stg.RetailTransactions;


-- =============================================
-- 3. DATA TYPE VALIDATION
-- =============================================

DROP TABLE IF EXISTS #ProfileData;

SELECT
    RawID,
    SourceSheet,
    Invoice,
    StockCode,
    Description,
    CustomerID,

    TRY_CONVERT(
        INT, NULLIF(TRIM(Quantity), '')
    ) AS ParsedQuantity,

    TRY_CONVERT(
        DECIMAL(19,4), NULLIF(TRIM(Price), '')
    ) AS ParsedPrice,

    TRY_CONVERT(
        DATETIME2(0),
        NULLIF(TRIM(InvoiceDate), ''),
        105
    ) AS ParsedInvoiceDate

INTO #ProfileData
FROM stg.RetailTransactions;


SELECT
    COUNT_BIG(*) AS TotalRecords,

    COUNT_BIG(*) - COUNT_BIG(ParsedQuantity)
        AS MissingOrInvalidQuantity,

    COUNT_BIG(*) - COUNT_BIG(ParsedPrice)
        AS MissingOrInvalidPrice,

    COUNT_BIG(*) - COUNT_BIG(ParsedInvoiceDate)
        AS MissingOrInvalidDate

FROM #ProfileData;


-- =============================================
-- 4. NEGATIVE AND ZERO VALUE ANALYSIS
-- =============================================

SELECT
    SUM(CASE WHEN ParsedQuantity < 0
        THEN 1 ELSE 0 END) AS NegativeQuantity,

    SUM(CASE WHEN ParsedQuantity = 0
        THEN 1 ELSE 0 END) AS ZeroQuantity,

    SUM(CASE WHEN ParsedPrice < 0
        THEN 1 ELSE 0 END) AS NegativePrice,

    SUM(CASE WHEN ParsedPrice = 0
        THEN 1 ELSE 0 END) AS ZeroPrice,

    SUM(CASE WHEN UPPER(TRIM(Invoice)) LIKE 'C%'
        THEN 1 ELSE 0 END) AS CancellationLines,

    MIN(ParsedQuantity) AS MinQuantity,
    MAX(ParsedQuantity) AS MaxQuantity,
    MIN(ParsedPrice) AS MinPrice,
    MAX(ParsedPrice) AS MaxPrice

FROM #ProfileData;


-- =============================================
-- 5. POTENTIAL DUPLICATE ANALYSIS
-- =============================================

WITH DuplicateGroups AS
(
    SELECT
        Invoice,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        Price,
        CustomerID,
        Country,

        COUNT_BIG(*) AS Occurrences

    FROM stg.RetailTransactions

    GROUP BY
        Invoice,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        Price,
        CustomerID,
        Country

    HAVING COUNT_BIG(*) > 1
)

SELECT
    COUNT_BIG(*) AS DuplicateGroups,
    COALESCE(SUM(Occurrences), 0)
        AS RecordsInDuplicateGroups,
    COALESCE(SUM(Occurrences - 1), 0)
        AS PotentialExcessRecords
FROM DuplicateGroups;


-- =============================================
-- 6. SOURCE AND DATE RANGE VALIDATION
-- =============================================

SELECT
    SourceSheet,
    COUNT_BIG(*) AS TotalRecords,
    MIN(ParsedInvoiceDate) AS EarliestDate,
    MAX(ParsedInvoiceDate) AS LatestDate,

    SUM(CASE WHEN ParsedInvoiceDate IS NULL
        THEN 1 ELSE 0 END) AS MissingOrInvalidDates

FROM #ProfileData

GROUP BY SourceSheet
ORDER BY SourceSheet;


-- Inspect date conversion
SELECT TOP (10)
    s.InvoiceDate AS OriginalDate,
    p.ParsedInvoiceDate AS ConvertedDate,
    p.SourceSheet
FROM #ProfileData AS p
INNER JOIN stg.RetailTransactions AS s
    ON p.RawID = s.RawID
ORDER BY p.RawID;


DROP TABLE IF EXISTS #ProfileData;
