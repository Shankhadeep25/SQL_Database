/*
Which category contribute most to the overall sales
*/
WITH category_sales AS(
SELECT 
category,
SUM(sales_amount) as total_sales
FROM gold.fact_sales s
LEFT JOIN gold.dim_products p
ON s.product_key = p.product_key
GROUP BY category
)

SELECT
category,
total_sales,
SUM(total_sales) OVER() as overall_sales,
CONCAT(ROUND((CAST(total_sales AS FLOAT)/ SUM(total_sales) OVER())*100, 2), '%') as percentage_sales
FROM category_sales
ORDER BY percentage_sales DESC