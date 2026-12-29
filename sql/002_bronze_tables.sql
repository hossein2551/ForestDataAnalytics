USE ForestAnalyticsDW;
GO

IF OBJECT_ID('audit.pipeline_run', 'U') IS NULL
CREATE TABLE audit.pipeline_run (
    run_id UNIQUEIDENTIFIER PRIMARY KEY,
    pipeline_name VARCHAR(100) NOT NULL,
    started_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    finished_at DATETIME2 NULL,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('RUNNING', 'SUCCESS', 'FAILED')),
    rows_processed INT NULL,
    error_message NVARCHAR(2000) NULL
);
GO

IF OBJECT_ID('bronze.production_raw', 'U') IS NULL
CREATE TABLE bronze.production_raw (
    raw_id BIGINT IDENTITY PRIMARY KEY,
    run_id UNIQUEIDENTIFIER NOT NULL
        REFERENCES audit.pipeline_run(run_id),
    event_id VARCHAR(100),
    production_date VARCHAR(30),
    facility_code VARCHAR(30),
    line_code VARCHAR(30),
    shift_code VARCHAR(20),
    product_code VARCHAR(30),
    production_m3 VARCHAR(30),
    energy_kwh VARCHAR(30),
    downtime_minutes VARCHAR(30),
    planned_minutes VARCHAR(30),
    ingested_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

IF OBJECT_ID('bronze.delivery_raw', 'U') IS NULL
CREATE TABLE bronze.delivery_raw (
    raw_id BIGINT IDENTITY PRIMARY KEY,
    run_id UNIQUEIDENTIFIER NOT NULL
        REFERENCES audit.pipeline_run(run_id),
    delivery_id VARCHAR(100),
    facility_code VARCHAR(30),
    supplier_code VARCHAR(30),
    planned_date VARCHAR(30),
    actual_date VARCHAR(30),
    timber_type VARCHAR(30),
    volume_m3 VARCHAR(30),
    cost_sek VARCHAR(30),
    ingested_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

SELECT SCHEMA_NAME(schema_id) AS schema_name,
       name AS table_name
FROM sys.tables
ORDER BY schema_name, table_name;
GO
