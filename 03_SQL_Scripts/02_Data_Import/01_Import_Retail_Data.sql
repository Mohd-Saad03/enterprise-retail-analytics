USE Enterprise_Retail_Analytics;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DROP TABLE IF EXISTS #ImportBuffer;

CREATE TABLE #ImportBuffer
(
    Invoice       NVARCHAR(50),
    StockCode     NVARCHAR(50),
    Description   NVARCHAR(1000),
    Quantity      NVARCHAR(50),
    InvoiceDate   NVARCHAR(100),
    Price         NVARCHAR(50),
    CustomerID    NVARCHAR(50),
    Country       NVARCHAR(150)
);

BEGIN TRY

    BEGIN TRANSACTION;

    -- Prevent accidental duplicate imports
    IF EXISTS (SELECT 1 FROM stg.RetailTransactions)
        THROW 50001, 'Staging table already contains data.', 1;

    -- Import first CSV file
    BULK INSERT #ImportBuffer
    FROM 'D:\Resume Project\01_Raw_Data\CSV\Retail_2009_2010.csv'
    WITH
    (
        FORMAT = 'CSV',
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        ROWTERMINATOR = '0x0a',
        CODEPAGE = '65001'
    );

    INSERT INTO stg.RetailTransactions
    (
        Invoice, StockCode, Description,
        Quantity, InvoiceDate, Price,
        CustomerID, Country, SourceSheet
    )
    SELECT
        Invoice, StockCode, Description,
        Quantity, InvoiceDate, Price,
        CustomerID, Country, 'Year 2009-2010'
    FROM #ImportBuffer;

    -- Empty temporary table for second file
    TRUNCATE TABLE #ImportBuffer;

    -- Import second CSV file
    BULK INSERT #ImportBuffer
    FROM 'D:\Resume Project\01_Raw_Data\CSV\Retail_2010_2011.csv'
    WITH
    (
        FORMAT = 'CSV',
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        ROWTERMINATOR = '0x0a',
        CODEPAGE = '65001'
    );

    INSERT INTO stg.RetailTransactions
    (
        Invoice, StockCode, Description,
        Quantity, InvoiceDate, Price,
        CustomerID, Country, SourceSheet
    )
    SELECT
        Invoice, StockCode, Description,
        Quantity, InvoiceDate, Price,
        CustomerID, Country, 'Year 2010-2011'
    FROM #ImportBuffer;

    -- Validate total imported records
    IF (SELECT COUNT_BIG(*) FROM stg.RetailTransactions)
        <> 1067371
        THROW 50002, 'Source row count does not match.', 1;

    COMMIT TRANSACTION;

    PRINT 'Both datasets imported successfully.';

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;

DROP TABLE IF EXISTS #ImportBuffer;

