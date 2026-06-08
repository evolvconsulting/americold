-- ============================================================
-- FILE FORMAT
-- Oracle Item Master CSV Definition
-- ============================================================
-- Run as: AMERICOLD_INGEST_ROLE

USE ROLE AMERICOLD_INGEST_ROLE;
USE WAREHOUSE AMERICOLD_PIPELINE_WH;
USE SCHEMA AMERICOLD_DB.RAW;

CREATE FILE FORMAT IF NOT EXISTS ITEM_MASTER_CSV_FORMAT
    TYPE = 'CSV'
    FIELD_DELIMITER = ','           -- TODO: Confirm delimiter with Americold
    RECORD_DELIMITER = '\n'
    SKIP_HEADER = 1                 -- TODO: Confirm header row exists
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    NULL_IF = ('', 'NULL', 'null')
    EMPTY_FIELD_AS_NULL = TRUE
    TRIM_SPACE = TRUE
    ERROR_ON_COLUMN_COUNT_MISMATCH = TRUE
    DATE_FORMAT = 'YYYY-MM-DD'     -- TODO: Confirm date format from Oracle
    TIMESTAMP_FORMAT = 'YYYY-MM-DD HH24:MI:SS'
    COMMENT = 'Oracle Item Master daily CSV export format';
