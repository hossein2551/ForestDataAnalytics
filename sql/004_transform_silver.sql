USE ForestAnalyticsDW;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @run UNIQUEIDENTIFIER;

SELECT TOP (1) @run = run_id
FROM audit.pipeline_run
WHERE pipeline_name = 'BRONZE_INGESTION'
  AND status = 'SUCCESS'
ORDER BY finished_at DESC, run_id DESC;

IF @run IS NULL
    THROW 50001, 'No successful ingestion found', 1;

BEGIN TRANSACTION;

-- Rebuild only the selected source batch.
DELETE FROM audit.data_quality_issue WHERE run_id = @run;
DELETE FROM silver.production WHERE run_id = @run;
DELETE FROM silver.delivery WHERE run_id = @run;

-- Production transformation.
WITH typed AS (
    SELECT raw_id,
        NULLIF(TRIM(event_id), '') AS event_id,
        TRY_CONVERT(DATE, NULLIF(TRIM(production_date), ''), 23) AS production_date,
        NULLIF(TRIM(facility_code), '') AS facility_code,
        NULLIF(TRIM(line_code), '') AS line_code,
        NULLIF(TRIM(shift_code), '') AS shift_code,
        NULLIF(TRIM(product_code), '') AS product_code,
        TRY_CONVERT(DECIMAL(12,2), NULLIF(TRIM(production_m3), '')) AS production_m3,
        TRY_CONVERT(DECIMAL(14,2), NULLIF(TRIM(energy_kwh), '')) AS energy_kwh,
        TRY_CONVERT(INT, NULLIF(TRIM(downtime_minutes), '')) AS downtime_minutes,
        TRY_CONVERT(INT, NULLIF(TRIM(planned_minutes), '')) AS planned_minutes,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(event_id)
            ORDER BY raw_id
        ) AS rn
    FROM bronze.production_raw
    WHERE run_id = @run
)
SELECT *,
    CASE
        WHEN event_id IS NULL THEN 'MISSING_ID'
        WHEN rn > 1 THEN 'DUPLICATE'
        WHEN production_date IS NULL THEN 'INVALID_DATE'
        WHEN facility_code IS NULL OR line_code IS NULL
          OR shift_code IS NULL OR product_code IS NULL
            THEN 'MISSING_DIMENSION'
        WHEN production_m3 IS NULL OR production_m3 < 0
            THEN 'INVALID_VOLUME'
        WHEN energy_kwh IS NULL OR energy_kwh < 0
            THEN 'INVALID_ENERGY'
        WHEN downtime_minutes IS NULL OR downtime_minutes < 0
          OR planned_minutes IS NULL OR planned_minutes <= 0
          OR downtime_minutes > planned_minutes
            THEN 'INVALID_TIME'
        ELSE NULL
    END AS rejection_reason
INTO #production
FROM typed;

INSERT INTO silver.production
SELECT @run, event_id, raw_id, production_date,
       facility_code, line_code, shift_code, product_code,
       production_m3, energy_kwh, downtime_minutes, planned_minutes
FROM #production
WHERE rejection_reason IS NULL;

INSERT INTO audit.data_quality_issue
    (run_id, source_table, raw_id, rule_code)
SELECT @run, 'bronze.production_raw', raw_id, rejection_reason
FROM #production
WHERE rejection_reason IS NOT NULL;

-- Delivery transformation.
WITH typed AS (
    SELECT raw_id,
        NULLIF(TRIM(delivery_id), '') AS delivery_id,
        NULLIF(TRIM(facility_code), '') AS facility_code,
        NULLIF(TRIM(supplier_code), '') AS supplier_code,
        TRY_CONVERT(DATE, NULLIF(TRIM(planned_date), ''), 23) AS planned_date,
        TRY_CONVERT(DATE, NULLIF(TRIM(actual_date), ''), 23) AS actual_date,
        NULLIF(TRIM(timber_type), '') AS timber_type,
        TRY_CONVERT(DECIMAL(12,2), NULLIF(TRIM(volume_m3), '')) AS volume_m3,
        TRY_CONVERT(DECIMAL(14,2), NULLIF(TRIM(cost_sek), '')) AS cost_sek,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(delivery_id)
            ORDER BY raw_id
        ) AS rn
    FROM bronze.delivery_raw
    WHERE run_id = @run
)
SELECT *,
    CASE
        WHEN delivery_id IS NULL THEN 'MISSING_ID'
        WHEN rn > 1 THEN 'DUPLICATE'
        WHEN planned_date IS NULL OR actual_date IS NULL
            THEN 'INVALID_DATE'
        WHEN facility_code IS NULL OR supplier_code IS NULL
          OR timber_type IS NULL THEN 'MISSING_DIMENSION'
        WHEN volume_m3 IS NULL OR volume_m3 <= 0
            THEN 'INVALID_VOLUME'
        WHEN cost_sek IS NULL OR cost_sek < 0
            THEN 'INVALID_COST'
        ELSE NULL
    END AS rejection_reason
INTO #delivery
FROM typed;

INSERT INTO silver.delivery
SELECT @run, delivery_id, raw_id, facility_code,
       supplier_code, planned_date, actual_date,
       timber_type, volume_m3, cost_sek
FROM #delivery
WHERE rejection_reason IS NULL;

INSERT INTO audit.data_quality_issue
    (run_id, source_table, raw_id, rule_code)
SELECT @run, 'bronze.delivery_raw', raw_id, rejection_reason
FROM #delivery
WHERE rejection_reason IS NOT NULL;

-- Reconciliation.
DECLARE @production INT = (
    SELECT COUNT(*) FROM silver.production WHERE run_id = @run
);

DECLARE @delivery INT = (
    SELECT COUNT(*) FROM silver.delivery WHERE run_id = @run
);

DECLARE @rejected INT = (
    SELECT COUNT(*) FROM audit.data_quality_issue WHERE run_id = @run
);

DECLARE @raw INT = (
    SELECT COUNT(*) FROM #production
) + (
    SELECT COUNT(*) FROM #delivery
);

IF @production + @delivery + @rejected <> @raw
    THROW 50002, 'Data reconciliation failed', 1;

COMMIT TRANSACTION;

SELECT @raw AS raw_rows,
       @production AS valid_production,
       @delivery AS valid_deliveries,
       @rejected AS rejected_rows;

SELECT rule_code, COUNT(*) AS detected
FROM audit.data_quality_issue
WHERE run_id = @run
GROUP BY rule_code
ORDER BY rule_code;

PRINT 'SILVER TRANSFORMATION PASSED';
GO
