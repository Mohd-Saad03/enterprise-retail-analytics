USE Enterprise_Retail_Analytics;
GO

IF SCHEMA_ID('stg') IS NULL
    EXEC('CREATE SCHEMA stg');

IF SCHEMA_ID('clean') IS NULL
    EXEC('CREATE SCHEMA clean');

IF SCHEMA_ID('dw') IS NULL
    EXEC('CREATE SCHEMA dw');

IF SCHEMA_ID('rpt') IS NULL
    EXEC('CREATE SCHEMA rpt');

IF SCHEMA_ID('audit') IS NULL
    EXEC('CREATE SCHEMA audit');
GO

SELECT name AS SchemaName
FROM sys.schemas
WHERE name IN ('stg', 'clean', 'dw', 'rpt', 'audit')
ORDER BY name;