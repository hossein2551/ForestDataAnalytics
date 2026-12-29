[![CI](https://github.com/hossein2551/ForestDataAnalytics/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/hossein2551/ForestDataAnalytics/actions/workflows/ci.yml)

# ForestDataAnalytics

An end-to-end analytics engineering project for the forestry
and manufacturing sector, built to demonstrate reliable data
pipelines, dimensional modelling and business intelligence.

## Architecture

```mermaid
flowchart LR
    A[Python Data Generator] --> B[CSV Sources]
    B --> C[Bronze - Raw Data]
    C --> D[Silver - Validation and Cleaning]
    D --> E[Gold - Dimensional Model]
    D --> F[Data Quality Audit]
    E --> G[Power BI]
    F --> G
```

## Technology Stack

- Python
- Microsoft SQL Server 2025
- Transact-SQL (T-SQL)
- Power BI Desktop
- DAX and TMDL
- ODBC Driver 18
- PowerShell
- uv
- Git and GitHub

## Features

- Deterministic synthetic production and delivery datasets.
- Bronze, Silver and Gold data architecture.
- Automated data ingestion and SQL transformations.
- Batch tracking and row-level source traceability.
- Duplicate detection and data quality validation.
- Transactional publication of reconciled batches.
- Seven dimensions and two fact tables.
- Power BI semantic model with ten relationships
  and eighteen DAX measures.
- Interactive facility filtering.
- Automated SQL verification tests.

## Verified Demo Results

| Metric | Result |
| --- | ---: |
| Raw records | 2,708 |
| Valid records | 2,700 |
| Rejected records | 8 |
| Data quality | 99.70% |
| Production events | 1,620 |
| Deliveries | 1,080 |
| Production volume | 196,613.34 m3 |
| Energy intensity | 80.13 kWh/m3 |
| Availability | 93.59% |
| On-time delivery | 62.69% |
| Delivery cost per m3 | 595.04 SEK |

## Power BI Reports

The report contains four analytical pages:

1. Executive Overview
2. Production & Energy
3. Supply Chain & Logistics
4. Data Quality

The Power BI Desktop file is available under `powerbi/`.

## Verification

- Nine automated SQL verification tests passed.
- Fifteen original DAX measures reconciled against SQL results.
- Three additional record-count measures validated through
  data quality reconciliation.
- Interactive facility filtering verified.
- Repeated pipeline execution verified against the
  deterministic demo baseline.

## Running Locally

Prerequisites:

- Windows and PowerShell
- SQL Server 2025 running on localhost
- Windows integrated database authentication
- ODBC Driver 18 for SQL Server
- sqlcmd, uv and Python
- Power BI Desktop

From the repository root:

```powershell
uv sync --locked
.\run-pipeline.ps1
```

Open `powerbi/ForestDataAnalytics.pbix` and refresh the report.

## Project Scope and Limitations

This is an independent portfolio project inspired by
analytics challenges in forestry and manufacturing.

All business data is synthetic. The project does not use
actual company data and is not affiliated with any forestry
company.

The Bronze, Silver and Gold architecture is implemented
locally using SQL Server. Microsoft Fabric deployment,
OneLake integration and cloud orchestration have not
been implemented or verified.

Pipeline execution is sequential. Concurrent publication,
production security and cloud scalability are outside the
current verified scope.

The local SQL connection trusts the server certificate
for development purposes only. Production certificate
validation requires additional configuration.

## Microsoft Fabric

See the [Microsoft Fabric migration plan](docs/fabric-migration.md)
for the proposed cloud architecture and acceptance criteria.

## Dashboard Preview

### Executive Overview

![Executive Overview](docs/screenshots/executive-overview.png)

### Production and Energy

![Production and Energy](docs/screenshots/production-energy.png)

### Supply Chain and Logistics

![Supply Chain and Logistics](docs/screenshots/supply-chain.png)

### Data Quality

![Data Quality](docs/screenshots/data-quality.png)

All dashboard values are based on synthetic demonstration data.

## Continuous Integration

GitHub Actions automatically validates the project on pushes
and pull requests.

The CI workflow includes:

- Python 3.12 and locked dependencies with uv.
- Python code quality checks using Ruff.
- Seven automated Python unit tests.
- An isolated SQL Server 2025 Docker container.
- Automated Bronze, Silver and Gold pipeline execution.
- Nine SQL verification tests per batch.
- Two consecutive batch executions to validate repeatability.
- Temporary database credentials and automatic container cleanup.

The first successful CI run completed in 49 seconds,
with all seven Python tests and all 18 SQL test executions passing.

Power BI report rendering and Microsoft Fabric deployment
are not included in the CI workflow.
