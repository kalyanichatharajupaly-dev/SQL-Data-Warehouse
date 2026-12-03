/*
===============================================================================
Change Over Time Analysis
===============================================================================
Script Purpose:
    Analyze sales trends over time by examining yearly and monthly
    customer counts, sales and quantities.
===============================================================================
*/

-- 1. Analyze sales by year and month
SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(sales_amount) AS total_sales,
    SUM(quantity) AS total_items
FROM gold_fact_sales
WHERE order_date IS NOT NULL
GROUP BY
    YEAR(order_date),
    MONTH(order_date)
ORDER BY
    order_year,
    order_month;

-- 2. Analyze sales by month using a formatted date
SELECT
    DATE_FORMAT(order_date, '%Y-%b') AS order_month,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(sales_amount) AS total_sales,
    SUM(quantity) AS total_items
FROM gold_fact_sales
WHERE order_date IS NOT NULL
GROUP BY
    YEAR(order_date),
    MONTH(order_date),
    DATE_FORMAT(order_date, '%Y-%b')
ORDER BY
    YEAR(order_date),
    MONTH(order_date);
