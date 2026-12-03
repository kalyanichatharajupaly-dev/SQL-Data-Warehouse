/*
===============================================================================
Proportional Analysis
===============================================================================
Script Purpose:
    Calculate each product category's contribution to overall sales.
===============================================================================
*/

-- 1. Find the percentage contribution of each category to total sales

WITH category_sales AS
(
    SELECT
        p.category,
        SUM(f.sales_amount) AS total_sales
    FROM gold_fact_sales AS f
    LEFT JOIN gold_dim_products AS p
        ON f.product_key = p.product_key
    GROUP BY p.category
)

SELECT
    category,
    total_sales,

    SUM(total_sales) OVER () AS overall_sales,

    ROUND(
        total_sales / NULLIF(SUM(total_sales) OVER (), 0) * 100,
        2
    ) AS percentage_of_total

FROM category_sales
ORDER BY percentage_of_total DESC;
