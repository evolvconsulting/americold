# Architecture

## Data Flow Diagram

```mermaid
flowchart TB
    subgraph External Sources
        KFC_SF[KFC Snowflake Account]
        ORACLE[Oracle Database<br/>On-Premises]
    end

    subgraph Cloud Storage
        S3[S3 Bucket / Azure Blob<br/>CSV Landing Zone]
    end

    subgraph Americold Snowflake Account
        direction TB
        
        subgraph Inbound
            KFC_DB[(KFC_SHARED_DB<br/>Database from Share)]
            EXT_STAGE[External Stage<br/>@ITEM_MASTER_STAGE]
            PIPE[Snowpipe<br/>ITEM_MASTER_PIPE]
            RAW[(RAW.ITEM_MASTER<br/>Landing Table)]
        end

        subgraph Transform
            STREAM[Stream<br/>ITEM_MASTER_STREAM]
            TASK[Task<br/>TRANSFORM_ITEM_MASTER]
            CLEAN[(CURATED.ITEM_MASTER<br/>Cleaned Table)]
        end

        subgraph Native App
            BY_APP[Blue Yonder Native App<br/>Marketplace Install]
            JOINED[(CURATED.KFC_ITEM_MAPPED<br/>Joined Output)]
        end

        subgraph Outbound
            SEC_VIEW[Secure View<br/>SHARED.VW_BLUE_YONDER_FEED]
            SHARE[Share<br/>AMERICOLD_TO_BLUEYONDER]
        end

        subgraph Monitoring
            ALERT1[Alert: Snowpipe Failure]
            ALERT2[Alert: Missing Daily File]
            ALERT3[Alert: Row Count Threshold]
            RMON[Resource Monitor]
        end
    end

    subgraph External Consumers
        BY_SF[Blue Yonder Snowflake Account]
    end

    KFC_SF -->|Secure Data Share<br/>Zero-Copy| KFC_DB
    ORACLE -->|Daily CSV Export<br/>~200MB| S3
    S3 -->|Auto-Ingest Notification| PIPE
    PIPE --> RAW
    RAW --> STREAM
    STREAM --> TASK
    TASK --> CLEAN
    KFC_DB --> BY_APP
    CLEAN --> BY_APP
    BY_APP --> JOINED
    JOINED --> SEC_VIEW
    SEC_VIEW --> SHARE
    SHARE -->|Secure Data Share<br/>Zero-Copy| BY_SF
```

## Component Architecture

```mermaid
C4Context
    title Americold Data Pipeline - Component View

    Person(americold_ops, "Americold Ops Team", "Monitors pipeline, manages shares")
    
    System_Boundary(sf, "Snowflake Account") {
        System(ingestion, "Ingestion Layer", "Snowpipe + External Stage")
        System(transform, "Transform Layer", "Streams + Tasks")
        System(app, "Blue Yonder App", "Native App - Join/Map")
        System(sharing, "Sharing Layer", "Secure Views + Shares")
        System(monitoring, "Monitoring", "Alerts + Resource Monitors")
    }

    System_Ext(kfc, "KFC Snowflake", "Data Provider")
    System_Ext(oracle, "Oracle (via S3)", "Item Master Source")
    System_Ext(by, "Blue Yonder Snowflake", "Data Consumer")

    Rel(kfc, sf, "Inbound Share")
    Rel(oracle, ingestion, "CSV via Snowpipe")
    Rel(ingestion, transform, "Stream triggers")
    Rel(transform, app, "Curated data")
    Rel(app, sharing, "Mapped output")
    Rel(sharing, by, "Outbound Share")
    Rel(americold_ops, monitoring, "Monitors")
```

## Sequence Diagram: Daily Pipeline Execution

```mermaid
sequenceDiagram
    participant Oracle
    participant S3 as Cloud Storage
    participant SP as Snowpipe
    participant Raw as Raw Table
    participant Stream
    participant Task as Transform Task
    participant Clean as Curated Table
    participant App as Blue Yonder App
    participant View as Secure View
    participant BY as Blue Yonder

    Oracle->>S3: Daily CSV export (~200MB)
    S3->>SP: SQS/Event notification
    SP->>Raw: COPY INTO (auto-ingest)
    Stream->>Stream: Detects new rows
    Task->>Clean: Scheduled transform (every 15min or on-stream)
    App->>App: Joins KFC share + Item Master
    App->>View: Output to mapped table
    Note over View,BY: Blue Yonder queries the<br/>secure view via their share<br/>on their own schedule
```

## Database Schema Layout

```
AMERICOLD_DB
├── RAW (schema)
│   ├── ITEM_MASTER              -- Landing table from Snowpipe
│   └── ITEM_MASTER_STREAM       -- CDC stream
├── CURATED (schema)
│   ├── ITEM_MASTER              -- Cleaned/transformed
│   └── KFC_ITEM_MAPPED          -- Output from Blue Yonder app
├── SHARED (schema)
│   └── VW_BLUE_YONDER_FEED     -- Secure view for outbound share
└── MONITORING (schema)
    └── PIPELINE_LOG             -- Alert/audit logging

KFC_SHARED_DB                    -- Database created from KFC's share
└── (schemas/views as defined by KFC)
```

## Network & Security

| Component | Security Control |
|-----------|-----------------|
| KFC Inbound Share | Snowflake-native share (no data movement, no credentials) |
| Oracle CSV | Encrypted at rest (S3 SSE) + in transit (TLS) |
| Snowpipe | IAM role-based access to S3 bucket |
| Blue Yonder App | Runs inside Americold's account (data never leaves) |
| Outbound Share | Secure view only (optimizer bypass prevention) |
| RBAC | 3 custom roles: INGEST, TRANSFORM, SHARE_ADMIN |
| Warehouse | XS, auto-suspend 60s, resource monitor at 80%/100% |

## Key Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Ingestion method | Snowpipe (serverless) | Auto-ingest on file arrival, no warehouse scheduling needed |
| Transform trigger | Stream + Task | Near-real-time; only processes new rows |
| Share type | Direct Share (not Listing) | Simpler for 1:1 relationship; no marketplace overhead |
| View security | Secure View | Prevents optimizer info leakage to consumer |
| Monitoring | Snowflake Alerts | Native, no external tooling needed |
| Environment | Single (prod only) | Volume and complexity don't warrant dev/staging |
