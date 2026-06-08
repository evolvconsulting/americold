# Admin Training: Share Management

## Training Objectives

After this session, you will be able to:
- Understand how Snowflake data sharing works (zero-copy)
- Check the status of inbound and outbound shares
- Add/remove objects from an outbound share
- Add/remove consumer accounts
- Troubleshoot share access issues
- Revoke access in an emergency

---

## Module 1: How Sharing Works

### Key Concepts

- **Zero-copy:** No data is moved or duplicated. Consumers read directly from your storage.
- **Secure views:** The consumer only sees the view's output, never the underlying tables.
- **Real-time:** Changes to your data are immediately visible to consumers (no sync delay).
- **No cost to consumer:** They use their own warehouse to query, but pay no storage for shared data.

### Our Sharing Setup

| Direction | From | To | What's Shared |
|-----------|------|-----|---------------|
| Inbound | KFC | Us | Supply chain data (their tables → our `KFC_SHARED_DB`) |
| Outbound | Us | Blue Yonder | Mapped output (`VW_BLUE_YONDER_FEED` secure view) |

---

## Module 2: Checking Share Status

### Inbound (KFC)

```sql
USE ROLE AMERICOLD_SHARE_ADMIN_ROLE;

-- See all inbound shares
SHOW SHARES;

-- Check KFC shared database
SHOW DATABASES LIKE 'KFC_SHARED_DB';

-- Verify data is fresh
SELECT COUNT(*), MAX(<timestamp_col>) AS latest
FROM KFC_SHARED_DB.<schema>.<table>;
```

### Outbound (Blue Yonder)

```sql
-- See our outbound shares
SHOW SHARES LIKE 'AMERICOLD_TO_BLUEYONDER';

-- See what's in the share
DESCRIBE SHARE AMERICOLD_TO_BLUEYONDER;

-- Verify secure view content
SELECT COUNT(*) FROM AMERICOLD_DB.SHARED.VW_BLUE_YONDER_FEED;
```

---

## Module 3: Managing the Outbound Share

### Add a New Table/View to the Share

```sql
-- Grant a new view to the existing share
GRANT SELECT ON VIEW AMERICOLD_DB.SHARED.<NEW_VIEW>
    TO SHARE AMERICOLD_TO_BLUEYONDER;
```

### Remove an Object from the Share

```sql
REVOKE SELECT ON VIEW AMERICOLD_DB.SHARED.<VIEW_NAME>
    FROM SHARE AMERICOLD_TO_BLUEYONDER;
```

### Add a New Consumer Account

```sql
ALTER SHARE AMERICOLD_TO_BLUEYONDER
    ADD ACCOUNTS = <NEW_ACCOUNT_LOCATOR>;
```

### Remove a Consumer Account

```sql
ALTER SHARE AMERICOLD_TO_BLUEYONDER
    REMOVE ACCOUNTS = <ACCOUNT_LOCATOR>;
```

---

## Module 4: Troubleshooting

| Issue | Check | Fix |
|-------|-------|-----|
| Blue Yonder says "no data" | `SELECT COUNT(*) FROM VW_BLUE_YONDER_FEED` | If 0 rows, check upstream pipeline |
| Blue Yonder says "access denied" | `DESCRIBE SHARE AMERICOLD_TO_BLUEYONDER` | Verify their account is listed |
| KFC data looks stale | Check with KFC — it's their data | Contact KFC team |
| Share view shows wrong columns | `DESCRIBE VIEW VW_BLUE_YONDER_FEED` | Recreate view with correct SELECT |

---

## Module 5: Emergency - Revoke Access

If you need to immediately stop Blue Yonder from accessing data:

```sql
-- THIS TAKES EFFECT IMMEDIATELY
ALTER SHARE AMERICOLD_TO_BLUEYONDER
    REMOVE ACCOUNTS = <BLUE_YONDER_ACCOUNT_LOCATOR>;
```

See [Share Revocation Runbook](../runbooks/share_revocation.md) for full procedure.

---

## Exercises (Hands-On)

1. Run `SHOW SHARES` and identify inbound vs outbound shares
2. Run `DESCRIBE SHARE AMERICOLD_TO_BLUEYONDER` — what objects are shared?
3. Query the secure view — what columns are visible?
4. Check if sensitive columns (UNIT_COST, SUPPLIER_ID) are exposed (they shouldn't be)

---

## Resources

- [Share Revocation Runbook](../runbooks/share_revocation.md)
- [Quick Reference Card](quick_reference_card.md)
- [Snowflake Docs: Secure Data Sharing](https://docs.snowflake.com/en/user-guide/data-sharing-intro)
