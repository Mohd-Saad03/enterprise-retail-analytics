# Business Requirements

## Project
Enterprise Retail Analytics

## Business Problem

Retail management requires a consolidated reporting
solution to analyse historical sales, customer behaviour,
product performance and transaction quality.

The source data contains overlapping reporting periods,
missing customer identifiers, cancellations and other
transaction exceptions that require investigation before
reliable business reporting can be produced.

## Stakeholders

- Executive Management
- Sales Managers
- Product Managers
- Customer Relationship Managers
- Data and BI Teams

## Functional Requirements

BR01 - Consolidate both historical source datasets.

BR02 - Identify missing values, duplicate candidates,
transaction exceptions and overlapping source records.

BR03 - Preserve original transactions for audit purposes.

BR04 - Develop a dimensional data warehouse.

BR05 - Calculate gross sales, net sales, cancellation
value, order counts and average order value.

BR06 - Analyse monthly sales trends and growth.

BR07 - Identify high-performing products and sales
concentration using Pareto analysis.

BR08 - Analyse repeat purchasing and customer
segmentation using RFM.

BR09 - Develop interactive Power BI reports.

BR10 - Demonstrate country-level row-level security.

BR11 - Validate record counts and financial totals.

BR12 - Investigate SQL reporting query performance
using indexes and execution plans.

## KPI Definitions

Gross Sales:
Eligible positive sales transaction value.

Cancellation Value:
Absolute monetary value of classified cancellations.

Net Sales:
Gross Sales minus Cancellation Value.

Average Order Value:
Gross Sales divided by distinct sales orders.

Repeat Customer Rate:
Customers with multiple sales orders divided by
identified purchasing customers in the selected context.

Cancellation Value Rate:
Cancellation Value divided by Gross Sales.

## Acceptance Criteria

- Source-to-warehouse record counts must reconcile.
- Source-to-warehouse raw transaction amounts must reconcile.
- Confirmed cross-source overlap copies must be excluded
  from business sales KPIs but retained for auditing.
- SQL and Power BI KPI results must be consistent.
- Regional transaction security must be demonstrated.
- Data limitations and reporting assumptions must be documented.

## Scope

Independent portfolio project using public historical data.
Stakeholders and business requirements represent a
simulated enterprise reporting scenario.
