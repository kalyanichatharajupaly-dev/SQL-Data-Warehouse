
/*
===============================================================================
Script: Gold Layer Data Quality Checks
===============================================================================
Database: data_warehouse
Platform: MySQL 8.0

Script Purpose:
    This script performs data quality checks on the Gold Layer views.

    The checks cover:
    - Duplicate records
    - NULL values
    - Data standardization
    - Dimension view validation
    - Fact and dimension integration
    - Referential integrity

Gold Layer Views:
    1. gold_dim_customers
    2. gold_dim_products
    3. gold_fact_sales

Usage:
    Execute this script after creating the Gold Layer views.

===============================================================================
*/

USE data_warehouse;


/*
===============================================================================
1. Customer Dimension: gold_dim_customers
===============================================================================
*/

-- Check for duplicate customer records
-- Expectation: No Results

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM gold_dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- Check for NULL values in customer key
-- Expectation: No Results

SELECT *
FROM gold_dim_customers
WHERE customer_key IS NULL;


-- Check for duplicate surrogate keys
-- Expectation: No Results

SELECT
    customer_key,
    COUNT(*) AS duplicate_count
FROM gold_dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1;


-- Check for NULL values in important customer columns
-- Expectation: No Results

SELECT *
FROM gold_dim_customers
WHERE customer_id IS NULL
   OR customer_number IS NULL
   OR first_name IS NULL
   OR last_name IS NULL;


-- Check distinct gender values
-- Expectation: Male, Female, or n/a

SELECT DISTINCT
    gender
FROM gold_dim_customers;


-- Check distinct marital status values
-- Expectation: Married, Single, or n/a

SELECT DISTINCT
    marital_status
FROM gold_dim_customers;


-- Check customer records and their integrated information

SELECT *
FROM gold_dim_customers;


/*
===============================================================================
2. Product Dimension: gold_dim_products
===============================================================================
*/

-- Check for duplicate product records
-- Expectation: No Results

SELECT
    product_number,
    COUNT(*) AS duplicate_count
FROM gold_dim_products
GROUP BY product_number
HAVING COUNT(*) > 1;


-- Check for duplicate surrogate keys
-- Expectation: No Results

SELECT
    product_key,
    COUNT(*) AS duplicate_count
FROM gold_dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;


-- Check for NULL values in important product columns
-- Expectation: No Results

SELECT *
FROM gold_dim_products
WHERE product_key IS NULL
   OR product_id IS NULL
   OR product_number IS NULL
   OR product_name IS NULL;


-- Check for NULL category information
-- Expectation: Review Results

SELECT *
FROM gold_dim_products
WHERE category_id IS NULL
   OR category IS NULL
   OR subcategory IS NULL;


-- Check distinct product categories

SELECT DISTINCT
    category
FROM gold_dim_products;


-- Check distinct product subcategories

SELECT DISTINCT
    subcategory
FROM gold_dim_products;


-- Check distinct maintenance values

SELECT DISTINCT
    maintenance
FROM gold_dim_products;


-- Check distinct product line values

SELECT DISTINCT
    product_line
FROM gold_dim_products;


-- Check product records in the Gold view

SELECT *
FROM gold_dim_products;


/*
===============================================================================
3. Sales Fact: gold_fact_sales
===============================================================================
*/

-- Check for NULL values in important sales columns
-- Expectation: No Results

SELECT *
FROM gold_fact_sales
WHERE order_number IS NULL
   OR product_key IS NULL
   OR customer_key IS NULL;


-- Check for NULL values in sales measures
-- Expectation: No Results

SELECT *
FROM gold_fact_sales
WHERE sales_amount IS NULL
   OR quantity IS NULL
   OR price IS NULL;


-- Check for invalid sales amounts
-- Expectation: No Results

SELECT *
FROM gold_fact_sales
WHERE sales_amount < 0;


-- Check for invalid quantities
-- Expectation: No Results

SELECT *
FROM gold_fact_sales
WHERE quantity <= 0;


-- Check for invalid prices
-- Expectation: No Results

SELECT *
FROM gold_fact_sales
WHERE price <= 0;


-- Check whether sales amount equals quantity multiplied by price
-- Expectation: No Results

SELECT *
FROM gold_fact_sales
WHERE sales_amount <> quantity * price;


-- Check sales records and their integrated information

SELECT *
FROM gold_fact_sales;


/*
===============================================================================
4. Fact and Dimension Integration Checks
===============================================================================
*/

-- Check whether all sales records successfully match
-- customer and product dimension records.
-- Expectation: No Results

SELECT
    f.*
FROM gold_fact_sales AS f
LEFT JOIN gold_dim_customers AS c
    ON f.customer_key = c.customer_key
LEFT JOIN gold_dim_products AS p
    ON f.product_key = p.product_key
WHERE p.product_key IS NULL
   OR c.customer_key IS NULL;


/*
===============================================================================
5. Gold Layer Record Count Summary
===============================================================================
*/

-- Check record counts in all Gold Layer views

SELECT
    'gold_dim_customers' AS view_name,
    COUNT(*) AS total_records
FROM gold_dim_customers

UNION ALL

SELECT
    'gold_dim_products',
    COUNT(*)
FROM gold_dim_products

UNION ALL

SELECT
    'gold_fact_sales',
    COUNT(*)
FROM gold_fact_sales;


/*
===============================================================================
END OF GOLD LAYER DATA QUALITY CHECKS
===============================================================================
*/
