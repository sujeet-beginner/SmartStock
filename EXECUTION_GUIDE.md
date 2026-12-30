# SmartStock – Database Execution Guide

## 1. Prerequisites

Before running the project, install:

- PostgreSQL
- pgAdmin 4
- Git (optional)

## 2. Create the Database

Open pgAdmin 4.

1. Connect to your PostgreSQL server.
2. Right-click Databases.
3. Select Create → Database.
4. Enter the database name:

```sql
smartstock_db
```

5. Click Save.

## 3. Project Repository

Clone the repository:

```bash
git clone https://github.com/sujeet-beginner/SmartStock.git
```

Open the project folder and locate the `sql` directory.

## 4. SQL Scripts Overview

The project contains 15 SQL scripts.

| Script | Purpose |
|---|---|
| 01 | Operational table creation |
| 02 | Staging table creation |
| 03 | Warehouse table creation |
| 04 | Basic analytics queries |
| 05 | Warehouse dimension loading |
| 06 | Sales fact loading |
| 07 | Purchase fact loading |
| 08 | Inventory snapshot loading |
| 09 | Data quality validation |
| 10 | Operational data constraints |
| 11 | End-to-end ETL workflow documentation |
| 12 | Automated ETL pipeline |
| 13 | Advanced analytics reports |
| 14 | Warehouse reconciliation and ETL fixes |
| 15 | End-to-end ETL testing |

## 5. Execution Order and Guidelines

For a fresh database, use the following general dependency order:

1. Create operational tables using script 01.
2. Create staging tables using script 02.
3. Create warehouse tables using script 03.
4. Apply operational data constraints using script 10.
5. Load and prepare operational and staging data.
6. Load warehouse dimensions using script 05.
7. Load warehouse fact tables using scripts 06, 07 and 08.
8. Configure the automated ETL pipeline using script 12.
9. Execute the relevant analytics queries using scripts 04 and 13.
10. Run data quality checks using scripts 09 and 15.

**Important execution notes:**

- Script 11 documents the end-to-end workflow and includes data-changing examples.
- Script 14 documents reconciliation and corrective changes made during development.
- Scripts 11 and 14 should not be executed blindly on an already populated database.
- Script 12 includes database modifications and procedure creation. Review its statements before rerunning.
- Script 15 contains validation queries and is intended for checking project results.

The scripts document the development process. Some scripts depend on previously loaded data and existing database objects, so a fresh installation may require adapting data-loading and historical reconciliation steps.

## 6. Automated ETL Pipeline

The automated ETL procedure is implemented using PostgreSQL PL/pgSQL.

The pipeline:

1. Reads incoming records from the staging schema.
2. Validates product and supplier information.
3. Checks selling price, purchase cost, quantity and expiry date.
4. Stores invalid records in the rejected-record table.
5. Loads valid records into operational tables.
6. Tracks processing status.

The procedure is named:

```sql
staging.process_raw_products()
```

To execute it after the procedure has been created and valid source records have been prepared:

```sql
CALL staging.process_raw_products();
```

## 7. Validation

Use the following scripts to verify the database:

- Script 09: Data quality validation.
- Script 15: End-to-end ETL testing.

These checks cover:

- Staging record processing.
- Rejected records.
- Product and supplier dimensions.
- Inventory snapshots.
- Sales and purchase fact reconciliation.
- Source-to-warehouse linkage.

## 8. Current Project Validation Results

The development database has been tested with the following results:

| Validation | Result |
|---|---|
| Staging records tracked | 8 |
| Processed records | 5 |
| Rejected records | 3 |
| Product dimension | 8 products |
| Supplier dimension | 5 suppliers |
| Sales fact records | 2 |
| Purchase fact records | 10 |
| Sales revenue | ₹390 |
| Purchase amount | ₹7,555 |
| Inventory snapshot | 8 products reconciled |
| Fact source linkage | All records linked |

### Known Data Quality Exception

One historical Cheese