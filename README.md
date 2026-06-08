# Americold x Snowflake: KFC / Blue Yonder Data Pipeline

## Overview

Turnkey data pipeline solution for Americold Logistics to:
1. Receive supply chain data from KFC via Snowflake zero-copy data share
2. Ingest daily "Item Master" dataset from Oracle (CSV)
3. Join/map datasets using Blue Yonder Native App
4. Share enriched output to Blue Yonder via Snowflake data share

**Total Estimated Effort:** ~87 hours | **Volume:** ~200MB/day | **Snowflake Cost:** <$5k/yr

---

## Architecture

```mermaid
flowchart LR
    subgraph External
        KFC[KFC<br/>Snowflake Account]
        Oracle[Oracle<br/>On-Prem]
        BY[Blue Yonder<br/>Snowflake Account]
    end

    subgraph Americold Snowflake
        direction TB
        KFC_DB[(KFC Shared DB<br/>Zero-Copy)]
        RAW[(Item Master<br/>Raw Table)]
        CLEAN[(Item Master<br/>Cleaned)]
        APP[Blue Yonder<br/>Native App]
        VIEW[(Secure View<br/>Outbound)]
    end

    KFC -->|Secure Data Share| KFC_DB
    Oracle -->|CSV → S3 → Snowpipe| RAW
    RAW -->|Stream + Task| CLEAN
    KFC_DB --> APP
    CLEAN --> APP
    APP --> VIEW
    VIEW -->|Secure Data Share| BY
```

---

## Role Summary

| Role | Hours | Responsibility |
|------|-------|----------------|
| Solution Architect | 20 | Design, coordination, training, KT |
| Data Engineer | 51 | Build, test, document, train, post-go-live |
| Client Partner | 11 | PM, coordination, UAT facilitation |
| **Total** | **~87** | |

---

## Personas Required

### Our Team

| Persona | Skills Needed | Engagement Pattern |
|---------|--------------|-------------------|
| **Solution Architect** | Snowflake architecture, data sharing, RBAC design, stakeholder communication | Heavy in Phase 1 (Discovery/Design), advisory in Phase 2 (Build), present for Phase 4 (UAT/Training) |
| **Data Engineer** | Snowflake SQL (Snowpipe, Streams, Tasks, Shares), cloud storage (S3/Azure), Native Apps | Light in Phase 1, heavy in Phases 2-4, async in Phase 5 (Support) |
| **Client Partner** | Project management, stakeholder management, vendor coordination | Continuous low-touch across all phases |

### Americold Team (Client)

| Persona | Skills Needed | When Needed |
|---------|--------------|-------------|
| **Data/Platform Admin** | Snowflake ACCOUNTADMIN or equivalent, can grant roles and create warehouses | Phase 1 (access setup) + Phase 4 (UAT) |
| **Operations/Analytics User** | Basic Snowflake SQL, can run queries, monitor dashboards | Phase 4 (Training recipient) + Phase 5 (Day-to-day owner) |
| **IT/Infrastructure** | Owns Oracle CSV export job, can configure cloud storage bucket | Phase 2 (Ingestion setup) |
| **Security/Compliance (optional)** | Reviews RBAC, network policies if required | Phase 1 if needed |

### External Partners

| Persona | Organization | When Needed |
|---------|-------------|-------------|
| **Share Admin** | KFC | Phase 2 — must create/configure their outbound share |
| **App Support / SE** | Blue Yonder | Phase 2-3 — field mapping support for their Native App |
| **Account Team** | Blue Yonder | Phase 2 — inbound share consumer account setup |

---

## Project Phases

| Phase | Focus | Lead | Key Deliverables |
|-------|-------|------|-----------------|
| 1 - Discovery & Design | Requirements, architecture, RBAC design | SA | Architecture doc, role grants, SLA definitions |
| 2 - Build | Pipeline, transforms, shares, alerting | DE | Working pipeline end-to-end |
| 3 - Integration Test | Cross-account testing with KFC + BY | DE + CP | Validated data flow, bug fixes |
| 4 - UAT & Training | Client testing, enablement, documentation | DE + SA | Trained staff, runbooks, quick-ref guide |
| 5 - Go-Live + Support | 30-day async support window | DE + SA | Self-sufficient client operations |

---

## Quick Links

| Document | Description |
|----------|-------------|
| [Architecture](docs/architecture.md) | Detailed architecture with data flow, components, and sequence diagrams |
| [Timeline](docs/timeline.md) | Phase-by-phase timeline with dependencies |
| [Role Breakdown](docs/role-breakdown.md) | Detailed hours by role and phase |
| [Assumptions & Risks](docs/assumptions-and-risks.md) | Project assumptions, risks, and mitigations |
| [Phase 2 Upsell](docs/phase2-upsell.md) | Security/governance add-ons for follow-on engagement |
| [SQL Templates](sql/) | Ready-to-customize Snowflake SQL for all pipeline components |
| [Runbooks](runbooks/) | Operational procedures for day-to-day management |
| [Training Materials](training/) | Guides, cheat sheets, and UAT test plan |
| [Estimate Spreadsheet](estimate/) | Detailed hour estimates (.xlsx) |

---

## Status Tracker

| Phase | Owner | Status |
|-------|-------|--------|
| Discovery & Design | SA | Not Started |
| Build - Ingestion | DE | Not Started |
| Build - Data Modeling | DE | Not Started |
| Build - Sharing | DE | Not Started |
| Build - Monitoring | DE | Not Started |
| Integration Test | DE + CP | Not Started |
| UAT & Training | DE + SA | Not Started |
| Go-Live | All | Not Started |
