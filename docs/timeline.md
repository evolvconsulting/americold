# Timeline

## Phase Overview

```mermaid
gantt
    title Americold Snowflake Pipeline Delivery
    dateFormat  YYYY-MM-DD
    axisFormat  %b %d

    section Phase 1: Discovery & Design
    Discovery & Requirements       :p1a, 2025-01-20, 3d
    Architecture Design            :p1b, after p1a, 2d
    RBAC + Monitoring Design       :p1c, after p1a, 2d
    Blue Yonder Coordination       :p1d, after p1a, 5d

    section Phase 2: Build
    Ingestion (Stage + Pipe + Task):p2a, after p1b, 4d
    Transform Pipeline             :p2b, after p2a, 2d
    KFC Inbound Share Setup        :p2c, after p1d, 2d
    Blue Yonder App Install + Map  :p2d, after p2b, 5d
    Outbound Share + RBAC          :p2e, after p2d, 2d
    Monitoring + Alerts            :p2f, after p2b, 2d

    section Phase 3: Integration Test
    End-to-End Test                :p3a, after p2e, 3d
    Bug Fixes                      :p3b, after p3a, 3d

    section Phase 4: UAT & Training
    UAT Sessions (Client-Driven)   :p4a, after p3b, 3d
    Admin Training (3 sessions)    :p4b, after p4a, 3d
    Documentation & KT Recording   :p4c, after p4a, 3d

    section Phase 5: Go-Live + Support
    Go-Live                        :milestone, after p4b, 0d
    30-Day Support Window          :p5a, after p4b, 30d
```

> **Note:** Dates above are illustrative. Actual timeline depends on engagement start date and external dependencies (KFC share readiness, Blue Yonder app access).

## Phase Details

### Phase 1: Discovery & Design (Week 1-2)

| Task | Owner | Hours | Dependencies |
|------|-------|-------|--------------|
| Discovery & Requirements Gathering | SA | 4 | Americold stakeholders available |
| Architecture Design & Documentation | SA | 4 | Requirements complete |
| Monitoring & Alerting Design | SA | 2 | Architecture approved |
| Blue Yonder Coordination (Technical) | SA | 2 | BY app access granted |
| Final Architecture Review & Handoff | SA | 2 | All design complete |
| **Phase 1 Total** | **SA** | **14** | |

**Exit Criteria:** Architecture doc approved, RBAC design signed off, KFC confirmed share-ready, BY app access confirmed.

---

### Phase 2: Build (Week 2-4)

| Task | Owner | Hours | Dependencies |
|------|-------|-------|--------------|
| Oracle CSV Ingestion (Snowpipe) | DE | 4 | S3 bucket + CSV format confirmed |
| Transform Pipeline (Stream + Task) | DE | 5 | Raw table populated |
| Pipeline Health Alerts | DE | 2 | Transform pipeline working |
| KFC Inbound Data Share | DE | 2 | KFC has created their share |
| Blue Yonder Native App | DE | 7 | App installed + KFC data available |
| Outbound Secure View + Share | DE | 2 | App output validated |
| RBAC Implementation | DE | 2 | RBAC design from SA |
| Retention & Time Travel Config | DE | 1 | All tables created |
| Cost Monitoring + Warehouse Config | DE | 1 | Warehouse in use |
| **Phase 2 Total** | **DE** | **26** | |

**Exit Criteria:** Pipeline runs end-to-end with sample data, shares active on both sides, alerts firing correctly.

---

### Phase 3: Integration Test (Week 4-5)

| Task | Owner | Hours | Dependencies |
|------|-------|-------|--------------|
| End-to-End Integration Test | DE | 2 | Phase 2 complete |
| Bug Fixes / Iteration | DE | 4 | Issues found in testing |
| KFC + BY External Account Testing | CP + DE | 2 | External partners available |
| **Phase 3 Total** | **DE + CP** | **8** | |

**Exit Criteria:** Data flows from Oracle → Snowflake → Blue Yonder with correct values. KFC share queryable. Alerts validated.

---

### Phase 4: UAT & Training (Week 5-6)

| Task | Owner | Hours | Dependencies |
|------|-------|-------|--------------|
| UAT Test Plan & Scripts | DE | 2 | Phase 3 passed |
| UAT Execution (Joint Sessions) | DE + SA | 2 | Americold team available |
| UAT Bug Fixes & Retest | DE | 3 | Issues found in UAT |
| Admin Training - Pipeline Ops | DE | 2 | Pipeline stable |
| Admin Training - Share Management | SA | 2 | Shares working |
| Admin Training - Blue Yonder App | DE | 2 | App config stable |
| Training Materials & Quick-Ref Guide | DE | 3 | Training sessions complete |
| Knowledge Transfer Session (Recorded) | SA | 2 | All components stable |
| **Phase 4 Total** | **DE + SA** | **18** | |

**Exit Criteria:** Americold team can independently operate pipeline, troubleshoot common issues, and manage shares. Recorded KT available.

---

### Phase 5: Go-Live + Support (Week 6-10)

| Task | Owner | Hours | Dependencies |
|------|-------|-------|--------------|
| 30-Day Post-Go-Live Support | DE + SA | 4 | Go-live complete |
| **Phase 5 Total** | **DE + SA** | **4** | |

**Exit Criteria:** No critical issues for 30 days. Client operating independently.

---

## Critical Path

```mermaid
flowchart LR
    A[KFC Share Ready] --> B[BY App Install]
    C[Oracle CSV Format Confirmed] --> D[Snowpipe Setup]
    D --> E[Transform Pipeline]
    E --> B
    B --> F[Outbound Share]
    F --> G[Integration Test]
    G --> H[UAT]
    H --> I[Go-Live]
```

**Critical path dependencies:**
1. KFC must have their share configured before Blue Yonder app can join data
2. Oracle CSV format must be finalized before ingestion can be built
3. Blue Yonder app mapping is the longest single task and blocks the outbound share

## Project Management Touchpoints (Client Partner)

| Touchpoint | Hours | When |
|------------|-------|------|
| Kickoff + Stakeholder Alignment | 2 | Week 1 |
| Weekly Check-ins | 2 | Weeks 2-5 |
| KFC Coordination | 2 | Weeks 1-3 |
| Blue Yonder Coordination (Business) | 2 | Weeks 1-4 |
| UAT Coordination + Sign-off | 2 | Week 5 |
| Final Delivery / Handoff Meeting | 1 | Week 6 |
| **CP Total** | **11** | |
