# Microsoft Fabric Migration Plan

## Status

Proposed target architecture. No Microsoft Fabric resources
have been provisioned or verified.

## Local to Cloud Mapping

| Local implementation | Proposed Fabric equivalent |
| --- | --- |
| Python CSV ingestion | Data Factory pipelines |
| Bronze SQL tables | Bronze Lakehouse |
| Silver SQL tables | Silver Delta tables |
| SQL transformations | Spark notebooks and T-SQL |
| Gold fact and dimension views | Fabric Warehouse tables |
| SQL audit tables | Pipeline monitoring and audit tables |
| PowerShell orchestration | Fabric Data Factory pipelines |
| Power BI Import model | Direct Lake candidate |
| Git repository | Fabric Git integration |

## Target Architecture

```mermaid
flowchart TD
    A[Source Systems] --> B[Fabric Data Factory]
    B --> C[OneLake Bronze]
    C --> D[Silver Lakehouse]
    D --> E[Gold Warehouse]
    D --> F[Data Quality Audit]
    E --> G[Power BI Semantic Model]
    F --> G
```

## Migration Roadmap

1. Provision an authorised Fabric workspace and capacity.
2. Create Bronze and Silver Lakehouses.
3. Migrate synthetic source data to OneLake.
4. Implement validation using Spark notebooks.
5. Create Gold fact and dimension tables in Fabric Warehouse.
6. Implement batch publication and reconciliation.
7. Rebuild and validate the Power BI semantic model.
8. Compare all results against the local SQL baseline.
9. Configure monitoring, access controls and CI/CD.
10. Validate performance, costs and operational recovery.

## Acceptance Criteria

- All 2,708 synthetic records reconciled.
- Exactly 2,700 accepted and 8 rejected records.
- No duplicate published business identifiers.
- KPI results match the local SQL baseline.
- Working semantic model relationships.
- Verified rerun and failure recovery behaviour.
- Cost and access controls reviewed.

## Limitations

This document describes a migration design, not an
implemented cloud deployment.

SQL compatibility, Spark transformations, Direct Lake,
workspace permissions, capacity requirements and deployment
pipelines require validation in an authorised Fabric environment.

## References

- https://learn.microsoft.com/en-us/fabric/onelake/onelake-medallion-lakehouse-architecture
- https://learn.microsoft.com/en-us/fabric/fundamentals/direct-lake-overview
- https://learn.microsoft.com/en-us/fabric/fundamentals/understand-best-practices-fabric-cicd
