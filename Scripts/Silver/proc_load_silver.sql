/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure performs the ETL (Extract, Transform, Load) process to
    populate the 'silver' tables in the 'data_warehouse' database using data
    from the 'bronze' layer.

Actions Performed:
    - Deletes existing records from all Silver tables before loading data.
    - Inserts transformed and cleansed data from Bronze into Silver tables.
    - Handles duplicate records and invalid values.
    - Performs data standardization and applies business rules.
    - Implements error handling and transaction rollback.
    - Tracks individual table loading durations and total execution time.
    - Displays loading progress, row counts, and execution statistics.

Parameters:
    None.
    This stored procedure does not accept any parameters or return any values.

Usage Example:
    CALL load_silver();

===============================================================================
*/

USE data_warehouse;

DROP PROCEDURE IF EXISTS load_silver;

DELIMITER $$

CREATE PROCEDURE load_silver()
BEGIN

    -- 1. Declare variables
    DECLARE v_start_time DATETIME(6);
    DECLARE v_step_start DATETIME(6);
    DECLARE v_step_end DATETIME(6);
    DECLARE v_step_duration DECIMAL(12,3);
    DECLARE v_total_duration DECIMAL(12,3);
    DECLARE v_rows_inserted INT DEFAULT 0;
    DECLARE v_error_message TEXT;

    -- 2. Error handler
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1
            v_error_message = MESSAGE_TEXT;

        ROLLBACK;

        SELECT
            'ERROR: Silver layer loading failed. Transaction rolled back.' AS status,
            v_error_message AS error_message,
            TIMESTAMPDIFF(
                MICROSECOND,
                v_start_time,
                NOW(6)
            ) / 1000000 AS elapsed_seconds;

        RESIGNAL;
    END;

	-- Temporary table to capture loading statistics
	DROP TEMPORARY TABLE IF EXISTS tmp_silver_load_log;

	CREATE TEMPORARY TABLE tmp_silver_load_log
	(
		step_no INT,
		table_name VARCHAR(100),
		rows_inserted BIGINT,
		duration_seconds DECIMAL(12,3)
	) ENGINE = InnoDB;
    -- 3. Start the full-refresh process
    SET v_start_time = NOW(6);

    SELECT
        'Starting Silver Layer Full Load' AS message,
        v_start_time AS start_time;

    START TRANSACTION;

    -- =====================================================
    -- STEP 1: DELETE EXISTING RECORDS FROM ALL SIX TABLES
    -- =====================================================

    SELECT 'STEP 1: Clearing existing Silver layer data' AS message;

    DELETE FROM silver_crm_sales_details;
    DELETE FROM silver_crm_prd_info;
    DELETE FROM silver_erp_px_cat_g1v2;
    DELETE FROM silver_erp_loc_a101;
    DELETE FROM silver_erp_cust_az12;
    DELETE FROM silver_crm_cust_info;

    SELECT 'All six Silver tables cleared successfully' AS status;


    -- =====================================================
    -- CRM TABLES
    -- =====================================================


    -- =====================================================
    -- STEP 2: CRM CUSTOMER INFORMATION
    -- =====================================================

    SET v_step_start = NOW(6);

    SELECT 'STEP 2: Loading CRM Customer Information' AS message;

    INSERT INTO silver_crm_cust_info
    (
        cst_id,
        cst_key,
        cst_firstname,
        cst_lastname,
        cst_marital_status,
        cst_gndr,
        cst_create_date
    )
    SELECT
        cst_id,
        cst_key,
        TRIM(cst_firstname),
        TRIM(cst_lastname),
        CASE  WHEN UPPER(TRIM(cst_marital_status)) = 'M'
                THEN 'Married'
              WHEN UPPER(TRIM(cst_marital_status)) = 'S'
                THEN 'Single'
            ELSE 'n/a'
        END,

        CASE WHEN UPPER(TRIM(cst_gndr)) = 'M'
                THEN 'Male'
             WHEN UPPER(TRIM(cst_gndr)) = 'F'
                THEN 'Female'
            ELSE 'n/a'
        END,
         cst_create_date

    FROM
    (
        SELECT
            *,
            ROW_NUMBER() OVER
            (
                PARTITION BY cst_id
                ORDER BY cst_create_date DESC, cst_key ASC
            ) AS rn
        FROM bronze_crm_cust_info
        WHERE cst_id IS NOT NULL
    ) AS ranked_customers
    WHERE rn = 1;

    SET v_rows_inserted = ROW_COUNT();
    SET v_step_end = NOW(6);

    SET v_step_duration =
        TIMESTAMPDIFF(MICROSECOND, v_step_start, v_step_end) / 1000000;

	  INSERT INTO tmp_silver_load_log
	VALUES (
		1,
		'silver_crm_cust_info',
		v_rows_inserted,
		v_step_duration
	);


    -- =====================================================
    -- STEP 3: CRM PRODUCT INFORMATION
    -- =====================================================

    SET v_step_start = NOW(6);

    SELECT 'STEP 3: Loading CRM Product Information' AS message;

    INSERT INTO silver_crm_prd_info
    (
        prd_id,
        cat_id,
        prd_key,
        prd_nm,
        prd_cost,
        prd_line,
        prd_start_dt,
        prd_end_dt
    )
    SELECT
        prd_id,
        REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
        SUBSTRING(prd_key, 7) AS prd_key,
        TRIM(prd_nm),
        NULLIF(prd_cost, 0),

        CASE UPPER(TRIM(prd_line))
            WHEN 'R' THEN 'Road'
            WHEN 'S' THEN 'Other Sales'
            WHEN 'M' THEN 'Mountain'
            WHEN 'T' THEN 'Touring'
            ELSE 'n/a'
        END AS prd_line,

        prd_start_dt,
        prd_end_dt

    FROM
    (
        SELECT
            prd_id,
            prd_key,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_dt,

            DATE_SUB(
                LEAD(prd_start_dt) OVER
                (   PARTITION BY prd_key
                    ORDER BY prd_start_dt
                ),
                INTERVAL 1 DAY
            ) AS prd_end_dt

        FROM bronze_crm_prd_info
    ) AS product_history;

    SET v_rows_inserted = ROW_COUNT();
    SET v_step_end = NOW(6);

    SET v_step_duration =
        TIMESTAMPDIFF(MICROSECOND, v_step_start, v_step_end) / 1000000;

	  INSERT INTO tmp_silver_load_log
	VALUES (2, 'silver_crm_prd_info',
			v_rows_inserted, v_step_duration);

    -- =====================================================
    -- STEP 4: CRM SALES DETAILS
    -- =====================================================

    SET v_step_start = NOW(6);

    SELECT 'STEP 4: Loading CRM Sales Details' AS message;

    INSERT INTO silver_crm_sales_details
    (
        sls_ord_num,
        sls_prd_key,
        sls_cust_id,
        sls_order_dt,
        sls_ship_dt,
        sls_due_dt,
        sls_sales,
        sls_quantity,
        sls_price
    )
    SELECT
        sls_ord_num,
        sls_prd_key,
        sls_cust_id,
			 CASE
			WHEN sls_order_dt BETWEEN '1990-01-01' AND '2050-12-31'
			THEN sls_order_dt
			ELSE NULL
		END AS sls_order_dt,

		CASE
			WHEN sls_ship_dt BETWEEN '1990-01-01' AND '2050-12-31'
			THEN sls_ship_dt
			ELSE NULL
		END AS sls_ship_dt,

		CASE
			WHEN sls_due_dt BETWEEN '1990-01-01' AND '2050-12-31'
			THEN sls_due_dt
			ELSE NULL
		END AS sls_due_dt,

        CASE
            WHEN sls_sales IS NULL OR sls_sales <= 0
                OR (
                    sls_price IS NOT NULL
                    AND sls_price > 0
                    AND sls_quantity > 0
                    AND sls_sales != sls_quantity * ABS(sls_price)
                )
            THEN
                CASE
                    WHEN sls_quantity > 0
                         AND sls_price IS NOT NULL
                    THEN sls_quantity * ABS(sls_price)
                    WHEN sls_sales > 0
                    THEN sls_sales
                    ELSE NULL
                END
            ELSE sls_sales
        END AS sls_sales,

        sls_quantity,

        CASE
            WHEN sls_price IS NULL OR sls_price <= 0
            THEN
                CASE
                    WHEN sls_sales > 0 AND sls_quantity > 0
                    THEN ROUND(sls_sales / sls_quantity)
                    ELSE NULL
                END
            ELSE sls_price
        END AS sls_price

    FROM bronze_crm_sales_details;

    SET v_rows_inserted = ROW_COUNT();
    SET v_step_end = NOW(6);

    SET v_step_duration =
        TIMESTAMPDIFF(MICROSECOND, v_step_start, v_step_end) / 1000000;

	INSERT INTO tmp_silver_load_log
	VALUES (3, 'silver_crm_sales_details',
			v_rows_inserted, v_step_duration);


    -- =====================================================
    -- ERP TABLES
    -- =====================================================


    -- =====================================================
    -- STEP 5: ERP CUSTOMER AZ12
    -- =====================================================

    SET v_step_start = NOW(6);

    SELECT 'STEP 5: Loading ERP Customer AZ12' AS message;

    INSERT INTO silver_erp_cust_az12
    (
        cid,
        bdate,
        gen
    )
    SELECT
        CASE
            WHEN UPPER(TRIM(cid)) LIKE 'NAS%'
                THEN SUBSTRING(TRIM(cid), 4)
            ELSE TRIM(cid)
        END AS cid,

        CASE
            WHEN bdate IS NULL
                OR bdate < '1924-01-01'
                OR bdate > CURDATE()
            THEN NULL
            ELSE bdate
        END AS bdate,

        CASE
            WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')
                THEN 'Male'
            WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE')
                THEN 'Female'
            ELSE 'n/a'
        END AS gen

    FROM bronze_erp_cust_az12
    WHERE cid IS NOT NULL
      AND TRIM(cid) != '';

    SET v_rows_inserted = ROW_COUNT();
    SET v_step_end = NOW(6);

    SET v_step_duration =
        TIMESTAMPDIFF(MICROSECOND, v_step_start, v_step_end) / 1000000;

	 INSERT INTO tmp_silver_load_log
	VALUES (4, 'silver_erp_cust_az12',
			v_rows_inserted, v_step_duration);


    -- =====================================================
    -- STEP 6: ERP LOCATION A101
    -- =====================================================

    SET v_step_start = NOW(6);

    SELECT 'STEP 6: Loading ERP Location A101' AS message;

    INSERT INTO silver_erp_loc_a101
    (
        cid,
        cntry
    )
    SELECT
        REPLACE(TRIM(cid), '-', '') AS cid,

        CASE
            WHEN UPPER(TRIM(cntry)) = 'DE'
                THEN 'Germany'
            WHEN UPPER(TRIM(cntry)) IN ('US', 'USA')
                THEN 'United States'
            WHEN cntry IS NULL OR TRIM(cntry) = ''
                THEN 'n/a'
            ELSE TRIM(cntry)
        END AS cntry

    FROM bronze_erp_loc_a101
    WHERE cid IS NOT NULL
      AND TRIM(cid) !=  '';

    SET v_rows_inserted = ROW_COUNT();
    SET v_step_end = NOW(6);

    SET v_step_duration =
        TIMESTAMPDIFF(MICROSECOND, v_step_start, v_step_end) / 1000000;

	INSERT INTO tmp_silver_load_log
	VALUES (5, 'silver_erp_prd_info',
			v_rows_inserted, v_step_duration);

    -- =====================================================
    -- STEP 7: ERP PRODUCT CATEGORY
    -- =====================================================

    SET v_step_start = NOW(6);

    SELECT 'STEP 7: Loading ERP Product Category' AS message;

    INSERT INTO silver_erp_px_cat_g1v2
    (
        id,
        cat,
        subcat,
        maintenance
    )
    SELECT
        TRIM(id),
        TRIM(cat),
        TRIM(subcat),
        TRIM(maintenance)

    FROM bronze_erp_px_cat_g1v2;

    SET v_rows_inserted = ROW_COUNT();
    SET v_step_end = NOW(6);

    SET v_step_duration =
        TIMESTAMPDIFF(MICROSECOND, v_step_start, v_step_end) / 1000000;

		INSERT INTO tmp_silver_load_log
	VALUES (6, 'silver_erp_px_cat_g1v2',
			v_rows_inserted, v_step_duration);


    -- =====================================================
    -- STEP 8: COMMIT AND DISPLAY TOTAL EXECUTION TIME
    -- =====================================================

    COMMIT;

    SET v_total_duration =
        TIMESTAMPDIFF(MICROSECOND, v_start_time, NOW(6)) / 1000000;

	-- Add total execution time to the log
	INSERT INTO tmp_silver_load_log
	VALUES (
		7,
		'TOTAL LOAD TIME',
		NULL,
		v_total_duration
	);

	-- Display all loading statistics in one result grid
	SELECT
		step_no,
		table_name,
		rows_inserted,
		duration_seconds
	FROM tmp_silver_load_log
	ORDER BY step_no;

	-- Display final execution summary
	SELECT
		'Silver Layer Full Load Completed Successfully' AS final_status,
		v_start_time AS start_time,
		NOW(6) AS end_time,
		v_total_duration AS total_duration_seconds;

	DROP TEMPORARY TABLE IF EXISTS tmp_silver_load_log;

END $$

DELIMITER ;

SHOW PROCEDURE STATUS
WHERE Db = 'data_warehouse'
  AND Name = 'load_silver';

CALL data_warehouse.load_silver();
