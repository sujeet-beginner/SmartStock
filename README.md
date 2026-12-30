# SmartStock – Inventory & Expiry Management System

A PostgreSQL-based inventory management and data warehousing project designed to manage retail inventory, monitor product expiry, automate ETL processing and generate business intelligence reports.

## Project Overview

SmartStock is a database-driven inventory management and analytics solution for small retail businesses.

The project manages products, suppliers, purchases, sales and inventory batches through an operational database. It also implements a staging layer and a PostgreSQL data warehouse to support data integration, reporting and business analysis.

The project demonstrates practical SQL, database design, ETL development, data quality validation and analytical reporting skills.

## Key Features

- Product and supplier management.
- Purchase and sales tracking.
- Inventory batch management.
- Product expiry and near-expiry monitoring.
- Data validation using SQL constraints.
- Staging and rejected-record management.
- Automated ETL processing using PL/pgSQL.
- Star-schema-based data warehouse.
- Sales, purchase and inventory fact tables.
- Source-to-warehouse reconciliation.
- Business analytics and reporting.

## Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational database and data warehouse |
| SQL | Data manipulation, transformation and reporting |
| PL/pgSQL | Automated ETL procedure |
| pgAdmin | Database administration and query execution |
| Git | Version control |
| GitHub | Source code management and project documentation |

**Planned enhancements:** Python, Pandas and Power BI.

## Database Architecture

SmartStock is organized into three main database schemas.

### 1. Operational Schema

Stores the original business transactions and operational data.

Main tables:
- categories
- suppliers
- products
- purchases
- purchase_items
- inventory_batches
- sales
- sale_items
- sale_batch_allocations

### 2. Staging Schema

Handles incoming data before it is transferred into operational and warehouse tables.

Main tables:
- raw_products
- raw_sales
- rejected_records
- etl_processed_records

### 3. Warehouse Schema

Stores transformed data for analytical reporting using a dimensional model.

Main tables:
- dim_date
- dim_product
- dim_supplier
- fact_sales
- fact_purchases
- fact_inventory_snapshot

## ETL Pipeline

The project implements an automated ETL workflow:

1. Extract incoming records into staging tables.
2. Validate product names, prices, quantities, suppliers and expiry dates.
3. Identify invalid records.
4. Store rejected records with their original data and rejection reasons.
5. Transform valid records.
6. Load valid transactions into operational tables.
7. Load dimensional and fact data into the warehouse.
8. Validate warehouse data against operational sources.

The automated ETL procedure is implemented using PostgreSQL PL/pgSQL.

## Analytics and Reports

The project includes SQL-based analytical reports for:

- Monthly sales performance.
- Supplier-wise purchase analysis.
- Product-wise inventory analysis.
- Product expiry risk analysis.
- Sales and purchase performance.
- Inventory stock reconciliation.

## Data Quality and Validation

The project includes:

- CHECK constraints for prices and quantities.
- Rejected-record tracking.
- ETL processing status tracking.
- Duplicate prevention using unique indexes.
- Source transaction ID tracking.
- Operational-to-warehouse reconciliation.
- Inventory snapshot validation.

End-to-end testing has been performed for staging records, dimensions, sales facts, purchase facts and inventory snapshots.

A known data-quality exception remains under investigation: one historical Cheese purchase item has no corresponding inventory batch because its expiry date is unavailable.

## Project Structure

```text
SmartStock/
│
├── README.md
│
└── sql/
    ├── 01_operational_tables.sql
    ├── 02_staging_tables.sql
    ├── 03_warehouse_tables.sql
    ├── 04_analytics_queries.sql
    ├── 05_warehouse_dimension_load.sql
    ├── 06_warehouse_fact_sales_load.sql
    ├── 07_warehouse_fact_purchases_load.sql
    ├── 08_warehouse_fact_inventory_snapshot_load.sql
    ├── 09_data_quality_validation.sql
    ├── 10_operational_data_constraints.sql
    ├── 11_end_to_end_etl_workflow.sql
    ├── 12_automated_etl_pipeline.sql
    ├── 13_advanced_analytics_reports.sql
    ├── 14_warehouse_reconciliation_and_etl_fixes.sql
    └── 15_end_to_end_etl_testing.sql
```

## Setup and Execution

### Prerequisites

- PostgreSQL
- pgAdmin 4
- Git (optional, for cloning the repository)

### Installation

1. Clone the repository:

```bash
git clone https://github.com/sujeet-beginner/SmartStock.git
```

2. Open pgAdmin and create a database named:

```text
smartstock_db
```

3. Connect to the database.

4. Execute the SQL scripts in the appropriate order, beginning with the operational, staging and warehouse table creation scripts.

5. Follow the ETL and data-loading scripts to populate the database.

**Important:** Some scripts document execution history and contain data-changing statements that are not safe to rerun on an already populated database. Review their contents before execution.

## Skills Demonstrated

- Relational database design
- PostgreSQL and advanced SQL
- Joins, aggregations and subqueries
- Database constraints and data validation
- ETL pipeline development
- PL/pgSQL stored procedures
- Star schema and dimensional modelling
- Fact and dimension table loading
- Data reconciliation
- Business analytics and reporting
- Git and GitHub

## Future Enhancements

- Python-based ETL automation.
- Pandas-based data cleaning and transformation.
- Power BI dashboards.
- Interactive inventory monitoring.
- Automated expiry alerts.

## Author

**SmartStock – PostgreSQL Data Warehousing Project**

GitHub: [sujeet-beginner](https://github.com/sujeet-beginner)

---

*This project was developed as a practical learning project to demonstrate database management, data warehousing, ETL processing and SQL analytics skills.*
