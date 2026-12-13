# Dataset Information

## Source

UCI Machine Learning Repository - Online Retail II

https://archive.ics.uci.edu/dataset/502/online%2Bretail%2Bii

DOI: https://doi.org/10.24432/C5CG6D

License: Creative Commons Attribution 4.0 International (CC BY 4.0).

## Dataset Coverage

- Period: 1 December 2009 to 9 December 2011
- Total transaction records: 1,067,371
- Original source: UK-based online retailer
- Currency: British Pound (GBP)
- Original worksheets: 2

## Source Columns

- Invoice
- StockCode
- Description
- Quantity
- InvoiceDate
- Price
- Customer ID
- Country

## Reproduction Instructions

1. Download the original dataset from UCI.
2. Extract online_retail_II.xlsx.
3. Place the workbook in 01_Raw_Data.
4. Export each worksheet separately as CSV UTF-8.
5. Preserve the original column order and headers.
6. Use the date format dd-MM-yyyy HH:mm.
7. Save the CSV files in 01_Raw_Data/CSV.

Expected CSV filenames:

- Retail_2009_2010.csv
- Retail_2010_2011.csv

Expected record counts, excluding headers:

- 2009-2010: 525,461
- 2010-2011: 541,910

Update the local file paths in the SQL import script before execution.

The original data files are excluded from Git to avoid unnecessary duplication.
