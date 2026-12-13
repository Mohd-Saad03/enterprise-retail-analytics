USE Enterprise_Retail_Analytics;
GO

CREATE OR ALTER VIEW rpt.vw_MonthlySales
AS

WITH MonthlyTotals AS
(
    SELECT
        YearMonth,

        SUM(CASE
            WHEN TransactionType = 'Sale'
            THEN LineAmount ELSE 0
        END) AS GrossSales,

        SUM(CASE
            WHEN TransactionType = 'Cancellation'
            THEN ABS(LineAmount) ELSE 0
        END) AS CancellationValue,

        SUM(LineAmount) AS NetSales,

        COUNT(DISTINCT CASE
            WHEN TransactionType = 'Sale'
            THEN InvoiceNumber
        END) AS TotalOrders,

        COUNT(DISTINCT CASE
            WHEN TransactionType = 'Sale'
            THEN CustomerID
        END) AS IdentifiedCustomers

    FROM rpt.vw_SalesTransactions

    GROUP BY YearMonth
),

DateBounds AS
(
    SELECT
        MIN(CalendarDate) AS FirstDate,
        MAX(CalendarDate) AS LastDate
    FROM rpt.vw_SalesTransactions
),

ReportingMonths AS
(
    SELECT DISTINCT d.YearMonth

    FROM dw.DimDate AS d
    CROSS JOIN DateBounds AS b

    WHERE d.CalendarDate BETWEEN
          b.FirstDate AND b.LastDate
)

SELECT
    m.YearMonth,
    COALESCE(t.GrossSales, 0) AS GrossSales,
    COALESCE(t.CancellationValue, 0) AS CancellationValue,
    COALESCE(t.NetSales, 0) AS NetSales,
    COALESCE(t.TotalOrders, 0) AS TotalOrders,
    COALESCE(t.IdentifiedCustomers, 0) AS IdentifiedCustomers

FROM ReportingMonths AS m

LEFT JOIN MonthlyTotals AS t
    ON m.YearMonth = t.YearMonth;
GO

SELECT *
FROM rpt.vw_MonthlySales
ORDER BY YearMonth;