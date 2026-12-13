/*
Project: Enterprise Retail Sales & Customer Analytics
Module: RFM Customer Segmentation
Author: Mohd Saad Ansari

Purpose:
Segment identified customers based on
purchase recency, frequency and monetary value.
*/

USE Enterprise_Retail_Analytics;
GO

CREATE OR ALTER VIEW rpt.vw_CustomerRFM
AS

WITH ReferenceDate AS
(
    SELECT
        DATEADD(DAY, 1, MAX(CalendarDate))
            AS AnalysisDate
    FROM rpt.vw_SalesTransactions
),

CustomerMetrics AS
(
    SELECT
        s.CustomerID,

        MAX(s.CalendarDate) AS LastPurchaseDate,

        DATEDIFF(
            DAY,
            MAX(s.CalendarDate),
            r.AnalysisDate
        ) AS RecencyDays,

        COUNT(DISTINCT s.InvoiceNumber)
            AS Frequency,

        SUM(s.LineAmount)
            AS MonetaryValue

    FROM rpt.vw_SalesTransactions AS s

    CROSS JOIN ReferenceDate AS r

    WHERE s.CustomerID IS NOT NULL
      AND s.TransactionType = 'Sale'

    GROUP BY
        s.CustomerID,
        r.AnalysisDate
),

CustomerScores AS
(
    SELECT
        *,

        NTILE(5) OVER
        (
            ORDER BY RecencyDays DESC, CustomerID
        ) AS R_Score,

        NTILE(5) OVER
        (
            ORDER BY Frequency ASC, CustomerID
        ) AS F_Score,

        NTILE(5) OVER
        (
            ORDER BY MonetaryValue ASC, CustomerID
        ) AS M_Score

    FROM CustomerMetrics
)

SELECT
    *,

    CONCAT(R_Score, F_Score, M_Score)
        AS RFMScore,

    R_Score + F_Score + M_Score
        AS TotalRFMScore,

    CASE

        WHEN R_Score >= 4
         AND F_Score >= 4
         AND M_Score >= 4
            THEN 'Champions'

        WHEN R_Score >= 3
         AND F_Score >= 4
            THEN 'Loyal Customers'

        WHEN R_Score >= 4
         AND F_Score <= 2
            THEN 'Recent Low-Frequency Customers'

        WHEN R_Score <= 2
         AND F_Score >= 3
            THEN 'At Risk'

        WHEN R_Score <= 2
         AND F_Score <= 2
            THEN 'Hibernating'

        ELSE 'Regular Customers'

    END AS CustomerSegment

FROM CustomerScores;
GO


-- Inspect customer segmentation

SELECT TOP (20) *
FROM rpt.vw_CustomerRFM
ORDER BY TotalRFMScore DESC,
         MonetaryValue DESC;


-- Summarize customer segments

SELECT
    CustomerSegment,

    COUNT(*) AS TotalCustomers,

    SUM(MonetaryValue)
        AS TotalGrossPurchaseValue,

    AVG(CAST(RecencyDays AS DECIMAL(10,2)))
        AS AverageRecencyDays,

    AVG(CAST(Frequency AS DECIMAL(10,2)))
        AS AverageOrderFrequency

FROM rpt.vw_CustomerRFM

GROUP BY CustomerSegment

ORDER BY TotalGrossPurchaseValue DESC;


-- Validate customer count

SELECT COUNT(*) AS SegmentedCustomers
FROM rpt.vw_CustomerRFM;
