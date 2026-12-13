USE Enterprise_Retail_Analytics;
GO

IF OBJECT_ID('audit.ETLLog', 'U') IS NULL
BEGIN
    CREATE TABLE audit.ETLLog
    (
        LogID BIGINT IDENTITY(1,1) PRIMARY KEY,
        ProcessName VARCHAR(100) NOT NULL,
        StartTime DATETIME2(3) NOT NULL
            DEFAULT SYSUTCDATETIME(),
        EndTime DATETIME2(3) NULL,
        ExecutionStatus VARCHAR(20) NOT NULL,
        RecordsProcessed BIGINT NULL,
        TotalAmount DECIMAL(38,4) NULL,
        ErrorMessage NVARCHAR(4000) NULL
    );
END;
GO

SELECT *
FROM audit.ETLLog;