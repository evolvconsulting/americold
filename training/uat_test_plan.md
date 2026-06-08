# UAT Test Plan

## Overview

This test plan validates the full Americold → KFC → Blue Yonder pipeline before go-live. Tests are designed so the Americold team can re-run them independently.

---

## Test Scenarios

### Scenario 1: Happy Path - Normal Daily Load

| Step | Action | Expected Result | Pass/Fail |
|------|--------|-----------------|-----------|
| 1.1 | Upload sample CSV to S3 stage path | File appears in `LIST @ITEM_MASTER_STAGE` | |
| 1.2 | Wait 2-3 minutes | Snowpipe auto-ingests file | |
| 1.3 | Query `AMERICOLD_DB.RAW.ITEM_MASTER` | New rows appear with correct `_SOURCE_FILE` | |
| 1.4 | Wait for transform task (up to 15 min) | `AMERICOLD_DB.CURATED.ITEM_MASTER` has cleaned data | |
| 1.5 | Verify outbound view | `SELECT * FROM AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED` returns expected rows | |
| 1.6 | Query from Blue Yonder account | BY can SELECT from their shared database | |

### Scenario 2: File Not Arriving

| Step | Action | Expected Result | Pass/Fail |
|------|--------|-----------------|-----------|
| 2.1 | Do NOT upload a file for 24 hours | | |
| 2.2 | Wait for alert schedule | `ALERT_DAILY_FILE_MISSING` fires | |
| 2.3 | Check email/notification | Alert email received by ops team | |
| 2.4 | Upload file manually | Pipeline resumes normally | |

### Scenario 3: Bad Data in CSV

| Step | Action | Expected Result | Pass/Fail |
|------|--------|-----------------|-----------|
| 3.1 | Upload CSV with invalid date format in one row | | |
| 3.2 | Check `COPY_HISTORY` | File loads with `ON_ERROR=SKIP_FILE` or partial load | |
| 3.3 | Check for error notification | Bad file is logged / alerted | |
| 3.4 | Re-upload corrected file | Data loads successfully on retry | |

### Scenario 4: Row Count Below Threshold

| Step | Action | Expected Result | Pass/Fail |
|------|--------|-----------------|-----------|
| 4.1 | Upload CSV with only 5 rows | File loads | |
| 4.2 | Wait for alert | `ALERT_ROW_COUNT_LOW` fires | |
| 4.3 | Verify alert content | Message indicates low row count | |

### Scenario 5: KFC Share Access

| Step | Action | Expected Result | Pass/Fail |
|------|--------|-----------------|-----------|
| 5.1 | Query KFC shared database | Data is accessible, current | |
| 5.2 | Check data freshness | Records are from expected date range | |
| 5.3 | Verify transform role can read | `AMERICOLD_TRANSFORM_ROLE` has SELECT access | |

### Scenario 6: Blue Yonder Outbound Share

| Step | Action | Expected Result | Pass/Fail |
|------|--------|-----------------|-----------|
| 6.1 | Describe the share | All expected objects present | |
| 6.2 | Verify secure view columns | No sensitive columns (UNIT_COST, SUPPLIER_ID) exposed | |
| 6.3 | Blue Yonder queries the view | Returns correct data, no errors | |
| 6.4 | Verify row filtering | Only ACTIVE_FLAG = TRUE records appear | |

### Scenario 7: Schema Change (Dry Run)

| Step | Action | Expected Result | Pass/Fail |
|------|--------|-----------------|-----------|
| 7.1 | Pause pipe and task | Both suspend successfully | |
| 7.2 | Add a new column to raw table | DDL succeeds | |
| 7.3 | Resume pipe and task | Both resume without error | |
| 7.4 | Upload file with extra column | Loads successfully, new column populated | |

### Scenario 8: Share Revocation (Dry Run)

| Step | Action | Expected Result | Pass/Fail |
|------|--------|-----------------|-----------|
| 8.1 | Remove BY from share | `ALTER SHARE ... REMOVE ACCOUNTS` succeeds | |
| 8.2 | Query from BY account | Access denied / database inaccessible | |
| 8.3 | Re-add BY to share | Access restored within minutes | |
| 8.4 | Query from BY account | Data accessible again | |

---

## Sign-Off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| Americold Ops | | | |
| Americold IT | | | |
| Solution Architect | | | |
| Data Engineer | | | |
| Client Partner | | | |

---

## Test Environment Details

| Item | Value |
|------|-------|
| Snowflake Account | |
| Warehouse | AMERICOLD_PIPELINE_WH |
| Database | AMERICOLD_DB |
| KFC Share DB | KFC_SHARED_DB |
| Test File Location | |
| Blue Yonder Test Account | |
