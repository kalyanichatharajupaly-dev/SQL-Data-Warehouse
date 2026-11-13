/*
===============================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' tables of the
    'data_warehouse' database from external CSV files.
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `LOAD DATA INFILE` command to load data from CSV files
      into the bronze tables.

Parameters:
    None.
  This stored procedure does not accept any parameters or return any values.

Usage Example:
    CALL load_bronze();
===============================================================================
*/

USE data_warehouse;
SELECT DATABASE();

DROP PROCEDURE IF EXISTS load_bronze;

CREATE PROCEDURE load_bronze()

    -- ====================================================
    -- Loading the Bronze Layer
    -- ====================================================

    -- ----------------------------------------------------
    -- Truncate all bronze tables (safe to re-run)
    -- ----------------------------------------------------
    TRUNCATE TABLE bronze_crm_cust_info;
    TRUNCATE TABLE bronze_crm_prd_info;
    TRUNCATE TABLE bronze_crm_sales_details;
    TRUNCATE TABLE bronze_erp_cust_az12;
    TRUNCATE TABLE bronze_erp_loc_a101;
    TRUNCATE TABLE bronze_erp_px_cat_g1v2;

    -- ====================================================
    -- Load CRM files
    -- ====================================================

    -- CRM: cust_info
    LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/cust_info.csv'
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
        cst_id          = NULLIF(@cst_id, ''),
        cst_create_date = STR_TO_DATE(NULLIF(@cst_create_date, ''), '%d-%m-%Y');

    -- CRM: prd_info
    LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/prd_info.csv'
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
        prd_cost     = NULLIF(@prd_cost, ''),
        prd_start_dt = STR_TO_DATE(NULLIF(@prd_start_dt, ''), '%Y-%m-%d'),
        prd_end_dt   = STR_TO_DATE(NULLIF(@prd_end_dt, ''), '%Y-%m-%d');

    -- CRM: sales_details
    LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/sales_details.csv'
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
            WHEN @sls_order_dt IS NULL OR @sls_order_dt IN ('', '0') THEN NULL
            WHEN LENGTH(@sls_order_dt) = 8
                THEN STR_TO_DATE(@sls_order_dt, '%Y%m%d')
            ELSE DATE_ADD('1899-12-30', INTERVAL CAST(@sls_order_dt AS UNSIGNED) DAY)
        END,
        sls_ship_dt = CASE
            WHEN @sls_ship_dt IS NULL OR @sls_ship_dt IN ('', '0') THEN NULL
            WHEN LENGTH(@sls_ship_dt) = 8
                THEN STR_TO_DATE(@sls_ship_dt, '%Y%m%d')
            ELSE DATE_ADD('1899-12-30', INTERVAL CAST(@sls_ship_dt AS UNSIGNED) DAY)
        END,
        sls_due_dt = CASE
            WHEN @sls_due_dt IS NULL OR @sls_due_dt IN ('', '0') THEN NULL
            WHEN LENGTH(@sls_due_dt) = 8
                THEN STR_TO_DATE(@sls_due_dt, '%Y%m%d')
            ELSE DATE_ADD('1899-12-30', INTERVAL CAST(@sls_due_dt AS UNSIGNED) DAY)
        END,
        sls_sales    = NULLIF(@sls_sales, ''),
        sls_quantity = NULLIF(@sls_quantity, ''),
        sls_price    = NULLIF(@sls_price, '');

    -- ====================================================
    -- Load ERP files
    -- ====================================================

    -- ERP: cust_az12
    LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Cust_AZ12.csv'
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
        BDATE = NULLIF(@BDATE, ''),
        GEN   = NULLIF(TRIM(@GEN), '');

    -- ERP: loc_a101
    LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/LOC_A101.csv'
    INTO TABLE bronze_erp_loc_a101
    FIELDS TERMINATED BY ','
    OPTIONALLY ENCLOSED BY '"'
    LINES TERMINATED BY '\r\n'
    IGNORE 1 LINES;

    -- ERP: px_cat_g1v2
    LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/PX_CAT_G1V2.csv'
    INTO TABLE bronze_erp_px_cat_g1v2
    FIELDS TERMINATED BY ','
    OPTIONALLY ENCLOSED BY '"'
    LINES TERMINATED BY '\r\n'
    IGNORE 1 LINES;


SELECT count(*) as total_records from bronze_crm_cust_info;
SELECT count(*) as total_records from bronze_crm_prd_info;
SELECT count(*) as total_records from bronze_crm_sales_details;
SELECT count(*) as total_records from bronze_erp_cust_az12;
SELECT count(*) as total_records from bronze_erp_loc_a101;
SELECT count(*) as total_records from bronze_erp_px_cat_g1v2;
