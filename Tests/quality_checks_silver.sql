
/*
===============================================================================
Script: Silver Layer Data Quality Checks
===============================================================================
Database: data_warehouse
Platform: MySQL 8.0

Script Purpose:
    This script performs data quality checks on all six Silver Layer tables.

    The checks cover:
    - NULL values
    - Duplicate records
    - Data standardization
    - Invalid values
    - Date validation
    - Referential integrity
    - Bronze and Silver record count comparison

Usage:
    Execute this script after loading data into the Silver Layer.

===============================================================================
*/

USE data_warehouse;


/*
===============================================================================
1. Silver CRM Customer Information
===============================================================================
*/

-- Check for NULL values or duplicate customer IDs
-- Expectation: No Results

SELECT
    cst_id,
    COUNT(*) AS duplicate_count
FROM silver_crm_cust_info
GROUP BY cst_id
HAVING cst_id IS NULL OR COUNT(*) > 1;


-- Check for NULL values in important columns
-- Expectation: No Results

SELECT *
FROM silver_crm_cust_info
WHERE cst_key IS NULL
   OR cst_firstname IS NULL
   OR cst_lastname IS NULL;


-- Check for empty customer names
-- Expectation: No Results

SELECT *
FROM silver_crm_cust_info
WHERE TRIM(cst_firstname) = ''
   OR TRIM(cst_lastname) = '';


-- Check for unwanted spaces in customer names
-- Expectation: No Results

SELECT *
FROM silver_crm_cust_info
WHERE cst_firstname <> TRIM(cst_firstname)
   OR cst_lastname <> TRIM(cst_lastname);


-- Check marital status values
-- Expectation: Only Married, Single, or n/a

SELECT DISTINCT
    cst_marital_status
FROM silver_crm_cust_info;


-- Check gender values
-- Expectation: Only Male, Female, or n/a

SELECT DISTINCT
    cst_gndr
FROM silver_crm_cust_info;


/*
===============================================================================
2. Silver CRM Product Information
===============================================================================
*/

-- Check for NULL values or duplicate product IDs
-- Expectation: No Results

SELECT
    prd_id,
    COUNT(*) AS duplicate_count
FROM silver_crm_prd_info
GROUP BY prd_id
HAVING prd_id IS NULL OR COUNT(*) > 1;


-- Check for NULL values in important product columns
-- Expectation: No Results

SELECT *
FROM silver_crm_prd_info
WHERE prd_key IS NULL
   OR prd_nm IS NULL;


-- Check for empty product keys or names
-- Expectation: No Results

SELECT *
FROM silver_crm_prd_info
WHERE TRIM(prd_key) = ''
   OR TRIM(prd_nm) = '';


-- Check for unwanted spaces in product columns
-- Expectation: No Results

SELECT *
FROM silver_crm_prd_info
WHERE prd_key <> TRIM(prd_key)
   OR prd_nm <> TRIM(prd_nm);


-- Check for invalid product costs
-- Expectation: No Results for negative costs
-- NULL costs are allowed because zero costs were converted to NULL

SELECT *
FROM silver_crm_prd_info
WHERE prd_cost < 0;


-- Check product line values
-- Expectation: Only Road, Other Sales, Mountain, Touring, or n/a

SELECT DISTINCT
    prd_line
FROM silver_crm_prd_info;


-- Check for invalid product date ranges
-- Expectation: No Results

SELECT *
FROM silver_crm_prd_info
WHERE prd_end_dt IS NOT NULL
  AND prd_end_dt < prd_start_dt;


/*
===============================================================================
3. Silver CRM Sales Details
===============================================================================
*/

-- Check for duplicate or NULL sales order numbers
-- Expectation: No Results

SELECT
    sls_ord_num,
    COUNT(*) AS duplicate_count
FROM silver_crm_sales_details
GROUP BY sls_ord_num
HAVING sls_ord_num IS NULL
    OR COUNT(*) > 1;


