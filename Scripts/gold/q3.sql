/*
Calculate the Total sales per month and the running total of sales over time
*/

SELECT
order_month,
total_sales,
SUM(total_sales) OVER(PARTITION BY YEAR(order_month) ORDER BY order_month) as running_total_sales,
AVG(avg_price) OVER(PARTITION BY YEAR(order_month) ORDER BY order_month) as moving_average
FROM
(
SELECT
DATETRUNC(month, order_date) as order_month,
SUM(sales_amount) as total_sales,
AVG(price) as avg_price
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(month, order_date)
) t