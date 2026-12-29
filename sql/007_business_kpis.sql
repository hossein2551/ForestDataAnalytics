USE ForestAnalyticsDW;
GO

CREATE OR ALTER VIEW gold.kpi_production AS
SELECT
    COUNT_BIG(*) AS production_events,
    SUM(production_m3) AS total_production_m3,
    SUM(energy_kwh) AS total_energy_kwh,
    SUM(downtime_minutes) AS total_downtime_minutes,
    CAST(
        SUM(energy_kwh) / NULLIF(SUM(production_m3), 0)
        AS DECIMAL(12,2)
    ) AS energy_kwh_per_m3,
    CAST(
        100.0 * SUM(downtime_minutes)
        / NULLIF(SUM(planned_minutes), 0)
        AS DECIMAL(8,2)
    ) AS downtime_pct,
    CAST(
        100.0 * (SUM(planned_minutes) - SUM(downtime_minutes))
        / NULLIF(SUM(planned_minutes), 0)
        AS DECIMAL(8,2)
    ) AS availability_pct
FROM gold.fact_production;
GO

CREATE OR ALTER VIEW gold.kpi_delivery AS
SELECT
    COUNT_BIG(*) AS total_deliveries,
    SUM(volume_m3) AS delivered_volume_m3,
    SUM(cost_sek) AS total_cost_sek,
    CAST(
        SUM(cost_sek) / NULLIF(SUM(volume_m3), 0)
        AS DECIMAL(12,2)
    ) AS cost_per_m3_sek,
    SUM(on_time) AS on_time_deliveries,
    CAST(
        100.0 * SUM(on_time) / NULLIF(COUNT_BIG(*), 0)
        AS DECIMAL(8,2)
    ) AS on_time_pct,
    CAST(
        AVG(CAST(
            CASE WHEN delay_days > 0 THEN delay_days ELSE 0 END
            AS DECIMAL(12,2)
        )) AS DECIMAL(8,2)
    ) AS average_delay_days
FROM gold.fact_delivery;
GO

CREATE OR ALTER VIEW gold.kpi_data_quality AS
WITH counts AS (
    SELECT
        b.run_id,
        (
            SELECT COUNT(*) FROM bronze.production_raw p
            WHERE p.run_id = b.run_id
        ) + (
            SELECT COUNT(*) FROM bronze.delivery_raw d
            WHERE d.run_id = b.run_id
        ) AS raw_rows,
        (
            SELECT COUNT(*) FROM silver.production p
            WHERE p.run_id = b.run_id
        ) + (
            SELECT COUNT(*) FROM silver.delivery d
            WHERE d.run_id = b.run_id
        ) AS valid_rows,
        (
            SELECT COUNT(*) FROM audit.data_quality_issue q
            WHERE q.run_id = b.run_id
        ) AS rejected_rows
    FROM audit.published_batch b
)
SELECT *,
    CAST(
        100.0 * valid_rows / NULLIF(raw_rows, 0)
        AS DECIMAL(8,2)
    ) AS data_quality_pct
FROM counts;
GO

SELECT * FROM gold.kpi_production;
SELECT * FROM gold.kpi_delivery;
SELECT * FROM gold.kpi_data_quality;
GO

PRINT 'BUSINESS KPI VIEWS CREATED';
GO
