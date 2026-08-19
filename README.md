# Retail Data Pipeline

A SQL Server data warehouse pipeline that ingests retail flat-file data, cleans and standardises it, and loads it into a production-ready star schema for business analytics.

---

## Project Structure

```
Retail_Data_Pipeline/
├── data/
│   ├── customers.csv       # 20 unique customers
│   ├── products.csv        # 20 unique products across 7 categories
│   └── orders.csv          # 50 clean orders (Jan – Jun 2024)
├── sql/
│   ├── create_database.sql # Create database + raw/dw schemas
│   ├── create_tables.sql   # Staging tables + star-schema tables
│   ├── load_data.sql       # BULK INSERT (with inline fallback)
│   ├── transformations.sql # Clean & load staging → star schema
│   └── analysis_queries.sql# 6 business reports
└── README.md
```

---

## Architecture

```
CSV Files (data/)
      │
      ▼
[raw schema]  ← Staging layer (all columns NVARCHAR, no constraints)
  raw.customers
  raw.products
  raw.orders
      │
      ▼  transformations.sql
[dw schema]   ← Star schema (typed, constrained, deduplicated)
  dw.dim_date
  dw.dim_customer
  dw.dim_product
  dw.fact_sales   (computed column: total_revenue = quantity × unit_price)
```

---

## Prerequisites

| Requirement | Version |
|---|---|
| SQL Server | 2016 or later (for `TRY_CAST`, `DATETIME2`, `FORMAT`) |
| SQL Server Management Studio (SSMS) | Any recent version |
| Permissions | `CREATE DATABASE`, `BULK INSERT` (sysadmin or bulkadmin role) |

---

## Execution Order

Run the scripts in this exact sequence:

```
1. create_database.sql   – creates Retail_DataWarehouse + raw/dw schemas
2. create_tables.sql     – builds all staging and warehouse tables
3. load_data.sql         – loads CSV data into raw staging tables
4. transformations.sql   – cleans data and populates the star schema
5. analysis_queries.sql  – runs 6 business reports against the warehouse
```

---

## Configuration

### BULK INSERT path (load_data.sql)

If you have SQL Server file access enabled, update the `@data_path` variable at the top of `load_data.sql` to point to the `data/` folder:

```sql
DECLARE @data_path NVARCHAR(500) = 'C:\Retail_Data_Pipeline\data\';
```

If BULK INSERT is unavailable (e.g. local permissions, Azure SQL), the script automatically falls back to inserting the full dataset as inline `INSERT` statements — no manual intervention required.

---

## Data Quality Rules Applied in transformations.sql

| Rule | Detail |
|---|---|
| Invalid IDs | Rows with non-integer `customer_id`, `product_id`, or `order_id` are skipped via `TRY_CAST` |
| Duplicates | `ROW_NUMBER() OVER (PARTITION BY ...)` keeps only the first occurrence of each ID |
| Negative / zero quantities | Orders with `quantity <= 0` are rejected |
| Orphan orders | Orders referencing a `customer_id` or `product_id` not present in the dimension tables are silently excluded (via `INNER JOIN`) |
| Blank / NULL city | Replaced with `'Unknown'` |
| Blank / NULL category | Replaced with `'Uncategorized'` |
| Customer name | Normalised to `UPPER CASE` |
| City name | Normalised to Proper Case (e.g. `san antonio` → `San Antonio`) |
| Email | Normalised to `lower case` |
| Whitespace | All text fields are `LTRIM`/`RTRIM` trimmed |

---

## Star Schema

### dw.dim_customer
| Column | Type | Notes |
|---|---|---|
| customer_key | INT IDENTITY PK | Surrogate key |
| customer_id | INT UNIQUE | Natural key from source |
| customer_name | NVARCHAR(200) | Stored in UPPER CASE |
| city | NVARCHAR(100) | Proper Case; NULL replaced with 'Unknown' |
| email | NVARCHAR(200) NULL | lower case |
| created_at | DATETIME2 | Row load timestamp |

### dw.dim_product
| Column | Type | Notes |
|---|---|---|
| product_key | INT IDENTITY PK | Surrogate key |
| product_id | INT UNIQUE | Natural key from source |
| product_name | NVARCHAR(200) | |
| category | NVARCHAR(100) | NULL replaced with 'Uncategorized' |
| unit_price | DECIMAL(10,2) | |
| created_at | DATETIME2 | Row load timestamp |

