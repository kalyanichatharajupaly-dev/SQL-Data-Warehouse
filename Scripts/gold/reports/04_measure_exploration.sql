/*
===============================================================================
Measure Exploration
===============================================================================
Script Purpose:
    Calculate important business measures such as sales, orders,
    quantities, prices, products and customers.
===============================================================================
*/

-- 1. Find total sales and total number of orders
SELECT
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT order_number) AS total_orders
FROM gold_fact_sales;

-- 2. Find the total number of items sold
SELECT
    SUM(quantity) AS total_items_sold
FROM gold_fact_sales;

-- 3. Find average sales per order
SELECT
    AVG(order_total) AS avg_sales_per_order
FROM
(
    SELECT
        order_number,
        SUM(sales_amount) AS order_total
    FROM gold_fact_sales
    WHERE order_number IS NOT NULL
    GROUP BY order_number
) AS order_summary;

-- 4. Find the average selling price
SELECT
    AVG(price) AS avg_price
FROM gold_fact_sales;

-- 5. Find the total number of products
SELECT
    COUNT(*) AS total_products
FROM gold_dim_products;

-- 6. Find the total number of customers
SELECT
    COUNT(*) AS total_customers
FROM gold_dim_customers;

-- 7. Find the total number of customers who placed an order
SELECT
    COUNT(DISTINCT customer_key) AS total_customers
FROM gold_fact_sales;

-- 8. Generate a report showing all key business metrics
SELECT
    'Total Sales' AS measure_name,
    SUM(sales_amount) AS measure_value
FROM gold_fact_sales

UNION ALL

SELECT
    'Total Orders',
    COUNT(DISTINCT order_number)
FROM gold_fact_sales

UNION ALL

SELECT
    'Total Items Sold',
    SUM(quantity)
FROM gold_fact_sales

UNION ALL

SELECT
    'Average Sales per Order',
    AVG(order_total)
FROM
(
    SELECT
        order_number,
        SUM(sales_amount) AS order_total
    FROM gold_fact_sales
    WHERE order_number IS NOT NULL
    GROUP BY order_number
) AS order_summary

UNION ALL

SELECT
    'Average Price',
    AVG(price)
FROM gold_fact_sales

UNION ALL

SELECT
    'Total Products',
    COUNT(*)
FROM gold_dim_products

UNION ALL

SELECT
    'Total Customers',
    COUNT(DISTINCT customer_id)
FROM gold_dim_customers;
