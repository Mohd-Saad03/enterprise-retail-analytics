USE Enterprise_Retail_Analytics;
GO

IF OBJECT_ID('stg.RetailTransactions', 'U') IS NULL
BEGIN
    CREATE TABLE stg.RetailTransactions
    (
        RawID           BIGINT IDENTITY(1,1) PRIMARY KEY,
        Invoice         NVARCHAR(50) NULL,
        StockCode       NVARCHAR(50) NULL,
        Description     NVARCHAR(1000) NULL,
        Quantity        NVARCHAR(50) NULL,
        InvoiceDate     NVARCHAR(100) NULL,
        Price           NVARCHAR(50) NULL,
        CustomerID      NVARCHAR(50) NULL,
        Country         NVARCHAR(150) NULL,
        SourceSheet     NVARCHAR(50) NOT NULL,
        LoadedAt        DATETIME2(0) NOT NULL
                        DEFAULT SYSUTCDATETIME()
    );
END;
GO

SELECT TOP (10) *
FROM stg.RetailTransactions;
