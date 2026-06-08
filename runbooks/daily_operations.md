# Daily Operations Runbook

## Daily Health Check (5 minutes)

Run these queries each morning to confirm the pipeline is healthy:

### 1. Check Snowpipe Status

```sql
-- Did files load in the last 24 hours?
SELECT
    PIPE_NAME,
    FILE_NAME,
    ROW_COUNT,
    FIRST_ERROR_MESSAGE,
    LAST_LOAD_TIME
FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'AMERICOLD_DB.RAW.ITEM_MASTER',
    START_TIME => DATEADD(HOUR, -24, CURRENT_TIMESTAMP())
))
ORDER BY LAST_LOAD_TIME DESC;
```

**Expected:** At least 1 file loaded in last 24 hours. Row count should be >100.

### 2. Check Transform Task

```sql
-- Is the task running on schedule?
SELECT
    NAME,
    STATE,
    LAST_COMMITTED_ON,
    LAST_SUSPENDED_ON,
    ERROR_MESSAGE
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
    TASK_NAME => 'TRANSFORM_ITEM_MASTER',
    SCHEDULED_TIME_RANGE_START => DATEADD(HOUR, -24, CURRENT_TIMESTAMP())
))
ORDER BY SCHEDULED_TIME DESC
LIMIT 10;
```

**Expected:** Multiple successful runs. State = 'SUCCEEDED'. No error messages.

### 3. Check Row Counts

```sql
SELECT 'RAW' AS layer, COUNT(*) AS rows FROM AMERICOLD_DB.RAW.ITEM_MASTER
UNION ALL
SELECT 'CURATED', COUNT(*) FROM AMERICOLD_DB.CURATED.ITEM_MASTER
UNION ALL
SELECT 'MAPPED', COUNT(*) FROM AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED
UNION ALL
SELECT 'OUTBOUND VIEW', COUNT(*) FROM AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED;
```

**Expected:** Numbers should be relatively consistent. RAW >= CURATED >= OUTBOUND.

### 4. Check Warehouse Credit Usage

```sql
SELECT
    WAREHOUSE_NAME,
    SUM(CREDITS_USED) AS credits_today
FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE START_TIME >= CURRENT_DATE()
AND WAREHOUSE_NAME = 'AMERICOLD_PIPELINE_WH'
GROUP BY 1;
```

**Expected:** < 1 credit/day for this workload.

---

## Alerts to Monitor

| Alert | Fires When | Action |
|-------|-----------|--------|
| ALERT_SNOWPIPE_NO_FILES | No files in 2 hours | Check S3 bucket + Oracle export |
| ALERT_DAILY_FILE_MISSING | No file in 24 hours | Contact Americold IT |
| ALERT_ROW_COUNT_LOW | File < 100 rows | Check source file for truncation |
| Resource Monitor (80%) | Approaching credit limit | Investigate unexpected queries |

---

## Common Actions

### Manually Trigger a File Re-load

```sql
-- If a file needs to be re-processed
ALTER PIPE AMERICOLD_DB.RAW.ITEM_MASTER_PIPE REFRESH
    PREFIX = 'item_master/2025-01-15';  -- specify the file path
```

### Pause/Resume the Transform Task

```sql
-- Pause (for maintenance)
ALTER TASK AMERICOLD_DB.CURATED.TRANSFORM_ITEM_MASTER SUSPEND;

-- Resume
ALTER TASK AMERICOLD_DB.CURATED.TRANSFORM_ITEM_MASTER RESUME;
```

### Check Alert Status

```sql
SHOW ALERTS IN SCHEMA AMERICOLD_DB.MONITORING;
```
