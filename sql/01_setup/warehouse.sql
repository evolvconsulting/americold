-- ============================================================
-- WAREHOUSE SETUP
-- Americold Snowflake Pipeline
-- ============================================================
-- Run as: ACCOUNTADMIN or SYSADMIN

CREATE WAREHOUSE IF NOT EXISTS AMERICOLD_PIPELINE_WH
    WAREHOUSE_SIZE = 'X-SMALL'
    AUTO_SUSPEND = 60              -- Aggressive: suspend after 1 min idle
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    MIN_CLUSTER_COUNT = 1
    MAX_CLUSTER_COUNT = 1
    COMMENT = 'Americold KFC/Blue Yonder pipeline - transforms and queries';

-- For Snowpipe (serverless, no warehouse needed)
-- Snowpipe uses Snowflake-managed compute, no warehouse config required
