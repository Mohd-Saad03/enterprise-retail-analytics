# Enterprise Retail Analytics

### End-to-End Data Analytics & Business Intelligence Project

SQL Server | T-SQL | ETL | Data Warehousing | Power BI | DAX | Excel

## Project Overview

An independent end-to-end analytics project using over
one million historical retail transaction records.

The project demonstrates the complete analytics lifecycle,
from raw data ingestion and quality investigation to SQL
development, dimensional modelling, performance optimization
and interactive business intelligence reporting.

## Key Project Results

| Metric | Result |
|---|---:|
| Transaction Records Processed | 1,067,371 |
| Raw Transaction Value Reconciled | GBP 19,287,250.57 |
| Financial Reconciliation Difference | GBP 0.00 |
| Cross-Source Overlap Copies Flagged | 22,523 |
| Missing Customer ID Records | 243,007 |
| Potential Excess Duplicate Records | 34,335 |
| SQL Scripts | 25 |
| Data Warehouse Tables | 5 |
| Gross Sales | GBP 20,533,741.92 |
| Net Sales | GBP 19,068,064.69 |
| Sales Orders | 40,077 |
| Identified Purchasing Customers | 5,878 |
| Repeat Customers | 4,255 |
| Repeat Customer Rate | 72.39% |
| Eligible Selling Products | 4,707 |
| Power BI Report Pages | 4 |
| RLS Roles Created | 3 |

## Dashboard Preview

### 1. Executive Overview

![Executive Overview](09_Screenshots/Power_BI/01_Executive_Overview.png)

### 2. Product Performance

![Product Performance](09_Screenshots/Power_BI/02_Product_Performance.png)

### 3. Customer Intelligence

![Customer Intelligence](09_Screenshots/Power_BI/03_Customer_Intelligence.png)

### 4. Data Quality and Audit

![Data Quality and Audit](09_Screenshots/Power_BI/04_Data_Quality_Audit.png)

### 5. Dimensional Data Model

![Star Schema](09_Screenshots/Power_BI/05_Star_Schema.png)

The model includes four dimension tables, one central
fact table and a disconnected historical audit summary.

## Download Power BI Report

[Download PBIX Report](05_Power_BI/Enterprise_Retail_Analytics.pbix)

Open using Microsoft Power BI Desktop.

---

## Business Problem

Retail management requires reliable reporting across
sales, products, customers and transaction quality.

The original data contains overlapping reporting periods,
missing customer identifiers, potential duplicates,
cancellations and financial exceptions.

These issues require investigation and consistent
business rules before meaningful reporting can be delivered.

This project implements a simulated enterprise reporting
solution using public historical retail data.

## Technology Stack

- Microsoft SQL Server
- SQL Server Management Studio
- T-SQL
- Power BI Desktop
- Power Query
- DAX
- Microsoft Excel for source preparation
- Git and GitHub

## Project Architecture

    Original Excel Dataset
              |
        CSV Extraction
              |
       SQL Staging Layer
              |
        Data Profiling
              |
    Standardization and Cleaning
              |
      ETL and Audit Logging
              |
    Dimensional Data Warehouse
              |
       SQL Reporting Views
              |
      Power BI Semantic Model
              |
    Interactive Business Reports

## SQL Server Implementation

- Database and schema creation
- Bulk data ingestion
- Data profiling and validation
- Data type conversion and standardization
- Missing value investigation
- Duplicate and overlap detection
- Transaction classification
- Transaction management
- TRY-CATCH error handling
- Temporary tables
- Common Table Expressions
- Recursive CTEs
- Window functions
- SQL views
- Stored procedures
- ETL audit logging
- Primary and foreign keys
- Nonclustered covering indexes
- Execution plan analysis
- Query performance benchmarking
- Financial reconciliation

## Data Warehouse

The project implements a dimensional star schema:

| Table | Records |
|---|---:|
| FactSales | 1,067,371 |
| DimCustomer | 5,943 |
| DimProduct | 5,131 |
| DimCountry | 43 |
| DimDate | 1,095 |

Original transactions are preserved for auditing.
Flagged cross-source overlap copies are excluded
from business reporting calculations.

## Power BI Report

### Page 1 - Executive Overview

