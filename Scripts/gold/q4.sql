/*
Analyze the yearly performance of product by compairing each product sales to 
both its average sales performance and previous year's sales
*/

WITH yearly_sales AS(
SELECT
YEAR(s.order_date) as order_year,
p.product_name,
SUM(s.sales_amount) as total_sales
FROM gold.fact_sales s
LEFT JOIN gold.dim_products p
ON s.product_key = p.product_key
WHERE s.order_date IS NOT NULL
GROUP BY YEAR(s.order_date), p.product_name
)

SELECT 
order_year,
product_name,
total_sales,
AVG(total_sales) OVER(PARTITION BY product_name) as avg_sales,
total_sales - AVG(total_sales) OVER(PARTITION BY product_name) as diff_avg,
CASE WHEN total_sales - AVG(total_sales) OVER(PARTITION BY product_name) > 0 THEN 'above-avg'
	WHEN total_sales - AVG(total_sales) OVER(PARTITION BY product_name) < 0 THEN 'below-avg'
	ELSE 'avg'
END avg_change,
LAG(total_sales) OVER(PARTITION BY product_name ORDER BY order_year) as py_sales,
total_sales - LAG(total_sales) OVER(PARTITION BY product_name ORDER BY order_year) as diff_py,
CASE WHEN total_sales - LAG(total_sales) OVER(PARTITION BY product_name ORDER BY order_year) > 0 THEN 'increase'
	WHEN total_sales - LAG(total_sales) OVER(PARTITION BY product_name ORDER BY order_year) < 0 THEN 'decrease'
	ELSE 'No-Change'
END py_change
FROM yearly_sales
ORDER BY product_name,order_year