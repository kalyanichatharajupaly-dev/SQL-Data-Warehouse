/*
===============================================================================
Cumulative Analysis
===============================================================================
Script Purpose:
    Calculate daily sales, running total sales and moving average price.
===============================================================================
*/

-- 1. Calculate daily sales, running total sales and moving average price

SELECT
    order_date,
    total_sales,

    SUM(total_sales) OVER (
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_sales,

    AVG(avg_price) OVER (
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS moving_avg_price

FROM
(
    SELECT
        DATE(order_date) AS order_date,
        SUM(sales_amount) AS total_sales,
        AVG(price) AS avg_price
    FROM gold_fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATE(order_date)
) AS daily_sales
ORDER BY order_date;
