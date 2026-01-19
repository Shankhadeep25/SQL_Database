/*
Segment product into cost ranges and
count how many products fall into each segments
*/

WITH prdt_seg AS(
SELECT
product_key,
product_name,
cost,
CASE WHEN cost < 100 THEN 'below-100'
	 WHEN cost BETWEEN 100 AND 500 THEN '100-500'
	 WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
	 ELSE 'Above 1000'
END cost_range
FROM gold.dim_products
)

SELECT
COUNT(product_key) AS prdt_count,
cost_range
FROM prdt_seg
GROUP BY cost_range
ORDER BY prdt_count DESC


/* 
Segment customers into three groups based on their spending behavior and history:

- VIP: Customers with a customer lifespan of at least 12 months and total spending greater than €5,000.
- Regular: Customers with a customer lifespan of at least 12 months and total spending of €5,000 or less.
- New: Customers with a customer lifespan of less than 12 months.

Then, calculate the total number of customers in each segment.
*/

WITH customer_spending AS (
SELECT
c.customer_key,
SUM(s.sales_amount) AS total_sales,
MIN(s.order_date) AS first_order,
MAX(s.order_date) AS last_order,
DATEDIFF(month, MIN(s.order_date), MAX(s.order_date)) AS lifespan
FROM gold.fact_sales s
LEFT JOIN gold.dim_customers c
ON s.customer_key = c.customer_key
GROUP BY c.customer_key
)


SELECT
COUNT(customer_key) as tot_cust,
customer_segment
FROM(
SELECT
customer_key,
lifespan,
total_sales,
CASE WHEN lifespan>=12 AND total_sales>5000 THEN 'VIP'
	WHEN lifespan>=12 AND total_sales<=5000 THEN 'REGULAR'
	ELSE 'NEW'
END customer_segment
FROM customer_spending
) t
GROUP BY customer_segment
ORDER BY tot_cust DESC