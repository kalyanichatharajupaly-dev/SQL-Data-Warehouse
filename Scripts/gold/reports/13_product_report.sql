/*
===============================================================================
Product Report
===============================================================================
Script Purpose:
    Create a product-level report containing product details,
    sales metrics, product segmentation and purchasing behavior.
===============================================================================
*/

CREATE OR REPLACE VIEW gold_report_products AS

WITH base_query AS
(
    SELECT
        f.order_number,
        f.customer_key,
        f.order_date,
        f.sales_amount,
        f.quantity,

        p.product_key,
        p.product_name,
        p.category,
        p.subcategory,
        p.cost

    FROM gold_fact_sales AS f
    LEFT JOIN gold_dim_products AS p
        ON f.product_key = p.product_key

    WHERE f.order_number IS NOT NULL
      AND p.product_key IS NOT NULL
),

product_aggregation AS
(
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,

        COUNT(DISTINCT order_number) AS total_orders,
        COUNT(DISTINCT customer_key) AS total_customers,

        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,

        MAX(order_date) AS last_order,

        TIMESTAMPDIFF(
            MONTH,
            MIN(order_date),
            MAX(order_date)
        ) AS lifespan,

        SUM(sales_amount) / NULLIF(SUM(quantity), 0)
            AS avg_selling_price

    FROM base_query

    GROUP BY
        product_key,
        product_name,
        category,
        subcategory,
        cost
)

SELECT
    product_key,
    product_name,
    category,
    subcategory,
    cost,

    last_order,

    -- Calculate recency in months
    TIMESTAMPDIFF(
        MONTH,
        last_order,
        CURDATE()
    ) AS recency,

    total_orders,
    total_customers,
    total_quantity,
    total_sales,
    avg_selling_price,

    -- Segment products based on total sales
    CASE
        WHEN total_sales > 50000 THEN 'High-Performer'
        WHEN total_sales >= 10000 THEN 'Mid-Range'
        ELSE 'Low-Performer'
    END AS product_seg,

    lifespan,

    -- Calculate average revenue per order
    total_sales / NULLIF(total_orders, 0) AS avg_order,

    -- Calculate average monthly sales
    CASE
        WHEN lifespan = 0 THEN total_sales
        ELSE total_sales / lifespan
    END AS avg_monthly_sales

FROM product_aggregation;


-- 2. Explore the product report
SELECT *
FROM gold_report_products;
