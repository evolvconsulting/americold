-- ============================================================
-- SNOWPIPE
-- Auto-Ingest for Oracle Item Master CSV
-- ============================================================
-- Run as: AMERICOLD_INGEST_ROLE

USE ROLE AMERICOLD_INGEST_ROLE;
USE WAREHOUSE AMERICOLD_PIPELINE_WH;
USE SCHEMA AMERICOLD_DB.RAW;

CREATE PIPE IF NOT EXISTS ITEM_MASTER_PIPE
    AUTO_INGEST = TRUE
    COMMENT = 'Auto-ingests Oracle Item Master CSV files from S3 on arrival'
AS
COPY INTO ITEM_MASTER (
    _SOURCE_FILE,
    _ROW_NUMBER,
    ITEM_ID,
    ITEM_DESCRIPTION,
    CATEGORY,
    SUBCATEGORY,
    SUPPLIER_ID,
    SUPPLIER_NAME,
    UNIT_COST,
    UNIT_OF_MEASURE,
    PACK_SIZE,
    WEIGHT_LBS,
    TEMPERATURE_ZONE,
    SHELF_LIFE_DAYS,
    ACTIVE_FLAG,
    EFFECTIVE_DATE,
    EXPIRATION_DATE,
    LAST_MODIFIED
)
FROM (
    SELECT
        METADATA$FILENAME,
        METADATA$FILE_ROW_NUMBER,
        $1,   -- ITEM_ID
        $2,   -- ITEM_DESCRIPTION
        $3,   -- CATEGORY
        $4,   -- SUBCATEGORY
        $5,   -- SUPPLIER_ID
        $6,   -- SUPPLIER_NAME
        $7,   -- UNIT_COST
        $8,   -- UNIT_OF_MEASURE
        $9,   -- PACK_SIZE
        $10,  -- WEIGHT_LBS
        $11,  -- TEMPERATURE_ZONE
        $12,  -- SHELF_LIFE_DAYS
        $13,  -- ACTIVE_FLAG
        $14,  -- EFFECTIVE_DATE
        $15,  -- EXPIRATION_DATE
        $16   -- LAST_MODIFIED
    FROM @ITEM_MASTER_STAGE
)
FILE_FORMAT = (FORMAT_NAME = 'ITEM_MASTER_CSV_FORMAT')
ON_ERROR = 'SKIP_FILE';

-- After creation, get the SQS ARN for S3 event notification setup:
-- SHOW PIPES LIKE 'ITEM_MASTER_PIPE';
-- Note the notification_channel column value → configure in AWS S3 bucket events
