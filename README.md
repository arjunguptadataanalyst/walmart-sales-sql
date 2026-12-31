# Walmart sales analysis in SQL Server

**Arjun Gupta · [Arjun Analyst](https://arjunguptadataanalyst.github.io/) · [Read the retail case study](https://arjunguptadataanalyst.github.io/walmart-sql.html)**

Which product line leads sales? In this retail exercise, **Sports and travel** sold the most units. **Food and beverages** led on tax-inclusive sales value. The choice of measure changes the answer even across the same 2,000 invoices.

![Sports and travel led in units sold by 101. Food and beverages led in sales value by about 22,383.](preview.svg)

## What the two rankings show

| Product line | Units sold | Tax-inclusive sales | Unit rank | Sales rank |
| --- | ---: | ---: | ---: | ---: |
| Sports and travel | 36,099 | 2,631,389.72 | 1 | 2 |
| Food and beverages | 35,998 | 2,653,773.18 | 2 | 1 |
| Fashion accessories | 33,878 | 2,338,775.94 | 3 | 4 |
| Electronic accessories | 33,682 | 2,396,533.41 | 4 | 3 |
| Home and lifestyle | 31,847 | 2,182,345.83 | 5 | 5 |
| Health and beauty | 29,883 | 2,072,008.59 | 6 | 6 |

I summed quantity and invoice total separately, then used `DENSE_RANK` to compare the rankings. The sample covers 1 January to 30 March 2019 across three branches. It contains 201,387 units and sales of 14,274,826.67. The file does not specify a currency. The table rounds each line independently.

I would use the unit ranking to start a replenishment review. The sales ranking helps identify which categories contribute the most to invoices. A promotion decision would also require a reliable margin calculation.

## Why I stopped short of a profit comparison

All 2,000 rows pass the check `Total = UnitPrice × Quantity + Tax`. On every row, reported gross income differs from `Total − Tax − COGS`. I kept those source columns for inspection and left profitability out of the conclusions.

## Files

- [analysis.sql](analysis.sql) defines the table, imports the CSV and derives time of day, weekday and month. The 28 numbered queries cover customers, branches, payment methods, products and ratings. Two additional queries reproduce the ranking and reconciliation checks.
- [questions.txt](questions.txt) contains the exercise prompts.
- [WalmartSalesData.csv](WalmartSalesData.csv) contains the practice transactions.

## Reproduce the results

1. Extract the repository on a Windows machine running SQL Server 2017 or later. Keep the CSV's LF line endings and grant the SQL Server service read access to this folder.
2. Create an empty database named `RetailPractice` using a case-insensitive collation. Use a login with table creation and bulk-import permissions.
3. Open PowerShell in the extracted folder. Run this command with the SQL Server command-line tools, replacing `localhost` if needed.

```powershell
sqlcmd.exe -S localhost -d RetailPractice -E -b -v DataDir="$PWD" -i .\analysis.sql
```

The last two result sets show six category rows and a quality check with 2,000 invoices, zero total mismatches and 2,000 income mismatches. Use a fresh database for each import.

## Data and publication notes

You can also [download the 2,000 invoices on Kaggle](https://www.kaggle.com/datasets/arjunguptadatanalyst/walmart-sales-dataset-sql), read [what each column holds](https://arjunguptadataanalyst.github.io/walmart-sales-dataset.html), or see [all 28 questions solved in a notebook](https://www.kaggle.com/code/arjunguptadatanalyst/walmart-sales-sql-28-questions-solved) without installing anything. The first 1,000 rows are adapted from the public Supermarket Sales sample on Kaggle, and the other 1,000 are synthetic. More [free practice datasets](https://arjunguptadataanalyst.github.io/datasets.html) are on my portfolio.

This is an independent portfolio exercise using sample data. The name follows the exercise title. The figures are not company disclosures. I replaced invoice identifiers and preserved quantities, prices and transaction values. The publication version uses a configurable import folder, fixed-precision decimals and comparable branch totals. It also covers all branches and weekdays in the breakdowns.

## How to cite

Gupta, A. (2026). *Walmart Sales Dataset for SQL (2,000 Invoices)* [Data set]. Kaggle. https://www.kaggle.com/datasets/arjunguptadatanalyst/walmart-sales-dataset-sql

For rows 1 to 1,000, also credit the public Supermarket Sales sample.
