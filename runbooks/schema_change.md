# Runbook: Oracle Schema Change

## When This Applies
- Oracle team adds/removes/renames columns in the Item Master table
- Date format changes
- Data type changes (e.g., VARCHAR to NUMBER)
- Delimiter or encoding changes in CSV export

## Impact Assessment

| Change Type | Impact | Severity |
|------------|--------|----------|
| New column added (at end) | Low — Snowpipe ignores extra columns if `ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE` | Low |
| Column removed | High — Snowpipe fails on column count mismatch | High |
| Column renamed | None — CSV is positional, not named | None |
| Column reordered | High — Data loads into wrong columns silently | Critical |
| Data type change | Medium — May cause load errors or silent truncation | Medium |
| Date format change | High — Dates parse incorrectly or fail | High |

## Procedure

### Step 1: Get the New Schema

Obtain from Americold IT:
- Updated column list (in order)
- New data types
- Sample file with new format

### Step 2: Pause the Pipeline

```sql
-- Pause Snowpipe (stop ingesting files with old format)
ALTER PIPE AMERICOLD_DB.RAW.ITEM_MASTER_PIPE SET PIPE_EXECUTION_PAUSED = TRUE;

-- Pause transform task
ALTER TASK AMERICOLD_DB.CURATED.TRANSFORM_ITEM_MASTER SUSPEND;
```

### Step 3: Update File Format (if needed)

```sql
-- Only if delimiter, encoding, date format, etc. changed
ALTER FILE FORMAT AMERICOLD_DB.RAW.ITEM_MASTER_CSV_FORMAT
    SET DATE_FORMAT = 'MM/DD/YYYY';  -- example
```

### Step 4: Update Raw Table

```sql
-- Add new columns
ALTER TABLE AMERICOLD_DB.RAW.ITEM_MASTER ADD COLUMN NEW_COLUMN_NAME VARCHAR;

-- Remove deprecated columns (optional - can leave nullable)
-- ALTER TABLE AMERICOLD_DB.RAW.ITEM_MASTER DROP COLUMN OLD_COLUMN;
```

### Step 5: Update Snowpipe COPY Statement

```sql
-- Recreate pipe with updated column mapping
CREATE OR REPLACE PIPE AMERICOLD_DB.RAW.ITEM_MASTER_PIPE
    AUTO_INGEST = TRUE
AS
COPY INTO ITEM_MASTER (...)
FROM (SELECT ... FROM @ITEM_MASTER_STAGE)
FILE_FORMAT = (FORMAT_NAME = 'ITEM_MASTER_CSV_FORMAT');
```

### Step 6: Update Transform Task

```sql
-- Update the MERGE statement to handle new/changed columns
CREATE OR REPLACE TASK AMERICOLD_DB.CURATED.TRANSFORM_ITEM_MASTER
    ...
AS
MERGE INTO ... ;
```

### Step 7: Update Curated Table

```sql
ALTER TABLE AMERICOLD_DB.CURATED.ITEM_MASTER ADD COLUMN NEW_COLUMN_NAME VARCHAR;
```

### Step 8: Update Secure View (if new column should be shared)

```sql
CREATE OR REPLACE SECURE VIEW AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED AS
SELECT ... , NEW_COLUMN_NAME
FROM AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED;
```

### Step 9: Test with Sample File

```sql
-- Load a test file manually
COPY INTO AMERICOLD_DB.RAW.ITEM_MASTER
FROM @ITEM_MASTER_STAGE/test_new_format.csv
FILE_FORMAT = ITEM_MASTER_CSV_FORMAT
ON_ERROR = 'ABORT_STATEMENT';

-- Verify data looks correct
SELECT * FROM AMERICOLD_DB.RAW.ITEM_MASTER
WHERE _SOURCE_FILE LIKE '%test_new_format%';
```

### Step 10: Resume Pipeline

```sql
-- Resume pipe
ALTER PIPE AMERICOLD_DB.RAW.ITEM_MASTER_PIPE SET PIPE_EXECUTION_PAUSED = FALSE;

-- Resume task
ALTER TASK AMERICOLD_DB.CURATED.TRANSFORM_ITEM_MASTER RESUME;
```

### Step 11: Verify End-to-End

- [ ] New file loads successfully
- [ ] Transform task processes new rows
- [ ] Curated table has correct values
- [ ] Outbound view returns expected data
- [ ] No alerts firing

## Communication

| Notify | When | Channel |
|--------|------|---------|
| Blue Yonder | If shared view columns change | Email + meeting |
| Internal team | Before starting changes | Slack |
| Americold ops | After changes complete | Email with updated quick-ref |