### dw.dim_date
| Column | Type | Notes |
|---|---|---|
| date_key | INT PK | YYYYMMDD integer |
| full_date | DATE UNIQUE | |
| day_of_week | TINYINT | 1=Sunday … 7=Saturday |
| day_name | NVARCHAR(10) | e.g. 'Monday' |
| day_of_month | TINYINT | |
| day_of_year | SMALLINT | |
| week_of_year | TINYINT | |
| month_number | TINYINT | |
| month_name | NVARCHAR(10) | e.g. 'January' |
| quarter_number | TINYINT | |
| year_number | SMALLINT | |
| is_weekend | BIT | 1 = Saturday or Sunday |

### dw.fact_sales
| Column | Type | Notes |
|---|---|---|
| sales_key | INT IDENTITY PK | Surrogate key |
| order_id | INT UNIQUE | Natural key from source |
| customer_key | INT FK | → dw.dim_customer |
| product_key | INT FK | → dw.dim_product |
| date_key | INT FK | → dw.dim_date |
| quantity | SMALLINT | > 0 enforced in ETL |
| unit_price | DECIMAL(10,2) | Snapshot of price at time of load |
| total_revenue | DECIMAL PERSISTED | Computed: quantity × unit_price |
| created_at | DATETIME2 | Row load timestamp |

---

## Analysis Reports (analysis_queries.sql)

| # | Report | Description |
|---|---|---|
| 1 | Executive KPI Summary | Total orders, customers, units, revenue, avg order value |
| 2 | Revenue by Product Category | Revenue and units per category, ranked |
| 3 | Monthly Revenue Trend | Month-by-month order volume and revenue |
| 4 | Top 10 Customers by Revenue | Highest-spending customers |
| 5 | Top 10 Best-Selling Products | Top products by revenue and units sold |
| 6 | Weekend vs Weekday Sales | Comparison of order patterns and revenue by day type |

---

## Known Limitations

- `dim_date` covers **2024 only**. Extend `@EndDate` in `transformations.sql` to support future years.
- `BULK INSERT` requires SQL Server file-system access and the `bulkadmin` role. On Azure SQL or restricted environments the inline fallback is used automatically.
- `FORMAT(..., 'C')` renders currency in the SQL Server session's locale. On non-English instances, add a second argument (e.g. `FORMAT(value, 'C', 'en-US')`) for consistent output.

---

## Bugs Fixed vs Original Version

| File | Issue | Fix Applied |
|---|---|---|
| `customers.csv` | Duplicate rows for customer_id 2 and 7 | Removed duplicates |
| `customers.csv` | Grace Lee city stored as lowercase `san antonio`; email as `GRACE.LEE@EMAIL.COM` | Corrected to `San Antonio` / `grace.lee@email.com` |
| `customers.csv` | Tina Young row had trailing comma producing extra empty field | Cleaned |
| `products.csv` | Duplicate rows for product_id 101 and 113 | Removed duplicates |
| `products.csv` | product_id 113 had NULL category | Fixed to `Electronics` |
| `orders.csv` | Duplicate order_id 1001 | Removed duplicate |
| `orders.csv` | Row with blank order_id | Removed |
| `orders.csv` | Order referencing non-existent customer_id 99 | Removed orphan row |
| `orders.csv` | Order with quantity = -1 | Removed invalid row |
| `load_data.sql` | Hardcoded user-specific path `C:\Users\maira\Downloads\...` | Changed to generic placeholder `C:\Retail_Data_Pipeline\data\` |
| `load_data.sql` | Fallback INSERT contained only 15 of 50 orders | Completed all 50 orders |
| `load_data.sql` | Order 1015 date was `2024-02-17` (mismatched CSV) | Corrected to `2024-02-18` |
| `transformations.sql` | No filter for negative / zero quantities in fact_sales load | Added `quantity > 0` guard |
| `transformations.sql` | NULL category replaced with `'General'` (inconsistent with table DEFAULT `'Uncategorized'`) | Aligned to `'Uncategorized'` |
| `transformations.sql` | City casing not normalised (e.g. `san antonio` passed through) | Added Proper Case normalisation |
| `analysis_queries.sql` | Only 2 reports; no monthly trend, top customers, top products, or day-type analysis | Added Reports 3–6 |
