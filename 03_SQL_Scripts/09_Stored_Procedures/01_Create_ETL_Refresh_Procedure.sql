/*
Project: Enterprise Retail Analytics
Module: Repeatable Fact Table Refresh
Author: Mohd Saad Ansari

Scope:
Refresh FactSales using cleaned data
and existing dimension members.
*/

USE Enterprise_Retail_Analytics;
GO

CREATE OR ALTER PROCEDURE dw.usp_RefreshFactSales
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@TRANCOUNT <> 0
        THROW 51000, 'Run outside an existing transaction.', 1;

    DECLARE @LogID BIGINT;
    DECLARE @SourceCount BIGINT;
    DECLARE @FactCount BIGINT;
    DECLARE @SourceAmount DECIMAL(38,4);
    DECLARE @FactAmount DECIMAL(38,4);
    DECLARE @UnknownCustomerKey INT;
    DECLARE @SourceOverlapCount BIGINT;
    DECLARE @FactOverlapCount BIGINT;


    -- 1. Register the process in the audit log

    INSERT INTO audit.ETLLog
    (
        ProcessName,
        ExecutionStatus
    )
    VALUES
    (
        'FactSales Refresh',
        'Running'
    );

    SET @LogID = SCOPE_IDENTITY();


    BEGIN TRY

        BEGIN TRANSACTION;


        -- 2. Identify the unknown customer member

        SELECT @UnknownCustomerKey = CustomerKey
        FROM dw.DimCustomer
        WHERE CustomerID IS NULL;


        -- 3. Prepare and map the source data

        SELECT
            s.RawID,

            CASE
                WHEN s.CustomerID IS NULL
                THEN @UnknownCustomerKey
                ELSE c.CustomerKey
            END AS CustomerKey,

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

        INTO #FactRefreshSource

        FROM clean.vw_ReportingPolicy AS s

        LEFT JOIN dw.DimCustomer AS c
            ON s.CustomerID = c.CustomerID

        LEFT JOIN dw.DimProduct AS p
            ON s.StockCode = p.StockCode

        LEFT JOIN dw.DimCountry AS co
            ON s.Country = co.CountryName

        LEFT JOIN dw.DimDate AS d
            ON CAST(s.InvoiceDate AS DATE) = d.CalendarDate;


        -- 4. Validate dimension mapping

        IF EXISTS
        (
            SELECT 1
            FROM #FactRefreshSource
            WHERE CustomerKey IS NULL
               OR ProductKey IS NULL
               OR CountryKey IS NULL
               OR DateKey IS NULL
        )
        BEGIN
            THROW 51001, 'Unmapped dimension member detected.', 1;
        END;


        -- 5. Capture source validation totals

        SELECT
            @SourceCount = COUNT_BIG(*),
            @SourceAmount = SUM(LineAmount),
            @SourceOverlapCount =
                SUM(CONVERT(BIGINT, IsOverlapCopy))
        FROM #FactRefreshSource;


        IF @SourceCount = 0
            THROW 51002, 'Source is empty. Refresh cancelled.', 1;


        -- 6. Refresh the fact table

        TRUNCATE TABLE dw.FactSales;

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

        FROM #FactRefreshSource;


        -- 7. Validate the refreshed table

        SELECT
            @FactCount = COUNT_BIG(*),
            @FactAmount = SUM(LineAmount),
            @FactOverlapCount =
                SUM(CONVERT(BIGINT, IsOverlapCopy))
        FROM dw.FactSales;


        IF @SourceCount <> @FactCount
            THROW 51003, 'Record count mismatch.', 1;


        IF COALESCE(@SourceAmount, 0)
           <> COALESCE(@FactAmount, 0)
            THROW 51004, 'Financial reconciliation failed.', 1;


        IF @SourceOverlapCount <> @FactOverlapCount
            THROW 51005, 'Overlap count mismatch.', 1;


        -- 8. Record successful execution

        UPDATE audit.ETLLog
        SET
            EndTime = SYSUTCDATETIME(),
            ExecutionStatus = 'Success',
            RecordsProcessed = @FactCount,
            TotalAmount = @FactAmount
        WHERE LogID = @LogID;


        COMMIT TRANSACTION;


        SELECT
            @SourceCount AS SourceRecords,
            @FactCount AS FactRecords,
            @FactAmount AS TotalAmount,
            @FactOverlapCount AS OverlapCopies,
            'PASS' AS ValidationStatus;


    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        UPDATE audit.ETLLog
        SET
            EndTime = SYSUTCDATETIME(),
            ExecutionStatus = 'Failed',
            ErrorMessage = ERROR_MESSAGE()
        WHERE LogID = @LogID;

        THROW;

    END CATCH;

END;
GO
