/*
===============================================================================
Data Segmentation
===============================================================================
Script Purpose:
    Segment products based on cost ranges and customers based on
    spending and customer history.
===============================================================================
*/

-- 1. Segment products based on cost range
--    Count how many products fall into each cost range

WITH product_segments AS
(
    SELECT
        product_key,
        product_name,

        CASE
            WHEN cost IS NULL THEN 'Unknown'
            WHEN cost < 100 THEN 'Below 100'
            WHEN cost < 500 THEN '100-499'
            WHEN cost <= 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS cost_range

    FROM gold_dim_products
)

SELECT
    cost_range,
    COUNT(*) AS total_products
FROM product_segments
GROUP BY cost_range
ORDER BY total_products DESC;


-- 2. Segment customers based on spending and customer history
--
-- VIP:
--     Customer history is at least 12 months
--     Total spending is more than 5000
--
-- Regular:
--     Customer history is at least 12 months
--     Total spending is 5000 or less
--
-- New:
--     Customer history is less than 12 months

WITH customer_segment AS
(
    SELECT
        c.customer_key,
        SUM(f.sales_amount) AS total_spend,
        MIN(f.order_date) AS first_order,
        MAX(f.order_date) AS last_order,

        TIMESTAMPDIFF(
            MONTH,
            MIN(f.order_date),
            MAX(f.order_date)
        ) AS lifespan

    FROM gold_fact_sales AS f
    LEFT JOIN gold_dim_customers AS c
        ON f.customer_key = c.customer_key

    WHERE c.customer_key IS NOT NULL
      AND f.order_date IS NOT NULL

    GROUP BY c.customer_key
),

customer_categories AS
(
    SELECT
        customer_key,
        total_spend,
        lifespan,

        CASE
            WHEN total_spend > 5000 AND lifespan >= 12
                THEN 'VIP'
            WHEN total_spend <= 5000 AND lifespan >= 12
                THEN 'Regular'
            ELSE 'New'
        END AS customer_seg

    FROM customer_segment
)

SELECT
    customer_seg,
    COUNT(customer_key) AS total_customers
FROM customer_categories
GROUP BY customer_seg
ORDER BY total_customers DESC;
