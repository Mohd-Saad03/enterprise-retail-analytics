/*
Project: Enterprise Retail Analytics
Module: Query Performance Benchmark
Author: Mohd Saad Ansari

Business requirement:
Daily sales performance by country and date range.
*/

USE Enterprise_Retail_Analytics;
GO

SET NOCOUNT ON;

DECLARE @CountryKey INT;

SELECT @CountryKey = CountryKey
FROM dw.DimCountry
WHERE CountryName = 'Germany';

-- Enable performance measurement

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    f.DateKey,
    COUNT_BIG(*) AS TransactionLines,
    SUM(f.Quantity) AS NetQuantity,
    SUM(f.LineAmount) AS NetSales

FROM dw.FactSales AS f

WHERE f.CountryKey = @CountryKey
  AND f.DateKey BETWEEN 20111101 AND 20111130
  AND f.IsOverlapCopy = 0
  AND f.TransactionType IN ('Sale', 'Cancellation')

GROUP BY f.DateKey
ORDER BY f.DateKey;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO 4
