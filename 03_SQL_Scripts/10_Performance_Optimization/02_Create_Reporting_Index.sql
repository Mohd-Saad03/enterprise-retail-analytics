/*
Module: Index Creation
Purpose: Improve country and date-based reporting
*/

USE Enterprise_Retail_Analytics;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactSales_Country_Date'
      AND object_id = OBJECT_ID('dw.FactSales')
)
BEGIN

    CREATE NONCLUSTERED INDEX IX_FactSales_Country_Date

    ON dw.FactSales
    (
        CountryKey,
        DateKey
    )

    INCLUDE
    (
        Quantity,
        LineAmount,
        TransactionType,
        IsOverlapCopy
    );

END;
GO

SELECT
    name AS IndexName,
    type_desc AS IndexType
FROM sys.indexes
WHERE object_id = OBJECT_ID('dw.FactSales')
  AND index_id > 0;
