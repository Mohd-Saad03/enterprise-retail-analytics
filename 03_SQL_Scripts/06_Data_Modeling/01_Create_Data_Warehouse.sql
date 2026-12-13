/*
Project: Enterprise Retail Sales & Customer Analytics
Module: Data Warehouse and Dimensional Modeling
Author: Mohd Saad Ansari

Grain:
One fact row per original transaction line.
All records retained for reconciliation and auditing.
*/

USE Enterprise_Retail_Analytics;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DROP TABLE IF EXISTS #WarehouseSource;

BEGIN TRY

    BEGIN TRANSACTION;

    -- Prevent accidental recreation

    IF OBJECT_ID('dw.FactSales', 'U') IS NOT NULL
       OR OBJECT_ID('dw.DimCustomer', 'U') IS NOT NULL
       OR OBJECT_ID('dw.DimProduct', 'U') IS NOT NULL
       OR OBJECT_ID('dw.DimCountry', 'U') IS NOT NULL
       OR OBJECT_ID('dw.DimDate', 'U') IS NOT NULL
    BEGIN
        THROW 50010, 'Warehouse tables already exist.', 1;
    END;


    -- Prepare source once for warehouse loading

    SELECT *
    INTO #WarehouseSource
    FROM clean.vw_ReportingPolicy;


    -- =========================================
    -- 1. CUSTOMER DIMENSION
    -- =========================================

    CREATE TABLE dw.DimCustomer
    (
        CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
        CustomerID NVARCHAR(50) NULL UNIQUE
    );

    -- Unknown customer member

    INSERT INTO dw.DimCustomer (CustomerID)
    VALUES (NULL);

    DECLARE @UnknownCustomerKey INT;

    SELECT @UnknownCustomerKey = CustomerKey
    FROM dw.DimCustomer
    WHERE CustomerID IS NULL;

    -- Insert identified customers

    INSERT INTO dw.DimCustomer (CustomerID)

    SELECT DISTINCT CustomerID
    FROM #WarehouseSource
    WHERE CustomerID IS NOT NULL;


    -- =========================================
    -- 2. PRODUCT DIMENSION
    -- =========================================

    CREATE TABLE dw.DimProduct
    (
        ProductKey INT IDENTITY(1,1) PRIMARY KEY,
        StockCode NVARCHAR(50) NOT NULL UNIQUE,
        ProductDescription NVARCHAR(1000) NOT NULL
    );


    -- Choose the most frequently used description
    -- for each stock code, with deterministic tie rules

    ;WITH DescriptionFrequency AS
    (
        SELECT
            StockCode,
            ProductDescription,
            COUNT_BIG(*) AS Frequency,
            MAX(InvoiceDate) AS LatestDate

        FROM #WarehouseSource

        WHERE ProductDescription IS NOT NULL
          AND IsOverlapCopy = 0

        GROUP BY
            StockCode,
            ProductDescription
    ),

    RankedDescriptions AS
    (
        SELECT
            *,

            ROW_NUMBER() OVER
            (
                PARTITION BY StockCode

                ORDER BY
                    Frequency DESC,
                    LatestDate DESC,
                    ProductDescription
            ) AS DescriptionRank

        FROM DescriptionFrequency
    )

    INSERT INTO dw.DimProduct
    (
        StockCode,
        ProductDescription
    )

    SELECT
        p.StockCode,

        COALESCE(
            r.ProductDescription,
            'Unknown Description'
        )

    FROM
    (
        SELECT DISTINCT StockCode
        FROM #WarehouseSource
        WHERE StockCode IS NOT NULL
    ) AS p

    LEFT JOIN RankedDescriptions AS r
        ON p.StockCode = r.StockCode
        AND r.DescriptionRank = 1;


    -- =========================================
    -- 3. COUNTRY DIMENSION
    -- =========================================

    CREATE TABLE dw.DimCountry
    (
        CountryKey INT IDENTITY(1,1) PRIMARY KEY,
        CountryName NVARCHAR(150) NOT NULL UNIQUE
    );

    INSERT INTO dw.DimCountry (CountryName)

    SELECT DISTINCT Country
    FROM #WarehouseSource
    WHERE Country IS NOT NULL;


    -- =========================================
    -- 4. DATE DIMENSION
    -- =========================================

    CREATE TABLE dw.DimDate
    (
        DateKey INT PRIMARY KEY,
        CalendarDate DATE NOT NULL UNIQUE,
        CalendarYear SMALLINT NOT NULL,
        CalendarQuarter TINYINT NOT NULL,
        MonthNumber TINYINT NOT NULL,
        YearMonth CHAR(7) NOT NULL
    );

    DECLARE @StartDate DATE;
    DECLARE @EndDate DATE;

    SELECT
        @StartDate =
            DATEFROMPARTS(YEAR(MIN(InvoiceDate)), 1, 1),

        @EndDate =
            DATEFROMPARTS(YEAR(MAX(InvoiceDate)), 12, 31)

    FROM #WarehouseSource;


    -- Generate a continuous calendar

    ;WITH DateSeries AS
    (
        SELECT @StartDate AS CalendarDate

        UNION ALL

        SELECT DATEADD(DAY, 1, CalendarDate)
        FROM DateSeries
        WHERE CalendarDate < @EndDate
    )

    INSERT INTO dw.DimDate
    (
        DateKey,
        CalendarDate,
        CalendarYear,
        CalendarQuarter,
        MonthNumber,
        YearMonth
    )

    SELECT
        CONVERT(INT,
            CONVERT(CHAR(8), CalendarDate, 112)
        ),

        CalendarDate,
        YEAR(CalendarDate),
        DATEPART(QUARTER, CalendarDate),
        MONTH(CalendarDate),
        CONVERT(CHAR(7), CalendarDate, 126)

    FROM DateSeries

    OPTION (MAXRECURSION 0);


    -- =========================================
    -- 5. FACT SALES TABLE
    -- =========================================

    CREATE TABLE dw.FactSales
    (
        RawID BIGINT PRIMARY KEY,

        CustomerKey INT NOT NULL,
        ProductKey INT NOT NULL,
        CountryKey INT NOT NULL,
        DateKey INT NOT NULL,

        InvoiceNumber NVARCHAR(50),
        InvoiceDate DATETIME2(0),
        Quantity INT,
        UnitPrice DECIMAL(19,4),
        LineAmount DECIMAL(28,4),

        TransactionType VARCHAR(40) NOT NULL,

        IsCancellation BIT NOT NULL,
        IsMissingCustomer BIT NOT NULL,
        IsMissingDescription BIT NOT NULL,
        IsPotentialExcessDuplicate BIT NOT NULL,
        IsCrossSourceDuplicate BIT NOT NULL,
        IsOverlapCopy BIT NOT NULL,
        IsSpecialCodeCandidate BIT NOT NULL,

        SourceSheet NVARCHAR(50) NOT NULL,

        CONSTRAINT FK_FactSales_Customer
            FOREIGN KEY (CustomerKey)
            REFERENCES dw.DimCustomer(CustomerKey),

        CONSTRAINT FK_FactSales_Product
            FOREIGN KEY (ProductKey)
            REFERENCES dw.DimProduct(ProductKey),

        CONSTRAINT FK_FactSales_Country
            FOREIGN KEY (CountryKey)
            REFERENCES dw.DimCountry(CountryKey),

        CONSTRAINT FK_FactSales_Date
            FOREIGN KEY (DateKey)
            REFERENCES dw.DimDate(DateKey)
    );


    -- =========================================
    -- 6. LOAD FACT TABLE
    -- =========================================

    INSERT INTO dw.FactSales
    (
        RawID,
        CustomerKey,
        ProductKey,
        CountryKey,
        DateKey,
        InvoiceNumber,
        InvoiceDate,
        Quantity,
        UnitPrice,
        LineAmount,
        TransactionType,
        IsCancellation,
        IsMissingCustomer,
        IsMissingDescription,
        IsPotentialExcessDuplicate,
        IsCrossSourceDuplicate,
        IsOverlapCopy,
        IsSpecialCodeCandidate,
        SourceSheet
    )

    SELECT
        s.RawID,

        CASE
            WHEN s.CustomerID IS NULL
            THEN @UnknownCustomerKey
            ELSE c.CustomerKey
        END,

        p.ProductKey,
        co.CountryKey,
        d.DateKey,

        s.InvoiceNumber,
        s.InvoiceDate,
        s.Quantity,
        s.UnitPrice,
        s.LineAmount,
        s.TransactionType,
        s.IsCancellation,
        s.IsMissingCustomer,
        s.IsMissingDescription,
        s.IsPotentialExcessDuplicate,
        s.IsCrossSourceDuplicate,
        s.IsOverlapCopy,
        s.IsSpecialCodeCandidate,
        s.SourceSheet

    FROM #WarehouseSource AS s

    LEFT JOIN dw.DimCustomer AS c
        ON s.CustomerID = c.CustomerID

    LEFT JOIN dw.DimProduct AS p
        ON s.StockCode = p.StockCode

    LEFT JOIN dw.DimCountry AS co
        ON s.Country = co.CountryName

    LEFT JOIN dw.DimDate AS d
        ON CAST(s.InvoiceDate AS DATE) = d.CalendarDate;


    -- =========================================
    -- 7. VALIDATE WAREHOUSE
    -- =========================================

    DECLARE @SourceCount BIGINT;
    DECLARE @FactCount BIGINT;
    DECLARE @SourceAmount DECIMAL(38,4);
    DECLARE @FactAmount DECIMAL(38,4);

    SELECT
        @SourceCount = COUNT_BIG(*),
        @SourceAmount = SUM(LineAmount)
    FROM clean.RetailTransactions;

    SELECT
        @FactCount = COUNT_BIG(*),
        @FactAmount = SUM(LineAmount)
    FROM dw.FactSales;


    IF @SourceCount <> @FactCount
        THROW 50011, 'Warehouse row count mismatch.', 1;

    IF COALESCE(@SourceAmount, 0)
       <> COALESCE(@FactAmount, 0)
        THROW 50012, 'Warehouse reconciliation failed.', 1;


    COMMIT TRANSACTION;


    SELECT
        @SourceCount AS SourceRecords,
        @FactCount AS FactRecords,
        @SourceAmount AS SourceAmount,
        @FactAmount AS FactAmount,
        'PASS' AS ValidationStatus;

    PRINT 'Data warehouse created successfully.';

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;


DROP TABLE IF EXISTS #WarehouseSource;
