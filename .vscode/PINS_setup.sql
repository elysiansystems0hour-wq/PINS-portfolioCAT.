/*
PROJECT: Global PINS Integrity & Revenue Reconciliation Engine
AUTHOR: Felicia Stricklin
TARGET ROLE: Senior Business Process Specialist (PINS) - Caterpillar Inc.
DESCRIPTION: 
    This framework automates the reconciliation of Machine Master data (PINS) 
    against global payment streams. It includes automated data quality 
    flagging for "Grief" resolution, duplicate PINS detection, and 
    WSA (World Sales Audit) compliance filtering.
*/
-- ============================================================================
-- 1. SETUP ENVIRONMENT & CONTEXT
-- ============================================================================
CREATE DATABASE IF NOT EXISTS EQUIPMENT_DB;
CREATE SCHEMA IF NOT EXISTS EQUIPMENT_DB.MACHINE_SALES_PINS;

-- ============================================================================
-- 2. CREATE AND POPULATE MACHINES TABLE
-- ============================================================================
CREATE OR REPLACE TABLE EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES (
  PINS            STRING,
  MODEL           STRING,
  PRODUCT_FAMILY  STRING,
  BRAND           STRING,
  REGION          STRING,
  SALE_DATE       DATE,
  DEALER_ID       STRING,
  STATUS          STRING
);

INSERT INTO EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES (PINS, MODEL, PRODUCT_FAMILY, BRAND, REGION, SALE_DATE, DEALER_ID, STATUS) VALUES
('CAT320X101','320 Hex','Excavator','CAT','North America','2024-01-15','D-774','Active'),
('CAT320X101','320 Hex','Excavator','CAT','North America','2024-01-18','D-882','Active'),
(NULL,'320 Hex','Excavator','CAT','North America','2024-01-20','D-774','Pending'),
('CAT420B301','420 Backhoe','Backhoe','CAT','Europe','2024-02-01','D-112','Pending'),
('JD450K992','450K Dozer','Dozer','JD','South America','2024-02-10','D-405','Active'),
('CAT999X-ERR','UNKNOWN','Unknown','CAT','Asia Pacific','2024-02-12','D-009','Flagged'),
('CAT745B222','745 Articulated','Articulated Truck','CAT','North America','2024-02-15','D-774','Active'),
('CAT320X555','320 Hex','Excavator','CAT','MARS','2024-02-20','D-112','Active'),
('CAT980M777','980M Loader','Loader','CAT','North America','2024-03-01','D-310','Retired'),
('COMPX9001','ZX900','Excavator','COMPETITOR','Europe','2024-03-10','D-220','Active');

-- ============================================================================
-- 3. CREATE AND POPULATE PAYMENTS TABLE
-- ============================================================================
CREATE OR REPLACE TABLE EQUIPMENT_DB.MACHINE_SALES_PINS.PAYMENTS (
    PINS_RAW      STRING,
    PAYMENT_ID    STRING,
    AMOUNT        FLOAT,
    PAYMENT_DATE  DATE
);

INSERT INTO EQUIPMENT_DB.MACHINE_SALES_PINS.PAYMENTS (PINS_RAW, PAYMENT_ID, AMOUNT, PAYMENT_DATE) VALUES
('CAT320X101', 'PAY-001', 250000, '2024-01-15'),
('CAT320X101', 'PAY-002', 250000, '2024-01-18'),
('CAT420B301', 'PAY-003', 120000, '2024-02-01'),
('JD450K992', 'PAY-004', 180000, '2024-02-10'),
('CAT745B222', 'PAY-005', 350000, '2024-02-15'),
('CAT320X555', 'PAY-006', 250000, '2024-02-20'),
('CAT980M777', 'PAY-007', 420000, '2024-03-01'),
('COMPX9001', 'PAY-008', 290000, '2024-03-10');

-- ============================================================================
-- 4. STANDARDIZED REGION + BRAND VIEW
-- ============================================================================
CREATE OR REPLACE VIEW EQUIPMENT_DB.MACHINE_SALES_PINS.V_MACHINES_STD AS
SELECT
    PINS,
    MODEL,
    PRODUCT_FAMILY,
    BRAND,
    CASE
        WHEN REGION = 'North America'   THEN 'NAM'
        WHEN REGION = 'South America'   THEN 'LATAM'
        WHEN REGION = 'Europe'          THEN 'EMEA'
        WHEN REGION = 'Asia Pacific'    THEN 'APAC'
        ELSE REGION
    END AS REGION_STD,
    REGION       AS REGION_RAW,
    SALE_DATE,
    DEALER_ID,
    STATUS,
    CASE
        WHEN BRAND = 'CAT' THEN 'CAT'
        ELSE 'NON_CAT'
    END AS BRAND_CLASS
FROM EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES;

-- ============================================================================
-- 5. CLEAN SALES VIEW (CAT ONLY, FILTERED ISSUES OUT)
-- ============================================================================
CREATE OR REPLACE VIEW EQUIPMENT_DB.MACHINE_SALES_PINS.V_CAT_SALES_CLEAN AS
SELECT 
    COALESCE(M.PINS, 'UNASSIGNED') AS "PINS ID",
    M.MODEL                        AS "Machine Model",
    M.PRODUCT_FAMILY               AS "Product Family",
    M.BRAND                        AS "Brand",
    M.REGION                       AS "Sales Region",
    M.SALE_DATE                    AS "Date of Sale",
    M.STATUS                       AS "Asset Status",
    P.AMOUNT                       AS "Sale Amount",
    P.PAYMENT_ID                   AS "Payment Reference"
