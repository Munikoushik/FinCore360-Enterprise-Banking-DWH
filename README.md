
# FinCore 360 — Enterprise Banking Data Warehouse & Analytics Platform

![Azure](https://img.shields.io/badge/Microsoft_Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)
![Databricks](https://img.shields.io/badge/Databricks-FF3621?style=for-the-badge&logo=databricks&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Apache Spark](https://img.shields.io/badge/Apache_Spark-E25A1C?style=for-the-badge&logo=apachespark&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![Delta Lake](https://img.shields.io/badge/Delta_Lake-00ADD8?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

## 1. Project Overview

FinCore 360 is an end-to-end cloud-native banking data engineering and analytics platform built on Microsoft Azure.

The project simulates a core banking system and transforms transactional data into an analytical data warehouse using metadata-driven incremental ingestion, Medallion Architecture, dimensional modelling, Delta Lake, Slowly Changing Dimensions (SCD Type 2), automated data quality validation and financial reconciliation.

The platform provides actionable insights into customer accounts, transaction performance, branch operations, transaction failures and financial balances through interactive Databricks AI/BI dashboards.

> This project uses entirely synthetic banking data and is designed as an enterprise-style data engineering portfolio project.

---

## 2. Project Highlights

| Metric | Result |
|---|---:|
| Source records processed | 821,126 |
| Unique customers | 10,000 |
| Bank branches | 50 |
| Customer bank accounts | 15,000 |
| Internal bank accounts | 50 |
| Transaction events | 106,012 |
| Successful transactions | 101,007 |
| Failed transactions | 5,005 |
| Transaction ledger entries | 202,014 |
| Daily account balance records | 451,500 |
| Transaction success rate | 95.28% |
| Customer closing balance | ₹1.53 Billion |
| Gross posted deposits | ₹1.56 Billion |
| Gross posted withdrawals | ₹31.01 Million |
| Source banking tables | 8 |
| Gold layer tables | 9 |
| Analytical SQL views | 8 |

Financial amounts are rounded dashboard values. Balance metrics reflect the October 30, 2026 snapshot. Reversals are reported separately.

---

## 3. Business Objectives

- Build a centralized banking data warehouse for business intelligence.
- Automate ingestion from a relational core banking database.
- Implement incremental data processing using watermark-based extraction.
- Maintain historical customer information using SCD Type 2.
- Monitor transaction success rates and failure patterns.
- Analyze branch performance and customer account balances.
- Ensure financial consistency through double-entry ledger reconciliation.
- Implement secure cloud authentication and centralized data governance.
- Deliver interactive executive and operational dashboards.

---

## 4. Enterprise Architecture

![Enterprise Architecture](architecture/enterprise_architecture.png)

The platform follows a layered architecture that separates transactional data, ingestion, transformation, analytical modelling and business intelligence.

### End-to-End Data Flow

1. Azure SQL Database stores normalized banking transactional data.
2. Azure Data Factory retrieves active ingestion configurations and watermark values.
3. Source data is incrementally extracted into ADLS Gen2 Bronze storage in Parquet format.
4. ADF retrieves the successful ingestion manifest and triggers a Databricks workflow.
5. PySpark transformations cleanse, validate and deduplicate incoming records.
6. Delta Lake MERGE operations incrementally maintain Silver tables.
7. Gold transformations populate dimensions, fact tables and historical customer records.
8. Automated quality checks validate financial and dimensional consistency.
9. Databricks SQL views expose analytical datasets.
10. Databricks AI/BI dashboards visualize banking KPIs.

---

## 5. Technology Stack

| Technology | Purpose |
|---|---|
| Microsoft Azure | Cloud infrastructure |
| Azure SQL Database | Core banking OLTP database |
| Azure Data Factory | Data ingestion and orchestration |
| Azure Data Lake Storage Gen2 | Cloud data lake |
| Azure Databricks | Distributed data processing |
| Apache Spark | Data transformation engine |
| PySpark | Data engineering transformations |
| Delta Lake | ACID transactions and incremental MERGE |
| Unity Catalog | Data governance and access management |
| Managed Identity | Passwordless service authentication |
| T-SQL | Database modelling and stored procedures |
| Databricks SQL | Analytical queries and views |
| Databricks Workflows | Automated notebook execution |
| Databricks AI/BI | Business intelligence dashboards |
| Genie Code | AI-assisted dashboard development |
| GitHub | Source code and project documentation |

---

## 6. Core Banking Database — OLTP

The source system is implemented using a normalized relational database with primary keys, foreign keys, unique constraints, check constraints and indexes.

### Entity Relationship Diagram

![Banking ER Diagram](architecture/banking_er_diagram.png)

### Source Tables

| Table | Description | Records |
|---|---|---:|
| banking.branches | Bank branch master data | 50 |
| banking.customers | Customer master information | 10,000 |
| banking.accounts | Customer and internal accounts | 15,050 |
| banking.account_holders | Primary and joint account ownership | 16,500 |
| banking.kyc_history | Historical KYC verification records | 20,000 |
| banking.transactions | Transaction headers and execution status | 106,012 |
| banking.transaction_entries | Double-entry financial ledger | 202,014 |
| banking.account_balance_daily | Daily account balance snapshots | 451,500 |
| **Total** | | **821,126** |

### Banking Business Rules

- Support for savings, current and internal bank accounts.
- Support for primary and joint account ownership.
- Deposit, withdrawal, transfer and reversal transactions.
- Double-entry accounting for posted transactions.
- Failed transactions are recorded without financial ledger postings.
- Customer balance validation before withdrawals and transfers.
- Reversal transactions generate compensating ledger entries.
- Historical KYC verification tracking.
- Daily opening and closing balance snapshots.
- Transaction processing in INR.

---

## 7. Metadata-Driven Incremental Ingestion

Azure Data Factory uses a reusable metadata-driven pipeline to ingest all eight source banking tables without requiring a separate pipeline for every table.

### ETL Control Framework

| Control Table | Responsibility |
|---|---|
| etl.ingestion_config | Source configuration and target mapping |
| etl.watermark_control | Last successful extraction watermark |
| etl.pipeline_audit | Execution status, row counts and error tracking |

### Incremental Loading Strategy

The ingestion framework uses the source updated_at column to identify new and modified records.

Each ingestion run captures:

- Previous successful watermark.
- Extraction start watermark.
- New upper watermark.
- Configured overlap window.
- Source extraction query.
- Pipeline run identifier.
- Target storage path.
- Extracted and copied record counts.
- Execution status and error details.

A five-minute overlap window reduces the risk of missing records around extraction boundaries. Downstream Delta MERGE operations handle overlapping records.

The watermark advances only after successful data copying and completion of the ingestion audit procedure.

### Bronze Storage Structure

```text
bronze/
└── banking/
    └── source_table/
        └── ingestion_date=YYYY-MM-DD/
            └── run_id=<pipeline_run_id>/
                └── data.parquet
```

### Pipeline Execution Flow

```mermaid
flowchart TD
    A[Lookup Active Configurations] --> B[Sequential ForEach]
    B --> C[Begin Ingestion]
    C --> D[Copy SQL Data to Bronze]
    D -->|Success| E[Complete Ingestion and Update Watermark]
    D -->|Failure| F[Record Failure]
    F --> G[Fail Pipeline]
    E --> H[All Tables Completed]
    H --> I[Lookup Successful Manifest]
    I --> J[Trigger Databricks Workflow]
    J --> K[Silver Incremental Processing]
    K --> L[Gold Incremental Processing]
    L --> M[Automated Data Quality Checks]
```

The successful ingestion manifest contains source table names, pipeline run identifiers, copied row counts and Bronze storage paths.

---

## 8. Medallion Architecture

### Bronze Layer — Raw Data

- Stores raw source data in Parquet format.
- Preserves ingestion history using run-specific directories.
- Separates extraction from downstream transformation.
- Enables replay of successfully ingested batches.
- Uses SQL audit metadata to identify successful ingestion runs.

### Silver Layer — Cleansed Data

- Reads successful Bronze ingestion batches.
- Validates required columns and primary keys.
- Standardizes string values and timestamps.
- Removes duplicate records.
- Detects conflicting records with identical keys and timestamps within a batch.
- Selects the latest record using PySpark window functions.
- Uses Delta Lake MERGE for incremental inserts and updates.
- Records processing metrics and execution status.

### Gold Layer — Business Data Warehouse

- Implements dimensional modelling.
- Maintains reusable conformed dimensions.
- Preserves customer history using SCD Type 2.
- Supports transaction event and ledger-entry analytics.
- Provides daily account balance snapshots.
- Supports joint account ownership through a bridge table.
- Exposes business-ready datasets for analytics.

---

## 9. Dimensional Modelling — Gold Layer

![Gold Layer Star Schema](architecture/gold_star_schema.png)

The Gold layer follows a fact constellation architecture, also known as a galaxy schema, where multiple fact tables share common dimensions.

### Dimension Tables

| Dimension | Purpose | Records |
|---|---|---:|
| dim_customer | Historical customer attributes using SCD Type 2 | 10,002 |
| dim_account | Account attributes and accounting classification | 15,050 |
| dim_branch | Bank branch master data | 50 |
| dim_date | Calendar and financial year attributes | 5,844 |
| dim_transaction_type | Transaction type classification | 4 |

### Fact Tables

| Fact Table | Grain | Records |
|---|---|---:|
| fact_transaction_entry | One row per financial ledger entry | 202,014 |
| fact_transaction_event | One row per transaction event | 106,012 |
| fact_account_balance_daily | One row per account per business date | 451,500 |

### Bridge Table

| Table | Purpose | Records |
|---|---|---:|
| bridge_account_customer | Maps accounts to primary and joint customer ownership | 16,500 |

### Modelling Decisions

- Separate transaction events from financial ledger entries to support failed transaction analysis.
- Use account-level grain for financial balance calculations.
- Avoid double-counting financial balances for jointly owned accounts.
- Maintain customer ownership using effective dates.
- Use deterministic surrogate keys for selected dimensions.
- Use a shared date dimension for consistent reporting.
- Exclude internal bank accounts from customer balance KPIs.

Customer-level historical analysis requires an effective-date join between ownership records and customer dimension versions.

---

## 10. Slowly Changing Dimension Type 2

The customer dimension implements SCD Type 2 to preserve historical changes in customer attributes.

### Implementation

- Generate an attribute hash using SHA-256.
- Compare incoming customer attributes with the current dimension record.
- Classify records as new, changed or unchanged.
- Expire the previous version when tracked attributes change.
- Insert a new dimension version.
- Maintain effective_from, effective_to, is_current and version_number.
- Use Delta Lake MERGE to apply the changes.

### Demonstrated Incremental Updates

| Customer | City | Version | Current |
|---|---|---:|---|
| Customer 1 | Hyderabad | 1 | False |
| Customer 1 | Bengaluru | 2 | True |
| Customer 2 | Hyderabad | 1 | False |
| Customer 2 | Chennai | 2 | True |

### Validation Results

| Metric | Count |
|---|---:|
| Unique customers | 10,000 |
| Total dimension records | 10,002 |
| Current customer records | 10,000 |
| Historical customer records | 2 |

The SCD Type 2 implementation was validated through incremental source updates and end-to-end pipeline execution.

---

## 11. Data Quality and Financial Reconciliation

Automated validation checks are integrated into the data processing workflow.

### Data Quality Checks

- Primary key uniqueness.
- Mandatory column validation.
- Duplicate record detection.
- Customer dimension surrogate key uniqueness.
- Exactly one current customer version.
- Valid SCD Type 2 effective dates.
- Current and historical record consistency.
- Source customer coverage in the Gold dimension.
- Duplicate account and business date detection.

### Financial Reconciliation Checks

- Global debit and credit equality.
- Valid double-entry postings for successful transactions.
- Posted ledger amounts match transaction header amounts.
- Failed transactions have no ledger entries.
- Daily closing balance formula validation.
- Daily balance continuity checks.
- Negative customer balance detection.

Customer account balances follow:

```text
Closing Balance = Opening Balance + Credits - Debits
```

Internal asset account balances follow:

```text
Closing Balance = Opening Balance + Debits - Credits
```

### Audit and Monitoring

Execution metadata is maintained through SQL ingestion audit tables and Databricks audit tables.

The automated quality workflow records validation results and raises an error when mandatory checks fail.

---

## 12. End-to-End Workflow Orchestration

Azure Data Factory orchestrates ingestion and triggers a Databricks job using the successful ingestion manifest.

```mermaid
flowchart LR
    A[Azure Data Factory] --> B[Successful Batch Manifest]
    B --> C[Silver Incremental Job]
    C --> D[Gold Incremental Job]
    D --> E[Data Quality Job]
    E --> F[Analytics Views and Dashboard]
```

### Workflow Capabilities

- Metadata-driven source ingestion.
- Sequential processing of source tables.
- Watermark-based incremental extraction.
- Run-specific Bronze storage.
- Parameterized Databricks job execution.
- Delta Lake incremental MERGE.
- Automated customer history maintenance.
- Data quality failure detection.
- Processing and ingestion audit logs.
- Replay of successful ingestion manifests.

The workflow was tested through source customer updates, ADF ingestion, Databricks execution and verification of historical customer dimension records.

---

## 13. Security and Data Governance

The platform uses Azure managed identities and Unity Catalog to reduce reliance on embedded credentials.

### Implemented Security Components

- Azure Data Factory managed identity.
- Azure Databricks Access Connector.
- Azure role-based access control.
- Unity Catalog storage credentials.
- Unity Catalog external locations.
- Private ADLS storage containers.
- Catalog and schema-based organization.
- Database-level permissions for ingestion.
- Databricks job execution permissions.

### Unity Catalog Structure

```text
fincore360
├── bronze
├── silver
├── gold
├── audit
└── analytics
```

The project uses a development environment. Production deployment would require additional network isolation, least-privilege reviews and operational security controls.

---

## 14. Banking Analytics and Dashboards

Databricks SQL views provide business-ready datasets for interactive AI/BI dashboards developed with Genie Code assistance.

### Analytical Views

| View | Business Purpose |
|---|---|
| vw_banking_kpis | Executive banking KPIs |
| vw_daily_transactions | Daily transaction trends |
| vw_branch_performance | Branch-level financial performance |
| vw_channel_analysis | Transaction channel performance |
| vw_failure_analysis | Transaction failure reasons |
| vw_account_distribution | Account type and status distribution |
| vw_daily_balance_trend | Daily customer balance trends |
| vw_transaction_type_analysis | Transaction type performance |

### Executive Banking Overview

![Executive Banking Overview](Dashboard/executive_dashboard.png)

The executive dashboard provides:

- Total customers and active bank accounts.
- Successful and failed transaction counts.
- Transaction success rate.
- Total customer balances.
- Gross posted deposits and withdrawals.
- Daily transaction performance.
- Savings versus current account distribution.
- Customer balance trends.
- Posted amounts by transaction type.

### Operational and Branch Analytics

![Operational and Branch Analytics](Dashboard/operational_dashboard.png)

The operational dashboard provides:

- Top-performing branches by customer balance.
- Failed transactions by reason.
- Transaction volume by channel.
- Transaction success rate by channel.
- Branch-level account and balance metrics.
- Transaction type performance.
- Interactive channel and branch filters.

---

## 15. Repository Structure

```text
FinCore360-Enterprise-Banking-DWH/
│
├── Azure data factory/
│   └── ADF ARM template exports
│
├── Dashboard/
│   ├── Dashboard JSON export
│   ├── executive_dashboard.png
│   └── operational_dashboard.png
│
├── Databricks_Notebooks/
│   ├── Bronze to Silver processing
│   ├── Gold dimensions
│   ├── Gold fact transformations
│   ├── Customer SCD Type 2
│   ├── Silver incremental processing
│   ├── Gold incremental processing
│   ├── Automated data quality
│   └── Banking analytics
│
├── SQL_Scripts/
│   └── Banking database SQL scripts
│
├── architecture/
│   ├── enterprise_architecture.png
│   ├── banking_er_diagram.png
│   ├── gold_star_schema.png
│   └── Editable diagram source files
│
├── .gitignore
├── LICENSE
└── README.md
```

### Project Artifacts

- [Azure Data Factory](Azure%20data%20factory/)
- [Databricks Notebooks](Databricks_Notebooks/)
- [SQL Scripts](SQL_Scripts/)
- [Banking Dashboards](Dashboard/)
- [Architecture Diagrams](architecture/)

---

## 16. Deployment and Execution

### Prerequisites

- Microsoft Azure subscription.
- Azure SQL Database.
- Azure Data Factory.
- ADLS Gen2 storage account.
- Azure Databricks workspace with Unity Catalog.
- Appropriate managed identity and RBAC permissions.
- Databricks SQL warehouse.

### Execution Sequence

1. Provision the required Azure resources.
2. Restore the banking database from a private BACPAC backup or reconstruct the source schema and data.
3. Configure SQL ingestion metadata and stored procedures.
4. Deploy the ADF ARM templates.
5. Configure SQL and ADLS linked services.
6. Configure Databricks managed identity and Unity Catalog.
7. Create Bronze, Silver, Gold and audit schemas.
8. Import the Databricks notebooks.
9. Execute the initial source ingestion pipeline.
10. Build the Silver and Gold Delta tables.
11. Configure the incremental Databricks workflow.
12. Integrate the Databricks job with Azure Data Factory.
13. Execute incremental ingestion and validation.
14. Create the analytical SQL views.
15. Import and publish the banking dashboard.

Environment-specific resource names, storage paths, workspace identifiers and permissions must be configured before execution.

---

## 17. Engineering Challenges and Solutions

| Challenge | Implemented Solution |
|---|---|
| Ingesting multiple source tables | Metadata-driven ADF pipeline |
| Repeated full source extraction | Watermark-based incremental loading |
| Overlapping extraction windows | Primary key-based Delta MERGE |
| Duplicate source records | PySpark deduplication and window functions |
| Historical customer changes | SCD Type 2 with SHA-256 attribute hashing |
| Financial consistency | Double-entry ledger reconciliation |
| Failed transaction reporting | Separate transaction event fact |
| Joint account double-counting | Account-grain facts and ownership bridge |
| Pipeline failure tracking | SQL and Databricks audit framework |
| Embedded service credentials | Managed identity authentication |
| Manual downstream execution | ADF-triggered Databricks workflow |

---

## 18. Current Limitations and Future Enhancements

### Current Limitations

- The platform uses synthetic data rather than production banking data.
- The public SQL script archive is partial; complete database reconstruction from scripts alone has not been verified.
- The private database backup is not included in the public repository, and restoration has not been tested.
- Hard-delete propagation is not implemented.
- Gold processing rebuilds transformation datasets before incremental MERGE operations.
- Customer history captures observed changes between ingestion runs rather than every intermediate source update.
- Failed transaction headers do not contain structured source and destination account identifiers.
- Cross-table ingestion and transformation are not a single atomic transaction.
- Production-scale performance and disaster recovery testing have not been performed.

### Future Enhancements

- Change Data Capture and streaming ingestion.
- Azure Event Hubs integration.
- Fully incremental Gold transformation processing.
- Automated CI/CD using Azure DevOps or GitHub Actions.
- Infrastructure as Code using Terraform.
- Automated alerting and operational monitoring.
- Historical branch attribution.
- Advanced fraud detection using machine learning.
- Conversational banking analytics using Databricks Genie.
- Private endpoints and enhanced network security.
- Automated recovery and disaster recovery testing.

---

## 19. Key Learning Outcomes

This project demonstrates practical experience in:

- Azure cloud data engineering.
- Relational database design.
- Banking data modelling.
- Metadata-driven ETL pipelines.
- Incremental ingestion and watermark management.
- Apache Spark and PySpark transformations.
- Delta Lake and Medallion Architecture.
- Dimensional modelling and fact constellation schemas.
- Slowly Changing Dimensions Type 2.
- Financial reconciliation and automated data quality.
- Managed identities and Unity Catalog.
- End-to-end workflow orchestration.
- Databricks SQL and AI-assisted business intelligence.

---

## 20. Author

**Muni Koushik**

Data Engineering | Azure | Databricks | PySpark | SQL

[GitHub Profile](https://github.com/Munikoushik)

---

## License

This project is licensed under the MIT License.

---

If you find this project useful, consider giving the repository a star.
