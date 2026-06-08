# Admin Training: Pipeline Operations

## Training Objectives

After this session, you will be able to:
- Monitor the daily pipeline health
- Identify and diagnose common issues
- Restart failed components
- Interpret alerts and take action
- Know when to escalate

---

## Module 1: Understanding the Pipeline

### Components (in order of data flow)

1. **S3 Bucket** → where Oracle drops the CSV daily
2. **Snowpipe** → auto-detects new files, loads to raw table
3. **Stream** → tracks new rows in raw table
4. **Task** → every 15 min, cleans and merges into curated table
5. **Blue Yonder App** → joins KFC data + curated Item Master
6. **Secure View** → exposes mapped output to Blue Yonder share

### What Can Go Wrong

| Component | Failure Mode | How You'll Know |
|-----------|-------------|-----------------|
| Oracle Export | Doesn't run | No file in S3 → alert fires |
| S3/Cloud Storage | Permissions change | Snowpipe can't read files |
| Snowpipe | Paused or errored | No new rows in raw table |
| Task | Suspended or failed | Curated table stale |
| Blue Yonder App | Mapping error | Mapped table has NULLs/errors |
| Share | Consumer removed | Blue Yonder can't query |

---

## Module 2: Monitoring Commands

### Check Snowpipe

```sql
-- Is the pipe running?
SELECT SYSTEM$PIPE_STATUS('AMERICOLD_DB.RAW.ITEM_MASTER_PIPE');

-- What's the load history?
SELECT * FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'AMERICOLD_DB.RAW.ITEM_MASTER',
    START_TIME => DATEADD(DAY, -7, CURRENT_TIMESTAMP())
)) ORDER BY LAST_LOAD_TIME DESC;
```

### Check Task

```sql
-- Task execution history
SELECT NAME, STATE, SCHEDULED_TIME, COMPLETED_TIME, ERROR_MESSAGE
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
    TASK_NAME => 'TRANSFORM_ITEM_MASTER',
    SCHEDULED_TIME_RANGE_START => DATEADD(DAY, -7, CURRENT_TIMESTAMP())
)) ORDER BY SCHEDULED_TIME DESC LIMIT 20;
```

### Check Alerts

```sql
-- Alert history (what fired and when)
SELECT *
FROM TABLE(INFORMATION_SCHEMA.ALERT_HISTORY(
    SCHEDULED_TIME_RANGE_START => DATEADD(DAY, -7, CURRENT_TIMESTAMP())
)) ORDER BY SCHEDULED_TIME DESC;
```

---

## Module 3: Common Fixes

### Restart Snowpipe

```sql
-- Resume if paused
ALTER PIPE AMERICOLD_DB.RAW.ITEM_MASTER_PIPE SET PIPE_EXECUTION_PAUSED = FALSE;

-- Force refresh (re-check for files)
ALTER PIPE AMERICOLD_DB.RAW.ITEM_MASTER_PIPE REFRESH;
```

### Restart Transform Task

```sql
ALTER TASK AMERICOLD_DB.CURATED.TRANSFORM_ITEM_MASTER RESUME;
```

### Reload a Specific File

```sql
-- If a file needs re-ingesting (e.g., was fixed and re-uploaded)
ALTER PIPE AMERICOLD_DB.RAW.ITEM_MASTER_PIPE REFRESH
    PREFIX = 'item_master/2025-01-15_export.csv';
```

---

## Module 4: When to Escalate

| Situation | Action | Who |
|-----------|--------|-----|
| File missing > 4 hours | Check with IT first | Americold IT |
| Snowpipe error you can't fix | Contact support | Our team (30-day window) |
| Task keeps failing | Check error message, contact support if unclear | Our team |
| Blue Yonder can't access share | Verify share exists, check account locator | Our team |
| Unexpected credit usage | Check resource monitor, suspend warehouse | ACCOUNTADMIN |

---

## Exercises (Hands-On)

1. Run the daily health check queries from the [Quick Reference Card](quick_reference_card.md)
2. Intentionally pause the transform task, then resume it
3. Check the Snowpipe status
4. Review the last 7 days of task history
5. Locate an alert in the alert history

---

## Resources

- [Quick Reference Card](quick_reference_card.md)
- [Daily Operations Runbook](../runbooks/daily_operations.md)
- [File Not Arriving Runbook](../runbooks/file_not_arriving.md)
- [Snowflake Docs: Snowpipe](https://docs.snowflake.com/en/user-guide/data-load-snowpipe)
- [Snowflake Docs: Tasks](https://docs.snowflake.com/en/user-guide/tasks-intro)
