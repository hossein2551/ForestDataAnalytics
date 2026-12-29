USE ForestAnalyticsDW;
GO

SET NOCOUNT ON;

IF (SELECT COUNT(*) FROM gold.fact_production) <> 1620
    THROW 50101, 'Production count mismatch', 1;

PRINT 'Production count: PASSED';

IF (SELECT COUNT(*) FROM gold.fact_delivery) <> 1080
    THROW 50102, 'Delivery count mismatch', 1;

PRINT 'Delivery count: PASSED';

IF NOT EXISTS (
    SELECT 1
    FROM gold.kpi_data_quality
    WHERE raw_rows = 2708
      AND valid_rows = 2700
      AND rejected_rows = 8
      AND raw_rows = valid_rows + rejected_rows
)
    THROW 50103, 'Data reconciliation failed', 1;

PRINT 'Data reconciliation: PASSED';

IF (SELECT SUM(rejected_rows)
    FROM gold.quality_issue_summary) <> 8
    THROW 50104, 'Error reconciliation failed', 1;

PRINT 'Error reconciliation: PASSED';

IF EXISTS (
    SELECT event_id
    FROM gold.fact_production
    GROUP BY event_id
    HAVING COUNT(*) > 1
)
    THROW 50105, 'Duplicate production events', 1;

PRINT 'Production uniqueness: PASSED';

IF EXISTS (
    SELECT delivery_id
    FROM gold.fact_delivery
    GROUP BY delivery_id
    HAVING COUNT(*) > 1
)
    THROW 50106, 'Duplicate deliveries', 1;

PRINT 'Delivery uniqueness: PASSED';

IF (SELECT COUNT(*) FROM gold.dim_facility) <> 3
    THROW 50107, 'Facility dimension mismatch', 1;

PRINT 'Facility dimension: PASSED';

IF ABS((SELECT energy_kwh_per_m3
        FROM gold.kpi_production) - 80.13) > 0.01
    THROW 50108, 'Energy KPI mismatch', 1;

PRINT 'Energy KPI: PASSED';

IF ABS((SELECT on_time_pct
        FROM gold.kpi_delivery) - 62.69) > 0.01
    THROW 50109, 'Delivery KPI mismatch', 1;

PRINT 'Delivery KPI: PASSED';

PRINT 'ALL 9 SQL VERIFICATION TESTS PASSED';
GO
