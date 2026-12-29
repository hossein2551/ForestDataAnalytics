USE ForestAnalyticsDW;
GO

IF OBJECT_ID('silver.production', 'U') IS NULL
CREATE TABLE silver.production (
    run_id UNIQUEIDENTIFIER NOT NULL
        REFERENCES audit.pipeline_run(run_id),
    event_id VARCHAR(100) NOT NULL,
    source_raw_id BIGINT NOT NULL
        REFERENCES bronze.production_raw(raw_id),
    production_date DATE NOT NULL,
    facility_code VARCHAR(30) NOT NULL,
    line_code VARCHAR(30) NOT NULL,
    shift_code VARCHAR(20) NOT NULL,
    product_code VARCHAR(30) NOT NULL,
    production_m3 DECIMAL(12,2) NOT NULL
        CHECK (production_m3 >= 0),
    energy_kwh DECIMAL(14,2) NOT NULL
        CHECK (energy_kwh >= 0),
    downtime_minutes INT NOT NULL
        CHECK (downtime_minutes >= 0),
    planned_minutes INT NOT NULL
        CHECK (planned_minutes > 0),
    PRIMARY KEY (run_id, event_id),
    CHECK (downtime_minutes <= planned_minutes)
);
GO

IF OBJECT_ID('silver.delivery', 'U') IS NULL
CREATE TABLE silver.delivery (
    run_id UNIQUEIDENTIFIER NOT NULL
        REFERENCES audit.pipeline_run(run_id),
    delivery_id VARCHAR(100) NOT NULL,
    source_raw_id BIGINT NOT NULL
        REFERENCES bronze.delivery_raw(raw_id),
    facility_code VARCHAR(30) NOT NULL,
    supplier_code VARCHAR(30) NOT NULL,
    planned_date DATE NOT NULL,
    actual_date DATE NOT NULL,
    timber_type VARCHAR(30) NOT NULL,
    volume_m3 DECIMAL(12,2) NOT NULL
        CHECK (volume_m3 > 0),
    cost_sek DECIMAL(14,2) NOT NULL
        CHECK (cost_sek >= 0),
    PRIMARY KEY (run_id, delivery_id)
);
GO

IF OBJECT_ID('audit.data_quality_issue', 'U') IS NULL
CREATE TABLE audit.data_quality_issue (
    issue_id BIGINT IDENTITY PRIMARY KEY,
    run_id UNIQUEIDENTIFIER NOT NULL
        REFERENCES audit.pipeline_run(run_id),
    source_table VARCHAR(100) NOT NULL,
    raw_id BIGINT NOT NULL,
    rule_code VARCHAR(50) NOT NULL,
    detected_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    UNIQUE (run_id, source_table, raw_id)
);
GO

SELECT SCHEMA_NAME(schema_id) AS schema_name,
       name AS table_name
FROM sys.tables
ORDER BY schema_name, table_name;
GO
