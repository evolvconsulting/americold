-- ============================================================
-- PIPELINE HEALTH ALERTS
-- Americold Snowflake Pipeline Monitoring
-- ============================================================
-- Run as: ACCOUNTADMIN (alerts require EXECUTE ALERT privilege)

-- Alert 1: Snowpipe has not loaded any files in the last 2 hours
CREATE OR REPLACE ALERT ALERT_SNOWPIPE_NO_FILES
    WAREHOUSE = AMERICOLD_PIPELINE_WH
    SCHEDULE = '60 MINUTE'
    IF (EXISTS (
        SELECT 1
        FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
            TABLE_NAME => 'AMERICOLD_DB.RAW.ITEM_MASTER',
            START_TIME => DATEADD(HOUR, -2, CURRENT_TIMESTAMP())
        ))
        HAVING COUNT(*) = 0
    ))
    THEN
        CALL SYSTEM$SEND_EMAIL(
            'AMERICOLD_ALERTS',  -- TODO: Create notification integration
            '<ALERT_EMAIL>',     -- TODO: Replace with ops team email
            'ALERT: Snowpipe - No files loaded in 2 hours',
            'The ITEM_MASTER_PIPE has not ingested any files in the last 2 hours. Check S3 bucket and Oracle export job.'
        );

ALTER ALERT ALERT_SNOWPIPE_NO_FILES RESUME;

-- Alert 2: Daily file not received by SLA time (e.g., 8 AM UTC)
CREATE OR REPLACE ALERT ALERT_DAILY_FILE_MISSING
    WAREHOUSE = AMERICOLD_PIPELINE_WH
    SCHEDULE = 'USING CRON 0 8 * * * UTC'  -- Check at 8 AM UTC daily
    IF (EXISTS (
        SELECT 1
        FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
            TABLE_NAME => 'AMERICOLD_DB.RAW.ITEM_MASTER',
            START_TIME => DATEADD(HOUR, -24, CURRENT_TIMESTAMP())
        ))
        HAVING COUNT(*) = 0
    ))
    THEN
        CALL SYSTEM$SEND_EMAIL(
            'AMERICOLD_ALERTS',
            '<ALERT_EMAIL>',
            'ALERT: Daily Item Master file not received',
            'No Item Master file has been loaded in the last 24 hours. Expected daily by 8 AM UTC. Check Oracle export schedule.'
        );

ALTER ALERT ALERT_DAILY_FILE_MISSING RESUME;

-- Alert 3: Row count drops below threshold (potential bad file)
CREATE OR REPLACE ALERT ALERT_ROW_COUNT_LOW
    WAREHOUSE = AMERICOLD_PIPELINE_WH
    SCHEDULE = '60 MINUTE'
    IF (EXISTS (
        SELECT 1
        FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
            TABLE_NAME => 'AMERICOLD_DB.RAW.ITEM_MASTER',
            START_TIME => DATEADD(HOUR, -1, CURRENT_TIMESTAMP())
        ))
        WHERE ROW_COUNT < 100  -- TODO: Set appropriate threshold based on expected volume
    ))
    THEN
        CALL SYSTEM$SEND_EMAIL(
            'AMERICOLD_ALERTS',
            '<ALERT_EMAIL>',
            'ALERT: Item Master file has unusually low row count',
            'A recently loaded file has fewer than 100 rows. This may indicate a truncated or corrupted export. Check source system.'
        );

ALTER ALERT ALERT_ROW_COUNT_LOW RESUME;
