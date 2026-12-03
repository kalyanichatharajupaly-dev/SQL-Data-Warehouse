/*
===============================================================================
Dimension Exploration
===============================================================================
Script Purpose:
    Explore the customer and product dimensions to understand
    the available countries, product categories and subcategories.
===============================================================================
*/

-- 1. Explore all countries where customers are located
SELECT DISTINCT
    country
FROM gold_dim_customers
ORDER BY country;

-- 2. Explore product categories, subcategories and product names
SELECT DISTINCT
    category,
    subcategory,
    product_name
FROM gold_dim_products
ORDER BY
    category,
    subcategory,
    product_name;
