# 📊 SQL Data Analytics — Sales Intelligence Platform

![SQL](https://img.shields.io/badge/SQL-T--SQL-blue?style=flat-square&logo=microsoftsqlserver)
![Database](https://img.shields.io/badge/Database-SQL%20Server-CC2927?style=flat-square&logo=microsoftsqlserver)
![Architecture](https://img.shields.io/badge/Architecture-Medallion%20(Gold)-FFD700?style=flat-square)
![Status](https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square)

> A **production-grade SQL analytics project** built on the **Gold layer of a Medallion Architecture**, delivering deep business intelligence across sales, customers, and products using advanced T-SQL techniques.

---

## 📌 Project Overview

This project implements a complete **data analytics pipeline** using Microsoft SQL Server. It models a retail business domain using a **star schema** (fact + dimension tables) and delivers a rich set of analytical queries covering time-series analysis, customer segmentation, product performance, and KPI reporting — all built on the curated **Gold layer** of a Medallion data warehouse.

The project demonstrates real-world analytical skills including window functions, CTEs, running totals, year-over-year comparisons, customer lifetime value segmentation, and reusable reporting views.

---

## 🏗️ Architecture

```
dataset/
├── gold.dim_customers.csv      ← Customer dimension (~1.5 MB)
├── gold.dim_products.csv       ← Product dimension (~27 KB)
└── gold.fact_sales.csv         ← Sales fact table (~3.5 MB)

Scripts/gold/
├── q1.sql   ← Database setup & bulk data ingestion
├── q2.sql   ← Monthly sales trend analysis (3 approaches)
├── q3.sql   ← Running totals & moving averages
├── q4.sql   ← Year-over-year product performance
├── q5.sql   ← Category contribution & market share
├── q6.sql   ← Product cost segmentation & customer lifecycle
├── q7.sql   ← Customer Report View (gold.report_customers)
└── q8.sql   ← Product Report View (gold.report_product)
```

**Schema:** `Gold` (Analytics layer — clean, business-ready data)

---

## 🗄️ Data Model

### Dimension Tables
| Table | Key Columns | Description |
|---|---|---|
| `gold.dim_customers` | `customer_key`, `customer_id`, `country`, `gender`, `birthdate` | Customer master data |
| `gold.dim_products` | `product_key`, `product_name`, `category`, `subcategory`, `cost` | Product catalogue |

### Fact Table
| Table | Key Columns | Description |
|---|---|---|
| `gold.fact_sales` | `order_number`, `product_key`, `customer_key`, `order_date`, `sales_amount`, `quantity`, `price` | Transactional sales data |

---

## 🔍 Analytical Queries

### `q2.sql` — Monthly Sales Trends
Aggregates total sales, customer count, and quantity sold per month using three approaches: `MONTH()`, `DATETRUNC()`, and `FORMAT()` — demonstrating flexibility in date handling.

### `q3.sql` — Running Totals & Moving Averages
Calculates cumulative sales within each year and the moving average of price using `SUM() OVER(...)` and `AVG() OVER(...)` window functions — enabling trend identification over time.

### `q4.sql` — Year-over-Year Product Performance
Uses a CTE + `LAG()` window function to compare each product's annual sales against:
- Its **historical average** → above/below average classification
- The **previous year's sales** → year-over-year growth/decline flag

### `q5.sql` — Category Market Share
Calculates each product category's **percentage contribution to total revenue** using `SUM() OVER()` and `CAST`-based percentage arithmetic.

### `q6.sql` — Segmentation Analysis
Two-part segmentation query:
1. **Product cost segmentation** — groups products into price bands (`<100`, `100–500`, `500–1000`, `>1000`)
2. **Customer lifecycle segmentation** — classifies customers as `VIP`, `Regular`, or `New` based on lifespan (months) and total spending using `DATEDIFF` + `CASE WHEN` logic

### `q7.sql` — Customer Report View (`gold.report_customers`)
A **reusable SQL View** consolidating:
- Full name, age, age group segmentation
- Customer segment (VIP / Regular / New)
- KPIs: recency, total orders, total sales, average order value (AOV), average monthly spend

### `q8.sql` — Product Report View (`gold.report_product`)
A **reusable SQL View** consolidating:
- Product attributes (category, subcategory, cost)
- Revenue-based product performance tier (High-Performer / Mid-Range / Low-Performer)
- KPIs: recency, average order revenue (AOR), average monthly revenue, unique customers

---

## ⚙️ Setup & Usage

### Prerequisites
- Microsoft SQL Server (2019+ recommended)
- SQL Server Management Studio (SSMS) or Azure Data Studio

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/Shankhadeep25/SQL_Database.git
   cd SQL_Database
   ```

2. **Run database initialization**
   Open and execute `Scripts/gold/q1.sql` in SSMS.
   > ⚠️ This will **drop and recreate** the `DataWarehouseAnalytics` database. Ensure no live data needs to be preserved.

3. **Update file paths** in `q1.sql` to match your local CSV directory:
   ```sql
   FROM 'C:\Your\Path\To\dataset\gold.dim_customers.csv'
   ```

4. **Run analytical queries** (`q2.sql` → `q8.sql`) in sequence or independently after the database is set up.

5. **Create reporting views** by executing `q7.sql` and `q8.sql`, then query them:
   ```sql
   SELECT * FROM gold.report_customers;
   SELECT * FROM gold.report_product;
   ```

---

## 🛠️ SQL Techniques Demonstrated

| Technique | Used In |
|---|---|
| `BULK INSERT` for CSV ingestion | q1.sql |
| `GROUP BY` + date functions (`DATETRUNC`, `FORMAT`, `MONTH`) | q2.sql |
| Window functions: `SUM() OVER`, `AVG() OVER` | q3.sql, q4.sql, q5.sql |
| `LAG()` for period-over-period comparison | q4.sql |
| Common Table Expressions (CTEs) | q4.sql, q5.sql, q6.sql, q7.sql, q8.sql |
| `CASE WHEN` conditional segmentation | q4.sql, q6.sql, q7.sql, q8.sql |
| `DATEDIFF` for lifespan & recency calculation | q6.sql, q7.sql, q8.sql |
| Star schema joins (`LEFT JOIN`) | q4.sql–q8.sql |
| `CREATE VIEW` for reusable reporting layers | q7.sql, q8.sql |
| `NULLIF` to avoid division-by-zero | q8.sql |

---

## 📁 Dataset

| File | Records (approx.) | Size |
|---|---|---|
| `gold.dim_customers.csv` | ~18,000 rows | 1.5 MB |
| `gold.dim_products.csv` | ~300 rows | 27 KB |
| `gold.fact_sales.csv` | ~60,000 rows | 3.5 MB |

---

## 👤 Author

**Shankhadeep** — [GitHub](https://github.com/Shankhadeep25)

---

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).
