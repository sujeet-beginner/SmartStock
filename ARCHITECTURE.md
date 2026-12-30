

\# SmartStock – System Architecture



\## 1. Architecture Overview



SmartStock uses a three-layer database architecture consisting of:



1\. Staging Layer

2\. Operational Layer

3\. Data Warehouse Layer



The system uses PostgreSQL and PL/pgSQL to manage data processing, validation, transformation and analytical reporting.



\## 2. Data Flow



```mermaid

flowchart TD

&#x20;   A\[Source Business Data] --> B\[Staging Schema]



&#x20;   B --> C\[ETL Validation and Transformation]



&#x20;   C -->|Invalid Records| D\[Rejected Records]

&#x20;   C -->|Valid Records| E\[Operational Schema]



&#x20;   E --> F\[Warehouse ETL Loading]



&#x20;   F --> G\[Dimension Tables]

&#x20;   F --> H\[Fact Tables]



&#x20;   G --> I\[Analytics and Reporting]

&#x20;   H --> I

```



\## 3. Architecture Components



\### Staging Layer



Receives and stores incoming data before processing.



Tables:

\- raw\_products

\- raw\_sales

\- rejected\_records

\- etl\_processed\_records



\### ETL Processing



Implemented using PostgreSQL PL/pgSQL.



Responsibilities:

\- Validate incoming records.

\- Identify invalid data.

\- Store rejected records and rejection reasons.

\- Process valid records.

\- Track processing status.



\### Operational Layer



Stores validated business transactions.



Tables include:

\- products

\- suppliers

\- purchases

\- purchase\_items

\- inventory\_batches

\- sales

\- sale\_items



\### Data Warehouse Layer



Stores transformed data using dimensional modelling.



Dimension tables:

\- dim\_date

\- dim\_product

\- dim\_supplier



Fact tables:

\- fact\_sales

\- fact\_purchases

\- fact\_inventory\_snapshot



\### Analytics Layer



Provides business reports for:

\- Monthly sales performance.

\- Supplier purchase analysis.

\- Product inventory analysis.

\- Expiry risk analysis.

\- Sales and purchase performance.



\## 4. Data Quality



The project includes:

\- CHECK constraints.

\- Rejected-record tracking.

\- ETL processing status tracking.

\- Unique indexes for duplicate prevention.

\- Source-to-warehouse reconciliation.

\- Inventory snapshot validation.



\## 5. Technologies



\- PostgreSQL

\- SQL

\- PL/pgSQL

\- pgAdmin 4

\- Git

\- GitHub



