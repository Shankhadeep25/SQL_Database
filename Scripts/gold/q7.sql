/*
================================================================================
Customer Report
================================================================================

Purpose:
- This report consolidates key customer metrics and behaviors.

Highlights:
1. Gathers essential fields such as customer names, ages, and transaction details.
2. Segments customers into categories (VIP, Regular, New) and age groups.
3. Aggregates customer-level metrics:
   - total orders
   - total sales
   - total quantity purchased
   - total products
   - lifespan (in months)
4. Calculates valuable KPIs:
   - recency (months since last order)
   - average order value
   - average monthly spend
================================================================================
*/

/*
1. Base Query: Retrieves core columns from tables
*/
CREATE VIEW gold.report_customers AS
WITH base_query AS (
SELECT
s.order_number,
s.order_date,
s.product_key,
s.sales_amount,
s.quantity,
c.customer_key,
c.customer_number,
CONCAT(c.first_name, ' ' , c.last_name) AS full_name,
DATEDIFF(year, c.birthdate, GETDATE()) AS age
FROM gold.fact_sales s
LEFT JOIN gold.dim_customers c
ON s.customer_key = c.customer_key
WHERE order_date IS NOT NULL
), customer_aggregation AS (

--- 2. Customer Aggregations:

SELECT
customer_key,
customer_number,
full_name,
age,
MAX(order_date) AS last_order, 
COUNT(DISTINCT order_number) AS tot_order,
SUM(sales_amount) AS tot_sales,
SUM(quantity) AS tot_quantity,
COUNT(DISTINCT product_key) as tot_prdt,
DATEDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan
FROM base_query
GROUP BY
	customer_key,
	customer_number,
	full_name,
	age
)

SELECT
customer_key,
customer_number,
full_name,
age,
CASE WHEN age<20 THEN 'Below 20'
	WHEN age>=20 AND age<40 THEN '20-40'
	WHEN age>=40 AND age<65 THEN '40-65'
	ELSE 'Above 65'
END age_seg,
CASE WHEN lifespan>=12 AND tot_sales>5000 THEN 'VIP'
	WHEN lifespan>=12	AND tot_sales<=5000 THEN 'Regular'
	ELSE 'NEW'
END cust_seg,
--Recency
DATEDIFF(month, last_order, GETDATE()) AS recency,
tot_order,
tot_sales,
tot_quantity,
tot_prdt,
lifespan,
--Compute average order value(AOV)
CASE WHEN tot_order = 0 THEN 0
	ELSE tot_sales/tot_order
END avg_order_value,
--average monthly spend
CASE WHEN lifespan=0 THEN tot_sales
	ELSE tot_sales/lifespan
END AS avg_monthly_spend
FROM customer_aggregation