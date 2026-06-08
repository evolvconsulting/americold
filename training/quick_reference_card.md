# Quick Reference Card

> Print this. Tape it to your monitor.

---

## Daily Check (2 minutes)

```sql
-- 1. Did today's file load?
SELECT FILE_NAME, ROW_COUNT, LAST_LOAD_TIME
FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'AMERICOLD_DB.RAW.ITEM_MASTER',
    START_TIME => DATEADD(HOUR, -24, CURRENT_TIMESTAMP())))
ORDER BY LAST_LOAD_TIME DESC LIMIT 5;

-- 2. Is the transform task running?
SELECT NAME, STATE, SCHEDULED_TIME, COMPLETED_TIME
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
    TASK_NAME => 'TRANSFORM_ITEM_MASTER',
    SCHEDULED_TIME_RANGE_START => DATEADD(HOUR, -24, CURRENT_TIMESTAMP())))
ORDER BY SCHEDULED_TIME DESC LIMIT 5;

-- 3. Row counts look normal?
SELECT 'RAW' AS layer, COUNT(*) FROM AMERICOLD_DB.RAW.ITEM_MASTER
UNION ALL SELECT 'CURATED', COUNT(*) FROM AMERICOLD_DB.CURATED.ITEM_MASTER
UNION ALL SELECT 'OUTBOUND', COUNT(*) FROM AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED;
```

---

## Common Fixes

| Problem | Fix |
|---------|-----|
| Snowpipe stopped | `ALTER PIPE ITEM_MASTER_PIPE SET PIPE_EXECUTION_PAUSED = FALSE;` |
| Task suspended | `ALTER TASK TRANSFORM_ITEM_MASTER RESUME;` |
| Need to reload a file | `ALTER PIPE ITEM_MASTER_PIPE REFRESH PREFIX='path/to/file';` |
| Check pipe status | `SELECT SYSTEM$PIPE_STATUS('AMERICOLD_DB.RAW.ITEM_MASTER_PIPE');` |

---

## Key Objects

| Object | Location | Purpose |
|--------|----------|---------|
| Raw Table | `AMERICOLD_DB.RAW.ITEM_MASTER` | Landing zone from Snowpipe |
| Curated Table | `AMERICOLD_DB.CURATED.ITEM_MASTER` | Cleaned data |
| Mapped Table | `AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED` | Blue Yonder app output |
| Outbound View | `AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED` | What Blue Yonder sees |
| KFC Data | `KFC_SHARED_DB` | Inbound from KFC |
| Snowpipe | `AMERICOLD_DB.RAW.ITEM_MASTER_PIPE` | Auto-ingest from S3 |
| Transform Task | `AMERICOLD_DB.CURATED.TRANSFORM_ITEM_MASTER` | 15-min transform |
| Warehouse | `AMERICOLD_PIPELINE_WH` | XS, auto-suspend 60s |

---

## Escalation Path

| Severity | Who | When |
|----------|-----|------|
| Low (file delayed < 4 hrs) | Check yourself first | Wait + monitor |
| Medium (file missing > 4 hrs) | Americold IT (Oracle team) | Oracle export is their responsibility |
| High (pipeline broken) | Contact our support team | During 30-day support window |
| Critical (data breach / wrong data shared) | Revoke share immediately | See [share_revocation.md](../runbooks/share_revocation.md) |

---

## Roles You'll Use

| Task | Role to Use |
|------|------------|
| Check pipeline / task status | `AMERICOLD_TRANSFORM_ROLE` |
| Manage shares | `AMERICOLD_SHARE_ADMIN_ROLE` |
| Check Snowpipe | `AMERICOLD_INGEST_ROLE` |
| Resource monitors / alerts | `ACCOUNTADMIN` |
