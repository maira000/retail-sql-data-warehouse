USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'Retail_DataWarehouse')
BEGIN
    ALTER DATABASE Retail_DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Retail_DataWarehouse;
    PRINT 'Existing Retail_DataWarehouse database dropped.';
END
GO

CREATE DATABASE Retail_DataWarehouse;
GO

USE Retail_DataWarehouse;
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'raw')
    EXEC('CREATE SCHEMA raw');
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'dw')
    EXEC('CREATE SCHEMA dw');
GO

PRINT 'Database and schemas [raw] and [dw] created successfully.';
GO