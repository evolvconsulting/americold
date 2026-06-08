-- ============================================================
-- CURATED VIEW
-- Secure View for Downstream Consumption
-- ============================================================
-- Run as: AMERICOLD_TRANSFORM_ROLE

USE ROLE AMERICOLD_TRANSFORM_ROLE;
USE WAREHOUSE AMERICOLD_PIPELINE_WH;
USE SCHEMA AMERICOLD_DB.CURATED;

-- Curated table (target for MERGE task)
CREATE TABLE IF NOT EXISTS ITEM_MASTER (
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
    TEMPERATURE_ZONE    VARCHAR,
    SHELF_LIFE_DAYS     NUMBER,
    ACTIVE_FLAG         BOOLEAN,
    EFFECTIVE_DATE      DATE,
    EXPIRATION_DATE     DATE,
    LAST_MODIFIED       TIMESTAMP_NTZ,
    _SOURCE_FILE        VARCHAR,
    _TRANSFORMED_AT     TIMESTAMP_NTZ,
    
    CONSTRAINT PK_ITEM_MASTER PRIMARY KEY (ITEM_ID)
)
DATA_RETENTION_TIME_IN_DAYS = 90
COMMENT = 'Curated Item Master - cleaned, deduped, ready for Blue Yonder app';
