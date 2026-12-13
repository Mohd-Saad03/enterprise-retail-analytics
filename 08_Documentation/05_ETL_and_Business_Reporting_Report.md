# ETL and Business Reporting Report

**Project:** Enterprise Retail Sales & Customer Analytics System  
**Author:** Mohd Saad Ansari  
**Date:** 12 December 2026

## Objective
Implement repeatable fact-table refresh logic, execution auditing, reusable SQL reporting views and business analytics.

## Implementation
- SQL Server T-SQL stored procedure `dw.usp_RefreshFactSales` refreshes the fact table from the cleaned reporting-policy view using existing dimension members.
- `audit.ETLLog` records execution status, timestamps, processed record counts, transaction amounts and errors.
- Transaction control, error handling, dimension mapping checks, record-count reconciliation, aggregate financial reconciliation and overlap-count validation protect the refresh.
- `rpt.vw_SalesTransactions` centralizes sales and cancellation eligibility, and `rpt.vw_MonthlySales` provides monthly reporting.
- Analytical SQL uses conditional aggregation, CTEs, LAG, DENSE_RANK and aggregate window functions for sales trends, product ranking, country contribution and repeat-customer analysis.

## Verified ETL execution
| Metric | Result |
|---|---:|
| Source and fact rows | 1,067,371 each |
| Aggregate transaction amount | GBP 19,287,250.5680 |
| Overlap copies flagged | 22,523 |
| Observed refresh time | 47.343 seconds |
| Execution status | Success |
| Validation | PASS |

One successful execution is evidenced by the uploaded screenshot. A second successful run was not independently verified. The procedure performs a full fact-table refresh using existing dimensions; automated source ingestion, dimension updates and scheduled execution are outside its demonstrated scope.

## Verified business reporting results
| KPI | Value |
|---|---:|
| Reporting transaction lines | 1,038,818 |
| Gross sales | GBP 20,533,741.9180 |
| Cancellation value | GBP 1,465,677.2300 |
| Net sales | GBP 19,068,064.6880 |
| Distinct sales invoices | 40,077 |
| Identified purchasing customers | 5,878 |
| Gross average order value | GBP 512.36 |
| Reporting months | 25 |

## Definitions and limitations
Reporting excludes matched cross-source copies and includes only classified Sale and Cancellation records. Gross sales use Sale lines; cancellation value is the absolute amount of Cancellation lines; net sales is their difference. Orders are distinct Sale invoice identifiers, and customers are distinct non-null purchasing IDs. Gross average order value is gross sales divided by orders. Qualifying special charges may be included. December 2011 is a partial month ending on the ninth. These are portfolio analytical metrics, not audited revenue. The underlying overlap policy is an analytical assumption, not a retailer-approved rule.

## Next stage
Performance benchmarking, customer and product analytics, Power BI semantic modeling and Excel MIS reporting.
