-- ============================================================
-- RETENTION CONFIGURATION
-- Time Travel and Data Retention Settings
-- ============================================================
-- Run as: SYSADMIN or table owner role

-- Raw layer: 14 days (enough to recover from bad loads)
ALTER TABLE AMERICOLD_DB.RAW.ITEM_MASTER SET DATA_RETENTION_TIME_IN_DAYS = 14;

-- Curated layer: 90 days (supports monthly reporting cycles + audit)
ALTER TABLE AMERICOLD_DB.CURATED.ITEM_MASTER SET DATA_RETENTION_TIME_IN_DAYS = 90;

-- Mapped output: 90 days (matches curated)
ALTER TABLE AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED SET DATA_RETENTION_TIME_IN_DAYS = 90;

-- Verify settings
SHOW TABLES LIKE 'ITEM_MASTER' IN SCHEMA AMERICOLD_DB.RAW;
SHOW TABLES LIKE 'ITEM_MASTER' IN SCHEMA AMERICOLD_DB.CURATED;
SHOW TABLES LIKE 'KFC_ITEM_MAPPED' IN SCHEMA AMERICOLD_DB.CURATED;