-- Check for NULL values in important sales columns
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_ord_num IS NULL
   OR sls_prd_key IS NULL
   OR sls_cust_id IS NULL;


-- Check for empty sales order numbers
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE TRIM(sls_ord_num) = '';


-- Check for invalid order dates
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_order_dt IS NOT NULL
  AND (
        sls_order_dt < '1990-01-01'
        OR sls_order_dt > '2050-12-31'
      );


-- Check for invalid shipping dates
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_ship_dt IS NOT NULL
  AND (
        sls_ship_dt < '1990-01-01'
        OR sls_ship_dt > '2050-12-31'
      );


-- Check for invalid due dates
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_due_dt IS NOT NULL
  AND (
        sls_due_dt < '1990-01-01'
        OR sls_due_dt > '2050-12-31'
      );


-- Check for order dates later than shipping dates
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_order_dt IS NOT NULL
  AND sls_ship_dt IS NOT NULL
  AND sls_order_dt > sls_ship_dt;


-- Check for order dates later than due dates
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_order_dt IS NOT NULL
  AND sls_due_dt IS NOT NULL
  AND sls_order_dt > sls_due_dt;


-- Check for negative sales values
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_sales < 0;


-- Check for invalid quantity values
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_quantity <= 0;


-- Check for invalid price values
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_price <= 0;


-- Check whether sales equals quantity multiplied by price
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_sales <> sls_quantity * sls_price;


/*
===============================================================================
4. Silver ERP Customer Information
===============================================================================
*/

-- Check for NULL values or duplicate customer IDs
-- Expectation: No Results

SELECT
    cid,
    COUNT(*) AS duplicate_count
FROM silver_erp_cust_az12
GROUP BY cid
HAVING cid IS NULL OR COUNT(*) > 1;


-- Check for empty customer IDs
-- Expectation: No Results

SELECT *
FROM silver_erp_cust_az12
WHERE TRIM(cid) = '';


-- Check for invalid birth dates
-- Expectation: No Results

SELECT *
FROM silver_erp_cust_az12
WHERE bdate IS NOT NULL
  AND (
        bdate < '1924-01-01'
        OR bdate > CURRENT_DATE()
      );


-- Check gender values
-- Expectation: Only Male, Female, or n/a

SELECT DISTINCT
    gen
FROM silver_erp_cust_az12;


-- Check for unwanted spaces in customer IDs
-- Expectation: No Results

SELECT *
FROM silver_erp_cust_az12
WHERE cid <> TRIM(cid);


-- Check customer IDs against CRM customer keys
-- Expectation: No Results

SELECT e.*
FROM silver_erp_cust_az12 AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM silver_crm_cust_info AS c
    WHERE c.cst_key = e.cid
);


/*
===============================================================================
5. Silver ERP Location Information
===============================================================================
*/

-- Check for NULL values or duplicate customer IDs
-- Expectation: No Results

SELECT
    cid,
    COUNT(*) AS duplicate_count
FROM silver_erp_loc_a101
GROUP BY cid
HAVING cid IS NULL OR COUNT(*) > 1;


-- Check for empty customer IDs
-- Expectation: No Results

SELECT *
FROM silver_erp_loc_a101
WHERE TRIM(cid) = '';


-- Check for unwanted hyphens in customer IDs
-- Expectation: No Results

SELECT *
FROM silver_erp_loc_a101
WHERE cid LIKE '%-%';


-- Check for unwanted spaces in customer IDs
-- Expectation: No Results

SELECT *
FROM silver_erp_loc_a101
WHERE cid <> TRIM(cid);


-- Check country values
-- Expectation: Review distinct country values

SELECT DISTINCT
    cntry
FROM silver_erp_loc_a101;


-- Check for NULL or empty country values
-- Expectation: No Results if country is required

SELECT *
FROM silver_erp_loc_a101
WHERE cntry IS NULL
   OR TRIM(cntry) = '';


-- Check location customer IDs against CRM customer keys
-- Expectation: No Results

