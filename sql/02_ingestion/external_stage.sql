-- ============================================================
-- EXTERNAL STAGE
-- S3 (or Azure/GCS) Stage for Oracle CSV Landing
-- ============================================================
-- Run as: AMERICOLD_INGEST_ROLE

USE ROLE AMERICOLD_INGEST_ROLE;
USE WAREHOUSE AMERICOLD_PIPELINE_WH;
USE SCHEMA AMERICOLD_DB.RAW;

-- Option A: AWS S3
CREATE STAGE IF NOT EXISTS ITEM_MASTER_STAGE
    URL = 's3://<YOUR_BUCKET_NAME>/item_master/'  -- TODO: Replace with actual bucket
    STORAGE_INTEGRATION = <YOUR_STORAGE_INTEGRATION>  -- TODO: Replace with integration name
    FILE_FORMAT = ITEM_MASTER_CSV_FORMAT
    COMMENT = 'Landing zone for Oracle Item Master daily CSV exports';

-- Option B: Azure Blob (uncomment if using Azure)
-- CREATE STAGE IF NOT EXISTS ITEM_MASTER_STAGE
--     URL = 'azure://<ACCOUNT>.blob.core.windows.net/<CONTAINER>/item_master/'
--     STORAGE_INTEGRATION = <YOUR_STORAGE_INTEGRATION>
--     FILE_FORMAT = ITEM_MASTER_CSV_FORMAT;

-- Option C: GCS (uncomment if using GCP)
-- CREATE STAGE IF NOT EXISTS ITEM_MASTER_STAGE
--     URL = 'gcs://<YOUR_BUCKET>/item_master/'
--     STORAGE_INTEGRATION = <YOUR_STORAGE_INTEGRATION>
--     FILE_FORMAT = ITEM_MASTER_CSV_FORMAT;

-- Verify stage
-- LIST @ITEM_MASTER_STAGE;
