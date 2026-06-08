# Runbook: File Not Arriving

## Symptoms
- `ALERT_DAILY_FILE_MISSING` alert fires
- No new rows in `AMERICOLD_DB.RAW.ITEM_MASTER` for 24+ hours
- `COPY_HISTORY` shows no recent loads

## Diagnosis Steps

### Step 1: Check if File Exists in Cloud Storage

```sql
LIST @AMERICOLD_DB.RAW.ITEM_MASTER_STAGE;
```

**If files are present** → Problem is with Snowpipe (go to Step 2)
**If no files** → Problem is with Oracle export (go to Step 3)

### Step 2: Snowpipe Not Picking Up Files

```sql
-- Check pipe status
SELECT SYSTEM$PIPE_STATUS('AMERICOLD_DB.RAW.ITEM_MASTER_PIPE');
```

| Status | Action |
|--------|--------|
| `"executionState":"RUNNING"` | Pipe is active, check S3 event notification |
| `"executionState":"PAUSED"` | Pipe was paused → `ALTER PIPE ... RESUME` |
| Error in output | Check error message, may need to recreate pipe |

**Manual refresh (force Snowpipe to check for files):**
```sql
ALTER PIPE AMERICOLD_DB.RAW.ITEM_MASTER_PIPE REFRESH;
```

### Step 3: Oracle Export Not Running

This is an Americold-owned issue. Escalation steps:

1. Contact Americold IT team (see escalation contacts below)
2. Confirm their Oracle cron/scheduler job is running
3. Confirm the S3 bucket permissions haven't changed
4. Ask for a manual CSV export to unblock

### Step 4: Check for Load Errors

```sql
-- Files that failed to load
SELECT *
FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'AMERICOLD_DB.RAW.ITEM_MASTER',
    START_TIME => DATEADD(DAY, -3, CURRENT_TIMESTAMP())
))
WHERE STATUS = 'LOAD_FAILED'
ORDER BY LAST_LOAD_TIME DESC;
```

Common errors:
- **Column count mismatch** → Oracle schema changed (see [schema_change.md](schema_change.md))
- **Data type error** → Bad data in CSV (date format, numeric overflow)
- **File not found** → S3 permissions or path changed

## Escalation

| Level | Contact | When |
|-------|---------|------|
| L1 | Americold Ops Team | File missing > 2 hours past SLA |
| L2 | Americold IT (Oracle team) | Oracle export confirmed not running |
| L3 | Cloud Infrastructure Team | S3 bucket or IAM issue |

## Resolution Checklist

- [ ] Root cause identified
- [ ] File loaded successfully (verify in `COPY_HISTORY`)
- [ ] Row counts back to normal
- [ ] Alert cleared (next run shows no issue)
- [ ] Root cause documented for future reference
