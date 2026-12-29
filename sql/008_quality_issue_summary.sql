CREATE OR ALTER VIEW gold.quality_issue_summary AS
SELECT
    q.run_id,
    q.source_table,
    q.rule_code,
    COUNT_BIG(*) AS rejected_rows
FROM audit.data_quality_issue q
INNER JOIN gold.kpi_data_quality k
    ON q.run_id = k.run_id
GROUP BY
    q.run_id,
    q.source_table,
    q.rule_code;
GO

SELECT rule_code, SUM(rejected_rows) AS total
FROM gold.quality_issue_summary
GROUP BY rule_code
ORDER BY rule_code;
GO
