USE ForestAnalyticsDW;
GO

CREATE OR ALTER VIEW gold.dim_date AS
WITH dates AS (
    SELECT production_date AS date_value
    FROM gold.fact_production

    UNION ALL

    SELECT planned_date FROM gold.fact_delivery

    UNION ALL

    SELECT actual_date FROM gold.fact_delivery
),
bounds AS (
    SELECT MIN(date_value) AS first_date,
           MAX(date_value) AS last_date
    FROM dates
)
SELECT
    d.date_key,
    YEAR(d.date_key) AS year_number,
    MONTH(d.date_key) AS month_number,
    DATEPART(QUARTER, d.date_key) AS quarter_number,
    DATEFROMPARTS(
        YEAR(d.date_key), MONTH(d.date_key), 1
    ) AS month_start
FROM bounds b
CROSS APPLY GENERATE_SERIES(
    0, DATEDIFF(DAY, b.first_date, b.last_date), 1
) s
CROSS APPLY (
    VALUES (DATEADD(DAY, s.value, b.first_date))
) d(date_key);
GO

CREATE OR ALTER VIEW gold.dim_facility AS
SELECT facility_code
FROM gold.fact_production
UNION
SELECT facility_code
FROM gold.fact_delivery;
GO

CREATE OR ALTER VIEW gold.dim_line AS
SELECT DISTINCT line_code FROM gold.fact_production;
GO

CREATE OR ALTER VIEW gold.dim_shift AS
SELECT DISTINCT shift_code FROM gold.fact_production;
GO

CREATE OR ALTER VIEW gold.dim_product AS
SELECT DISTINCT product_code FROM gold.fact_production;
GO

CREATE OR ALTER VIEW gold.dim_supplier AS
SELECT DISTINCT supplier_code FROM gold.fact_delivery;
GO

CREATE OR ALTER VIEW gold.dim_timber AS
SELECT DISTINCT timber_type FROM gold.fact_delivery;
GO

SELECT 'Date' AS dimension_name, COUNT(*) AS members
FROM gold.dim_date
UNION ALL
SELECT 'Facility', COUNT(*) FROM gold.dim_facility
UNION ALL
SELECT 'Line', COUNT(*) FROM gold.dim_line
UNION ALL
SELECT 'Shift', COUNT(*) FROM gold.dim_shift
UNION ALL
SELECT 'Product', COUNT(*) FROM gold.dim_product
UNION ALL
SELECT 'Supplier', COUNT(*) FROM gold.dim_supplier
UNION ALL
SELECT 'Timber', COUNT(*) FROM gold.dim_timber;
GO

PRINT 'GOLD DIMENSIONS CREATED';
GO
