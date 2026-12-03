/*
===============================================================================
Ranking Analysis
===============================================================================
Script Purpose:
    Identify top-performing and bottom-performing products,
    and customers with the fewest orders.
===============================================================================
*/

-- 1. Find the top 10 products by sales
SELECT
    p.product_key,
    p.product_name,
    SUM(f.sales_amount) AS total_sales
FROM gold_fact_sales AS f
LEFT JOIN gold_dim_products AS p
    ON f.product_key = p.product_key
GROUP BY
    p.product_key,
    p.product_name
ORDER BY total_sales DESC
LIMIT 10;

-- 2. Rank the top 10 products by sales using ROW_NUMBER()
SELECT *
FROM
(
    SELECT
        p.product_key,
        p.product_name,
        SUM(f.sales_amount) AS total_sales,
        ROW_NUMBER() OVER (
            ORDER BY SUM(f.sales_amount) DESC, p.product_key
        ) AS rn
    FROM gold_fact_sales AS f
    LEFT JOIN gold_dim_products AS p
        ON f.product_key = p.product_key
    GROUP BY
        p.product_key,
        p.product_name
) AS ranked_products
WHERE rn <= 10
ORDER BY rn;

-- 3. Find the bottom 10 products by sales
SELECT
    p.product_key,
    p.product_name,
    SUM(f.sales_amount) AS total_sales
FROM gold_fact_sales AS f
LEFT JOIN gold_dim_products AS p
    ON f.product_key = p.product_key
GROUP BY
    p.product_key,
    p.product_name
ORDER BY total_sales ASC
LIMIT 10;

-- 4. Rank the bottom 10 products by sales using ROW_NUMBER()
SELECT *
FROM
(
    SELECT
        p.product_key,
        p.product_name,
        SUM(f.sales_amount) AS total_sales,
        ROW_NUMBER() OVER (
            ORDER BY SUM(f.sales_amount) ASC, p.product_key
        ) AS rn
    FROM gold_fact_sales AS f
    LEFT JOIN gold_dim_products AS p
        ON f.product_key = p.product_key
    GROUP BY
        p.product_key,
        p.product_name
) AS ranked_products
WHERE rn <= 10
ORDER BY rn;

-- 5. Find the three customers with the fewest orders
SELECT
    c.customer_key,
    c.first_name,
    c.last_name,
    COUNT(DISTINCT f.order_number) AS total_orders
FROM gold_fact_sales AS f
LEFT JOIN gold_dim_customers AS c
    ON f.customer_key = c.customer_key
GROUP BY
    c.customer_key,
    c.first_name,
    c.last_name
ORDER BY total_orders ASC
LIMIT 3;
