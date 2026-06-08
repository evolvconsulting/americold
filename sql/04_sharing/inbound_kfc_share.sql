-- ============================================================
-- INBOUND KFC SHARE
-- Create Database from KFC's Shared Data
-- ============================================================
-- Run as: AMERICOLD_SHARE_ADMIN_ROLE (needs IMPORT SHARE privilege)

USE ROLE AMERICOLD_SHARE_ADMIN_ROLE;

-- View available inbound shares
SHOW SHARES;

-- Create database from KFC's share
-- TODO: Replace <KFC_ACCOUNT_LOCATOR> and <SHARE_NAME> with actual values
CREATE DATABASE IF NOT EXISTS KFC_SHARED_DB
    FROM SHARE <KFC_ACCOUNT_LOCATOR>.<SHARE_NAME>
    COMMENT = 'Zero-copy data share from KFC - supply chain data';

-- Verify access
SHOW SCHEMAS IN DATABASE KFC_SHARED_DB;
-- SHOW TABLES IN SCHEMA KFC_SHARED_DB.<SCHEMA_NAME>;

-- Grant access to transform role (for Blue Yonder app to read)
GRANT USAGE ON DATABASE KFC_SHARED_DB TO ROLE AMERICOLD_TRANSFORM_ROLE;
-- GRANT USAGE ON SCHEMA KFC_SHARED_DB.<SCHEMA_NAME> TO ROLE AMERICOLD_TRANSFORM_ROLE;
-- GRANT SELECT ON ALL TABLES IN SCHEMA KFC_SHARED_DB.<SCHEMA_NAME> TO ROLE AMERICOLD_TRANSFORM_ROLE;

-- Validation queries
-- SELECT COUNT(*) FROM KFC_SHARED_DB.<SCHEMA_NAME>.<TABLE_NAME>;
-- SELECT * FROM KFC_SHARED_DB.<SCHEMA_NAME>.<TABLE_NAME> LIMIT 10;
