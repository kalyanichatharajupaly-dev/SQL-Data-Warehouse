/*
===============================================================================
Customer Report
===============================================================================
Script Purpose:
    Create a customer-level report containing customer details,
    purchasing metrics, customer segmentation and spending behavior.
===============================================================================
*/

CREATE OR REPLACE VIEW gold_report_customers AS

WITH base_query AS
(
    SELECT
        f.order_number,
        f.product_key,
        f.order_date,
        f.sales_amount,
        f.quantity,

        c.customer_key,
        c.customer_number,

        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,

        TIMESTAMPDIFF(
            YEAR,
            c.birthday,
            CURDATE()
        ) AS age,

        c.country

    FROM gold_fact_sales AS f
    LEFT JOIN gold_dim_customers AS c
        ON f.customer_key = c.customer_key

    WHERE f.order_number IS NOT NULL
      AND c.customer_key IS NOT NULL
),

customer_aggregation AS
(
    SELECT
        customer_key,
        customer_number,
        customer_name,
        age,
        country,

        COUNT(DISTINCT order_number) AS total_orders,
        SUM(sales_amount) AS total_sales,
        COUNT(DISTINCT product_key) AS total_products,
        SUM(quantity) AS total_items,

        MAX(order_date) AS last_order,

        TIMESTAMPDIFF(
            MONTH,
            MIN(order_date),
            MAX(order_date)
        ) AS lifespan

    FROM base_query

    GROUP BY
        customer_key,
        customer_number,
        customer_name,
        age,
        country
)

SELECT
    customer_key,
    customer_number,
    customer_name,
    age,

    CASE
        WHEN age IS NULL THEN 'Unknown'
        WHEN age < 20 THEN 'Under 20'
        WHEN age BETWEEN 20 AND 29 THEN '20-29'
        WHEN age BETWEEN 30 AND 39 THEN '30-39'
        WHEN age BETWEEN 40 AND 49 THEN '40-49'
        WHEN age BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60 and Above'
    END AS age_group,

    country,
    total_orders,

    -- Calculate average revenue per order
    total_sales / NULLIF(total_orders, 0) AS avg_order,

    total_products,
    total_items,
    last_order,

    -- Calculate recency in months
    TIMESTAMPDIFF(
        MONTH,
        last_order,
        CURDATE()
    ) AS recency,

    lifespan,

    -- Segment customers based on spending and lifespan
    CASE
        WHEN total_sales > 5000 AND lifespan >= 12 THEN 'VIP'
        WHEN total_sales <= 5000 AND lifespan >= 12 THEN 'Regular'
        ELSE 'New'
    END AS customer_seg,

    -- Calculate average monthly spend
    CASE
        WHEN lifespan = 0 THEN total_sales
        ELSE total_sales / lifespan
    END AS avg_monthly_spend

FROM customer_aggregation;


-- 2. Explore the customer report
SELECT *
FROM gold_report_customers;
