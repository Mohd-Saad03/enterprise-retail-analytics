# SQL Analytics and Final Validation

**Project:** Enterprise Retail Sales & Customer Analytics System  
**Author:** Mohd Saad Ansari  
**Date:** 12 December 2026

## Product Pareto analysis
The SQL analysis ranks selling stock codes by gross sales after excluding matched source overlap copies and stock-code candidates identified by the existing special-code heuristic. A cumulative SUM window function calculates sales concentration.

| Metric | Verified result |
|---|---:|
| Eligible selling stock codes | 4,707 |
| Stock codes reaching 80% of eligible gross sales | 1,031 |
| Proportion of eligible stock codes | 21.90% |
| Eligible gross sales | GBP 19,699,784.9700 |
| Highest-ranked stock code | 22423 |
| Highest-ranked description | REGENCY CAKESTAND 3 TIER |
| Gross sales for highest-ranked stock code | GBP 331,084.2700 |

Business use: prioritize review of high-contribution products for merchandising and purchasing. The data does not establish inventory availability, margins or the effect of any intervention. The stock-code filter is a heuristic, not a confirmed merchandise master.

## RFM customer segmentation
RFM uses the latest historical transaction date plus one day as the analysis reference, distinct sales invoices as frequency, and gross qualifying purchase value as monetary value. NTILE(5) assigns ordered score buckets, with CustomerID as a deterministic tie-breaker. Segment thresholds are portfolio-defined. Unknown customers are excluded.

Visible RFM results: 1,293 Champions, GBP 11,865,411.6150 gross purchase value, average recency about 20.19 days, average frequency about 17.11 orders. The overall purchasing customer count of 5,878 was independently visible in the core KPI result; the separate RFM total and full segment summary are not visible in the screenshots provided.

## Final benchmark result validation (supplement to Report 06)
The follow-up SQL result comparison using the clustered and nonclustered access paths returned 23 rows for each and PASS. The prior benchmark recorded logical reads of 16,333 before and 11 after (99.93% reduction), with median warm-run elapsed time of 141 ms before and 71 ms after (49.65% reduction). The first run in each group was excluded as a warm-up. These improvements apply to the tested Germany/November 2011 daily reporting query, not the entire database or Power BI report. The follow-up comparison validates result equality on the database at test time.

## Reporting policy
Retain every original fact row for audit. Exclude matched overlap copies and non-Sale/non-Cancellation classifications from primary sales KPIs. Within-source repeats are not automatically removed. No audited business savings or production deployment are claimed.

## Next stage
Import the existing SQL warehouse into Power BI Desktop, verify the four one-to-many relationships, create measures matching SQL totals, and build the report pages.
