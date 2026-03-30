CREATE OR REPLACE VIEW V_CAT_SALES_PORTFOLIO AS
SELECT 
    PINS AS "PINS ID",
    MODEL AS "Machine Model",
    PRODUCT_FAMILY AS "Product Family",
    BRAND AS "Brand",
    -- This handles that "MARS" error we saw in the 1118 file
    CASE 
        WHEN REGION = 'MARS' THEN 'Unknown' 
        WHEN REGION IS NULL THEN 'Unassigned'
        ELSE REGION 
    END AS "Sales Region",
    SALE_DATE AS "Date of Sale",
    STATUS AS "Asset Status"
FROM EQUIPMENT_DB.MACHINE_SALES_PINS.CAT_SALES_TABLE; -- Ensure this matches your table name!