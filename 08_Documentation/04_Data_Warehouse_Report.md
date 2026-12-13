# Data Warehouse and Dimensional Modeling Report

**Project:** Enterprise Retail Sales & Customer Analytics System  
**Author:** Mohd Saad Ansari  
**Date:** 12 December 2026

## Objective

Develop a centralized dimensional data model to support business intelligence, sales analysis, customer analytics and management reporting.

## Architecture

A star schema consisting of one fact table and four dimension tables was implemented using Microsoft SQL Server and T-SQL.

The fact table maintains one record per original transaction line.

## Verified Table Counts

- FactSales: 1,067,371
- DimCustomer: 5,943, including one unknown customer member
- DimProduct: 5,131
- DimCountry: 43
- DimDate: 1,095

## Technical Implementation

- Dimensional modeling and star schema
- Fact and dimension tables
- Surrogate keys
- Primary and foreign key constraints
- Unknown customer mapping
- Recursive CTE for calendar generation
- Window functions for representative product description selection
- Cross-source duplicate occurrence matching
- Transaction-controlled warehouse loading
- Record count and financial reconciliation

## Duplicate Handling Results

- Overlapping source copies identified: 22,523
- Original records preserved: 1,067,371
- Gross sales before overlap treatment: GBP 20,972,594.5680
- Gross sales after overlap treatment: GBP 20,533,741.9180
- Cancellation value after overlap treatment: GBP 1,465,677.2300
- Net sales after overlap treatment: GBP 19,068,064.6880
- Potential net sales overstatement addressed: GBP 377,488.4500

The overlap policy is an explicit analytical assumption. Within-source repeated transactions remain preserved.

## Validation Results

- Source records: 1,067,371
- Fact records: 1,067,371
- Source transaction amount: GBP 19,287,250.5680
- Warehouse transaction amount: GBP 19,287,250.5680
- Aggregate reconciliation difference: GBP 0
- Active and trusted foreign key relationships: 4
- Warehouse creation time: approximately 34 seconds
- Validation status: PASS

The reporting sales metrics exclude overlap copies and separately classified adjustments. They are analytical transaction-based measures rather than audited financial statements.

## Next Stage

Repeatable ETL processing, execution logging, reusable reporting views, advanced SQL analysis and query performance optimization.