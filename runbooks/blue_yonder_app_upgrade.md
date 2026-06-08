# Runbook: Blue Yonder Native App Upgrade

## When This Applies
- Blue Yonder publishes a new version of their Native App on Marketplace
- Snowflake notifies of available app update
- Bug fix or feature needed from newer version

## Pre-Upgrade Checklist

- [ ] Review Blue Yonder release notes for breaking changes
- [ ] Confirm current field mapping configuration is documented
- [ ] Verify backup of current output data exists (Time Travel)
- [ ] Schedule maintenance window (pipeline will be paused)
- [ ] Notify Blue Yonder / Americold ops team

## Procedure

### Step 1: Document Current State

```sql
-- Record current output row count
SELECT COUNT(*) FROM AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED;

-- Record sample output for comparison
CREATE TABLE AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED_PRE_UPGRADE AS
SELECT * FROM AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED
LIMIT 1000;
```

### Step 2: Pause Downstream Pipeline

```sql
ALTER TASK AMERICOLD_DB.CURATED.TRANSFORM_ITEM_MASTER SUSPEND;
```

### Step 3: Upgrade the App

In Snowsight:
1. Navigate to **Data Products → Apps**
2. Find **Blue Yonder** app
3. Click **Upgrade** (if available)
4. Review and accept new permissions (if any)

Or via SQL:
```sql
-- Check current version
SHOW APPLICATIONS LIKE 'BLUE_YONDER%';

-- Upgrade (syntax depends on app)
-- ALTER APPLICATION <APP_NAME> UPGRADE;
```

### Step 4: Verify App Functions

```sql
-- Test that the app can still access input data
-- (Specific commands depend on Blue Yonder app interface)
-- CALL BLUE_YONDER_APP.PUBLIC.CHECK_STATUS();
```

### Step 5: Re-Run Mapping

```sql
-- Trigger a re-map with the upgraded app
-- (Specific commands depend on Blue Yonder app interface)
-- CALL BLUE_YONDER_APP.PUBLIC.RUN_MAPPING();
```

### Step 6: Validate Output

```sql
-- Compare post-upgrade output to pre-upgrade
SELECT
    'PRE' AS version, COUNT(*) AS rows
FROM AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED_PRE_UPGRADE
UNION ALL
SELECT 'POST', COUNT(*)
FROM AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED;

-- Check for differences in a sample
-- (Column comparison depends on actual schema)
```

### Step 7: Resume Pipeline

```sql
ALTER TASK AMERICOLD_DB.CURATED.TRANSFORM_ITEM_MASTER RESUME;
```

### Step 8: Clean Up

```sql
-- Remove pre-upgrade backup after confirming stability (wait 48 hrs)
-- DROP TABLE AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED_PRE_UPGRADE;
```

## Rollback

If the upgrade breaks the mapping:

```sql
-- Restore previous output from Time Travel
CREATE OR REPLACE TABLE AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED
    CLONE AMERICOLD_DB.CURATED.KFC_ITEM_MAPPED
    AT (TIMESTAMP => '<TIMESTAMP_BEFORE_UPGRADE>');
```

Then contact Blue Yonder support to rollback the app version or fix the mapping.

## Version History

| Date | Version | Changes | Issues |
|------|---------|---------|--------|
| | | | |
