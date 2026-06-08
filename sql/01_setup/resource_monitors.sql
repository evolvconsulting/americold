-- ============================================================
-- RESOURCE MONITORS
-- Americold Snowflake Pipeline - Cost Control
-- ============================================================
-- Run as: ACCOUNTADMIN

CREATE RESOURCE MONITOR IF NOT EXISTS AMERICOLD_PIPELINE_MONITOR
    WITH
        CREDIT_QUOTA = 10                    -- ~$30/month at list price (XS warehouse)
        FREQUENCY = MONTHLY
        START_TIMESTAMP = IMMEDIATELY
        TRIGGERS
            ON 80 PERCENT DO NOTIFY          -- Alert at 80%
            ON 100 PERCENT DO SUSPEND        -- Hard stop at 100%
            ON 100 PERCENT DO SUSPEND_IMMEDIATE;

-- Attach to warehouse
ALTER WAREHOUSE AMERICOLD_PIPELINE_WH SET RESOURCE_MONITOR = AMERICOLD_PIPELINE_MONITOR;