SELECT e.*
FROM silver_erp_loc_a101 AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM silver_crm_cust_info AS c
    WHERE c.cst_key = e.cid
);


/*
===============================================================================
6. Silver ERP Product Category Information
===============================================================================
*/

-- Check for NULL values or duplicate category IDs
-- Expectation: No Results

SELECT
    id,
    COUNT(*) AS duplicate_count
FROM silver_erp_px_cat_g1v2
GROUP BY id
HAVING id IS NULL OR COUNT(*) > 1;


-- Check for NULL values in important category columns
-- Expectation: No Results

SELECT *
FROM silver_erp_px_cat_g1v2
WHERE cat IS NULL
   OR subcat IS NULL;


-- Check for empty category values
-- Expectation: No Results

SELECT *
FROM silver_erp_px_cat_g1v2
WHERE TRIM(cat) = ''
   OR TRIM(subcat) = '';


-- Check for unwanted spaces in category columns
-- Expectation: No Results

SELECT *
FROM silver_erp_px_cat_g1v2
WHERE id <> TRIM(id)
   OR cat <> TRIM(cat)
   OR subcat <> TRIM(subcat)
   OR maintenance <> TRIM(maintenance);


-- Check distinct category values

SELECT DISTINCT
    cat
FROM silver_erp_px_cat_g1v2;


-- Check distinct subcategory values

SELECT DISTINCT
    subcat
FROM silver_erp_px_cat_g1v2;


-- Check distinct maintenance values

SELECT DISTINCT
    maintenance
FROM silver_erp_px_cat_g1v2;


-- Check product category IDs against ERP category IDs
-- Expectation: No Results

SELECT p.*
FROM silver_crm_prd_info AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM silver_erp_px_cat_g1v2 AS e
    WHERE e.id = p.cat_id
);


/*
===============================================================================
7. Bronze vs Silver Record Count Comparison
===============================================================================
*/

-- Compare record counts between Bronze and Silver tables

SELECT
    'crm_cust_info' AS table_name,
    (SELECT COUNT(*) FROM bronze_crm_cust_info) AS bronze_count,
    (SELECT COUNT(*) FROM silver_crm_cust_info) AS silver_count

UNION ALL

SELECT
    'crm_prd_info',
    (SELECT COUNT(*) FROM bronze_crm_prd_info),
    (SELECT COUNT(*) FROM silver_crm_prd_info)

UNION ALL

SELECT
    'crm_sales_details',
    (SELECT COUNT(*) FROM bronze_crm_sales_details),
    (SELECT COUNT(*) FROM silver_crm_sales_details)

UNION ALL

SELECT
    'erp_cust_az12',
    (SELECT COUNT(*) FROM bronze_erp_cust_az12),
    (SELECT COUNT(*) FROM silver_erp_cust_az12)

UNION ALL

SELECT
    'erp_loc_a101',
    (SELECT COUNT(*) FROM bronze_erp_loc_a101),
    (SELECT COUNT(*) FROM silver_erp_loc_a101)

UNION ALL

SELECT
    'erp_px_cat_g1v2',
    (SELECT COUNT(*) FROM bronze_erp_px_cat_g1v2),
    (SELECT COUNT(*) FROM silver_erp_px_cat_g1v2);


/*
===============================================================================
8. Final Data Review
===============================================================================
*/

-- Review Silver CRM Customer Information
SELECT *
FROM silver_crm_cust_info;


-- Review Silver CRM Product Information
SELECT *
FROM silver_crm_prd_info;


-- Review Silver CRM Sales Details
SELECT *
FROM silver_crm_sales_details;


-- Review Silver ERP Customer Information
SELECT *
FROM silver_erp_cust_az12;


-- Review Silver ERP Location Information
SELECT *
FROM silver_erp_loc_a101;


-- Review Silver ERP Product Category Information
SELECT *
FROM silver_erp_px_cat_g1v2;


/*
===============================================================================
END OF DATA QUALITY CHECKS
===============================================================================
*/
