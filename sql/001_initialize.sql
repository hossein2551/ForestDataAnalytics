IF DB_ID(N'ForestAnalyticsDW') IS NULL
    CREATE DATABASE ForestAnalyticsDW;
GO

USE ForestAnalyticsDW;
GO

IF SCHEMA_ID(N'bronze') IS NULL
    EXEC('CREATE SCHEMA bronze');
GO

IF SCHEMA_ID(N'silver') IS NULL
    EXEC('CREATE SCHEMA silver');
GO

IF SCHEMA_ID(N'gold') IS NULL
    EXEC('CREATE SCHEMA gold');
GO

IF SCHEMA_ID(N'audit') IS NULL
    EXEC('CREATE SCHEMA audit');
GO

SELECT name AS schema_name
FROM sys.schemas
WHERE name IN ('bronze', 'silver', 'gold', 'audit')
ORDER BY name;
GO
