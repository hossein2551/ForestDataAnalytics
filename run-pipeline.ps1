$ErrorActionPreference = "Stop"

Push-Location $PSScriptRoot

function Invoke-SqlFile {
    param(
        [string]$File,
        [string]$Database = "ForestAnalyticsDW"
    )

    Write-Host "`n=== $File ===" -ForegroundColor Cyan

    sqlcmd -S localhost -E -C -d $Database -b -i $File

    if ($LASTEXITCODE -ne 0) {
        throw "SQL execution failed: $File"
    }
}

try {
    $timer = [Diagnostics.Stopwatch]::StartNew()

    Invoke-SqlFile ".\sql\001_initialize.sql" "master"
    Invoke-SqlFile ".\sql\002_bronze_tables.sql"
    Invoke-SqlFile ".\sql\003_silver_tables.sql"

    Write-Host "`n=== GENERATE DATA ===" -ForegroundColor Cyan

    uv run --locked python .\src\generate_data.py

    if ($LASTEXITCODE -ne 0) {
        throw "Data generation failed"
    }

    Write-Host "`n=== BRONZE INGESTION ===" -ForegroundColor Cyan

    uv run --locked python .\src\ingest.py

    if ($LASTEXITCODE -ne 0) {
        throw "Bronze ingestion failed"
    }

    Invoke-SqlFile ".\sql\004_transform_silver.sql"
    Invoke-SqlFile ".\sql\005_gold_facts.sql"
    Invoke-SqlFile ".\sql\006_gold_dimensions.sql"
    Invoke-SqlFile ".\sql\007_business_kpis.sql"
    Invoke-SqlFile ".\sql\008_quality_issue_summary.sql"
    Invoke-SqlFile ".\sql\009_verify_demo.sql"

    $timer.Stop()

    Write-Host "`n==============================" -ForegroundColor Green
    Write-Host "PIPELINE COMPLETED SUCCESSFULLY" -ForegroundColor Green
    Write-Host "Execution time: $($timer.Elapsed.TotalSeconds) seconds"
    Write-Host "==============================" -ForegroundColor Green
}
finally {
    Pop-Location
}
