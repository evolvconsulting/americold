# Assumptions & Risks

## Assumptions

| # | Assumption | Impact if Wrong |
|---|-----------|-----------------|
| 1 | KFC already has a Snowflake account and is willing to create the share (or we set up a Reader Account) | Adds 4-8 hrs for Reader Account setup + requires Americold to fund the reader compute |
| 2 | Oracle CSV export mechanism already exists — Americold owns the extract job | If we need to build the Oracle extract, add 8-16 hrs + Oracle expertise |
| 3 | Blue Yonder Native App is available on Snowflake Marketplace and supports their use case | If not on Marketplace, may need custom ETL for BY mapping (+20 hrs) |
| 4 | Single environment (no separate dev/staging/prod) — prod-only build | If they need dev + prod, multiply infra work by 1.5x |
| 5 | ~200MB daily volume — no performance engineering or large warehouse needed | If volume is significantly higher, may need Medium warehouse + partition strategy |
| 6 | No cross-region replication / DR required at this scale | Cross-region replication adds 4-6 hrs + ongoing cost |
| 7 | Americold has at least 1 person available for UAT testing and to receive training | Without a recipient, training is wasted — reschedule risk |
| 8 | Blue Yonder will provide support/documentation for their native app field mapping | If BY is unresponsive, the 7-hr app task could stretch to 14+ |
| 9 | Americold can grant ACCOUNTADMIN (or delegated equiv) access for initial setup | Without admin access, every DDL requires a ticket to their team |
| 10 | CSV file format is stable and documented (delimiter, encoding, header row, date formats) | Schema discovery adds 2-4 hrs to ingestion phase |

---

## Risks

| # | Risk | Likelihood | Impact | Severity | Mitigation |
|---|------|-----------|--------|----------|------------|
| 1 | **KFC delay in setting up their share** | Medium | High | **High** | Flag as prerequisite in SOW with hard deadline. Offer Reader Account as fallback. Start other work first. |
| 2 | **Blue Yonder app field mapping complexity** | Medium | High | **High** | Get BY involved early in discovery. Budget 7hrs but flag 12hr ceiling in SOW. Request BY SE support. |
| 3 | **Oracle schema changes mid-project** | Low | Medium | **Medium** | Schema change protocol in runbook. Request schema freeze during build window. Version the file format. |
| 4 | **Americold internal approvals (RBAC / security)** | Medium | Medium | **Medium** | Start RBAC design in Week 1. Submit for approval before build begins. Have SA present to security team. |
| 5 | **Americold staff availability for UAT / training** | Medium | Medium | **Medium** | Schedule UAT sessions in SOW with committed dates. Offer recorded sessions as backup. |
| 6 | **Blue Yonder app upgrade breaks mapping** | Low | High | **Medium** | Pin app version during build. Include upgrade process in runbook. 30-day support covers initial risk. |
| 7 | **S3 bucket permissions / cross-account access issues** | Low | Low | **Low** | Standard IAM role setup. Test with single file before full pipeline build. |
| 8 | **CSV file arrives late or not at all** | Medium | Low | **Low** | Alert fires within SLA window. Runbook covers manual re-trigger. Not a project risk — operational. |

---

## Risk Matrix

```mermaid
quadrantChart
    title Risk Assessment
    x-axis Low Likelihood --> High Likelihood
    y-axis Low Impact --> High Impact
    quadrant-1 Monitor
    quadrant-2 Mitigate Actively
    quadrant-3 Accept
    quadrant-4 Watch

    KFC Share Delay: [0.5, 0.8]
    BY App Complexity: [0.5, 0.8]
    Oracle Schema Change: [0.3, 0.5]
    Internal Approvals: [0.5, 0.5]
    Staff Availability: [0.5, 0.5]
    BY App Upgrade: [0.2, 0.7]
    S3 Permissions: [0.3, 0.3]
    Late CSV: [0.6, 0.2]
```

---

## Dependency Map

| Dependency | Owner | Needed By | Status |
|-----------|-------|-----------|--------|
| KFC Snowflake account locator | KFC | Week 2 | Not Started |
| KFC share created and accessible | KFC | Week 3 | Not Started |
| Oracle CSV sample file | Americold IT | Week 1 | Not Started |
| S3 bucket (or Azure Blob) provisioned | Americold IT | Week 2 | Not Started |
| Blue Yonder app Marketplace listing confirmed | Blue Yonder | Week 1 | Not Started |
| Blue Yonder consumer account locator | Blue Yonder | Week 4 | Not Started |
| Americold Snowflake ACCOUNTADMIN access | Americold | Week 1 | Not Started |
| Americold ops team member identified for training | Americold | Week 4 | Not Started |

---

## Contingency Budget

If top risks materialize, estimated additional hours:

| Scenario | Additional Hours | Additional Cost |
|----------|-----------------|-----------------|
| KFC needs Reader Account instead of share | +4 | ~$1.5k |
| Blue Yonder app mapping takes 2x | +7 | ~$2.5k |
| Both top risks hit | +11 | ~$4k |

**Recommendation:** Quote at 90-100 hours to absorb one risk materialization without change order.
