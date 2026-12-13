USE Enterprise_Retail_Analytics;
GO

CREATE OR ALTER VIEW rpt.vw_SalesTransactions
AS

SELECT
    f.RawID,
    f.InvoiceNumber,
    f.InvoiceDate,
    d.CalendarDate,
    d.CalendarYear,
    d.CalendarQuarter,
    d.MonthNumber,
    d.YearMonth,

    c.CustomerID,

    p.StockCode,
    p.ProductDescription,

    co.CountryName,

    f.Quantity,
    f.UnitPrice,
    f.LineAmount,
    f.TransactionType,
    f.IsMissingCustomer,
    f.IsSpecialCodeCandidate

FROM dw.FactSales AS f

INNER JOIN dw.DimCustomer AS c
    ON f.CustomerKey = c.CustomerKey

INNER JOIN dw.DimProduct AS p
    ON f.ProductKey = p.ProductKey

INNER JOIN dw.DimCountry AS co
    ON f.CountryKey = co.CountryKey

INNER JOIN dw.DimDate AS d
    ON f.DateKey = d.DateKey

WHERE f.IsOverlapCopy = 0
  AND f.TransactionType IN ('Sale', 'Cancellation');
GO

SELECT TOP (20) *
FROM rpt.vw_SalesTransactions;

SELECT
    COUNT_BIG(*) AS ReportingTransactionLines,
    SUM(LineAmount) AS NetSales
FROM rpt.vw_SalesTransactions;