/*
Project: Enterprise Retail Sales & Customer Analytics
Module: Data Import Validation
Author: Mohd Saad Ansari
*/

USE Enterprise_Retail_Analytics;
GO

-- 1. Verify database context
SELECT DB_NAME() AS CurrentDatabase;


-- 2. Validate total imported records
SELECT
    COUNT_BIG(*) AS TotalRecords,
    1067371 AS ExpectedRecords,
    CASE
        WHEN COUNT_BIG(*) = 1067371 THEN 'PASS'
        ELSE 'FAIL'
    END AS ValidationStatus
FROM stg.RetailTransactions;


-- 3. Validate individual source counts
SELECT
    SourceSheet,
    COUNT_BIG(*) AS TotalRecords,
    CASE
        WHEN SourceSheet = 'Year 2009-2010'
             AND COUNT_BIG(*) = 525461 THEN 'PASS'
        WHEN SourceSheet = 'Year 2010-2011'
             AND COUNT_BIG(*) = 541910 THEN 'PASS'
        ELSE 'FAIL'
    END AS ValidationStatus
FROM stg.RetailTransactions
GROUP BY SourceSheet;


-- 4. Inspect imported records
SELECT TOP (20) *
FROM stg.RetailTransactions
ORDER BY RawID;


-- 5. Identify missing customer IDs
SELECT
    COUNT_BIG(*) AS TotalRecords,
    SUM(CASE
        WHEN CustomerID IS NULL
             OR TRIM(CustomerID) = ''
        THEN 1 ELSE 0
    END) AS MissingCustomerIDs
FROM stg.RetailTransactions;


-- 6. Inspect maximum column lengths
SELECT
    MAX(LEN(Invoice)) AS MaxInvoiceLength,
    MAX(LEN(StockCode)) AS MaxStockCodeLength,
    MAX(LEN(Description)) AS MaxDescriptionLength,
    MAX(LEN(Country)) AS MaxCountryLength
FROM stg.RetailTransactions;


-- 7. Inspect imported date formats
SELECT TOP (20)
    InvoiceDate,
    SourceSheet
FROM stg.RetailTransactions
ORDER BY RawID;
