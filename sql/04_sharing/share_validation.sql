-- ============================================================
-- SHARE VALIDATION QUERIES
-- Verify inbound and outbound shares are working
-- ============================================================

-- ==============================
-- INBOUND: KFC Share Validation
-- ==============================
USE ROLE AMERICOLD_SHARE_ADMIN_ROLE;

-- Check share is accessible
SHOW SHARES;

-- Row counts
SELECT COUNT(*) AS kfc_row_count FROM KFC_SHARED_DB.<SCHEMA_NAME>.<TABLE_NAME>;

-- Sample data
SELECT * FROM KFC_SHARED_DB.<SCHEMA_NAME>.<TABLE_NAME> LIMIT 10;

-- Check freshness (if there's a timestamp column)
-- SELECT MAX(<TIMESTAMP_COL>) AS latest_record FROM KFC_SHARED_DB.<SCHEMA_NAME>.<TABLE_NAME>;

-- ==============================
-- OUTBOUND: Blue Yonder Share Validation
-- ==============================

-- Verify share metadata
DESCRIBE SHARE AMERICOLD_TO_BLUEYONDER;

-- Check what's in the secure view
SELECT COUNT(*) AS outbound_row_count FROM AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED;
SELECT * FROM AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED LIMIT 10;

-- Verify no sensitive columns are exposed
DESCRIBE VIEW AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED;

-- Check share usage (after Blue Yonder starts querying)
-- SELECT *
-- FROM SNOWFLAKE.DATA_SHARING_USAGE.LISTING_ACCESS_HISTORY
-- WHERE LISTING_GLOBAL_NAME = 'AMERICOLD_TO_BLUEYONDER'
-- ORDER BY QUERY_DATE DESC
-- LIMIT 20;
