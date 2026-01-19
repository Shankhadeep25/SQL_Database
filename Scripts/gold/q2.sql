SELECT
MONTH(order_date) orders_month,
SUM(sales_amount) as total_sales,
COUNT(DISTINCT customer_key) as total_customer,
SUM(quantity) as total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY MONTH(order_date)
ORDER BY MONTH(order_date)


-- Using DATETRUNC

SELECT
DATETRUNC(month, order_date) orders_month,
SUM(sales_amount) as total_sales,
COUNT(DISTINCT customer_key) as total_customer,
SUM(quantity) as total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(month, order_date)
ORDER BY DATETRUNC(month, order_date)


-- USING FORMAT

SELECT
FORMAT(order_date, 'yyyy-MM') orders_month,
SUM(sales_amount) as total_sales,
COUNT(DISTINCT customer_key) as total_customer,
SUM(quantity) as total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY FORMAT(order_date, 'yyyy-MM')
ORDER BY FORMAT(order_date, 'yyyy-MM')