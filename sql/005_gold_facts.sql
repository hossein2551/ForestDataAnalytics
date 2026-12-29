USE ForestAnalyticsDW;
GO

IF OBJECT_ID('audit.published_batch', 'U') IS NULL
CREATE TABLE audit.published_batch (
    singleton_id INT PRIMARY KEY CHECK (singleton_id = 1),
    run_id UNIQUEIDENTIFIER NOT NULL
        REFERENCES audit.pipeline_run(run_id),
    published_at DATETIME2 NOT NULL
);
GO

CREATE OR ALTER VIEW gold.fact_production AS
SELECT p.*
FROM silver.production p
JOIN audit.published_batch b ON p.run_id = b.run_id;
GO

CREATE OR ALTER VIEW gold.fact_delivery AS
SELECT d.*,
       DATEDIFF(DAY, planned_date, actual_date) AS delay_days,
       CASE
           WHEN actual_date <= planned_date THEN 1
           ELSE 0
       END AS on_time
FROM silver.delivery d
JOIN audit.published_batch b ON d.run_id = b.run_id;
GO

DECLARE @run UNIQUEIDENTIFIER;

SELECT TOP (1) @run = run_id
FROM audit.pipeline_run
WHERE pipeline_name = 'BRONZE_INGESTION'
  AND status = 'SUCCESS'
ORDER BY finished_at DESC, run_id DESC;

IF @run IS NULL
    THROW 50003, 'No successful source batch', 1;

DECLARE @raw INT = (
    SELECT COUNT(*) FROM bronze.production_raw WHERE run_id = @run
) + (
    SELECT COUNT(*) FROM bronze.delivery_raw WHERE run_id = @run
);

DECLARE @valid INT = (
    SELECT COUNT(*) FROM silver.production WHERE run_id = @run
) + (
    SELECT COUNT(*) FROM silver.delivery WHERE run_id = @run
);

DECLARE @rejected INT = (
    SELECT COUNT(*) FROM audit.data_quality_issue WHERE run_id = @run
);

IF @raw = 0 OR @valid = 0 OR @raw <> @valid + @rejected
    THROW 50004, 'Unreconciled batch cannot be published', 1;

SET XACT_ABORT ON;
BEGIN TRANSACTION;

UPDATE audit.published_batch
SET run_id = @run,
    published_at = SYSUTCDATETIME()
WHERE singleton_id = 1;

IF @@ROWCOUNT = 0
    INSERT INTO audit.published_batch
    VALUES (1, @run, SYSUTCDATETIME());

COMMIT TRANSACTION;

SELECT COUNT(*) AS production_facts
FROM gold.fact_production;

SELECT COUNT(*) AS delivery_facts
FROM gold.fact_delivery;

PRINT 'GOLD FACTS PUBLISHED';
GO
