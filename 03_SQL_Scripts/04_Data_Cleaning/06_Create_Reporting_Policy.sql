/*
Project: Enterprise Retail Analytics
Module: Duplicate Handling and Reporting Policy
Author: Mohd Saad Ansari
*/

USE Enterprise_Retail_Analytics;
GO

CREATE OR ALTER VIEW clean.vw_ReportingPolicy
AS

WITH SourceOccurrences AS
(
    SELECT
        *,

        ROW_NUMBER() OVER
        (
            PARTITION BY
                InvoiceNumber,
                StockCode,
                ProductDescription,
                Quantity,
                InvoiceDate,
                UnitPrice,
                CustomerID,
                Country,
                SourceSheet
            ORDER BY RawID
        ) AS OccurrenceInSource

    FROM clean.RetailTransactions
),

MatchedOccurrences AS
(
    SELECT
        *,

        MIN(SourceSheet) OVER
        (
            PARTITION BY
                InvoiceNumber,
                StockCode,
                ProductDescription,
                Quantity,
                InvoiceDate,
                UnitPrice,
                CustomerID,
                Country,
                OccurrenceInSource
        ) AS PreferredSource

    FROM SourceOccurrences
)

SELECT
    *,

    CASE
        WHEN SourceSheet <> PreferredSource
        THEN 1 ELSE 0
    END AS IsOverlapCopy

FROM MatchedOccurrences;
GO


-- Verify the reporting policy

SELECT
    IsOverlapCopy,
    TransactionType,
    COUNT_BIG(*) AS TotalRecords,
    SUM(LineAmount) AS TotalAmount

FROM clean.vw_ReportingPolicy

GROUP BY
    IsOverlapCopy,
    TransactionType

ORDER BY
    IsOverlapCopy,
    TransactionType;


-- Calculate preliminary reporting KPIs
-- After cross-source overlap treatment

SELECT
    SUM(CASE
        WHEN TransactionType = 'Sale'
        THEN LineAmount ELSE 0
    END) AS GrossSales,

    SUM(CASE
        WHEN TransactionType = 'Cancellation'
        THEN ABS(LineAmount) ELSE 0
    END) AS CancellationValue,

    SUM(CASE
        WHEN TransactionType IN ('Sale', 'Cancellation')
        THEN LineAmount ELSE 0
    END) AS NetSales

FROM clean.vw_ReportingPolicy
WHERE IsOverlapCopy = 0;