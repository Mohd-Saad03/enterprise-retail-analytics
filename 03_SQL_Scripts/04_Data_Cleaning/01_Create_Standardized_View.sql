/*
Project: Enterprise Retail Sales & Customer Analytics
Module: Data Standardization
Author: Mohd Saad Ansari
Date: 12 December 2026
*/

USE Enterprise_Retail_Analytics;
GO

CREATE OR ALTER VIEW clean.vw_StandardizedTransactions
AS

WITH StandardizedData AS
(
    SELECT
        RawID,

        NULLIF(UPPER(TRIM(Invoice)), '')
            AS InvoiceNumber,

        NULLIF(UPPER(TRIM(StockCode)), '')
            AS StockCode,

        NULLIF(TRIM(Description), '')
            AS ProductDescription,

        TRY_CONVERT(
            INT,
            NULLIF(TRIM(Quantity), '')
        ) AS Quantity,

        TRY_CONVERT(
            DATETIME2(0),
            NULLIF(TRIM(InvoiceDate), ''),
            105
        ) AS InvoiceDate,

        TRY_CONVERT(
            DECIMAL(19,4),
            NULLIF(TRIM(Price), '')
        ) AS UnitPrice,

        NULLIF(TRIM(CustomerID), '')
            AS CustomerID,

        NULLIF(
            TRIM(REPLACE(Country, CHAR(13), '')),
            ''
        ) AS Country,

        SourceSheet,
        LoadedAt

    FROM stg.RetailTransactions
)

SELECT
    RawID,
    InvoiceNumber,
    StockCode,
    ProductDescription,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,

    CAST(
        Quantity * UnitPrice AS DECIMAL(28,4)
    ) AS LineAmount,

    CASE
        WHEN InvoiceNumber LIKE 'C%'
        THEN 1 ELSE 0
    END AS IsCancellation,

    CASE
        WHEN CustomerID IS NULL
        THEN 1 ELSE 0
    END AS IsMissingCustomer,

    CASE
        WHEN ProductDescription IS NULL
        THEN 1 ELSE 0
    END AS IsMissingDescription,

    SourceSheet,
    LoadedAt

FROM StandardizedData;
GO


-- Verify the standardized view

SELECT TOP (20) *
FROM clean.vw_StandardizedTransactions
ORDER BY RawID;


-- Confirm that no records were removed

SELECT
    COUNT_BIG(*) AS StandardizedRecords
FROM clean.vw_StandardizedTransactions;
