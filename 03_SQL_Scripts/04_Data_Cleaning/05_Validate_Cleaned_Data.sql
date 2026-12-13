/*
Module: Cleaned Data Validation
Purpose: Verify cleaning and classification results
*/

USE Enterprise_Retail_Analytics;
GO

-- 1. Compare record counts

SELECT
    (SELECT COUNT_BIG(*)
     FROM stg.RetailTransactions) AS RawRecords,

    (SELECT COUNT_BIG(*)
     FROM clean.RetailTransactions) AS CleanedRecords;


-- 2. Business transaction summary

SELECT
    TransactionType,
    COUNT_BIG(*) AS TotalRecords,
    SUM(LineAmount) AS TotalAmount
FROM clean.RetailTransactions
GROUP BY TransactionType
ORDER BY TotalRecords DESC;


-- 3. Data quality summary

SELECT
    COUNT_BIG(*) AS TotalRecords,

    SUM(IsMissingCustomer)
        AS MissingCustomers,

    SUM(IsMissingDescription)
        AS MissingDescriptions,

    SUM(IsPotentialExcessDuplicate)
        AS PotentialExcessDuplicates,

    SUM(IsCrossSourceDuplicate)
        AS CrossSourceDuplicateGroupRows,

    SUM(IsZeroPrice)
        AS ZeroPriceRecords,

    SUM(IsNegativePrice)
        AS NegativePriceRecords,

    SUM(IsSpecialCodeCandidate)
        AS SpecialCodeCandidates

FROM clean.RetailTransactions;


-- 4. Preliminary financial KPIs

SELECT

    SUM(CASE
        WHEN TransactionType = 'Sale'
        THEN LineAmount ELSE 0
    END) AS GrossSalesCandidate,

    SUM(CASE
        WHEN TransactionType = 'Cancellation'
        THEN ABS(LineAmount) ELSE 0
    END) AS CancellationValue,

    SUM(CASE
        WHEN TransactionType IN ('Sale', 'Cancellation')
        THEN LineAmount ELSE 0
    END) AS NetSalesCandidate,

    COUNT(DISTINCT CASE
        WHEN TransactionType = 'Sale'
        THEN InvoiceNumber
    END) AS SalesInvoices,

    COUNT(DISTINCT CASE
        WHEN TransactionType = 'Sale'
        THEN CustomerID
    END) AS IdentifiedSalesCustomers

FROM clean.RetailTransactions;


-- 5. Measure potential duplicate financial impact

SELECT
    TransactionType,

    SUM(CASE
        WHEN IsPotentialExcessDuplicate = 1
        THEN 1 ELSE 0
    END) AS PotentialExcessRows,

    SUM(CASE
        WHEN IsPotentialExcessDuplicate = 1
        THEN LineAmount ELSE 0
    END) AS PotentialDuplicateAmount

FROM clean.RetailTransactions
GROUP BY TransactionType;


-- 6. Inspect cleaned transaction records

SELECT TOP (20) *
FROM clean.RetailTransactions
ORDER BY RawID;
