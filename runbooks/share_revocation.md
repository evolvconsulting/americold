# Runbook: Share Revocation

## When to Use
- Security incident requiring immediate data access removal
- Business relationship ended with Blue Yonder
- Data exposed that shouldn't be in the share
- Compliance/legal request to stop sharing

## Emergency: Immediate Revocation

### Revoke Blue Yonder's Access (< 30 seconds)

```sql
USE ROLE AMERICOLD_SHARE_ADMIN_ROLE;

-- Option A: Remove consumer account (they lose access immediately)
ALTER SHARE AMERICOLD_TO_BLUEYONDER REMOVE ACCOUNTS = <BLUE_YONDER_ACCOUNT_LOCATOR>;

-- Option B: Drop the share entirely (nuclear option)
-- DROP SHARE AMERICOLD_TO_BLUEYONDER;
```

**Blue Yonder impact:** Their database created from this share becomes immediately inaccessible. Any queries against it will fail.

### Revoke KFC's Inbound Share (if needed)

```sql
-- Drop our database from their share (we lose access)
DROP DATABASE KFC_SHARED_DB;
```

**Our impact:** Blue Yonder app will fail on next run (missing KFC data). Transform pipeline unaffected.

## Controlled Revocation (Planned)

### Step 1: Notify Partners

Before revoking:
- [ ] Notify Blue Yonder (business team) with effective date
- [ ] Notify KFC if dropping their inbound share
- [ ] Document reason in change log

### Step 2: Verify No Downstream Dependencies

```sql
-- Check if anything else depends on the share view
SELECT *
FROM SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY
WHERE BASE_OBJECTS_ACCESSED LIKE '%VW_BLUE_YONDER_FEED%'
AND QUERY_START_TIME > DATEADD(DAY, -30, CURRENT_TIMESTAMP())
ORDER BY QUERY_START_TIME DESC;
```

### Step 3: Execute Revocation

```sql
-- Remove consumer
ALTER SHARE AMERICOLD_TO_BLUEYONDER REMOVE ACCOUNTS = <BLUE_YONDER_ACCOUNT_LOCATOR>;

-- Optionally drop the share and view
-- DROP SHARE AMERICOLD_TO_BLUEYONDER;
-- DROP VIEW AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED;
```

### Step 4: Clean Up RBAC

```sql
-- If share admin role is no longer needed
-- REVOKE ROLE AMERICOLD_SHARE_ADMIN_ROLE FROM USER <USERNAME>;
```

## Re-Enabling a Share

To restore access after revocation:

```sql
-- Re-add consumer
ALTER SHARE AMERICOLD_TO_BLUEYONDER ADD ACCOUNTS = <BLUE_YONDER_ACCOUNT_LOCATOR>;

-- Blue Yonder must recreate their database from share on their end:
-- CREATE DATABASE <NAME> FROM SHARE <AMERICOLD_LOCATOR>.AMERICOLD_TO_BLUEYONDER;
```

## Audit Trail

After any revocation, log it:

| Date | Action | Reason | Authorized By | Executed By |
|------|--------|--------|---------------|-------------|
| | | | | |
