/*
===============================================================================
Date Exploration
===============================================================================
Script Purpose:
    Explore date ranges, available sales history and customer ages.
===============================================================================
*/

-- 1. Identify the date range of sales
--    Calculate the number of years of available sales history

SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    TIMESTAMPDIFF(
        YEAR,
        MIN(order_date),
        MAX(order_date)
    ) AS order_range_years
FROM gold_fact_sales;

-- 2. Explore customer ages
SELECT
    customer_key,
    birthday,
    TIMESTAMPDIFF(
        YEAR,
        birthday,
        CURDATE()
    ) AS age
FROM gold_dim_customers
WHERE birthday IS NOT NULL;

-- 3. Identify the oldest and youngest customers
SELECT
    MIN(birthday) AS oldest_customer_birthday,
    TIMESTAMPDIFF(
        YEAR,
        MIN(birthday),
        CURDATE()
    ) AS oldest_customer_age,
    MAX(birthday) AS youngest_customer_birthday,
    TIMESTAMPDIFF(
        YEAR,
        MAX(birthday),
        CURDATE()
    ) AS youngest_customer_age
FROM gold_dim_customers
WHERE birthday IS NOT NULL;