FROM EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES M
LEFT JOIN EQUIPMENT_DB.MACHINE_SALES_PINS.PAYMENTS P
    ON M.PINS = P.PINS_RAW
WHERE
      M.BRAND = 'CAT'
  AND M.REGION != 'MARS'
  AND M.MODEL  != 'UNKNOWN';

-- ============================================================================
-- 6. DATA QUALITY ISSUE CLASSIFICATION VIEW
-- ============================================================================
CREATE OR REPLACE VIEW EQUIPMENT_DB.MACHINE_SALES_PINS.V_DATA_QUALITY_ISSUES AS
SELECT
    M.*,
    CASE
        WHEN PINS IS NULL      THEN 'MISSING_PIN'
        WHEN REGION = 'MARS'   THEN 'INVALID_REGION'
        WHEN MODEL = 'UNKNOWN' THEN 'UNKNOWN_MODEL'
        ELSE 'OK'
    END AS PRIMARY_ISSUE,
    CASE
        WHEN PINS IS NULL    THEN 1 ELSE 0 END AS IS_MISSING_PIN,
    CASE
        WHEN REGION = 'MARS' THEN 1 ELSE 0 END AS IS_INVALID_REGION,
    CASE
        WHEN MODEL = 'UNKNOWN' THEN 1 ELSE 0 END AS IS_UNKNOWN_MODEL
FROM EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES M
WHERE PINS IS NULL
   OR REGION = 'MARS'
   OR MODEL = 'UNKNOWN';

-- ============================================================================
-- 7. DUPLICATE PIN DETECTION VIEW
-- ============================================================================
CREATE OR REPLACE VIEW EQUIPMENT_DB.MACHINE_SALES_PINS.V_DUPLICATE_PINS AS
WITH PIN_COUNTS AS (
    SELECT
        PINS,
        COUNT(*) AS CNT
    FROM EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES
    WHERE PINS IS NOT NULL
    GROUP BY PINS
    HAVING COUNT(*) > 1
)
SELECT
    M.*,
    'DUPLICATE_PIN' AS ISSUE_TYPE,
    C.CNT           AS DUP_COUNT
FROM EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES M
JOIN PIN_COUNTS C
  ON M.PINS = C.PINS;

-- ============================================================================
-- 8. PAYMENT CONSISTENCY VIEW
-- ============================================================================
CREATE OR REPLACE VIEW EQUIPMENT_DB.MACHINE_SALES_PINS.V_PAYMENT_CONSISTENCY AS
SELECT
    'MACHINE_WITHOUT_PAYMENT' AS ISSUE_TYPE,
    M.PINS,
    M.MODEL,
    M.BRAND,
    M.REGION,
    M.SALE_DATE,
    NULL         AS PAYMENT_ID,
    NULL         AS AMOUNT
FROM EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES M
LEFT JOIN EQUIPMENT_DB.MACHINE_SALES_PINS.PAYMENTS P
  ON M.PINS = P.PINS_RAW
WHERE P.PAYMENT_ID IS NULL

UNION ALL

SELECT
    'PAYMENT_WITHOUT_MACHINE' AS ISSUE_TYPE,
    P.PINS_RAW AS PINS,
    NULL       AS MODEL,
    NULL       AS BRAND,
    NULL       AS REGION,
    NULL       AS SALE_DATE,
    P.PAYMENT_ID,
    P.AMOUNT
FROM EQUIPMENT_DB.MACHINE_SALES_PINS.PAYMENTS P
LEFT JOIN EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES M
  ON P.PINS_RAW = M.PINS
WHERE M.PINS IS NULL;

-- ============================================================================
-- 9. SUMMARY VIEW FOR BUSINESS STAKEHOLDERS
-- ============================================================================
CREATE OR REPLACE VIEW EQUIPMENT_DB.MACHINE_SALES_PINS.V_CAT_SALES_SUMMARY AS
SELECT
    "Sales Region",
    COUNT(*)                   AS MACHINE_COUNT,
    SUM("Sale Amount")         AS TOTAL_SALES,
    COUNT(DISTINCT "PINS ID")  AS DISTINCT_PINS
FROM EQUIPMENT_DB.MACHINE_SALES_PINS.V_CAT_SALES_CLEAN
GROUP BY "Sales Region"
ORDER BY "Sales Region";

-- ============================================================================
-- 10. QUICK CHECKS & WSA-STYLE AUDIT LENS
-- ============================================================================
SELECT * FROM EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES;
SELECT * FROM EQUIPMENT_DB.MACHINE_SALES_PINS.PAYMENTS;
SELECT * FROM EQUIPMENT_DB.MACHINE_SALES_PINS.V_CAT_SALES_CLEAN;
SELECT * FROM EQUIPMENT_DB.MACHINE_SALES_PINS.V_DATA_QUALITY_ISSUES;
SELECT * FROM EQUIPMENT_DB.MACHINE_SALES_PINS.V_DUPLICATE_PINS;
SELECT * FROM EQUIPMENT_DB.MACHINE_SALES_PINS.V_PAYMENT_CONSISTENCY;
SELECT * FROM EQUIPMENT_DB.MACHINE_SALES_PINS.V_CAT_SALES_SUMMARY;

SELECT 
    M.MODEL      AS Machine_Family,
    M.PINS       AS Validated_PINS,
    P.PINS_RAW   AS Unreconciled_Source_Data,
    P.AMOUNT     AS Audit_Value_USD,
    P.PAYMENT_DATE AS WSA_Reporting_Date
FROM EQUIPMENT_DB.MACHINE_SALES_PINS.MACHINES M
LEFT JOIN EQUIPMENT_DB.MACHINE_SALES_PINS.PAYMENTS P
    ON M.PINS = P.PINS_RAW;
