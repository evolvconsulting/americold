-- ============================================================
-- OUTBOUND SHARE TO BLUE YONDER
-- Secure View + Share Creation
-- ============================================================
-- Run as: AMERICOLD_SHARE_ADMIN_ROLE

USE ROLE AMERICOLD_SHARE_ADMIN_ROLE;
USE WAREHOUSE AMERICOLD_PIPELINE_WH;

-- Step 1: Create the secure view (controls what Blue Yonder sees)
USE SCHEMA AMERICOLD_DB.SHARED;

CREATE OR REPLACE SECURE VIEW VW_BLUE_YONDER_FEED AS
SELECT
    -- TODO: Replace with actual columns from Blue Yonder app output
    ITEM_ID,
    ITEM_DESCRIPTION,
    CATEGORY,
    SUBCATEGORY,
    TEMPERATURE_ZONE,
    PACK_SIZE,
    WEIGHT_LBS,
    UNIT_OF_MEASURE,
    ACTIVE_FLAG,
    EFFECTIVE_DATE,
    EXPIRATION_DATE,
    LAST_MODIFIED
    -- NOTE: Excluding SUPPLIER_ID, SUPPLIER_NAME, UNIT_COST (sensitive)
FROM AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED  -- Output from Blue Yonder app
WHERE ACTIVE_FLAG = TRUE
COMMENT = 'Secure view shared to Blue Yonder - active mapped items only';

-- Step 2: Create the share
CREATE SHARE IF NOT EXISTS AMERICOLD_TO_BLUEYONDER
    COMMENT = 'Americold → Blue Yonder: Mapped KFC/Item Master supply chain data';

-- Step 3: Grant database + schema + view to share
GRANT USAGE ON DATABASE AMERICOLD_DB TO SHARE AMERICOLD_TO_BLUEYONDER;
GRANT USAGE ON SCHEMA AMERICOLD_DB.SHARED TO SHARE AMERICOLD_TO_BLUEYONDER;
GRANT SELECT ON VIEW AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED TO SHARE AMERICOLD_TO_BLUEYONDER;

-- Step 4: Add Blue Yonder as consumer
-- TODO: Replace with Blue Yonder's actual account locator
ALTER SHARE AMERICOLD_TO_BLUEYONDER ADD ACCOUNTS = <BLUE_YONDER_ACCOUNT_LOCATOR>;

-- Validation
SHOW SHARES LIKE 'AMERICOLD_TO_BLUEYONDER';
DESCRIBE SHARE AMERICOLD_TO_BLUEYONDER;
