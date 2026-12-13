USE Enterprise_Retail_Analytics;
GO

EXEC dw.usp_RefreshFactSales;

SELECT
    *,
    DATEDIFF(MILLISECOND, StartTime, EndTime)
        AS DurationMilliseconds
FROM audit.ETLLog
ORDER BY LogID DESC;