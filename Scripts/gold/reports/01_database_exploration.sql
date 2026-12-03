/*
===============================================================================
Database Exploration
===============================================================================
Script Purpose:
    Explore the database objects and column details in the data warehouse.
===============================================================================
*/

-- 1. Explore all database objects
SHOW FULL TABLES;

-- 2. Explore all columns in the data warehouse
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE,
    COLUMN_KEY
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'data_warehouse'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- 3. Explore the customer dimension columns
SHOW COLUMNS FROM gold_dim_customers;
