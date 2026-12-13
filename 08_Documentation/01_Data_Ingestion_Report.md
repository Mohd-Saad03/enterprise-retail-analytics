# Data Ingestion Report

**Project:** Enterprise Retail Sales & Customer Analytics System  
**Author:** Mohd Saad Ansari  
**Date:** 12 December 2026  
**Project type:** Independent portfolio project using public historical retail data

## 1. Objective and source
Consolidate two worksheets of the UCI Online Retail II dataset into a SQL Server staging environment for subsequent validation, transformation, analysis and reporting. The source workbook is retained unchanged; each worksheet was exported separately to CSV UTF-8.

Source: https://archive.ics.uci.edu/dataset/502/online+retail+ii

## 2. Environment and architecture
- Microsoft SQL Server 2025 (17.x) and SQL Server Management Studio (SSMS).
- Database: `Enterprise_Retail_Analytics`.
- Schemas: `stg`, `clean`, `dw`, `rpt`, `audit`.
- Local CSV directory: `D:\Resume Project\01_Raw_Data\CSV\`.
- Temporary import table: `#ImportBuffer` (eight source fields).
- Permanent staging table: `stg.RetailTransactions` (eight source fields plus RawID, SourceSheet and LoadedAt).

## 3. Implementation
1. Created a dedicated database and logical schemas.
2. Defined a raw staging table using text columns for incoming source values, an identity primary key and ingestion metadata.
3. Imported each UTF-8 CSV with `BULK INSERT` into a temporary eight-column buffer.
4. Copied the buffer into the staging table using `INSERT INTO ... SELECT`, adding the source worksheet identifier.
5. Cleared the temporary buffer between imports.
6. Wrapped both imports in a transaction with `SET XACT_ABORT ON`, `TRY...CATCH`, `ROLLBACK` and `THROW` for failure handling.
7. Checked that staging was empty before loading to prevent accidental duplicate full loads.
8. Validated the combined source row count before committing the transaction.
9. Ran post-ingestion validation and subsequently confirmed per-source record counts, date ranges and conversion results.

## 4. Observed results
| Metric | Result |
|---|---:|
| Source worksheets | 2 |
| Source columns | 8 |
| Staging columns | 11 |
| Year 2009-2010 records | 525,461 |
| Year 2010-2011 records | 541,910 |
| Combined records | 1,067,371 |
| Expected combined count | 1,067,371 |
| Row-count validation | PASS |
| Successful import runtime (local observation) | Approximately 19 seconds |

The runtime is a single observed execution, not a comparative performance benchmark. Matching counts establish completeness at the row-count level, not the correctness of every individual field.

## 5. Troubleshooting and recovery
### Error 4861 — unable to open second CSV
The first import attempt failed when SQL Server could not open the second CSV. Excel was closed and the import was successfully retried. File locking was suspected; the precise operating-system cause was not confirmed.

The failed transaction was rolled back. A count query in the correct database confirmed that staging contained zero records before the retry. The successful import passed the combined-count check and committed. Identity values consumed during the failed transaction were not reused; gaps in RawID are expected and are not evidence of missing source records.

### Error 208 — invalid object name
The verification query was initially executed in `master` rather than `Enterprise_Retail_Analytics`. Correcting the database context resolved the issue. No database or table deletion was needed.

## 6. Validation and limitations
- Both source counts were confirmed by SQL query results.
- All source rows remain available for downstream processing.
- SourceSheet and LoadedAt provide source and ingestion tracking. RawID is a database-generated identifier, not the original Excel row number or a business transaction identifier.
- The worksheets have overlapping date ranges (1–9 December 2010); duplicate analysis is required before final revenue reporting.
- The staging load is a guarded full load, not an incremental or scheduled production pipeline.

## 7. Reproduction scripts and evidence
- `03_SQL_Scripts/01_Database_Setup/01_Create_Database.sql`
- `03_SQL_Scripts/01_Database_Setup/02_Create_Schemas.sql`
- `03_SQL_Scripts/01_Database_Setup/03_Create_Staging_Table.sql`
- `03_SQL_Scripts/02_Data_Import/01_Import_Retail_Data.sql`
- `03_SQL_Scripts/02_Data_Import/02_Validate_Data_Import.sql`
- Successful import and validation screenshots (save in `09_Screenshots/SQL` if not already saved).

## 8. Next stage
Profile missing values, conversion issues, repeated rows and unusual transactions. Standardize data and investigate business exceptions before establishing the final analytical model and reporting definitions.
