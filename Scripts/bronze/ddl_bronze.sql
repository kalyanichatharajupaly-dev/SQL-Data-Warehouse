/*
===============================================================================
Data Loading Script: Load Bronze Layer (CRM + ERP)
Project: MySQL Data Warehouse
Purpose:
    Loads six source CSV files into the six Bronze tables.

IMPORTANT:
    1. Run 01_create_bronze_tables.sql first if the tables do not exist.
    2. Confirm the CSV files are in the MySQL server Uploads directory below.
    3. This script TRUNCATES each target table before loading it.
    4. LOAD DATA INFILE is executed as a standalone statement because MySQL
       does not permit LOAD DATA INFILE inside a stored procedure.
    5. The line ending below is CRLF (\r\n), matching the current project script.
       If a file uses LF only, change that file's LINES TERMINATED BY to '\n'.
===============================================================================
*/

USE DATA_WAREHOUSE;

-- ============================================================================
-- CRM SOURCE DATA
-- ============================================================================

-- 1. CRM Customer Info
TRUNCATE TABLE bronze_crm_cust_info;

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/cust_info.csv'
INTO TABLE bronze_crm_cust_info
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    @cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    @cst_create_date
)
SET
    cst_id = NULLIF(TRIM(@cst_id), ''),
    cst_create_date = STR_TO_DATE(
        NULLIF(TRIM(@cst_create_date), ''),
        '%d-%m-%Y'
    );

-- 2. CRM Product Info
TRUNCATE TABLE bronze_crm_prd_info;

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/prd_info.csv'
INTO TABLE bronze_crm_prd_info
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    prd_id,
    prd_key,
    prd_nm,
    @prd_cost,
    prd_line,
    @prd_start_dt,
    @prd_end_dt
)
SET
    prd_cost = NULLIF(TRIM(@prd_cost), ''),
    prd_start_dt = STR_TO_DATE(
        NULLIF(TRIM(@prd_start_dt), ''),
        '%Y-%m-%d'
    ),
    prd_end_dt = STR_TO_DATE(
        NULLIF(TRIM(@prd_end_dt), ''),
        '%Y-%m-%d'
    );

-- 3. CRM Sales Details
TRUNCATE TABLE bronze_crm_sales_details;

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/sales_details.csv'
INTO TABLE bronze_crm_sales_details
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    @sls_order_dt,
    @sls_ship_dt,
    @sls_due_dt,
    @sls_sales,
    @sls_quantity,
    @sls_price
)
SET
    sls_order_dt = CASE
        WHEN NULLIF(TRIM(@sls_order_dt), '') IS NULL
             OR TRIM(@sls_order_dt) = '0'
            THEN NULL
        WHEN CHAR_LENGTH(TRIM(@sls_order_dt)) = 8
            THEN STR_TO_DATE(TRIM(@sls_order_dt), '%Y%m%d')
        ELSE DATE_ADD(
            '1899-12-30',
            INTERVAL CAST(TRIM(@sls_order_dt) AS UNSIGNED) DAY
        )
    END,
    sls_ship_dt = CASE
        WHEN NULLIF(TRIM(@sls_ship_dt), '') IS NULL
             OR TRIM(@sls_ship_dt) = '0'
            THEN NULL
        WHEN CHAR_LENGTH(TRIM(@sls_ship_dt)) = 8
            THEN STR_TO_DATE(TRIM(@sls_ship_dt), '%Y%m%d')
        ELSE DATE_ADD(
            '1899-12-30',
            INTERVAL CAST(TRIM(@sls_ship_dt) AS UNSIGNED) DAY
        )
    END,
    sls_due_dt = CASE
        WHEN NULLIF(TRIM(@sls_due_dt), '') IS NULL
             OR TRIM(@sls_due_dt) = '0'
            THEN NULL
        WHEN CHAR_LENGTH(TRIM(@sls_due_dt)) = 8
            THEN STR_TO_DATE(TRIM(@sls_due_dt), '%Y%m%d')
        ELSE DATE_ADD(
            '1899-12-30',
            INTERVAL CAST(TRIM(@sls_due_dt) AS UNSIGNED) DAY
        )
    END,
    sls_sales = NULLIF(TRIM(@sls_sales), ''),
    sls_quantity = NULLIF(TRIM(@sls_quantity), ''),
    sls_price = NULLIF(TRIM(@sls_price), '');

-- ============================================================================
-- ERP SOURCE DATA
-- ============================================================================

-- 4. ERP Customer AZ12
TRUNCATE TABLE bronze_erp_cust_az12;

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Cust_AZ12.csv'
INTO TABLE bronze_erp_cust_az12
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    CID,
    @BDATE,
    @GEN
)
SET
    BDATE = STR_TO_DATE(
        NULLIF(TRIM(@BDATE), ''),
        '%Y-%m-%d'
    ),
    GEN = NULLIF(TRIM(@GEN), '');

-- 5. ERP Location A101
TRUNCATE TABLE bronze_erp_loc_a101;

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/LOC_A101.csv'
INTO TABLE bronze_erp_loc_a101
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    CID,
    CNTRY
);

-- 6. ERP Product Category
TRUNCATE TABLE bronze_erp_px_cat_g1v2;

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/PX_CAT_G1V2.csv'
INTO TABLE bronze_erp_px_cat_g1v2
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    ID,
    CAT,
    SUBCAT,
    MAINTENANCE
);

-- ============================================================================
-- END OF BRONZE DATA LOADING
-- Run 03_check_bronze_load.sql to validate the six loaded tables.
-- ============================================================================
