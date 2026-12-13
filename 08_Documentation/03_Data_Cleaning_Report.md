# Data Cleaning and Classification Report

**Project:** Enterprise Retail Sales & Customer Analytics System  
**Author:** Mohd Saad Ansari  
**Date:** 12 December 2026

## Objective

Transform raw retail transaction data into a standardized, classified and auditable dataset suitable for dimensional modeling and business intelligence.

## Technical Implementation

- SQL views and explicit data type conversion
- Text standardization
- Multiple Common Table Expressions
- ROW_NUMBER and PARTITION BY
- Window-based duplicate identification
- Business transaction classification
- Data quality flags
- Physical cleaned transaction table
- Clustered primary key
- Transaction management and error handling
- Record count and aggregate financial reconciliation

## Verified Results

- Original records: 1,067,371
- Cleaned records: 1,067,371
- Record-count preservation: 100%
- Source transaction amount: GBP 19,287,250.5680
- Cleaned transaction amount: GBP 19,287,250.5680
- Financial reconciliation difference: GBP 0
- Cleaning script execution time: approximately 24 seconds

## Data Quality Findings

- Missing customer IDs: 243,007
- Missing descriptions: 4,382
- Potential excess duplicate records: 34,335
- Rows in cross-source duplicate groups: 45,046
- Special stock code candidates: 6,093
- Zero-price records: 6,202
- Negative-price records: 5

## Transaction Classification

- Sale: 1,041,670
- Cancellation: 19,493
- Zero Value Transaction: 6,202
- Negative Price Adjustment: 5
- Cancellation Exception: 1

## Reporting Policy

All original records are preserved. Matching occurrences across overlapping source worksheets are to be flagged and excluded from primary sales calculations to reduce potential double-counting.

Within-source repeated records are retained unless further evidence supports removal.

Missing customer information does not automatically invalidate a transaction.

The proposed overlap policy is an analytical assumption rather than a rule confirmed by the original retailer.

## Validation

Record-count and aggregate transaction-value reconciliation passed successfully.

## Next Stage

Dimensional modeling, star schema development, repeatable ETL processing and business reporting.