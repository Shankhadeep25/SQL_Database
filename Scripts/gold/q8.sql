/*
====================================================================================================
Product Report
====================================================================================================

Purpose:
- This report consolidates key product metrics and behaviors.

Highlights:
1. Gathers essential product attributes such as product name, category, subcategory, and cost.
2. Segments products by revenue to identify High-Performers, Mid-Range, and Low-Performers.
3. Aggregates product-level metrics:
   - total orders
   - total sales
   - total quantity sold
   - total customers (unique)
   - lifespan (in months)
4. Calculates valuable KPIs:
   - recency (months since last sale)
   - average order revenue (AOR)
   - average monthly revenue

====================================================================================================
*/
CREATE VIEW gold.report_product AS
WITH base_query AS (
SELECT
p.product_name,
p.product_key,
p.category,
p.subcategory,
p.cost,
s.customer_key,
s.order_number,
s.sales_amount,
s.quantity,
s.order_date
FROM gold.fact_sales s
LEFT JOIN gold.dim_products p
ON s.product_key = p.product_key
WHERE order_date IS NOT NULL
), cust_agg AS (

SELECT
product_key,
product_name,
category,
subcategory,
cost,
MAX(order_date) AS last_order_date,
COUNT(DISTINCT order_number) AS tot_order,
SUM(sales_amount) AS tot_sales,
SUM(quantity) AS tot_quantity,
COUNT(DISTINCT customer_key) AS tot_cust,
DATEDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan,
ROUND(AVG(CAST(sales_amount AS FLOAT)/ NULLIF(quantity, 0)),1) AS avg_selling_price
FROM base_query
GROUP BY
	product_name,
	product_key,
	category,
	subcategory,
	cost
)

SELECT
product_key,
product_name,
category,
subcategory,
cost,
last_order_date,
--Recency
DATEDIFF(month, last_order_date, GETDATE()) AS recency,
CASE WHEN tot_sales> 50000 THEN 'High-Performer'
	WHEN tot_sales>= 10000 THEN 'Mid-Range'
	ELSE 'Low-Performers'
END AS prdt_seg,
--average order revenue (AOR)
CASE WHEN tot_order=0 THEN 0
	ELSE tot_sales/tot_order
END AS aor,
--- average monthly revenue
CASE WHEN lifespan=0 THEN tot_order
	ELSE tot_sales/lifespan
END AS avg_monthly_rev,
tot_order,
tot_sales,
tot_quantity,
tot_cust,
lifespan,
avg_selling_price
FROM cust_agg