/*
===============================================================================
Performance Analysis
===============================================================================
Script Purpose:
    Analyze yearly product performance by comparing current-year sales
    with previous-year sales and average yearly sales.
===============================================================================
*/

-- 1. Compare yearly product sales with previous-year sales and average sales

WITH yearly_sales AS
(
    SELECT
        YEAR(f.order_date) AS order_year,
        p.product_key,
        p.product_name,
        SUM(f.sales_amount) AS current_sales
    FROM gold_fact_sales AS f
    LEFT JOIN gold_dim_products AS p
        ON f.product_key = p.product_key
    WHERE f.order_date IS NOT NULL
    GROUP BY
        YEAR(f.order_date),
        p.product_key,
        p.product_name
),

sales_comparison AS
(
    SELECT
        order_year,
        product_key,
        product_name,
        current_sales,

        LAG(current_sales) OVER (
            PARTITION BY product_key
            ORDER BY order_year
        ) AS previous_sales,

        AVG(current_sales) OVER (
            PARTITION BY product_key
        ) AS avg_sales

    FROM yearly_sales
)

SELECT
    order_year,
    product_key,
    product_name,
    current_sales,
    previous_sales,

    current_sales - previous_sales AS diff_prev,

    CASE
        WHEN previous_sales IS NULL THEN 'No Previous Data'
        WHEN current_sales > previous_sales THEN 'Increase'
        WHEN current_sales < previous_sales THEN 'Decrease'
        ELSE 'No Change'
    END AS py_change,

    avg_sales,

    current_sales - avg_sales AS diff_avg,

    CASE
        WHEN current_sales > avg_sales THEN 'Above Average'
        WHEN current_sales < avg_sales THEN 'Below Average'
        ELSE 'Average'
    END AS avg_change

FROM sales_comparison
ORDER BY
    product_key,
    order_year;
