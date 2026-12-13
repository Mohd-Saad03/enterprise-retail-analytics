/* Verify identical aggregate outputs using both indexes.
   Run locally on the unchanged portfolio database. */
USE Enterprise_Retail_Analytics;
GO
SET NOCOUNT ON;
DROP TABLE IF EXISTS #Before, #After;
DECLARE @CountryKey INT;
SELECT @CountryKey = CountryKey FROM dw.DimCountry WHERE CountryName = 'Germany';
IF @CountryKey IS NULL THROW 52001, 'Germany not found.', 1;

SELECT DateKey, COUNT_BIG(*) AS TransactionLines,
       SUM(Quantity) AS NetQuantity, SUM(LineAmount) AS NetSales
INTO #Before
FROM dw.FactSales WITH (INDEX(1))
WHERE CountryKey = @CountryKey AND DateKey BETWEEN 20111101 AND 20111130
  AND IsOverlapCopy = 0 AND TransactionType IN ('Sale','Cancellation')
GROUP BY DateKey;

SELECT DateKey, COUNT_BIG(*) AS TransactionLines,
       SUM(Quantity) AS NetQuantity, SUM(LineAmount) AS NetSales
INTO #After
FROM dw.FactSales WITH (INDEX(IX_FactSales_Country_Date))
WHERE CountryKey = @CountryKey AND DateKey BETWEEN 20111101 AND 20111130
  AND IsOverlapCopy = 0 AND TransactionType IN ('Sale','Cancellation')
GROUP BY DateKey;

SELECT (SELECT COUNT(*) FROM #Before) AS BeforeRows,
       (SELECT COUNT(*) FROM #After) AS AfterRows,
       CASE WHEN NOT EXISTS (SELECT * FROM #Before EXCEPT SELECT * FROM #After)
             AND NOT EXISTS (SELECT * FROM #After EXCEPT SELECT * FROM #Before)
             AND EXISTS (SELECT 1 FROM #Before)
            THEN 'PASS' ELSE 'FAIL' END AS ResultValidation;
DROP TABLE IF EXISTS #Before, #After;
