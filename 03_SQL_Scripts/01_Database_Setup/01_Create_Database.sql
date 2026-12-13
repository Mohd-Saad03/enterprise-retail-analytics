USE master;
GO

IF DB_ID('Enterprise_Retail_Analytics') IS NULL
BEGIN
    CREATE DATABASE Enterprise_Retail_Analytics;
END;
GO

USE Enterprise_Retail_Analytics;
GO

SELECT DB_NAME() AS CurrentDatabase;