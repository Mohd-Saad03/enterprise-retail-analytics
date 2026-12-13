/*
Project: Enterprise Retail Sales & Customer Analytics
Module: Data Cleaning and Transaction Classification
Author: Mohd Saad Ansari
Date: 12 December 2026

Purpose:
1. Classify business transactions
2. Identify duplicate candidates
3. Flag data quality issues
4. Create a physical cleaned table
5. Validate record and financial integrity
*/

USE Enterprise_Retail_Analytics;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY

    BEGIN TRANSACTION;

    -- Prevent accidental recreation
    IF OBJECT_ID('clean.RetailTransactions', 'U') IS NOT NULL
        THROW 50003, 'Cleaned table already exists.', 1;


    -- =============================================
    -- 1. DUPLICATE IDENTIFICATION
    -- =============================================

    WITH DuplicateAnalysis AS
    (
        SELECT
            *,

            ROW_NUMBER() OVER
            (
                PARTITION BY
                    InvoiceNumber,
                    StockCode,
                    ProductDescription,
                    Quantity,
                    InvoiceDate,
                    UnitPrice,
                    CustomerID,
                    Country
                ORDER BY RawID
            ) AS DuplicateRank,

            COUNT_BIG(*) OVER
            (
                PARTITION BY
                    InvoiceNumber,
                    StockCode,
                    ProductDescription,
                    Quantity,
                    InvoiceDate,
                    UnitPrice,
                    CustomerID,
                    Country
            ) AS DuplicateGroupSize,

            MIN(SourceSheet) OVER
            (
                PARTITION BY
                    InvoiceNumber,
                    StockCode,
                    ProductDescription,
                    Quantity,
                    InvoiceDate,
                    UnitPrice,
                    CustomerID,
                    Country
            ) AS FirstSource,

            MAX(SourceSheet) OVER
            (
                PARTITION BY
                    InvoiceNumber,
                    StockCode,
                    ProductDescription,
                    Quantity,
                    InvoiceDate,
                    UnitPrice,
                    CustomerID,
                    Country
            ) AS LastSource

        FROM clean.vw_StandardizedTransactions
    ),

    -- =============================================
    -- 2. BUSINESS TRANSACTION CLASSIFICATION
    -- =============================================

    ClassifiedTransactions AS
    (
        SELECT
            *,

            CASE
                WHEN InvoiceNumber IS NULL
                  OR StockCode IS NULL
                  OR Quantity IS NULL
                  OR InvoiceDate IS NULL
                  OR UnitPrice IS NULL
                    THEN 'Invalid Record'

                WHEN UnitPrice < 0
                    THEN 'Negative Price Adjustment'

                WHEN UnitPrice = 0
                    THEN 'Zero Value Transaction'

                WHEN IsCancellation = 1
                 AND Quantity < 0
                    THEN 'Cancellation'

                WHEN IsCancellation = 1
                 AND Quantity >= 0
                    THEN 'Cancellation Exception'

                WHEN Quantity > 0
                 AND UnitPrice > 0
                 AND IsCancellation = 0
                    THEN 'Sale'

                ELSE 'Other Adjustment'

            END AS TransactionType

        FROM DuplicateAnalysis
    )


    -- =============================================
    -- 3. CREATE PHYSICAL CLEANED TABLE
    -- =============================================

    SELECT
        RawID,
        InvoiceNumber,
        StockCode,
        ProductDescription,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country,
        LineAmount,

        TransactionType,

        IsCancellation,
        IsMissingCustomer,
        IsMissingDescription,

        DuplicateRank,
        DuplicateGroupSize,

        CASE
            WHEN DuplicateGroupSize > 1
            THEN 1 ELSE 0
        END AS IsDuplicateGroup,

        CASE
            WHEN DuplicateRank > 1
            THEN 1 ELSE 0
        END AS IsPotentialExcessDuplicate,

        CASE
            WHEN FirstSource <> LastSource
            THEN 1 ELSE 0
        END AS IsCrossSourceDuplicate,

        CASE
            WHEN UnitPrice = 0
            THEN 1 ELSE 0
        END AS IsZeroPrice,

        CASE
            WHEN UnitPrice < 0
            THEN 1 ELSE 0
        END AS IsNegativePrice,

        CASE
            WHEN Quantity < 0
            THEN 1 ELSE 0
        END AS IsNegativeQuantity,

        CASE
            WHEN StockCode NOT LIKE '[0-9]%'
            THEN 1 ELSE 0
        END AS IsSpecialCodeCandidate,

        SourceSheet,
        LoadedAt,

        SYSUTCDATETIME() AS CleanedAt

    INTO clean.RetailTransactions

    FROM ClassifiedTransactions;


    -- =============================================
    -- 4. ADD PRIMARY KEY
    -- =============================================

    ALTER TABLE clean.RetailTransactions
    ADD CONSTRAINT PK_CleanRetailTransactions
    PRIMARY KEY CLUSTERED (RawID);


    -- =============================================
    -- 5. VALIDATE RECORD INTEGRITY
    -- =============================================

    DECLARE @SourceCount BIGINT;
    DECLARE @CleanCount BIGINT;

    SELECT @SourceCount = COUNT_BIG(*)
    FROM stg.RetailTransactions;

    SELECT @CleanCount = COUNT_BIG(*)
    FROM clean.RetailTransactions;

    IF @SourceCount <> @CleanCount
        THROW 50004, 'Record count validation failed.', 1;


    -- =============================================
    -- 6. VALIDATE FINANCIAL INTEGRITY
    -- =============================================

    DECLARE @SourceAmount DECIMAL(38,4);
    DECLARE @CleanAmount DECIMAL(38,4);

    SELECT @SourceAmount = SUM(LineAmount)
    FROM clean.vw_StandardizedTransactions;

    SELECT @CleanAmount = SUM(LineAmount)
    FROM clean.RetailTransactions;

    IF COALESCE(@SourceAmount, 0)
       <> COALESCE(@CleanAmount, 0)
        THROW 50005, 'Financial reconciliation failed.', 1;


    COMMIT TRANSACTION;

    PRINT 'Cleaned transaction table created successfully.';

    SELECT
        @SourceCount AS SourceRecords,
        @CleanCount AS CleanedRecords,
        @SourceAmount AS SourceAmount,
        @CleanAmount AS CleanedAmount,
        'PASS' AS ValidationStatus;

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