- Gross Sales and Net Sales
- Total Orders
- Identified Customers
- Average Order Value
- Cancellation Value Rate
- Monthly Sales Trends
- Month-over-Month Growth
- Country Performance

### Page 2 - Product Performance

- Selling Products
- Product Gross and Net Sales
- Product Rankings
- Cancellation Analysis
- Historical Pareto Analysis
- Product Performance Details

### Page 3 - Customer Intelligence

- Identified Customers
- Repeat Customers
- Repeat Customer Rate
- Customer Gross Sales
- Top Customers
- Historical RFM Segmentation
- Customer Performance Details

### Page 4 - Data Quality and Audit

- Missing Customer Identifiers
- Potential Duplicate Records
- Cross-Source Overlap Copies
- Transaction Exceptions
- Transaction Classification
- ETL Reconciliation

## Business Insights

### Product Concentration

1,031 out of 4,707 eligible selling products account
for approximately 80% of eligible gross sales.

This highlights the importance of prioritizing
high-contributing products while considering cancellations.

### Customer Behaviour

72.39% of identified purchasing customers placed
more than one sales order during the historical period.

### Customer Segmentation

5,878 customers were classified into six RFM segments.

2,352 customers belong to the Hibernating or At Risk
segments, representing potential historical customer
re-engagement opportunities.

### Data Quality

243,007 transaction records contain missing customer IDs.

22,523 cross-source overlap copies were flagged and
excluded from business KPIs while retained for auditing.

## ETL and Financial Validation

| Validation | Result |
|---|---|
| Source Records | 1,067,371 |
| Cleaned Records | 1,067,371 |
| Warehouse Records | 1,067,371 |
| Record Count Difference | 0 |
| Source Raw Amount | GBP 19,287,250.57 |
| Warehouse Raw Amount | GBP 19,287,250.57 |
| Financial Difference | GBP 0.00 |
| Reconciliation Status | PASS |

## Query Performance Optimization

A nonclustered covering index was created to support
country and date-based reporting queries.

Before-and-after SQL Server execution plans and
benchmark statistics are retained in the testing folder.

Query result equivalence was validated successfully.

## Row-Level Security

Three demonstration security roles were created:

- UK_Manager
- Germany_Manager
- Global_Manager

Country-level transaction access is restricted through
the country dimension.

The UK role was demonstrated using Power BI Desktop.

This is a local portfolio security demonstration,
not a production security implementation.

## Repository Structure

| Folder | Description |
|---|---|
| 01_Raw_Data | Dataset source and preparation |
| 02_Business_Requirements | Business objectives and requirements |
| 03_SQL_Scripts | Complete SQL implementation |
| 05_Power_BI | Power BI report and DAX measures |
| 07_Testing | Validation and performance evidence |
| 08_Documentation | Technical project documentation |
| 09_Screenshots | Project screenshots |

## Reproducing the Project

1. Download the original dataset from UCI.
2. Prepare both CSV files using the dataset README.
3. Install Microsoft SQL Server and SSMS.
4. Update the local CSV paths in the import script.
5. Execute database setup and data import scripts.
6. Execute profiling, cleaning and reporting policy scripts.
7. Create the ETL audit log and data warehouse.
8. Create reporting views before dependent analytics scripts.
9. Create and test the ETL refresh procedure.
10. Execute business analysis and optimization scripts.
11. Open the Power BI report in Power BI Desktop.
12. Update the SQL Server connection before refreshing.

Review individual script dependencies before execution.

## Reporting Limitations

- December 2011 contains partial-month data.
- Some transactions have unidentified customers.
- Product eligibility uses a stock-code heuristic.
- Data quality issue categories may overlap.
- RFM classifications represent historical behaviour.
- Historical Pareto and audit summaries are static snapshots.
- Global summaries and customer attributes are not fully
  restricted by the demonstration RLS rules.
- Additional acceptance testing and Excel MIS reporting
  remain outstanding.

## Dataset Attribution

Online Retail II - UCI Machine Learning Repository

https://archive.ics.uci.edu/dataset/502/online%2Bretail%2Bii

DOI: https://doi.org/10.24432/C5CG6D

Dataset License: Creative Commons Attribution 4.0 International.

## Author

Mohd Saad Ansari

Data Analytics | SQL | Business Intelligence

GitHub: https://github.com/Mohd-Saad03

