# Data Profiling Report

**Project:** Enterprise Retail Sales & Customer Analytics System  
**Author:** Mohd Saad Ansari  
**Date:** 12 December 2026

## Dataset Overview

- Total transaction records: 1,067,371
- Distinct invoice identifiers: 53,628
- Distinct stock codes: 5,131
- Identified customers: 5,942
- Countries: 43

## Data Quality Findings

- Missing customer IDs: 243,007 (22.77%)
- Missing product descriptions: 4,382
- Negative quantities: 22,950
- Cancellation invoice lines: 19,494
- Zero-price records: 6,202
- Negative-price records: 5
- Potential duplicate groups: 32,907
- Records belonging to duplicate groups: 67,242
- Potential excess duplicate records: 34,335

## Data Type Validation

- Missing or unconvertible quantities: 0
- Missing or unconvertible prices: 0
- Missing or unconvertible dates: 0

## Outlier Analysis

- Minimum quantity: -80,995
- Maximum quantity: 80,995
- Minimum unit price: -£53,594.36
- Maximum unit price: £38,970

## Technical Implementation

SQL data profiling was performed using conditional aggregation, CTEs, temporary tables, GROUP BY, HAVING, TRY_CONVERT, DISTINCT and missing-value analysis.

The profiling script completed in approximately 14 seconds in the local SQL Server environment.

## Business Decisions

Missing customer IDs will not automatically invalidate sales transactions. Duplicate candidates, negative quantities, negative prices and extreme values require additional investigation before exclusion.

The original staging data remains unchanged.

## Next Stage

Data standardization, transaction classification, exception handling and evidence-based cleaning.