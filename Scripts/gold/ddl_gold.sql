
/*
===============================================================================
Script: Gold Layer View Creation (Silver -> Gold)
===============================================================================
Database: data_warehouse
Platform: MySQL 8.0

Script Purpose:
    This script creates views in the Gold Layer of the data warehouse.
    The Gold Layer represents the business-level data model, designed to
    support analytical queries, reporting, and business intelligence.

    The Gold Layer consists of dimension views and a fact view, following
    a Star Schema data modeling approach.

Views Created:
    1. gold_dim_customers
       - Combines CRM and ERP customer information.
       - Includes customer demographic and geographic details.

    2. gold_dim_products
       - Combines CRM product information with ERP product category details.
       - Includes only current product records.

    3. gold_fact_sales
       - Combines sales transaction details with customer and product
         dimension views.
       - Provides measures such as sales amount, quantity, and price.

Execution Steps:
    Step 1: Create the Customer Dimension View.
    Step 2: Create the Product Dimension View.
    Step 3: Create the Sales Fact View.

Important:
    These objects are created as SQL views, not physical tables.
    The views retrieve data from the Silver Layer and provide a
    business-friendly structure for analytical reporting.

Usage:
    Execute this script after loading data into the Silver Layer.

===============================================================================
*/


USE data_warehouse;


/*
===============================================================================
STEP 1: Create Customer Dimension View
===============================================================================
*/

CREATE OR REPLACE VIEW gold_dim_customers AS
SELECT
    ROW_NUMBER() OVER (ORDER BY ci.cst_id) AS customer_key,
    ci.cst_id AS customer_id,
    ci.cst_key AS customer_number,
    ci.cst_firstname AS first_name,
    ci.cst_lastname AS last_name,
    ci.cst_marital_status AS marital_status,
    CASE
        WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
        ELSE COALESCE(ca.gen, 'n/a')
    END AS gender,
    ci.cst_create_date AS customer_create,
    ca.bdate AS birthday,
    la.cntry AS country
FROM silver_crm_cust_info AS ci
LEFT JOIN silver_erp_cust_az12 AS ca
    ON ci.cst_key = ca.cid
LEFT JOIN silver_erp_loc_a101 AS la
    ON ci.cst_key = la.cid;


/*
===============================================================================
STEP 2: Create Product Dimension View
===============================================================================
*/

CREATE OR REPLACE VIEW gold_dim_products AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY pn.prd_start_dt, pn.prd_key
    ) AS product_key,
    pn.prd_id AS product_id,
    pn.prd_key AS product_number,
    pn.prd_nm AS product_name,
    pn.cat_id AS category_id,
    pc.cat AS category,
    pc.subcat AS subcategory,
    pc.maintenance,
    pn.prd_cost AS cost,
    pn.prd_line AS product_line,
    pn.prd_start_dt AS start_date
FROM silver_crm_prd_info AS pn
LEFT JOIN silver_erp_px_cat_g1v2 AS pc
    ON pn.cat_id = pc.id
WHERE pn.prd_end_dt IS NULL;


/*
===============================================================================
STEP 3: Create Sales Fact View
===============================================================================
*/

CREATE OR REPLACE VIEW gold_fact_sales AS
SELECT
    sd.sls_ord_num AS order_number,
    gd.product_key,
    gc.customer_key,
    sd.sls_order_dt AS order_date,
    sd.sls_ship_dt AS shipping_date,
    sd.sls_due_dt AS due_date,
    sd.sls_sales AS sales_amount,
    sd.sls_quantity AS quantity,
    sd.sls_price AS price
FROM silver_crm_sales_details AS sd
LEFT JOIN gold_dim_products AS gd
    ON sd.sls_prd_key = gd.product_number
LEFT JOIN gold_dim_customers AS gc
    ON sd.sls_cust_id = gc.customer_id;


/*
===============================================================================
END OF GOLD LAYER VIEW CREATION
===============================================================================
*/
