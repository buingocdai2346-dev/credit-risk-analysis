IF DB_ID('CreditRisk') IS NULL
    CREATE DATABASE CreditRisk;
GO

USE CreditRisk;
GO

IF SCHEMA_ID('stg') IS NULL
    EXEC('CREATE SCHEMA stg');
GO

