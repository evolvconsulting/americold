-- ============================================================
-- RAW TABLE
-- Landing Table for Oracle Item Master
-- ============================================================
-- Run as: AMERICOLD_INGEST_ROLE
-- TODO: Replace column definitions with actual Oracle schema

USE ROLE AMERICOLD_INGEST_ROLE;
USE WAREHOUSE AMERICOLD_PIPELINE_WH;
USE SCHEMA AMERICOLD_DB.RAW;

CREATE TABLE IF NOT EXISTS ITEM_MASTER (
    -- Metadata columns (added by pipeline)
    _LOADED_AT          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    _SOURCE_FILE        VARCHAR,
    _ROW_NUMBER         NUMBER,

    -- Business columns (TODO: replace with actual Oracle schema)
    ITEM_ID             VARCHAR NOT NULL,
    ITEM_DESCRIPTION    VARCHAR,
    CATEGORY            VARCHAR,
    SUBCATEGORY         VARCHAR,
    SUPPLIER_ID         VARCHAR,
    SUPPLIER_NAME       VARCHAR,
    UNIT_COST           NUMBER(12,4),
    UNIT_OF_MEASURE     VARCHAR,
    PACK_SIZE           NUMBER,
    WEIGHT_LBS          NUMBER(10,3),
    TEMPERATURE_ZONE    VARCHAR,        -- e.g., FROZEN, REFRIGERATED, AMBIENT
    SHELF_LIFE_DAYS     NUMBER,
    ACTIVE_FLAG         BOOLEAN,
    EFFECTIVE_DATE      DATE,
    EXPIRATION_DATE     DATE,
    LAST_MODIFIED       TIMESTAMP_NTZ
)
DATA_RETENTION_TIME_IN_DAYS = 14
COMMENT = 'Raw landing table for Oracle Item Master daily CSV. Loaded via Snowpipe.';
