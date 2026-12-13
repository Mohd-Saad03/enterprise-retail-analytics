# SQL Query Optimization Report

**Project:** Enterprise Retail Sales & Customer Analytics System  
**Author:** Mohd Saad Ansari  
**Date:** 12 December 2026

## Objective and workload
Optimize a daily sales aggregation for Germany, November 2011, on `dw.FactSales` (1,067,371 rows). The query filters by CountryKey, DateKey, IsOverlapCopy and TransactionType, and aggregates transaction counts, net quantity and net sales by DateKey.

## Implementation
Created the nonclustered covering index `IX_FactSales_Country_Date` with keys `(CountryKey, DateKey)` and included columns `(Quantity, LineAmount, TransactionType, IsOverlapCopy)`. The existing clustered primary key was retained.

## Benchmark methodology
The same query was executed four times in SSMS for each condition with STATISTICS IO, STATISTICS TIME and actual execution plans enabled. Run 1 was treated as warm-up; medians of runs 2–4 were used. No generalized workload or production SLA claim is made.

| Run | Before logical reads | After logical reads | Before CPU (ms) | After CPU (ms) | Before elapsed (ms) | After elapsed (ms) |
|---|---:|---:|---:|---:|---:|---:|
| 1 (warm-up) | 16333 | 11 | 264 | 15 | 2480 | 137 |
| 2 | 16333 | 11 | 266 | 0 | 141 | 75 |
| 3 | 16333 | 11 | 282 | 16 | 147 | 71 |
| 4 | 16333 | 11 | 341 | 0 | 137 | 59 |
| Median (2–4) | 16333 | 11 | 282 | 0 | 141 | 71 |

- Logical read reduction: (16,333 − 11) / 16,333 × 100 = **99.93%** (approximately 1,485 times fewer logical reads).
- Median elapsed time reduction: (141 − 71) / 141 × 100 = **49.65%**.
- Reported zero CPU timings reflect measurement granularity, not an absence of CPU work; no CPU reduction percentage is claimed.

## Actual execution plan comparison

| Property | Before | After |
|---|---|---|
| Fact table access | Clustered Index Scan | Nonclustered Index Seek |
| Actual rows read | 1,067,371 | 1,148 |
| Qualifying rows from access operator | 1,147 | 1,147 |
| Final grouped rows | 23 | 23 |

The uploaded plans contain the same benchmark statement and show consistent access operators and row counts in all four executions of each test. The optimized plan uses the new covering index. Matching row counts support consistency but do not prove that every output value matches; a separate two-way EXCEPT test is provided for that validation and its result is pending.

## Business significance and limitations
The index improves selective country/date reporting in this local SQL Server benchmark. Additional indexes use disk space and introduce write/refresh maintenance costs. These results should not be generalized to all reports, full ETL refreshes or Power BI Import-mode interactions.

## Evidence
- `07_Testing/Query_Benchmarks/01_Before_Index_Messages.txt`
- `07_Testing/Query_Benchmarks/02_After_Index_Messages.txt`
- `07_Testing/Query_Benchmarks/03_Before_Index.sqlplan`
- `07_Testing/Query_Benchmarks/04_After_Index.sqlplan`

## Portfolio resume wording
Optimized a country/date SQL Server reporting query on a 1.06M-row fact table using a nonclustered covering index and actual execution plan analysis, reducing logical reads by 99.93% and median elapsed time by 49.65% in a four-run local benchmark (first run excluded).
