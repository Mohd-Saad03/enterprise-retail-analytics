/*
Module: Data Warehouse Validation
*/

USE Enterprise_Retail_Analytics;
GO

-- 1. Verify all five tables

SELECT 'DimCustomer' AS TableName,
       COUNT_BIG(*) AS TotalRecords
FROM dw.DimCustomer

UNION ALL

SELECT 'DimProduct', COUNT_BIG(*)
FROM dw.DimProduct

UNION ALL

SELECT 'DimCountry', COUNT_BIG(*)
FROM dw.DimCountry

UNION ALL

SELECT 'DimDate', COUNT_BIG(*)
FROM dw.DimDate

UNION ALL

SELECT 'FactSales', COUNT_BIG(*)
FROM dw.FactSales;


-- 2. Verify dimensional relationships

SELECT
    name AS ForeignKeyName,
    OBJECT_NAME(parent_object_id) AS FactTable,
    OBJECT_NAME(referenced_object_id) AS DimensionTable,
    is_disabled,
    is_not_trusted

FROM sys.foreign_keys

WHERE parent_object_id =
      OBJECT_ID('dw.FactSales');


-- 3. Verify unknown customer mapping

SELECT
    COUNT_BIG(*) AS UnknownCustomerTransactions,
    SUM(f.LineAmount) AS TransactionAmount

FROM dw.FactSales AS f

INNER JOIN dw.DimCustomer AS c
    ON f.CustomerKey = c.CustomerKey

WHERE c.CustomerID IS NULL;


-- 4. Test a real multidimensional report

SELECT TOP (10)
    co.CountryName,
    COUNT_BIG(*) AS TransactionLines,
    SUM(f.LineAmount) AS GrossSales

FROM dw.FactSales AS f

INNER JOIN dw.DimCountry AS co
    ON f.CountryKey = co.CountryKey

WHERE f.TransactionType = 'Sale'
  AND f.IsOverlapCopy = 0

GROUP BY co.CountryName

ORDER BY GrossSales DESC;


-- 5. Verify warehouse financial integrity

SELECT
    COUNT_BIG(*) AS FactRecords,
    SUM(LineAmount) AS TotalTransactionAmount,

    SUM(CASE
        WHEN IsOverlapCopy = 1
        THEN 1 ELSE 0
    END) AS ExcludedOverlapCopies

FROM dw.FactSales;